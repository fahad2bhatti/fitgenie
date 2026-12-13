// lib/screens/paywall_screen.dart
//
// FitGenie Pro paywall. Plans RevenueCat offerings se aate hain; purchase aur
// restore dono ke natije ProService ke through jaate hain. Play policy ke
// mutabiq price, renewal aur cancel info screen par maujood hai.

import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../core/legal_links.dart';
import '../services/pro_service.dart';
import '../widgets/app_snackbar.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final ProService _pro = ProService.instance;

  bool _loading = true;
  bool _restoring = false;

  /// Set when the store login could not be restored, so the button asks for a
  /// retry instead of silently doing nothing.
  bool _identityBlocked = false;
  OfferingsError _error = OfferingsError.none;
  Offerings? _offerings;
  Package? _selected;

  @override
  void initState() {
    super.initState();
    _pro.addListener(_onProChanged);
    _load();
  }

  @override
  void dispose() {
    _pro.removeListener(_onProChanged);
    super.dispose();
  }

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = OfferingsError.none;
    });

    final result = await _pro.fetchOfferings();
    if (!mounted) return;

    final packages = result.packages;
    Package? selected;
    for (final p in packages) {
      if (p.packageType == PackageType.annual) {
        selected = p;
        break;
      }
    }
    if (selected == null) {
      for (final p in packages) {
        if (p.packageType == PackageType.monthly) {
          selected = p;
          break;
        }
      }
    }
    if (selected == null && packages.isNotEmpty) selected = packages.first;

    setState(() {
      _offerings = result.offerings;
      _selected = selected;
      _loading = false;
      _error = selected == null ? result.error : OfferingsError.none;
    });
  }

  String _planLabel(Package p) {
    switch (p.packageType) {
      case PackageType.monthly:
        return AppStrings.get('pro_monthly');
      case PackageType.annual:
        return AppStrings.get('pro_yearly');
      default:
        return p.storeProduct.title;
    }
  }

  String _planPeriod(Package p) {
    switch (p.packageType) {
      case PackageType.monthly:
        return AppStrings.get('pro_per_month');
      case PackageType.annual:
        return AppStrings.get('pro_per_year');
      default:
        return '';
    }
  }

  /// Real saving of the yearly plan against 12 monthly payments, straight from
  /// the store prices. Null when either price is missing or there is no saving.
  int? _yearlySavingPercent() {
    final packages =
        _offerings?.current?.availablePackages ?? const <Package>[];
    double? monthly;
    double? annual;
    for (final p in packages) {
      if (p.packageType == PackageType.monthly) {
        monthly = p.storeProduct.price;
      } else if (p.packageType == PackageType.annual) {
        annual = p.storeProduct.price;
      }
    }
    if (monthly == null || annual == null || monthly <= 0) return null;
    final full = monthly * 12;
    if (annual >= full) return null;
    final percent = ((full - annual) / full * 100).round();
    return percent > 0 ? percent : null;
  }

  /// Trial label only when the store product really has an introductory offer.
  /// Play policy needs the price charged after the trial on the same line.
  String? _trialLabel(Package p) {
    final intro = ProService.trialOfferOf(p);
    if (intro == null) return null;
    final period = p.packageType == PackageType.annual
        ? AppStrings.get('pro_per_year')
        : AppStrings.get('pro_per_month');
    final price = p.storeProduct.priceString;
    if (intro.periodUnit == PeriodUnit.day && intro.periodNumberOfUnits > 0) {
      return AppStrings.get('pro_trial_then_price', params: {
        'count': '${intro.periodNumberOfUnits}',
        'price': price,
        'period': period,
      });
    }
    return AppStrings.get('pro_trial_then_price_short',
        params: {'price': price, 'period': period});
  }

  Future<void> _purchase() async {
    final pkg = _selected;
    if (pkg == null || _pro.isBusy) return;

    if (!_pro.canPurchase) {
      // The store login may have failed at startup; try once before giving up
      // so the button never does nothing without telling the user.
      final ready = await _pro.retryIdentity();
      if (!mounted) return;
      if (!ready) {
        setState(() => _identityBlocked = true);
        AppSnackbar.showError(context, AppStrings.get('pro_connect_failed'));
        return;
      }
      setState(() => _identityBlocked = false);
    }

    final outcome = await _pro.purchase(pkg);
    if (!mounted) return;

    switch (outcome) {
      case PurchaseOutcome.success:
        AppSnackbar.showSuccess(context, AppStrings.get('pro_active'));
        Navigator.of(context).pop(true);
      case PurchaseOutcome.pending:
        AppSnackbar.showInfo(context, AppStrings.get('pro_pending'));
      case PurchaseOutcome.cancelled:
        AppSnackbar.showInfo(context, AppStrings.get('pro_cancelled'));
      case PurchaseOutcome.network:
        AppSnackbar.showError(context, AppStrings.get('pro_network_error'));
      case PurchaseOutcome.declined:
        AppSnackbar.showError(context, AppStrings.get('pro_err_declined'));
      case PurchaseOutcome.alreadyOwned:
        AppSnackbar.showInfo(context, AppStrings.get('pro_err_already_owned'));
      case PurchaseOutcome.billingUnavailable:
        AppSnackbar.showError(context, AppStrings.get('pro_err_billing'));
      case PurchaseOutcome.failed:
        AppSnackbar.showError(context, AppStrings.get('pro_err_generic'));
    }
  }

  /// Second chance for the store login; reloads the plans when it works.
  Future<void> _retryConnect() async {
    final ready = await _pro.retryIdentity();
    if (!mounted) return;
    if (!ready) {
      AppSnackbar.showError(context, AppStrings.get('pro_connect_failed'));
      return;
    }
    setState(() => _identityBlocked = false);
    await _load();
  }

  Future<void> _restore() async {
    if (_restoring || _pro.isBusy) return;
    // restorePurchases() returns at once when the store is not linked, which
    // used to surface as "no purchases found". Say what is really wrong.
    if (!_pro.canPurchase) {
      AppSnackbar.showError(context, AppStrings.get('pro_restore_offline'));
      return;
    }
    setState(() => _restoring = true);
    try {
      await _pro.restorePurchases();
      if (!mounted) return;
      if (_pro.isPro) {
        AppSnackbar.showSuccess(context, AppStrings.get('pro_restore_done'));
        Navigator.of(context).pop(true);
      } else {
        AppSnackbar.showInfo(context, AppStrings.get('pro_no_restore'));
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(context, AppStrings.get('pro_network_error'));
      }
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _openUrl(String url) async {
    try {
      final opened =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        AppSnackbar.showError(context, AppStrings.get('login_link_error'));
      }
    } catch (_) {
      if (mounted) {
        AppSnackbar.showError(context, AppStrings.get('login_link_error'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _pro.isPro
            ? _buildActiveState()
            : _loading
                ? _buildLoadingState()
                : _selected == null
                    ? _buildUnavailableState()
                    : _buildOfferState(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: FitGenieTheme.primary),
          const SizedBox(height: 16),
          Text(
            AppStrings.get('pro_loading'),
            style: const TextStyle(color: FitGenieTheme.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// Two distinct failures: the plan simply is not sellable right now, or the
  /// store could not be reached. Both offer Retry.
  Widget _buildUnavailableState() {
    final isNetwork = _error == OfferingsError.network;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isNetwork ? Icons.cloud_off_rounded : Icons.schedule_rounded,
              size: 44,
              color: FitGenieTheme.muted,
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.get(isNetwork
                  ? 'pro_network_error'
                  : 'pro_unavailable_offerings'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitGenieTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              style: FilledButton.styleFrom(
                backgroundColor: FitGenieTheme.primary,
                foregroundColor: FitGenieTheme.onPrimary,
              ),
              label: Text(AppStrings.get('pro_retry')),
            ),
            TextButton(
              onPressed: _restoring ? null : _restore,
              child: Text(AppStrings.get('pro_restore')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveState() {
    final expires = _pro.proExpiresAt;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: FitGenieTheme.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.verified_rounded,
                size: 38, color: FitGenieTheme.primary),
          ),
          const SizedBox(height: 20),
          Text(
            AppStrings.get('pro_active_title'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: FitGenieTheme.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.get('pro_active_sub'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: FitGenieTheme.muted, fontSize: 14),
          ),
          if (expires != null) ...[
            const SizedBox(height: 8),
            Text(
              AppStrings.get(
                _pro.willRenew ? 'pro_renews_on' : 'pro_expires_on',
                params: {'date': _formatDate(expires)},
              ),
              style: const TextStyle(color: FitGenieTheme.muted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _openUrl(playStoreSubscriptionsUrl),
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(AppStrings.get('pro_manage')),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferState() {
    final packages =
        _offerings?.current?.availablePackages ?? const <Package>[];
    final saving = _yearlySavingPercent();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        FitGenieTheme.screenPadding,
        0,
        FitGenieTheme.screenPadding,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FitGenieTheme.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  AppStrings.get('pro_badge'),
                  style: const TextStyle(
                    color: FitGenieTheme.onPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            AppStrings.get('pro_title'),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: FitGenieTheme.text,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.get('pro_subtitle'),
            style: const TextStyle(
              color: FitGenieTheme.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          // Exactly the six promises that are actually shipped.
          _featureRow(Icons.auto_awesome_rounded, AppStrings.get('pro_h1')),
          _featureRow(Icons.restaurant_menu_rounded, AppStrings.get('pro_h2')),
          _featureRow(Icons.trending_up_rounded, AppStrings.get('pro_h3')),
          _featureRow(Icons.insights_rounded, AppStrings.get('pro_h4')),
          _featureRow(Icons.bar_chart_rounded, AppStrings.get('pro_h5')),
          _featureRow(Icons.emoji_events_rounded, AppStrings.get('pro_h6')),
          const SizedBox(height: 10),
          Text(
            AppStrings.get('pro_more_features'),
            style: const TextStyle(
              color: FitGenieTheme.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            AppStrings.get('pro_choose_plan').toUpperCase(),
            style: const TextStyle(
              color: FitGenieTheme.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          for (final p in packages) ...[
            _planCard(
              p,
              savingPercent:
                  p.packageType == PackageType.annual ? saving : null,
              trialLabel: _trialLabel(p),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _pro.isBusy
                  ? null
                  : (_identityBlocked ? _retryConnect : _purchase),
              style: FilledButton.styleFrom(
                backgroundColor: FitGenieTheme.primary,
                foregroundColor: FitGenieTheme.onPrimary,
                disabledBackgroundColor:
                    FitGenieTheme.primary.withValues(alpha: 0.4),
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FitGenieTheme.radiusMD),
                ),
              ),
              child: _pro.isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: FitGenieTheme.onPrimary,
                      ),
                    )
                  : Text(
                      AppStrings.get(
                          _identityBlocked ? 'pro_retry' : 'pro_continue'),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              AppStrings.get('pro_renew_note'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: FitGenieTheme.muted,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: (_restoring || _pro.isBusy) ? null : _restore,
              child: Text(
                AppStrings.get('pro_restore'),
                style: const TextStyle(
                    color: FitGenieTheme.textSecondary, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.get('pro_terms'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: FitGenieTheme.muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: () => _openUrl(legalTermsUrl),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  AppStrings.get('pro_terms_link'),
                  style: const TextStyle(
                    color: FitGenieTheme.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                AppStrings.get('pro_and'),
                style:
                    const TextStyle(color: FitGenieTheme.muted, fontSize: 11),
              ),
              TextButton(
                onPressed: () => _openUrl(legalPrivacyUrl),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  AppStrings.get('pro_privacy_link'),
                  style: const TextStyle(
                    color: FitGenieTheme.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _featureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: FitGenieTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: FitGenieTheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: FitGenieTheme.text,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _planCard(
    Package p, {
    int? savingPercent,
    String? trialLabel,
  }) {
    final isSelected = _selected?.identifier == p.identifier;
    final period = _planPeriod(p);

    return InkWell(
      onTap: () => setState(() => _selected = p),
      borderRadius: BorderRadius.circular(FitGenieTheme.radiusLG),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: FitGenieTheme.card,
          borderRadius: BorderRadius.circular(FitGenieTheme.radiusLG),
          border: Border.all(
            color: isSelected ? FitGenieTheme.primary : FitGenieTheme.border,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color:
                      isSelected ? FitGenieTheme.primary : FitGenieTheme.muted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _planLabel(p),
                        style: const TextStyle(
                          color: FitGenieTheme.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (period.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          period,
                          style: const TextStyle(
                              color: FitGenieTheme.muted, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
                Text(
                  p.storeProduct.priceString,
                  style: const TextStyle(
                    color: FitGenieTheme.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (savingPercent != null || trialLabel != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (savingPercent != null)
                    _pill(
                      AppStrings.get('pro_save_badge',
                          params: {'percent': '$savingPercent'}),
                      FitGenieTheme.success,
                    ),
                  if (savingPercent != null && trialLabel != null)
                    const SizedBox(width: 8),
                  if (trialLabel != null) _pill(trialLabel, FitGenieTheme.teal),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
