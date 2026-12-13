import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:purchases_flutter/purchases_flutter.dart';

/// Result of a purchase attempt, mapped from RevenueCat error codes so the UI
/// never has to know the SDK's exception types.
enum PurchaseOutcome {
  success,
  pending,
  cancelled,

  /// Store unreachable: offline, timeout, or DNS blocked.
  network,

  /// Payment declined or the user is not allowed to pay.
  declined,

  /// This Google account already owns the subscription.
  alreadyOwned,

  /// Play Billing is unavailable or misconfigured on this device.
  billingUnavailable,

  /// Anything else.
  failed,
}

/// Why an offerings request did not produce a usable plan list. The paywall
/// must not show "check your internet" for a store-side configuration gap.
enum OfferingsError {
  none,

  /// RevenueCat is not configured (missing API key) or the user is not signed
  /// in yet, so no request was made.
  notConfigured,

  /// The request reached the store/Billing but failed (offline, timeout, store
  /// outage).
  network,

  /// The request worked but the current offering has no packages (plan not
  /// configured in the RevenueCat dashboard / Play Console).
  empty,
}

/// Offerings plus a reason when they are missing.
class OfferingsResult {
  final Offerings? offerings;
  final OfferingsError error;

  const OfferingsResult(this.offerings, this.error);

  List<Package> get packages =>
      offerings?.current?.availablePackages ?? const <Package>[];
}

/// RevenueCat identity, local entitlement state, and server reconciliation.
/// The RevenueCat public SDK key is supplied at build time; secret keys stay
/// in the Cloudflare Worker environment.
class ProService extends ChangeNotifier with WidgetsBindingObserver {
  ProService._();
  static final ProService instance = ProService._();

  static const String _revenueCatApiKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_API_KEY',
  );
  static const String _workerUrl = String.fromEnvironment(
    'FITGENIE_WORKER_URL',
    defaultValue: 'https://fitgenie-ai.fahadsaeed2622.workers.dev',
  );
  static const String _entitlementId = 'pro';

  bool _configured = false;
  bool _isPro = false;
  bool _busy = false;
  bool _pending = false;
  bool _identitySynced = false;
  String? _uid;
  CustomerInfo? _customerInfo;
  Offerings? _offerings;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  bool get isPro => _isPro;
  bool get isConfigured => _configured;
  bool get isBusy => _busy;
  bool get isPending => _pending;
  bool get canPurchase => _configured && _uid != null && _identitySynced;

  /// Active Pro entitlement, if the SDK has reported one.
  EntitlementInfo? get entitlement =>
      _customerInfo?.entitlements.active[_entitlementId];

  /// Store product id of the active plan (e.g. `fitgenie_pro_yearly`).
  String? get activeProductId => entitlement?.productIdentifier;

  /// Last offerings fetched by the paywall/profile, so price chips do not
  /// trigger a second store round-trip.
  Offerings? get cachedOfferings => _offerings;

  String? get monthlyPrice => _priceOf(PackageType.monthly);
  String? get yearlyPrice => _priceOf(PackageType.annual);

  String? _priceOf(PackageType type) {
    final packages =
        _offerings?.current?.availablePackages ?? const <Package>[];
    for (final p in packages) {
      if (p.packageType == type) return p.storeProduct.priceString;
    }
    return null;
  }

  /// True when the store reported a payment problem on the active plan
  /// (Play keeps Pro alive during the grace period). The profile shows a small
  /// banner so the user can fix the payment method before Pro ends.
  bool get hasBillingIssue => entitlement?.billingIssueDetectedAt != null;

  /// True when the active store product looks like the yearly plan.
  bool get isYearlyPlan {
    final id = (activeProductId ?? '').toLowerCase();
    return id.contains('year') || id.contains('annual');
  }

  /// True only when the store says the subscription will renew.
  bool get willRenew => entitlement?.willRenew ?? false;

  /// End of the paid period (renewal date when auto-renewing).
  DateTime? get proExpiresAt {
    final raw = entitlement?.expirationDate;
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  /// True when any active package carries an introductory / free-trial offer.
  /// Read from the SDK so a trial is never promised when the store has none.
  static IntroductoryPrice? trialOfferOf(Package package) =>
      package.storeProduct.introductoryPrice;

  Future<void> initialize() async {
    if (_configured) return;
    if (_revenueCatApiKey.trim().isEmpty) {
      debugPrint('RevenueCat disabled: pass REVENUECAT_ANDROID_API_KEY');
      return;
    }

    try {
      if (kDebugMode) await Purchases.setLogLevel(LogLevel.debug);
      await Purchases.configure(
        PurchasesConfiguration(_revenueCatApiKey.trim()),
      );
      _configured = true;
      Purchases.addCustomerInfoUpdateListener(_onCustomerInfoUpdated);
      WidgetsBinding.instance.addObserver(this);
    } catch (error) {
      debugPrint('RevenueCat initialization failed: $error');
    }
  }

  Future<void> identify(User? user) async {
    if (!_configured) return;
    final nextUid = user?.uid;
    if (_uid == nextUid && _identitySynced) {
      if (nextUid != null) await refresh();
      return;
    }

    final uidChanged = _uid != nextUid;
    if (uidChanged) {
      await _subscription?.cancel();
      _subscription = null;
      _uid = nextUid;
      _identitySynced = false;
      _isPro = false;
      _pending = false;
      _customerInfo = null;
      notifyListeners();
    }

    if (nextUid == null) {
      _identitySynced = false;
      _isPro = false;
      notifyListeners();
      try {
        await Purchases.logOut();
      } catch (error) {
        debugPrint('RevenueCat logout failed: $error');
      }
      return;
    }

    try {
      final result = await Purchases.logIn(nextUid);
      // Beech mein account badal gaya to purane user ka result apply na karo.
      if (_uid != nextUid) return;
      _identitySynced = true;
      _applyCustomerInfo(result.customerInfo);
    } catch (error) {
      // Identity sync fail: RevenueCat abhi bhi purane user par ho sakta hai,
      // is liye uski customer info ko naye account par apply nahi karte.
      debugPrint('RevenueCat login failed: $error');
    }

    if (uidChanged) {
      _subscription = FirebaseFirestore.instance
          .collection('users')
          .doc(nextUid)
          .snapshots()
          .listen((snapshot) {
        final subscription = snapshot.data()?['subscription'];
        if (subscription is Map<String, dynamic> &&
            subscription['isPro'] == true) {
          // pro-expiry-fix: purana flag ignore karo agar expiry guzar chuki ho.
          final exp = subscription['expiresAtMs'];
          final expired = exp is num &&
              exp.toInt() <= DateTime.now().millisecondsSinceEpoch;
          if (!expired) _setIsPro(true);
        }
      }, onError: (Object error) {
        debugPrint('Subscription status listener failed: $error');
      });
    }

    if (_identitySynced) await refresh();
  }

  /// Re-runs the RevenueCat login for the signed-in user. Called when the
  /// paywall opens but [canPurchase] is false, so a failed startup login does
  /// not leave a purchase button that does nothing.
  Future<bool> retryIdentity() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    await initialize();
    if (!_configured) return false;
    if (_uid != user.uid) {
      await identify(user);
      return canPurchase;
    }
    try {
      final result = await Purchases.logIn(user.uid);
      if (_uid != user.uid) return false;
      _identitySynced = true;
      _applyCustomerInfo(result.customerInfo);
      return true;
    } catch (error) {
      debugPrint('RevenueCat retry login failed: $error');
      return false;
    }
  }

  Future<Offerings?> getOfferings() async => (await fetchOfferings()).offerings;

  /// Like [getOfferings] but tells the UI *why* there is nothing to show.
  Future<OfferingsResult> fetchOfferings() async {
    if (!_configured || _uid == null) {
      return const OfferingsResult(null, OfferingsError.notConfigured);
    }
    try {
      final offerings = await Purchases.getOfferings();
      _offerings = offerings;
      if (offerings.current == null ||
          offerings.current!.availablePackages.isEmpty) {
        return OfferingsResult(offerings, OfferingsError.empty);
      }
      return OfferingsResult(offerings, OfferingsError.none);
    } catch (error) {
      debugPrint('RevenueCat offerings failed: $error');
      return const OfferingsResult(null, OfferingsError.network);
    }
  }

  Future<PurchaseOutcome> purchase(Package package) async {
    if (_busy || !canPurchase) return PurchaseOutcome.failed;
    _busy = true;
    _pending = false;
    notifyListeners();
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _applyCustomerInfo(result.customerInfo);
      // Worker/webhook ke update mein thori der lag sakti hai; scan/chat
      // foran chal saken is liye kuch retries.
      await _syncSubscriptionWithWorker(retryUntilActive: true);
      return _isPro ? PurchaseOutcome.success : PurchaseOutcome.pending;
    } on PlatformException catch (error) {
      final outcome = _outcomeFor(PurchasesErrorHelper.getErrorCode(error));
      if (outcome == PurchaseOutcome.pending) _pending = true;
      if (outcome != PurchaseOutcome.cancelled) {
        debugPrint(
            'RevenueCat purchase failed: ${error.code} ${error.message}');
      }
      return outcome;
    } catch (error) {
      debugPrint('RevenueCat purchase failed: $error');
      return PurchaseOutcome.failed;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Maps store errors to outcomes the paywall can explain to the user.
  static PurchaseOutcome _outcomeFor(PurchasesErrorCode code) {
    switch (code) {
      case PurchasesErrorCode.purchaseCancelledError:
        return PurchaseOutcome.cancelled;
      case PurchasesErrorCode.paymentPendingError:
        return PurchaseOutcome.pending;
      case PurchasesErrorCode.networkError:
      case PurchasesErrorCode.offlineConnectionError:
      case PurchasesErrorCode.productRequestTimeout:
      case PurchasesErrorCode.apiEndpointBlocked:
        return PurchaseOutcome.network;
      case PurchasesErrorCode.productAlreadyPurchasedError:
      case PurchasesErrorCode.receiptAlreadyInUseError:
      case PurchasesErrorCode.receiptInUseByOtherSubscriberError:
        return PurchaseOutcome.alreadyOwned;
      case PurchasesErrorCode.purchaseNotAllowedError:
      case PurchasesErrorCode.ineligibleError:
        return PurchaseOutcome.declined;
      case PurchasesErrorCode.storeProblemError:
      case PurchasesErrorCode.configurationError:
      case PurchasesErrorCode.insufficientPermissionsError:
        return PurchaseOutcome.billingUnavailable;
      default:
        return PurchaseOutcome.failed;
    }
  }

  /// Restores Play Store purchases. Throws only when the store itself fails;
  /// callers decide how to surface the error.
  Future<void> restorePurchases() async {
    if (_busy || !canPurchase) return;
    _busy = true;
    notifyListeners();
    try {
      final info = await Purchases.restorePurchases();
      _applyCustomerInfo(info);
      await _syncSubscriptionWithWorker(retryUntilActive: true);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (!canPurchase) return;
    try {
      final info = await Purchases.getCustomerInfo();
      _applyCustomerInfo(info);
    } catch (error) {
      debugPrint('RevenueCat customer refresh failed: $error');
    }
    await _syncSubscriptionWithWorker();
  }

  void _onCustomerInfoUpdated(CustomerInfo info) {
    if (!_identitySynced) return;
    _applyCustomerInfo(info);
    unawaited(_syncSubscriptionWithWorker());
  }

  void _applyCustomerInfo(CustomerInfo info) {
    _customerInfo = info;
    final active = info.entitlements.active.containsKey(_entitlementId);
    if (active) _pending = false;
    _isPro = active;
    // pro-expiry-fix: hamesha notify karo, isPro flip hone par bhi (expiry),
    // taake ads/paywall/profile foran rebuild hon. Plan name / renewal date
    // bhi customer info se aati hain.
    notifyListeners();
  }

  void _setIsPro(bool value) {
    if (_isPro == value) return;
    _isPro = value;
    notifyListeners();
  }

  /// Purchase/restore ke baad worker ko update karta hai. `retryUntilActive`
  /// ke saath thori der retry hota hai taake webhook delay ke dauran bhi
  /// server-side scan/chat check Pro dekh le.
  Future<void> _syncSubscriptionWithWorker(
      {bool retryUntilActive = false}) async {
    const delays = [
      Duration.zero,
      Duration(seconds: 2),
      Duration(seconds: 5),
    ];
    final attempts = retryUntilActive ? delays.length : 1;
    for (var i = 0; i < attempts; i++) {
      if (i > 0) await Future<void>.delayed(delays[i]);
      final status = await _postSubscriptionSync();
      if (status != false) return; // Pro mil gaya, ya jawab nahi aaya
    }
  }

  /// Worker ka jawab: true = Pro, false = abhi Pro nahi, null = sync nahi hua.
  Future<bool?> _postSubscriptionSync() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.uid != _uid || _workerUrl.isEmpty) return null;
    try {
      final token = await user.getIdToken();
      if (token == null || token.isEmpty) return null;
      final response = await http
          .post(
            Uri.parse('$_workerUrl/sync-subscription'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(const {}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data['isPro'] is bool) {
          final isPro = data['isPro'] as bool;
          // Webhook race: worker ka false active local entitlement ko na gire.
          // Expiry RevenueCat ki customer info se aati hai.
          if (isPro) _setIsPro(true);
          return isPro;
        }
        return null;
      }
      debugPrint('Subscription sync failed: ${response.statusCode}');
      return null;
    } catch (error) {
      // Webhooks remain the durable source; sync is a best-effort fast path.
      debugPrint('Subscription sync unavailable: $error');
      return null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }
}
