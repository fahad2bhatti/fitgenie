// lib/screens/paywall_screen.dart
//
// FitGenie Pro paywall. Plans RevenueCat offerings se aate hain; purchase aur
// restore dono ke natije ProService ke through jaate hain. Play policy ke
// mutabiq price, renewal aur cancel info screen par maujood hai.

import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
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
  bool _failed = false;
  bool _restoring = false;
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
      _failed = false;
    });

    final offerings = await _pro.getOfferings();
    if (!mounted) return;

    final packages = offerings?.current?.availablePackages ?? const <Package>[];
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
      _offerings = offerings;
      _selected = selected;
      _loading = false;
      _failed = selected == null;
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

  Future<void> _purchase() async {
    final pkg = _selected;
    if (pkg == null || _pro.isBusy || !_pro.canPurchase) return;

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
      case PurchaseOutcome.failed:
        AppSnackbar.showError(context, AppStrings.get('pro_unavailable'));
    }
  }

  Future<void> _restore() async {
    if (_restoring || _pro.isBusy || !_pro.canPurchase) return;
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
        AppSnackbar.showError(context, AppStrings.get('pro_unavailable'));
      }
    } finally {
      if (mounted) setState(() => _restoring = false);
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
                : _failed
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

  Widget _buildUnavailableState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 44, color: FitGenieTheme.muted),
            const SizedBox(height: 16),
            Text(
              AppStrings.get('pro_unavailable'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitGenieTheme.textSecondary),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _load,
              style: FilledButton.styleFrom(
                backgroundColor: FitGenieTheme.primary,
                foregroundColor: FitGenieTheme.onPrimary,
              ),
              child: Text(AppStrings.get('pro_continue')),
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
    return Padding(
      padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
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
        ],
      ),
    );
  }

  Widget _buildOfferState() {
    final packages =
        _offerings?.current?.availablePackages ?? const <Package>[];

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
          _featureRow(Icons.document_scanner_rounded,
              AppStrings.get('pro_feature_scans')),
          _featureRow(
              Icons.auto_awesome_rounded, AppStrings.get('pro_feature_chat')),
          _featureRow(Icons.block_rounded, AppStrings.get('pro_feature_ads')),
          _featureRow(Icons.fitness_center_rounded,
              AppStrings.get('pro_feature_programs')),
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
            _planCard(p),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _pro.isBusy ? null : _purchase,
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
                      AppStrings.get('pro_continue'),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
            ),
          ),
          const SizedBox(height: 8),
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

  Widget _planCard(Package p) {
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
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: isSelected ? FitGenieTheme.primary : FitGenieTheme.muted,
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
      ),
    );
  }
}
