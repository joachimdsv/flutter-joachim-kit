import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'tokens.g.dart';

/// Interaction states reported by [JoPressable] to its builder.
@immutable
class JoPressState {
  const JoPressState({
    this.hovered = false,
    this.pressed = false,
    this.focused = false,
    this.enabled = true,
  });

  final bool hovered;
  final bool pressed;
  final bool focused;
  final bool enabled;
}

/// Shared interaction layer of every tappable Joachim component:
/// hover, press (scale .97), keyboard activation, and the 2px focus ring
/// drawn 2px outside the shape in `focus`.
class JoPressable extends StatefulWidget {
  const JoPressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.onLongPress,
    this.borderRadius = JoachimShapes.pill,
    this.scaleOnPress = true,
    this.semanticLabel,
    this.isButton = true,
    this.selected,
    this.toggled,
    this.tooltip,
    this.focusNode,
    this.autofocus = false,
  });

  final VoidCallback? onTap;

  /// Long press (touch) or secondary action. Also enables the widget.
  final VoidCallback? onLongPress;
  final Widget Function(BuildContext context, JoPressState state) builder;
  final BorderRadius borderRadius;
  final bool scaleOnPress;
  final String? semanticLabel;
  final bool isButton;
  final bool? selected;
  final bool? toggled;
  final String? tooltip;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<JoPressable> createState() => _JoPressableState();
}

class _JoPressableState extends State<JoPressable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _activate() => widget.onTap?.call();

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final state = JoPressState(hovered: _hovered && _enabled, pressed: _pressed && _enabled, focused: _focused, enabled: _enabled);
    Widget child = widget.builder(context, state);

    if (widget.scaleOnPress) {
      child = AnimatedScale(
        scale: state.pressed ? 0.97 : 1,
        duration: context.joReduceMotion ? Duration.zero : JoachimDurations.fast,
        curve: Curves.easeOut,
        child: child,
      );
    }

    child = CustomPaint(
      foregroundPainter: _focused ? _FocusRingPainter(jo.focus, widget.borderRadius) : null,
      child: child,
    );

    child = FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
          _activate();
          return null;
        }),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTap: widget.onTap != null ? _activate : null,
        onLongPress: widget.onLongPress,
        child: child,
      ),
    );

    child = Semantics(
      button: widget.isButton,
      enabled: _enabled,
      selected: widget.selected,
      toggled: widget.toggled,
      label: widget.semanticLabel,
      onTap: widget.onTap != null ? _activate : null,
      onLongPress: widget.onLongPress,
      child: child,
    );

    if (widget.tooltip != null) child = Tooltip(message: widget.tooltip, child: child);
    return child;
  }
}

class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter(this.color, this.radius);

  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).inflate(3); // 2px offset + half of the 2px stroke
    final rrect = radius.resolve(TextDirection.ltr).toRRect(rect);
    // grow the radii with the offset so the ring stays concentric
    final grown = RRect.fromLTRBAndCorners(
      rrect.left,
      rrect.top,
      rrect.right,
      rrect.bottom,
      topLeft: rrect.tlRadius + const Radius.circular(3),
      topRight: rrect.trRadius + const Radius.circular(3),
      bottomRight: rrect.brRadius + const Radius.circular(3),
      bottomLeft: rrect.blRadius + const Radius.circular(3),
    );
    canvas.drawRRect(
      grown,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter old) => old.color != color || old.radius != radius;
}
