// lib/screens/meal_scanner_screen.dart
// meal-scanner-redesign-v1

import 'dart:io';
import 'dart:math' show min;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../core/language_provider.dart';
import '../services/ad_manager.dart';
import '../services/ai_service.dart';
import '../services/badge_service.dart';
import '../services/open_food_facts_service.dart';
import '../services/pro_service.dart';
import '../services/scan_quota_service.dart';
import '../widgets/fg_card.dart';
import '../widgets/medical_disclaimer.dart';
import 'paywall_screen.dart';

/// Strips leading emoji/symbols from a localized string (titles still carry them).
String _plain(String s) =>
    s.replaceFirst(RegExp(r'^[^\p{L}\p{N}]+', unicode: true), '').trim();

/// Screen-local strings (English + Roman Urdu). Move into AppStrings later.
class _T {
  _T._();
  static bool get _en => LanguageProvider().isEnglish;
  static String get upgrade => _en ? 'Upgrade' : 'Upgrade karo';
  static String get pro => 'Pro';
  static String get tryAgain => _en ? 'Try again' : 'Dobara try karo';
  static String get photoInstead =>
      _en ? 'Scan with photo' : 'Photo se scan karo';
  static String get cameraOff => _en
      ? 'Camera access is off. Allow it in Settings to scan barcodes.'
      : 'Camera ki ijazat band hai. Barcode scan ke liye Settings mein allow karo.';
  static String get cameraError => _en
      ? 'Camera could not start. Try again.'
      : 'Camera start nahi hua. Dobara try karo.';
}

const _dialogShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(FitGenieTheme.radiusLG)),
);

enum _ErrorAction { none, retryPhoto, photoInstead, retryBarcode }

class MealScannerScreen extends StatefulWidget {
  const MealScannerScreen({super.key});

  @override
  State<MealScannerScreen> createState() => _MealScannerScreenState();
}

class _MealScannerScreenState extends State<MealScannerScreen> {
  final AIService _aiService = AIService();
  final OpenFoodFactsService _foodFactsService = OpenFoodFactsService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  bool _scanUnlocked = false; // is photo ke liye ad ho chuka
  MealAnalysis? _analysis;
  bool _loading = false;
  String? _error;
  _ErrorAction _errorAction = _ErrorAction.none;
  int? _quotaLeft;

  @override
  void initState() {
    super.initState();
    _refreshQuotaChip();
  }

  /// "5/15 scans left today" next to the frame.
  Future<void> _refreshQuotaChip() async {
    try {
      final left = await ScanQuotaService.instance.remaining();
      if (mounted) setState(() => _quotaLeft = left);
    } catch (_) {
      // Offline: keep it hidden instead of showing a wrong number.
    }
  }

  // Daily scan limit: free ko dailyFree, Pro ko dailyPro.
  Future<bool> _passScanLimit() async {
    try {
      if (await ScanQuotaService.instance.remaining() > 0) return true;
    } catch (_) {
      return true; // Firestore offline: feature block na karo
    }
    if (!mounted) return false;

    // Pro user ki bhi limit poori ho gayi: upsell nahi, bas batao
    if (ProService.instance.isPro) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: FitGenieTheme.card,
          shape: _dialogShape,
          title: Text(AppStrings.get('pro_scan_limit_title')),
          content: Text(AppStrings.get('pro_scan_limit_pro_body',
              params: {'count': '${ScanQuotaService.dailyPro}'})),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppStrings.get('pro_ok')),
            ),
          ],
        ),
      );
      return false;
    }

    final goPro = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitGenieTheme.card,
        shape: _dialogShape,
        title: Text(AppStrings.get('pro_scan_limit_title')),
        content: Text(
          AppStrings.get('pro_scan_limit_body', params: {
            'count': '${ScanQuotaService.dailyFree}',
            'proCount': '${ScanQuotaService.dailyPro}',
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.get('pro_not_now')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.get('pro_upgrade_cta')),
          ),
        ],
      ),
    );
    if (goPro == true && mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      );
      if (ProService.instance.isPro) return true;
    }
    return false;
  }

  Future<void> _consumeScanQuota() async {
    try {
      await ScanQuotaService.instance.tryConsume();
      // Achievement counters (best effort, offline safe).
      await BadgeService.instance.recordMealScan();
    } catch (e) {
      debugPrint('Scan quota update failed: $e');
    }
    // Worker ka mirror doc response ke baad likha ja sakta hai, is liye pehle
    // local count ghatao, phir thori der baad server se confirm karo.
    if (mounted && _quotaLeft != null) {
      setState(() {
        _quotaLeft = _quotaLeft! > 0 ? _quotaLeft! - 1 : 0;
      });
    }
    _confirmQuotaLater();
  }

  Future<void> _confirmQuotaLater() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    try {
      final server = await ScanQuotaService.instance.remaining();
      if (!mounted) return;
      setState(() {
        final local = _quotaLeft;
        _quotaLeft = local == null ? server : min(local, server);
      });
    } catch (_) {}
  }

  // Ad ready na ho (No fill) to scan free. Warna opt-in dialog, phir rewarded.
  Future<bool> _passAdGate() async {
    if (!AdManager.instance.isRewardedReady(RewardKind.scan)) return true;
    final watch = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitGenieTheme.card,
        shape: _dialogShape,
        title: Text(AppStrings.get('ad_scan_title')),
        content: Text(AppStrings.get('ad_scan_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.get('chat_cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppStrings.get('ad_watch')),
          ),
        ],
      ),
    );
    if (watch != true) return false;
    final result = await AdManager.instance.showRewarded(RewardKind.scan);
    return result != RewardResult.dismissed;
  }

  Future<void> _openPaywall() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaywallScreen()),
    );
    if (!mounted) return;
    _refreshQuotaChip();
  }

  // ==========================================
  // PICK IMAGE
  // ==========================================
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _analysis = null;
          _error = null;
          _errorAction = _ErrorAction.none;
        });

        // Naya photo = naya scan = naya ad
        _scanUnlocked = false;
        _analyzeImage();
      }
    } catch (e) {
      _showSnackBar(
        AppStrings.get('scanner_pick_error', params: {'error': e.toString()}),
        isError: true,
      );
    }
  }

  // ==========================================
  // ANALYZE IMAGE (AI)
  // ==========================================
  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    // Har naye photo par ek ad; analysis fail hone par retry mein dobara nahi
    if (!_scanUnlocked) {
      if (!await _passScanLimit()) {
        if (mounted) setState(() => _selectedImage = null);
        return;
      }
      if (!await _passAdGate()) {
        if (mounted) setState(() => _selectedImage = null);
        return;
      }
      _scanUnlocked = true;
      if (!mounted) return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _errorAction = _ErrorAction.none;
      _analysis = null;
    });

    try {
      debugPrint('Starting image analysis...');
      final analysis = await _aiService.analyzeMealPhoto(_selectedImage!);
      debugPrint('Analysis complete: ${analysis.foodName}');
      await _consumeScanQuota();

      if (mounted) {
        setState(() {
          _analysis = analysis;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('Analysis error: $e');
      if (mounted) {
        setState(() {
          _error = AppStrings.get('scanner_error', params: {
            'error': e.toString().substring(0, min(50, e.toString().length))
          });
          _errorAction = _ErrorAction.retryPhoto;
          _loading = false;
        });
      }
    }
  }

  // ==========================================
  // SCAN BARCODE (Open Food Facts)
  // ==========================================
  Future<void> _scanBarcode() async {
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _BarcodeScannerPage()),
    );
    if (!mounted) return;
    if (barcode == null || barcode.isEmpty) return;

    setState(() {
      _selectedImage = null; // barcode result replaces any photo preview
      _loading = true;
      _error = null;
      _errorAction = _ErrorAction.none;
      _analysis = null;
    });

    try {
      debugPrint('Looking up barcode: $barcode');
      final result = await _foodFactsService.getProductByBarcode(barcode);

      if (!mounted) return;

      if (result == null) {
        setState(() {
          _loading = false;
          _error = AppStrings.get('scanner_barcode_not_found');
          _errorAction = _ErrorAction.photoInstead;
        });
        return;
      }

      setState(() {
        _analysis = result;
        _loading = false;
      });
    } catch (e) {
      debugPrint('Barcode lookup error: $e');
      if (mounted) {
        setState(() {
          _error = AppStrings.get('scanner_barcode_error');
          _errorAction = _ErrorAction.retryBarcode;
          _loading = false;
        });
      }
    }
  }

  void _runErrorAction() {
    switch (_errorAction) {
      case _ErrorAction.retryPhoto:
        _analyzeImage();
      case _ErrorAction.photoInstead:
        _pickImage(ImageSource.camera);
      case _ErrorAction.retryBarcode:
        _scanBarcode();
      case _ErrorAction.none:
        break;
    }
  }

  // ==========================================
  // SAVE TO CALORIES
  // ==========================================
  void _saveToCalories() {
    if (_analysis == null) return;

    Navigator.pop(context, _analysis);

    _showSnackBar(
      AppStrings.get('scanner_added', params: {
        'food': _analysis!.foodName,
        'calories': '${_analysis!.calories}',
      }),
      isError: false,
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? FitGenieTheme.error : FitGenieTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.all(Radius.circular(FitGenieTheme.radiusMD)),
        ),
      ),
    );
  }

  // ==========================================
  // BUILD
  // ==========================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: AppBar(title: Text(_plain(AppStrings.get('scanner_title')))),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            FitGenieTheme.screenPadding,
            FitGenieTheme.spaceXS,
            FitGenieTheme.screenPadding,
            FitGenieTheme.spaceLG,
          ),
          child: Column(
            children: [
              _buildQuotaRow(),
              const SizedBox(height: FitGenieTheme.spaceSM),
              _buildScanFrame(),
              const SizedBox(height: FitGenieTheme.spaceMD),
              Row(
                children: [
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.photo_camera_outlined,
                      label: AppStrings.get('scanner_camera'),
                      primary: true,
                      onTap: () => _pickImage(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: FitGenieTheme.spaceSM),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.photo_library_outlined,
                      label: AppStrings.get('scanner_gallery'),
                      onTap: () => _pickImage(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: FitGenieTheme.spaceSM),
              SizedBox(
                width: double.infinity,
                child: _ActionButton(
                  icon: Icons.qr_code_scanner,
                  label: AppStrings.get('scanner_scan_barcode'),
                  onTap: _scanBarcode,
                ),
              ),
              const SizedBox(height: FitGenieTheme.spaceMD),
              const MedicalDisclaimerBanner(compact: true),
              if (_loading) ...[
                const SizedBox(height: FitGenieTheme.spaceMD),
                _buildLoadingCard(),
              ],
              if (_error != null) ...[
                const SizedBox(height: FitGenieTheme.spaceMD),
                _buildErrorCard(),
              ],
              if (_analysis != null) ...[
                const SizedBox(height: FitGenieTheme.spaceMD),
                _buildResultCard(),
                const SizedBox(height: FitGenieTheme.spaceMD),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _saveToCalories,
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(AppStrings.get('scanner_add')),
                    style: FilledButton.styleFrom(
                      backgroundColor: FitGenieTheme.primary,
                      foregroundColor: FitGenieTheme.onPrimary,
                      minimumSize: const Size.fromHeight(52),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(
                            Radius.circular(FitGenieTheme.radiusMD)),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Scans left (Free aur Pro dono), phir Upgrade link ya Pro label.
  Widget _buildQuotaRow() {
    final t = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: ProService.instance,
      builder: (context, _) {
        final isPro = ProService.instance.isPro;
        final left = _quotaLeft;
        final limit = ScanQuotaService.instance.dailyLimit;
        return SizedBox(
          height: 40,
          child: Row(
            children: [
              if (left != null)
                Text(
                  AppStrings.get('quota_left_scans', params: {
                    'left': '${min(left, limit)}',
                    'limit': '$limit',
                  }),
                  style: t.bodySmall?.copyWith(
                    color: FitGenieTheme.muted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              const Spacer(),
              if (isPro)
                const _ProTag()
              else
                TextButton(
                  onPressed: _openPaywall,
                  child: Text(_T.upgrade),
                ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // SCAN FRAME: flat surface, viewfinder corners.
  // Pro: corners in accent. Free: neutral.
  // ==========================================
  Widget _buildScanFrame() {
    return ListenableBuilder(
      listenable: ProService.instance,
      builder: (context, _) {
        final cornerColor = ProService.instance.isPro
            ? FitGenieTheme.primary
            : FitGenieTheme.muted;
        return Stack(
          children: [
            Container(
              height: 280,
              width: double.infinity,
              decoration: BoxDecoration(
                color: FitGenieTheme.card,
                borderRadius: BorderRadius.circular(FitGenieTheme.radiusXL),
                border: Border.all(color: FitGenieTheme.border),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(FitGenieTheme.radiusXL),
                child: _selectedImage != null
                    ? Image.file(_selectedImage!, fit: BoxFit.cover)
                    : _buildEmptyPreview(),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _ScanCornersPainter(color: cornerColor),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyPreview() {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: FitGenieTheme.spaceLG),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.restaurant_menu_outlined,
                size: 32, color: FitGenieTheme.muted),
            const SizedBox(height: FitGenieTheme.spaceMD),
            Text(
              _plain(AppStrings.get('scanner_placeholder')),
              style: t.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FitGenieTheme.spaceSM),
            Text(
              AppStrings.get('scanner_camera_gallery_hint'),
              style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    final t = Theme.of(context).textTheme;
    return FGCard(
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: FitGenieTheme.primary,
            ),
          ),
          const SizedBox(width: FitGenieTheme.spaceMD),
          Expanded(
            child: Text(
              _plain(AppStrings.get('scanner_loading')),
              style: t.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    final t = Theme.of(context).textTheme;
    final actionLabel = switch (_errorAction) {
      _ErrorAction.retryPhoto || _ErrorAction.retryBarcode => _T.tryAgain,
      _ErrorAction.photoInstead => _T.photoInstead,
      _ErrorAction.none => null,
    };
    return FGCard(
      border: Border.all(color: FitGenieTheme.error.withValues(alpha: 0.35)),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: FitGenieTheme.error, size: 20),
          const SizedBox(width: FitGenieTheme.spaceMD),
          Expanded(
            child: Text(
              _error!,
              style: t.bodyMedium?.copyWith(color: FitGenieTheme.textSecondary),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: _runErrorAction,
              child: Text(actionLabel),
            ),
        ],
      ),
    );
  }

  // ==========================================
  // RESULT: one card, nutrition-label style.
  // Big calorie number, heavy rule, hairline macro rows, quiet tip.
  // ==========================================
  Widget _buildResultCard() {
    final a = _analysis!;
    final t = Theme.of(context).textTheme;
    final local = a.foodNameHindi.trim();
    final showLocal = local.isNotEmpty &&
        local.toLowerCase() != a.foodName.trim().toLowerCase();
    final tone = a.isHealthy ? FitGenieTheme.success : FitGenieTheme.warning;

    return FGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.foodName,
                      style: t.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (showLocal)
                      Text(
                        local,
                        style:
                            t.bodyMedium?.copyWith(color: FitGenieTheme.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: FitGenieTheme.spaceXS),
                    Text(
                      a.quantity,
                      style: t.bodySmall
                          ?.copyWith(color: FitGenieTheme.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: FitGenieTheme.spaceMD),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${a.calories}',
                    style: t.displaySmall?.copyWith(
                      color: FitGenieTheme.hot,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    AppStrings.get('scanner_kcal'),
                    style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: FitGenieTheme.spaceMD),
          // Signature: the heavy rule from a nutrition label (used once).
          Container(height: 3, color: FitGenieTheme.text),
          _macroRow(AppStrings.get('scanner_protein'), '${a.protein}g'),
          _macroRow(AppStrings.get('scanner_carbs'), '${a.carbs}g'),
          _macroRow(AppStrings.get('scanner_fat'), '${a.fat}g'),
          _macroRow(AppStrings.get('scanner_fiber'), '${a.fiber}g'),
          Padding(
            padding: const EdgeInsets.only(top: FitGenieTheme.spaceMD),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  a.isHealthy ? Icons.check_circle_outline : Icons.info_outline,
                  size: 18,
                  color: tone,
                ),
                const SizedBox(width: FitGenieTheme.spaceSM),
                Expanded(
                  child: Text(
                    a.healthTip,
                    style: t.bodyMedium
                        ?.copyWith(color: FitGenieTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroRow(String label, String value) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: FitGenieTheme.spaceSM + FitGenieTheme.spaceXS,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: FitGenieTheme.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: t.bodyMedium?.copyWith(color: FitGenieTheme.textSecondary),
          ),
          Text(
            value,
            style: t.titleMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// PRO TAG (quiet, accent hairline)
// ==========================================
class _ProTag extends StatelessWidget {
  const _ProTag();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FitGenieTheme.spaceSM,
        vertical: FitGenieTheme.spaceXS,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FitGenieTheme.radiusSM),
        border: Border.all(
          color: FitGenieTheme.primary.withValues(alpha: 0.6),
        ),
      ),
      child: Text(
        _T.pro,
        style: t.labelSmall?.copyWith(color: FitGenieTheme.primary),
      ),
    );
  }
}

// ==========================================
// SCAN CORNERS PAINTER
// ==========================================
class _ScanCornersPainter extends CustomPainter {
  final Color color;

  _ScanCornersPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const len = 22.0;
    const inset = 14.0;
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(inset, inset + len)
      ..lineTo(inset, inset)
      ..lineTo(inset + len, inset)
      ..moveTo(w - inset - len, inset)
      ..lineTo(w - inset, inset)
      ..lineTo(w - inset, inset + len)
      ..moveTo(w - inset, h - inset - len)
      ..lineTo(w - inset, h - inset)
      ..lineTo(w - inset - len, h - inset)
      ..moveTo(inset + len, h - inset)
      ..lineTo(inset, h - inset)
      ..lineTo(inset, h - inset - len);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ScanCornersPainter oldDelegate) =>
      oldDelegate.color != color;
}

// ==========================================
// ACTION BUTTON: one filled (primary), others outlined
// ==========================================
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = primary ? FitGenieTheme.onPrimary : FitGenieTheme.text;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(FitGenieTheme.radiusMD),
      side: primary
          ? BorderSide.none
          : const BorderSide(color: FitGenieTheme.border),
    );
    return Material(
      color: primary ? FitGenieTheme.primary : Colors.transparent,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FitGenieTheme.spaceMD,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: FitGenieTheme.spaceSM),
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: fg),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// BARCODE SCANNER PAGE
// Pops the first detected barcode value back to the caller.
// ==========================================
class _BarcodeScannerPage extends StatefulWidget {
  const _BarcodeScannerPage();

  @override
  State<_BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<_BarcodeScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
    ],
  );
  bool _handled = false;
  bool _torchOn = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled || !mounted) return;
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final value = barcodes.first.rawValue;
    if (value == null || value.isEmpty) return;

    _handled = true;
    Navigator.pop(context, value);
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      if (!mounted) return;
      setState(() {
        _torchOn = !_torchOn;
      });
    } catch (_) {}
  }

  Widget _cameraError(MobileScannerException error) {
    final t = Theme.of(context).textTheme;
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FitGenieTheme.spaceLG),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined,
                size: 32, color: FitGenieTheme.muted),
            const SizedBox(height: FitGenieTheme.spaceMD),
            Text(
              denied ? _T.cameraOff : _T.cameraError,
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(color: FitGenieTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: AppBar(
        title: Text(_plain(AppStrings.get('scanner_barcode_title'))),
        actions: [
          IconButton(
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            color:
                _torchOn ? FitGenieTheme.primary : FitGenieTheme.textSecondary,
            onPressed: _toggleTorch,
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error, [child]) => _cameraError(error),
          ),
          Center(
            child: Container(
              width: 260,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(
                  color: FitGenieTheme.text.withValues(alpha: 0.6),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(FitGenieTheme.radiusLG),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(FitGenieTheme.spaceLG),
                child: Text(
                  AppStrings.get('scanner_barcode_hint'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: FitGenieTheme.textSecondary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
