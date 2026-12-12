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
  final JoachimIcons? icon;
  final JoachimIcons? iconRight;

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
                child: JoIcon(icon!, size: iconSize, color: fg),
              ),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: JoachimTypeScale.label.copyWith(fontSize: font, height: 1, color: fg),
              ),
            ),
            if (iconRight != null && !loading)
              Padding(
                padding: const EdgeInsets.only(left: JoachimSpace.s2),
                child: JoIcon(iconRight!, size: iconSize, color: fg),
              ),
          ],
        );
        return AnimatedOpacity(
          opacity: s.enabled || loading ? 1 : 0.45,
          duration: JoachimDurations.fast,
          child: AnimatedContainer(
            duration: context.joReduceMotion ? Duration.zero : const Duration(milliseconds: 160),
            height: h,
            width: expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: padX),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: JoachimShapes.pill,
              border: Border.all(color: border),
            ),
            child: Center(widthFactor: 1, child: content),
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
  });

  final JoachimIcons icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final JoIconButtonVariant variant;

  /// 56px with the bubble corner (FAB style) instead of 44px.
  final bool large;

  /// Small amber dot (unread, news).
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final radius = large ? JoachimShapes.bubble : JoachimShapes.md;
    final dim = large ? 56.0 : 44.0;
    return JoPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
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
              alignment: Alignment.center,
              children: [
                JoIcon(icon, size: large ? 24 : 20, color: fg),
                if (badge) Positioned(top: 9, right: 9, child: JoDot(color: jo.amber, ring: jo.bg)),
              ],
            ),
          ),
        );
      },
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
  final JoachimIcons? icon;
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
        final leading = selected ? JoachimIcons.check : icon;
        return Opacity(
          opacity: s.enabled || onTap == null ? 1 : 0.45,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s3),
            decoration: BoxDecoration(
              color: selected ? jo.amberSoft : (s.hovered ? jo.surface2 : jo.surface2.withValues(alpha: 0)),
              borderRadius: JoachimShapes.pill,
              border: Border.all(color: selected ? jo.amber : jo.lineStrong),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  JoIcon(leading, size: 16, color: fg),
                  const SizedBox(width: 6),
                ],
                Text(label,
                    style: JoachimTypeScale.label.copyWith(fontWeight: FontWeight.w500, height: 1, color: fg)),
              ],
            ),
          ),
        );
      },
    );
  }
}
