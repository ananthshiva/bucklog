import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// A white card with a hairline border; the basic container on every screen.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.lg),
    this.onTap,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: color ?? c.card,
      shape: RoundedRectangleBorder(
        borderRadius: Radii.card,
        side: BorderSide(color: borderColor ?? c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A section title with an optional action ("See all").
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(
      Space.page,
      Space.xxl,
      Space.sm,
      Space.sm,
    ),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Semantics(
            header: true,
            child: Text(title, style: context.text.titleMedium),
          ),
          if (trailing != null) ...[const SizedBox(width: Space.sm), trailing!],
          const Spacer(),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// A friendly empty state: icon, title, one line, optional action.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Space.xxxl,
        vertical: compact ? Space.xl : Space.xxxl * 2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 56 : 72,
            height: compact ? 56 : 72,
            decoration: BoxDecoration(
              color: context.scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: compact ? 26 : 34,
              color: context.scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: Space.lg),
          Text(
            title,
            style: context.text.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Space.xs),
          Text(
            message,
            style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[const SizedBox(height: Space.lg), action!],
        ],
      ),
    );
  }
}

/// A circle with the payee's initials, or a shop icon for merchants.
class PayeeAvatar extends StatelessWidget {
  const PayeeAvatar({
    super.key,
    required this.name,
    this.merchant = false,
    this.size = 48,
  });

  final String name;
  final bool merchant;
  final double size;

  static String initials(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty && RegExp(r'[A-Za-z0-9]').hasMatch(w[0]))
        .toList();
    if (words.isEmpty) return '₹';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.scheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: s.primaryContainer,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: merchant
          ? Icon(
              Icons.storefront_rounded,
              color: s.onPrimaryContainer,
              size: size * 0.48,
            )
          : Text(
              initials(name),
              style: context.text.titleMedium?.copyWith(
                color: s.onPrimaryContainer,
                fontSize: size * 0.36,
              ),
            ),
    );
  }
}

/// A rounded photo thumbnail from the private photo folder.
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({
    super.key,
    required this.path,
    this.size = 44,
    this.radius = 14,
  });

  final String path;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.file(
        File(path),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * dpr).round(),
        gaplessPlayback: true,
        errorBuilder: (context, _, _) => Container(
          width: size,
          height: size,
          color: context.colors.sunken,
          child: Icon(
            Icons.broken_image_outlined,
            size: size * 0.45,
            color: context.colors.inkFaint,
          ),
        ),
      ),
    );
  }
}

/// A small rounded status label.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    required this.background,
    this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: background, borderRadius: Radii.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// A count badge (e.g. Pending).
class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count, this.color});
  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: color ?? context.scheme.secondary,
        borderRadius: Radii.pill,
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: context.text.labelMedium?.copyWith(color: Palette.ink),
      ),
    );
  }
}
