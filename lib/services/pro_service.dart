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
enum PurchaseOutcome { success, pending, cancelled, failed }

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
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  bool get isPro => _isPro;
  bool get isConfigured => _configured;
  bool get isBusy => _busy;
  bool get isPending => _pending;
  bool get canPurchase => _configured && _uid != null && _identitySynced;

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
          _setIsPro(true);
        }
      }, onError: (Object error) {
        debugPrint('Subscription status listener failed: $error');
      });
    }

    if (_identitySynced) await refresh();
  }

  Future<Offerings?> getOfferings() async {
    if (!_configured || _uid == null) return null;
    try {
      return await Purchases.getOfferings();
    } catch (error) {
      debugPrint('RevenueCat offerings failed: $error');
      return null;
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
      switch (PurchasesErrorHelper.getErrorCode(error)) {
        case PurchasesErrorCode.purchaseCancelledError:
          return PurchaseOutcome.cancelled;
        case PurchasesErrorCode.paymentPendingError:
          _pending = true;
          return PurchaseOutcome.pending;
        default:
          debugPrint(
              'RevenueCat purchase failed: ${error.code} ${error.message}');
          return PurchaseOutcome.failed;
      }
    } catch (error) {
      debugPrint('RevenueCat purchase failed: $error');
      return PurchaseOutcome.failed;
    } finally {
      _busy = false;
      notifyListeners();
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
    final active = info.entitlements.active.containsKey(_entitlementId);
    if (active) _pending = false;
    _setIsPro(active);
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
