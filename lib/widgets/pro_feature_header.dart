// lib/widgets/pro_feature_header.dart
// pro-feature-header-v1
//
// Shared look for Pro-only things: a quiet PRO tag, a one-time entrance
// (fade + small rise, no loops), a section header and an upsell row.

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';

/// Small outlined PRO tag. Accent hairline, no fill, no glow.
class ProTag extends StatelessWidget {
  final bool compact;

  const ProTag({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : FitGenieTheme.spaceSM,
        vertical: compact ? 1 : 2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FitGenieTheme.radiusSM),
        border: Border.all(
          color: FitGenieTheme.primary.withValues(alpha: 0.6),
        ),
      ),
      child: Text(
        AppStrings.get('pro_badge'),
        style: t.labelSmall?.copyWith(
          color: FitGenieTheme.primary,
          fontSize: compact ? 9 : 10,
        ),
      ),
    );
  }
}

/// One-time entrance: fade in and rise 12px. Plays once when first built.
class ProReveal extends StatelessWidget {
  final Widget child;
  final int delayMs;

  const ProReveal({super.key, required this.child, this.delayMs = 0});

  static const int _baseMs = 280;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    final total = _baseMs + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delayMs / total, 1, curve: Curves.easeOutCubic),
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (1 - v) * 12),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Title (display font) + PRO tag, optional subtitle line.
class ProSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const ProSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                style: t.headlineSmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: FitGenieTheme.spaceSM),
            const ProTag(),
            if (trailing != null) ...[
              const Spacer(),
              trailing!,
            ],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: FitGenieTheme.spaceXS),
          Text(
            subtitle!,
            style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
          ),
        ],
      ],
    );
  }
}

/// PRO tag, text and chevron row for free users. Opens the paywall via [onTap].
class ProUpsellRow extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const ProUpsellRow({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(FitGenieTheme.radiusSM),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            const ProTag(compact: true),
            const SizedBox(width: FitGenieTheme.spaceSM),
            Expanded(
              child: Text(
                text,
                style: t.bodySmall?.copyWith(
                  color: FitGenieTheme.textSecondary,
                ),
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: FitGenieTheme.muted),
          ],
        ),
      ),
    );
  }
}
