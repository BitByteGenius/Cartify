import 'package:cartify/core/theme/ojikart_theme_extension.dart';
import 'package:flutter/material.dart';

/// Unified, theme-aware, API-driven actionable empty state widget for all
/// OjiKart screens (Search, Category, Brand, Wishlist, Cart, Orders, Coupons,
/// Notifications, Unserved City).
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.primaryLabel,
    this.onPrimaryTap,
    this.secondaryLabel,
    this.onSecondaryTap,
    this.footer,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? primaryLabel;
  final VoidCallback? onPrimaryTap;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryTap;
  final Widget? footer;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ext = OjiKartThemeExtension.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: ext.successTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: ext.accessiblePrimary),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ext.heading,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: ext.muted,
                  height: 1.4,
                ),
              ),
              if (primaryLabel != null && onPrimaryTap != null) ...[
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: onPrimaryTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ext.ctaBg,
                    foregroundColor: ext.ctaFg,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    primaryLabel!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
              if (secondaryLabel != null && onSecondaryTap != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onSecondaryTap,
                  child: Text(
                    secondaryLabel!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ext.accessiblePrimary,
                    ),
                  ),
                ),
              ],
              if (footer != null) ...[
                const SizedBox(height: 16),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
