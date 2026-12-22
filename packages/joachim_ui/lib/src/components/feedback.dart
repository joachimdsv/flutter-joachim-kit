import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../foundation/icons.dart';
import '../foundation/localizations.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';
import '../mascot/mascot.dart';
import 'actions.dart';

/// Status tones. Each one also has its icon: color never carries meaning alone.
enum JoTone { neutral, info, success, warning, danger }

extension on JoTone {
  JoachimIcons get icon => switch (this) {
        JoTone.info => JoachimIcons.info,
        JoTone.success => JoachimIcons.check,
        JoTone.warning => JoachimIcons.alert,
        JoTone.danger => JoachimIcons.alert,
        JoTone.neutral => JoachimIcons.sparkle,
      };

  (Color bg, Color fg) colors(JoachimTokens jo) => switch (this) {
        JoTone.neutral => (jo.surface3, jo.ink),
        JoTone.info => (jo.infoSoft, jo.infoText),
        JoTone.success => (jo.sageSoft, jo.sageText),
        JoTone.warning => (jo.warningSoft, jo.warningText),
        JoTone.danger => (jo.dangerSoft, jo.dangerText),
      };
}

/// Short status label (caption, 24px pill, taller with large system font
/// sizes). Truncated with an ellipsis when the space is too small.
class JoBadge extends StatelessWidget {
  const JoBadge(this.label, {super.key, this.tone = JoTone.neutral, this.dot = false});

  final String label;
  final JoTone tone;

  /// Leading dot in the text color.
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = tone.colors(context.jo);
    return Container(
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: JoachimShapes.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: JoachimTypeScale.caption.copyWith(height: 1, color: fg)),
          ),
        ],
      ),
    );
  }
}

/// Toast with the mascot at 40px. Brief, then what comes next:
/// "Projet créé." + action "Ouvrir". Use [showJoToast] to display one.
class JoToast extends StatelessWidget {
  const JoToast({
    super.key,
    required this.title,
    this.message,
    this.tone = JoTone.neutral,
    this.pose,
    this.actionLabel,
    this.onAction,
    this.onClose,
    this.closeLabel,
  });

  final String title;
  final String? message;
  final JoTone tone;

  /// Defaults to a pose matching [tone].
  final JoachimPose? pose;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onClose;

  /// Defaults to [JoachimLocalizations.close] (« Fermer », “Close”).
  final String? closeLabel;

  JoachimPose get _pose =>
      pose ??
      switch (tone) {
        JoTone.success => JoachimPose.content,
        JoTone.danger => JoachimPose.oups,
        JoTone.warning => JoachimPose.surpris,
        JoTone.info => JoachimPose.idee,
        JoTone.neutral => JoachimPose.envoi,
      };

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.fromLTRB(JoachimSpace.s3, JoachimSpace.s2, JoachimSpace.s2, JoachimSpace.s2),
        decoration: BoxDecoration(
          color: jo.surface3,
          borderRadius: JoachimShapes.bubble,
          boxShadow: jo.shadow3,
          border: tone == JoTone.danger ? Border.all(color: jo.danger) : null,
        ),
        child: Row(
          children: [
            JoachimMascot(pose: _pose, size: 40, decorative: true, animate: false),
            const SizedBox(width: JoachimSpace.s3),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: JoachimSpace.s2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: JoachimTypeScale.body.copyWith(fontWeight: FontWeight.w600, color: jo.ink)),
                    if (message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(message!, style: JoachimTypeScale.bodyS.copyWith(color: jo.inkMuted)),
                      ),
                  ],
                ),
              ),
            ),
            if (actionLabel != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: jo.amberText,
                  overlayColor: jo.amberSoft,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s3),
                  shape: const StadiumBorder(),
                  textStyle: JoachimTypeScale.label.copyWith(fontWeight: FontWeight.w700),
                ),
                child: Text(actionLabel!),
              ),
            if (onClose != null)
              JoIconButton(icon: const JoIcon(JoachimIcons.x), semanticLabel: closeLabel ?? JoachimLocalizations.of(context).close, onPressed: onClose),
          ],
        ),
      ),
    );
  }
}

VoidCallback? _hideCurrentToast;

/// Hides the toast currently shown by [showJoToast], if any.
void hideJoToast() => _hideCurrentToast?.call();

/// Shows a [JoToast] at the bottom of the screen (above the keyboard and
/// safe area) and hides it after [duration]. Returns a function that hides
/// it early.
///
/// Like Flutter's SnackBars, only one toast is visible at a time (a new one
/// replaces the previous one), and it is removed, with its timer cancelled,
/// as soon as the screen that showed it is closed.
VoidCallback showJoToast(
  BuildContext context, {
  required String title,
  String? message,
  JoTone tone = JoTone.neutral,
  JoachimPose? pose,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 4),
  bool showClose = true,
}) {
  hideJoToast();
  final overlay = Overlay.of(context, rootOverlay: true);
  final route = ModalRoute.of(context);
  late OverlayEntry entry;
  Timer? timer;
  var removed = false;
  final key = GlobalKey<_ToastHostState>();
  final token = Object();

  void remove({bool animate = true}) {
    if (removed) return;
    removed = true;
    timer?.cancel();
    if (identical(_currentToast, token)) {
      _currentToast = null;
      _hideCurrentToast = null;
    }
    void detach() {
      if (entry.mounted) entry.remove();
    }

    final host = key.currentState;
    if (!animate || host == null || !host.mounted) {
      detach();
    } else {
      host.hide().whenComplete(detach);
    }
  }

  entry = OverlayEntry(
    builder: (ctx) => _ToastHost(
      key: key,
      onDispose: () {
        // The overlay itself went away (app closed, navigator replaced).
        removed = true;
        timer?.cancel();
      },
      child: JoToast(
        title: title,
        message: message,
        tone: tone,
        pose: pose,
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                onAction();
                remove();
              },
        onClose: showClose ? remove : null,
      ),
    ),
  );
  overlay.insert(entry);
  timer = Timer(duration, remove);
  // Close with the screen that showed it.
  route?.popped.whenComplete(() => remove(animate: false));
  _currentToast = token;
  _hideCurrentToast = remove;
  return remove;
}

// Identity of the toast currently shown (so an old one never clears a newer one).
Object? _currentToast;

class _ToastHost extends StatefulWidget {
  const _ToastHost({super.key, required this.child, this.onDispose});

  final Widget child;
  final VoidCallback? onDispose;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: JoachimDurations.enter, reverseDuration: JoachimDurations.base);

  @override
  void initState() {
    super.initState();
    _c.forward();
  }

  Future<void> hide() => _c.reverse();

  @override
  void dispose() {
    widget.onDispose?.call();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = context.joReduceMotion;
    return Positioned(
      left: JoachimSpace.s4,
      right: JoachimSpace.s4,
      bottom: JoachimSpace.s4,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Center(
            child: AnimatedBuilder(
              animation: _c,
              child: Material(type: MaterialType.transparency, child: widget.child),
              builder: (context, child) {
                if (reduce) return child!;
                final t = JoachimCurves.enter.transform(_c.value);
                return Opacity(
                  opacity: _c.value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 6 * (1 - t)),
                    child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Persistent in-page message (info, success, warning, danger).
class JoBanner extends StatelessWidget {
  const JoBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = JoTone.info,
    this.actionLabel,
    this.onAction,
  }) : assert(tone != JoTone.neutral, 'A banner always has a status tone.');

  final String message;
  final String? title;
  final JoTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final (bg, fg) = tone.colors(jo);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Text(title!,
              style: JoachimTypeScale.body
                  .copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600, color: jo.ink)),
        Text(message, style: JoachimTypeScale.body.copyWith(fontSize: 14, height: 20 / 14, color: jo.ink)),
      ],
    );
    return Semantics(
      liveRegion: tone == JoTone.danger,
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(JoachimSpace.s4, JoachimSpace.s3, JoachimSpace.s3, JoachimSpace.s3),
        decoration: BoxDecoration(color: bg, borderRadius: JoachimShapes.md),
        child: LayoutBuilder(builder: (context, c) {
          // Beside the text when there is room, below it otherwise, so a
          // long label never overflows.
          final below = actionLabel != null && c.maxWidth < 360 + actionLabel!.length * 4;
          final action = actionLabel == null
              ? null
              : JoButton(label: actionLabel!, onPressed: onAction, size: JoButtonSize.sm, variant: JoButtonVariant.ghost);
          return Row(
            crossAxisAlignment: below ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              JoIcon(tone.icon, size: 20, color: fg),
              const SizedBox(width: JoachimSpace.s3),
              Expanded(
                child: below
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          text,
                          const SizedBox(height: JoachimSpace.s2),
                          Transform.translate(offset: const Offset(-JoachimSpace.s4, 0), child: action),
                        ],
                      )
                    : text,
              ),
              if (action != null && !below) ...[
                const SizedBox(width: JoachimSpace.s2),
                Flexible(child: action),
              ],
            ],
          );
        }),
      ),
    );
  }
}

/// Progress bar filled with `sage` and striped with `sage-ring`, like
/// Joachim's ringed tail. The rings scroll while waiting.
class JoTailProgress extends StatefulWidget {
  const JoTailProgress({super.key, this.value, this.label, this.semanticLabel});

  /// 0.0 – 1.0, or `null` for indeterminate.
  final double? value;
  final String? label;

  /// Used when [label] is null. Defaults to [JoachimLocalizations.progress]
  /// (« Progression », “Progress”).
  final String? semanticLabel;

  @override
  State<JoTailProgress> createState() => _JoTailProgressState();
}

class _JoTailProgressState extends State<JoTailProgress> with TickerProviderStateMixin {
  late final AnimationController _rings =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _indet =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(JoTailProgress old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (context.joReduceMotion) {
      _rings.stop();
      _indet.stop();
      return;
    }
    if (!_rings.isAnimating) _rings.repeat();
    if (widget.value == null) {
      if (!_indet.isAnimating) _indet.repeat();
    } else {
      _indet.stop();
    }
  }

  @override
  void dispose() {
    _rings.dispose();
    _indet.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final v = widget.value?.clamp(0.0, 1.0);
    final percent = v == null ? null : (v * 100).round();
    return Semantics(
      label: widget.label ?? widget.semanticLabel ?? JoachimLocalizations.of(context).progress,
      value: percent == null ? null : '$percent %',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            ExcludeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Text(widget.label!,
                        style: JoachimTypeScale.bodyS.copyWith(fontWeight: FontWeight.w600, color: jo.ink)),
                  ),
                  if (percent != null)
                    Text('$percent %', style: JoachimTypeScale.mono.copyWith(fontSize: 13, color: jo.inkMuted)),
                ],
              ),
            ),
            const SizedBox(height: JoachimSpace.s2),
          ],
          SizedBox(
            height: 12,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: v ?? 0.4),
              duration: context.joReduceMotion ? Duration.zero : JoachimDurations.slow,
              curve: JoachimCurves.standard,
              builder: (context, fill, _) => AnimatedBuilder(
                animation: Listenable.merge([_rings, _indet]),
                builder: (context, _) => CustomPaint(
                  painter: _TailPainter(
                    track: jo.surface3,
                    fill: jo.sage,
                    ring: jo.sageRing,
                    fraction: fill,
                    shift: _rings.value * 28,
                    indeterminate: v == null ? Curves.easeInOut.transform(_indet.value) : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  _TailPainter({
    required this.track,
    required this.fill,
    required this.ring,
    required this.fraction,
    required this.shift,
    this.indeterminate,
  });

  final Color track, fill, ring;
  final double fraction, shift;
  final double? indeterminate;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    final outer = RRect.fromRectAndRadius(Offset.zero & size, r);
    canvas.drawRRect(outer, Paint()..color = track);
    canvas.save();
    canvas.clipRRect(outer);

    final w = size.width * fraction;
    final left = indeterminate == null ? 0.0 : w * (-1 + 3.6 * indeterminate!);
    final fillRect = RRect.fromRectAndRadius(Rect.fromLTWH(left, 0, w, size.height), r);
    if (w > 0) {
      canvas.drawRRect(fillRect, Paint()..color = fill);
      canvas.save();
      canvas.clipRRect(fillRect);
      final p = Paint()..color = ring;
      // repeating 9px gap + 5px ring, scrolling right by `shift`
      for (var x = left - 14 + (shift % 14); x < left + w; x += 14) {
        canvas.drawRect(Rect.fromLTWH(x + 9, 0, 5, size.height), p);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TailPainter o) =>
      o.fraction != fraction || o.shift != shift || o.indeterminate != indeterminate || o.fill != fill || o.track != track;
}

/// Thin 4px progress bar (in a card, under a top bar, in a list row).
/// `value` 0.0 – 1.0, or `null` for indeterminate.
class JoLinearProgress extends StatelessWidget {
  const JoLinearProgress({super.key, this.value, this.semanticLabel, this.color});

  final double? value;

  /// Defaults to [JoachimLocalizations.progress] (« Progression », “Progress”).
  final String? semanticLabel;

  /// Defaults to `sage`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final v = value?.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel ?? JoachimLocalizations.of(context).progress,
      value: v == null ? null : '${(v * 100).round()} %',
      child: ExcludeSemantics(
        child: LinearProgressIndicator(
          value: v,
          minHeight: 4,
          borderRadius: JoachimShapes.pill,
          color: color ?? jo.sage,
          backgroundColor: jo.surface3,
        ),
      ),
    );
  }
}

/// Loading placeholder with a shimmer between `surface-2` and `surface-3`.
class JoSkeleton extends StatefulWidget {
  const JoSkeleton({super.key, this.width, this.height = 14, this.round = false});

  final double? width;
  final double height;

  /// Fully rounded (avatar, pill).
  final bool round;

  @override
  State<JoSkeleton> createState() => _JoSkeletonState();
}

class _JoSkeletonState extends State<JoSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.joReduceMotion) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final x = 2.0 - 4.0 * _c.value;
          return Container(
            width: widget.width ?? double.infinity,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.round ? JoachimRadius.pill : JoachimRadius.xs),
              gradient: LinearGradient(
                begin: Alignment(x - 1, 0),
                end: Alignment(x + 1, 0),
                colors: [jo.surface2, jo.surface3, jo.surface2],
                stops: const [0.25, 0.5, 0.75],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Empty state with the mascot: what is missing, why, and the action.
class JoEmptyState extends StatelessWidget {
  const JoEmptyState({
    super.key,
    required this.title,
    this.message,
    this.state = JoachimMascotState.empty,
    this.pose,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.compact = false,
  });

  final String title;
  final String? message;
  final JoachimMascotState state;
  final JoachimPose? pose;
  final String? actionLabel;
  final Widget? actionIcon;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: compact
              ? const EdgeInsets.all(JoachimSpace.s5)
              : const EdgeInsets.symmetric(horizontal: JoachimSpace.s6, vertical: JoachimSpace.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              JoachimMascot(state: state, pose: pose, size: compact ? 96 : 140),
              const SizedBox(height: JoachimSpace.s4),
              Text(title,
                  textAlign: TextAlign.center,
                  style: JoachimTypeScale.titleM.copyWith(color: jo.ink)),
              if (message != null) ...[
                const SizedBox(height: JoachimSpace.s2),
                Text(message!, textAlign: TextAlign.center, style: JoachimTypeScale.body.copyWith(color: jo.inkMuted)),
              ],
              if (actionLabel != null || secondaryLabel != null) ...[
                const SizedBox(height: JoachimSpace.s5),
                Wrap(
                  spacing: JoachimSpace.s2,
                  runSpacing: JoachimSpace.s2,
                  alignment: WrapAlignment.center,
                  children: [
                    if (actionLabel != null) JoButton.primary(label: actionLabel!, icon: actionIcon, onPressed: onAction),
                    if (secondaryLabel != null)
                      JoButton(label: secondaryLabel!, variant: JoButtonVariant.ghost, onPressed: onSecondary),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
