import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../theme/tag_style.dart';
import '../theme/tokens.dart';

/// A rounded square with the tag's icon on its tint. Used as list leading.
class TagAvatar extends StatelessWidget {
  const TagAvatar({super.key, required this.tag, this.size = 44});

  /// Null shows the neutral "no tag" avatar.
  final Tag? tag;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = tag;
    final bg = t == null ? context.colors.sunken : tagTint(context, t.color);
    final fg = t == null ? context.colors.inkFaint : tagColor(context, t.color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Icon(
        t == null ? Icons.sell_outlined : tagIcon(t.icon),
        color: fg,
        size: size * 0.5,
      ),
    );
  }
}

/// A selectable tag chip for the payment screen and filters.
class TagChip extends StatelessWidget {
  const TagChip({
    super.key,
    required this.tag,
    required this.selected,
    required this.onTap,
    this.suggested = false,
  });

  final Tag tag;
  final bool selected;
  final bool suggested;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = tagColor(context, tag.color);
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: '${tag.name}${suggested ? ', suggested' : ''}',
      excludeSemantics: true,
      child: Material(
        color: selected ? tagTint(context, tag.color) : c.card,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? color : c.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: AnimatedPadding(
            duration: Motion.fast,
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? Icons.check_rounded : tagIcon(tag.icon),
                  size: 18,
                  color: color,
                ),
                const SizedBox(width: 6),
                Text(
                  tag.name,
                  style: context.text.labelLarge?.copyWith(
                    color: selected ? color : c.ink,
                  ),
                ),
                if (suggested && !selected) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.auto_awesome_rounded, size: 14, color: color),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small inline label: coloured dot + name. Used in list subtitles.
class TagLabel extends StatelessWidget {
  const TagLabel({super.key, required this.tag});
  final Tag tag;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: tagColor(context, tag.color),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          tag.name,
          style: context.text.bodySmall?.copyWith(color: context.colors.inkMuted),
        ),
      ],
    );
  }
}
