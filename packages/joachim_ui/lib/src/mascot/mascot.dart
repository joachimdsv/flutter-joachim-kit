import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// The 16 poses of Joachim. Prefer [JoachimMascotState]: it maps a system
/// state to the right pose and keeps the app consistent.
enum JoachimPose {
  salut('Joachim te salue'),
  repos('Joachim au repos'),
  travail('Joachim travaille'),
  reflexion('Joachim réfléchit'),
  recherche('Joachim cherche'),
  fete('Joachim fait la fête'),
  content('Joachim est content'),
  envoi('Joachim envoie un message'),
  oups('Joachim a fait une erreur'),
  triste('Joachim est triste'),
  sommeil('Joachim dort'),
  idee('Joachim a une idée'),
  surpris('Joachim est surpris'),
  lecture('Joachim lit'),
  cafe('Joachim fait une pause café'),
  clin('Joachim fait un clin d’œil');

  const JoachimPose(this.label);

  /// Default accessible description (French, like the rest of the UI copy).
  final String label;

  /// Asset path inside the `joachim_ui` package.
  String get asset => 'assets/mascot/$name.svg';
}

/// System states the mascot reflects (heuristic 1: visibility of system status).
enum JoachimMascotState {
  /// Onboarding, first launch, successful sign-in.
  welcome(JoachimPose.salut),

  /// Nothing happening.
  idle(JoachimPose.repos),

  /// Work taking more than 1 s.
  loading(JoachimPose.travail),

  /// Computing, generating, AI.
  thinking(JoachimPose.reflexion),

  /// Search in progress or no result.
  searching(JoachimPose.recherche),

  /// Goal reached, purchase, major step.
  success(JoachimPose.fete),

  /// Simple action succeeded.
  done(JoachimPose.content),

  /// Message, form or invitation sent.
  sent(JoachimPose.envoi),

  /// Recoverable error.
  error(JoachimPose.oups),

  /// Offline, data loss.
  offline(JoachimPose.triste),

  /// Empty list, nothing to do.
  empty(JoachimPose.sommeil),

  /// Tip, new feature, suggestion.
  tip(JoachimPose.idee),

  /// Warning, unexpected action.
  surprise(JoachimPose.surpris),

  /// Documentation, help, articles.
  reading(JoachimPose.lecture),

  /// Pause, maintenance, idle session.
  paused(JoachimPose.cafe),

  /// Easter eggs, light messages.
  playful(JoachimPose.clin);

  const JoachimMascotState(this.pose);

  final JoachimPose pose;
}

/// Joachim himself: one pose per system state, never random decoration.
///
/// Sizes: 40 (toast) · 72 (bubble) · 88–96 (dialog) · 140 (empty state) ·
/// 200+ (onboarding). Never under 32. One mascot per screen.
class JoachimMascot extends StatefulWidget {
  const JoachimMascot({
    super.key,
    this.state,
    this.pose,
    this.size = 96,
    this.semanticLabel,
    this.decorative = false,
    this.animate = true,
  }) : assert(size >= 32, 'Joachim is never drawn under 32px.');

  /// System state to reflect. Ignored when [pose] is set.
  final JoachimMascotState? state;

  /// Explicit pose. Defaults to the pose of [state], else [JoachimPose.repos].
  final JoachimPose? pose;

  final double size;

  /// Overrides the default description of the pose.
  final String? semanticLabel;

  /// Hide from screen readers when nearby text already says the same thing.
  final bool decorative;

  /// "Pop" entrance animation (skipped under reduce motion).
  final bool animate;

  /// The pose that will be drawn.
  JoachimPose get resolvedPose => pose ?? state?.pose ?? JoachimPose.repos;

  /// Preloads every pose so the first display is instant. Call it once,
  /// for example in `main()` after `WidgetsFlutterBinding.ensureInitialized()`.
  static Future<void> precacheAll() async {
    for (final p in JoachimPose.values) {
      final loader = SvgAssetLoader(p.asset, packageName: 'joachim_ui');
      await svg.cache.putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null));
    }
  }

  @override
  State<JoachimMascot> createState() => _JoachimMascotState();
}

class _JoachimMascotState extends State<JoachimMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _c.forward();
    } else {
      _c.value = 1;
    }
  }

  @override
  void didUpdateWidget(JoachimMascot old) {
    super.didUpdateWidget(old);
    if (widget.animate && old.resolvedPose != widget.resolvedPose) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pose = widget.resolvedPose;
    Widget img = SvgPicture.asset(
      pose.asset,
      package: 'joachim_ui',
      width: widget.size,
      height: widget.size,
      excludeFromSemantics: true,
    );
    if (!context.joReduceMotion) {
      img = AnimatedBuilder(
        animation: _c,
        child: img,
        builder: (context, child) {
          final t = JoachimCurves.enter.transform(_c.value);
          return Opacity(
            opacity: _c.value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 6 * (1 - t)),
              child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
            ),
          );
        },
      );
    }
    img = SizedBox.square(dimension: widget.size, child: img);
    if (widget.decorative) return ExcludeSemantics(child: img);
    return Semantics(image: true, label: widget.semanticLabel ?? pose.label, child: img);
  }
}

/// The mascot next to a speech bubble. Joachim may speak in the first
/// person here ("Je m'en occupe").
class JoachimMascotBubble extends StatelessWidget {
  const JoachimMascotBubble({
    super.key,
    this.state,
    this.pose,
    this.title,
    required this.message,
    this.mascotOnRight = false,
    this.size = 72,
    this.live = false,
  });

  final JoachimMascotState? state;
  final JoachimPose? pose;
  final String? title;
  final String message;
  final bool mascotOnRight;
  final double size;

  /// Announce changes to screen readers (a `status` live region).
  final bool live;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final bubble = Flexible(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.only(bottom: JoachimSpace.s4),
        padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s4, vertical: JoachimSpace.s3),
        decoration: BoxDecoration(
          color: jo.surface2,
          borderRadius: mascotOnRight ? JoachimShapes.bubbleRight : JoachimShapes.bubble,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(title!,
                    style: JoachimTypeScale.titleS.copyWith(fontSize: 16, height: 22 / 16, color: jo.ink)),
              ),
            Text(message, style: JoachimTypeScale.body.copyWith(fontSize: 14, height: 20 / 14, color: jo.inkMuted)),
          ],
        ),
      ),
    );
    final mascot = JoachimMascot(state: state, pose: pose, size: size, decorative: true);
    return Semantics(
      liveRegion: live,
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: mascotOnRight
            ? [bubble, const SizedBox(width: JoachimSpace.s2), mascot]
            : [mascot, const SizedBox(width: JoachimSpace.s2), bubble],
      ),
    );
  }
}
