import 'package:material_ui/material_ui.dart';

import '../foundation/icons.dart';
import '../foundation/pressable.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

enum JoButtonVariant {
  /// The one amber action of the screen.
  primary,

  /// Tonal button (default).
  secondary,

  /// Text-only button, for the less important action.
  ghost,

  /// Destructive action.
  danger,
}

enum JoButtonSize { sm, md, lg }

/// Pill button. Label = verb + object ("Supprimer le fichier"), never "OK".
///
/// [icon] and [iconRight] take any widget: `JoIcon(JoachimIcons.save)`,
/// `Icon(Icons.save)`… They are sized and colored by the button. A label
/// too long for the available width is truncated with an ellipsis; the
/// height ([size]) is a minimum, so large system font sizes make it taller.
class JoButton extends StatelessWidget {
  const JoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = JoButtonVariant.secondary,
    this.size = JoButtonSize.md,
    this.icon,
    this.iconRight,
    this.loading = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  });

  const JoButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = JoButtonSize.md,
    this.icon,
    this.iconRight,
    this.loading = false,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
  }) : variant = JoButtonVariant.primary;

  final String label;
  final VoidCallback? onPressed;
  final JoButtonVariant variant;
  final JoButtonSize size;
  final Widget? icon;
  final Widget? iconRight;

  /// Shows a spinner and disables the button while work is in progress.
  final bool loading;

  /// Full width.
  final bool expand;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final (double h, double padX, double font, double iconSize) = switch (size) {
      JoButtonSize.sm => (36, JoachimSpace.s4, 14, 16),
      JoButtonSize.md => (44, JoachimSpace.s5, 15, 18),
      JoButtonSize.lg => (52, JoachimSpace.s6, 16, 18),
    };
    final enabled = onPressed != null && !loading;

    return JoPressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, s) {
        final (Color bg, Color fg, Color border) = switch (variant) {
          JoButtonVariant.primary => (s.hovered ? jo.amberHover : jo.amber, jo.onAmber, Colors.transparent),
          JoButtonVariant.secondary => (s.hovered ? jo.surface3 : jo.surface2, jo.ink, jo.line),
          JoButtonVariant.ghost => (s.hovered ? jo.surface2 : jo.surface2.withValues(alpha: 0), jo.ink, Colors.transparent),
          JoButtonVariant.danger => (jo.danger, jo.onDanger, Colors.transparent),
        };
        final content = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              Padding(
                padding: const EdgeInsets.only(right: JoachimSpace.s2),
                child: JoSpinner(color: fg, size: 16),
              )
            else if (icon != null)
              Padding(
                padding: const EdgeInsets.only(right: JoachimSpace.s2),
                child: JoIconSlot(icon!, size: iconSize, color: fg),
              ),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: JoachimTypeScale.label.copyWith(fontSize: font, height: 1, color: fg),
              ),
            ),
            if (iconRight != null && !loading)
              Padding(
                padding: const EdgeInsets.only(left: JoachimSpace.s2),
                child: JoIconSlot(iconRight!, size: iconSize, color: fg),
              ),
          ],
        );
        return AnimatedOpacity(
          opacity: s.enabled || loading ? 1 : 0.45,
          duration: JoachimDurations.fast,
          child: AnimatedContainer(
            duration: context.joReduceMotion ? Duration.zero : const Duration(milliseconds: 160),
            // Minimum height, not a fixed one: the button grows with the
            // system font size instead of clipping its label.
            constraints: BoxConstraints(minHeight: h),
            width: expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: padX, vertical: JoachimSpace.s2),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: JoachimShapes.pill,
              border: Border.all(color: border),
            ),
            child: Center(widthFactor: 1, heightFactor: 1, child: content),
          ),
        );
      },
    );
  }
}

/// Small circular loading indicator in the current color.
class JoSpinner extends StatelessWidget {
  const JoSpinner({super.key, this.size = 16, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        strokeCap: StrokeCap.round,
        color: color ?? context.jo.ink,
      ),
    );
  }
}

enum JoIconButtonVariant { ghost, tonal, primary }

/// Square icon-only button. [semanticLabel] is required: it is read by
/// screen readers and shown as a tooltip.
class JoIconButton extends StatelessWidget {
  const JoIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.variant = JoIconButtonVariant.ghost,
    this.large = false,
    this.badge = false,
    this.count,
  });

  /// Any icon widget: `JoIcon(JoachimIcons.bell)`, `Icon(Icons.notifications)`…
  final Widget icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final JoIconButtonVariant variant;

  /// 56px with the bubble corner (FAB style) instead of 44px.
  final bool large;

  /// Small amber dot (unread, news). Ignored when [count] is set.
  final bool badge;

  /// Counter in an amber pill ("3", "99+"). Hidden when 0 or null; it is
  /// added to the accessible label ("Notifications, 3").
  final int? count;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final radius = large ? JoachimShapes.bubble : JoachimShapes.md;
    final dim = large ? 56.0 : 44.0;
    final showCount = count != null && count! > 0;
    final label = showCount ? '$semanticLabel, $count' : semanticLabel;
    return JoPressable(
      onTap: onPressed,
      semanticLabel: label,
      tooltip: semanticLabel,
      borderRadius: radius,
      builder: (context, s) {
        final (Color bg, Color fg) = switch (variant) {
          JoIconButtonVariant.ghost => (s.hovered ? jo.surface2 : jo.surface2.withValues(alpha: 0), jo.ink),
          JoIconButtonVariant.tonal => (s.hovered ? jo.surface3 : jo.surface2, jo.ink),
          JoIconButtonVariant.primary => (jo.amber, jo.onAmber),
        };
        return Opacity(
          opacity: s.enabled ? 1 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: dim,
            height: dim,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: radius,
              boxShadow: variant == JoIconButtonVariant.primary ? jo.shadow2 : null,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                JoIconSlot(icon, size: large ? 24 : 20, color: fg),
                if (showCount)
                  Positioned(top: 4, right: 2, child: JoCountBadge(count!, ring: jo.bg))
                else if (badge)
                  Positioned(top: 9, right: 9, child: JoDot(color: jo.amber, ring: jo.bg)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Amber counter pill ("3", "99+"), used on icon buttons and tab bars.
class JoCountBadge extends StatelessWidget {
  const JoCountBadge(this.count, {super.key, this.ring, this.max = 99});

  final int count;
  final Color? ring;

  /// Above this, shows "max+".
  final int max;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: jo.amber,
          borderRadius: JoachimShapes.pill,
          boxShadow: ring == null ? null : [BoxShadow(color: ring!, spreadRadius: 2)],
        ),
        alignment: Alignment.center,
        child: Text(
          count > max ? '$max+' : '$count',
          // It sits on a fixed-size icon and the count is in the accessible
          // label: it grows a little with the font size, not more.
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
          style: JoachimTypeScale.mono.copyWith(fontSize: 11, height: 1, fontWeight: FontWeight.w700, color: jo.onAmber),
        ),
      ),
    );
  }
}

/// 8px status dot with a ring in the background color.
class JoDot extends StatelessWidget {
  const JoDot({super.key, required this.color, this.ring, this.size = 8});

  final Color color;
  final Color? ring;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: ring == null ? null : [BoxShadow(color: ring!, spreadRadius: 2)],
      ),
    );
  }
}

/// Filter or choice chip. Selected: amber-soft fill and a check icon.
/// 36px high at least, taller with large system font sizes.
class JoChip extends StatelessWidget {
  const JoChip({
    super.key,
    required this.label,
    this.selected = false,
    this.icon,
    this.onTap,
  });

  final String label;
  final bool selected;

  /// Any icon widget, replaced by a check mark while selected.
  final Widget? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return JoPressable(
      onTap: onTap,
      semanticLabel: label,
      toggled: selected,
      builder: (context, s) {
        final fg = selected ? jo.amberText : jo.ink;
        final leading = selected ? const JoIcon(JoachimIcons.check) : icon;
        return Opacity(
          opacity: s.enabled || onTap == null ? 1 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s3, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? jo.amberSoft : (s.hovered ? jo.surface2 : jo.surface2.withValues(alpha: 0)),
              borderRadius: JoachimShapes.pill,
              border: Border.all(color: selected ? jo.amber : jo.lineStrong),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  JoIconSlot(leading, size: 16, color: fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                      style: JoachimTypeScale.label.copyWith(fontWeight: FontWeight.w500, height: 1, color: fg)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
