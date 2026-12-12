import 'package:material_ui/material_ui.dart';

import '../foundation/icons.dart';
import '../foundation/pressable.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// Card with the bubble corner. No shadow at rest; tappable cards lift on
/// hover. Use [amber] for the one highlighted card of a screen.
class JoCard extends StatelessWidget {
  const JoCard({
    super.key,
    this.eyebrow,
    this.title,
    this.child,
    this.footer,
    this.amber = false,
    this.flat = false,
    this.onTap,
    this.padding = const EdgeInsets.all(JoachimSpace.s5),
    this.semanticLabel,
  });

  /// Mono uppercase over-title in `amber-text` ("ÉTAPE 2 / 3").
  final String? eyebrow;
  final String? title;

  /// Body; texts inside default to `ink-muted`.
  final Widget? child;
  final Widget? footer;
  final bool amber;

  /// Tonal card on `surface-2`, without border.
  final bool flat;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    Widget card(JoPressState s) {
      final bg = amber ? jo.amber : (flat ? jo.surface2 : jo.surface1);
      final fgTitle = amber ? jo.onAmber : jo.ink;
      final fgBody = amber ? jo.onAmber : jo.inkMuted;
      final border = amber || flat ? Colors.transparent : (s.hovered ? jo.lineStrong : jo.line);
      return AnimatedContainer(
        duration: context.joReduceMotion ? Duration.zero : JoachimDurations.base,
        transform: Matrix4.translationValues(0, s.hovered ? -2 : 0, 0),
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: JoachimShapes.bubble,
          border: Border.all(color: border),
          boxShadow: s.hovered ? jo.shadow2 : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (eyebrow != null)
              Padding(
                padding: const EdgeInsets.only(bottom: JoachimSpace.s2),
                child: Text(eyebrow!.toUpperCase(),
                    style: JoachimTypeScale.eyebrow.copyWith(color: amber ? jo.onAmber : jo.amberText)),
              ),
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: JoachimSpace.s2),
                child: Text(title!, style: JoachimTypeScale.titleS.copyWith(color: fgTitle)),
              ),
            if (child != null)
              DefaultTextStyle.merge(
                style: JoachimTypeScale.body.copyWith(color: fgBody),
                child: IconTheme.merge(data: IconThemeData(color: fgBody), child: child!),
              ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.only(top: JoachimSpace.s4),
                child: footer!,
              ),
          ],
        ),
      );
    }

    if (onTap == null) return card(const JoPressState());
    return JoPressable(
      onTap: onTap,
      semanticLabel: semanticLabel ?? title,
      borderRadius: JoachimShapes.bubble,
      scaleOnPress: false,
      builder: (context, s) => card(s),
    );
  }
}

/// List row (min 56px): icon or leading widget, title, subtitle, trailing.
/// Tappable rows get a chevron by default.
class JoListItem extends StatelessWidget {
  const JoListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final JoachimIcons? icon;
  final Widget? leading;

  /// Trailing widget; a `String` is shown as muted meta text.
  final Object? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    Widget row(JoPressState s) {
      final Widget? lead = leading ??
          (icon == null
              ? null
              : Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: jo.surface2, borderRadius: BorderRadius.circular(JoachimRadius.sm)),
                  child: Center(child: JoIcon(icon!, color: jo.amberText)),
                ));
      final Widget? trail = switch (trailing) {
        final Widget w => w,
        final String t => Text(t, style: JoachimTypeScale.bodyS.copyWith(color: jo.inkMuted)),
        _ => onTap != null ? JoIcon(JoachimIcons.chevronRight, size: 18, color: jo.inkSubtle) : null,
      };
      return AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s4, vertical: JoachimSpace.s2),
        decoration: BoxDecoration(
          color: s.hovered ? jo.surface2 : jo.surface2.withValues(alpha: 0),
          borderRadius: JoachimShapes.md,
        ),
        child: Row(
          children: [
            if (lead != null) ...[lead, const SizedBox(width: JoachimSpace.s3)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: JoachimTypeScale.body.copyWith(fontWeight: FontWeight.w600, color: jo.ink)),
                  if (subtitle != null)
                    Text(subtitle!, style: JoachimTypeScale.bodyS.copyWith(color: jo.inkMuted)),
                ],
              ),
            ),
            if (trail != null) ...[const SizedBox(width: JoachimSpace.s3), trail],
          ],
        ),
      );
    }

    if (onTap == null) return MergeSemantics(child: row(const JoPressState()));
    return JoPressable(
      onTap: onTap,
      borderRadius: JoachimShapes.md,
      scaleOnPress: false,
      builder: (context, s) => MergeSemantics(child: row(s)),
    );
  }
}

enum JoAvatarSize { sm, md, lg }

enum JoPresence { online, busy, offline }

/// Round avatar: photo, or initials on `fur`. Optional presence dot.
class JoAvatar extends StatelessWidget {
  const JoAvatar({super.key, required this.name, this.image, this.size = JoAvatarSize.md, this.presence});

  final String name;
  final ImageProvider? image;
  final JoAvatarSize size;
  final JoPresence? presence;

  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final s = words.take(2).map((w) => w.characters.first).join().toUpperCase();
    return s.isEmpty ? '?' : s;
  }

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final (double dim, double font) = switch (size) {
      JoAvatarSize.sm => (32, 12),
      JoAvatarSize.md => (44, 15),
      JoAvatarSize.lg => (64, 22),
    };
    final dot = (dim * 0.25).clamp(8.0, double.infinity);
    return Semantics(
      label: name,
      image: true,
      child: SizedBox.square(
        dimension: dim,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: dim,
              height: dim,
              decoration: BoxDecoration(
                color: jo.fur,
                shape: BoxShape.circle,
                image: image == null ? null : DecorationImage(image: image!, fit: BoxFit.cover),
              ),
              alignment: Alignment.center,
              child: image == null
                  ? ExcludeSemantics(
                      child: Text(initials,
                          style: JoachimTypeScale.label.copyWith(fontSize: font, height: 1, fontWeight: FontWeight.w700, color: jo.onAmber)),
                    )
                  : null,
            ),
            if (presence != null)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: dot,
                  height: dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: switch (presence!) {
                      JoPresence.online => jo.sage,
                      JoPresence.busy => jo.amber,
                      JoPresence.offline => jo.lineStrong,
                    },
                    boxShadow: [BoxShadow(color: jo.bg, spreadRadius: 2)],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
