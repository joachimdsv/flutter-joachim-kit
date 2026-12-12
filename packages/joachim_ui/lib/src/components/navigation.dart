import 'package:material_ui/material_ui.dart';

import '../foundation/icons.dart';
import '../foundation/pressable.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';
import '../mascot/mascot.dart';
import 'actions.dart';

/// One tab of [JoTabs].
class JoTab<T> {
  const JoTab({required this.value, required this.label, this.count});

  final T value;
  final String label;

  /// Optional counter shown in a mono pill.
  final int? count;
}

/// Underlined tabs to switch views inside a screen. Scrolls horizontally
/// when there are too many.
class JoTabs<T> extends StatelessWidget {
  const JoTabs({super.key, required this.tabs, required this.value, required this.onChanged});

  final List<JoTab<T>> tabs;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: jo.line))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (i, tab) in tabs.indexed) ...[
              if (i > 0) const SizedBox(width: JoachimSpace.s5),
              JoPressable(
                onTap: () => onChanged(tab.value),
                semanticLabel: tab.count == null ? tab.label : '${tab.label}, ${tab.count}',
                selected: tab.value == value,
                borderRadius: BorderRadius.circular(JoachimRadius.xs),
                scaleOnPress: false,
                builder: (context, s) {
                  final on = tab.value == value;
                  return SizedBox(
                    height: 44,
                    child: Stack(
                      children: [
                        Center(
                          widthFactor: 1,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(tab.label,
                                  style: JoachimTypeScale.body.copyWith(
                                      fontWeight: FontWeight.w600, color: on || s.hovered ? jo.ink : jo.inkMuted)),
                              if (tab.count != null) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: jo.surface3, borderRadius: JoachimShapes.pill),
                                  child: Text('${tab.count}',
                                      style: JoachimTypeScale.mono
                                          .copyWith(fontSize: 12, height: 1.2, fontWeight: FontWeight.w600, color: jo.inkMuted)),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: AnimatedContainer(
                            duration: context.joReduceMotion ? Duration.zero : JoachimDurations.base,
                            height: 3,
                            decoration: BoxDecoration(
                              color: on ? jo.amber : jo.amber.withValues(alpha: 0),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A link of [JoTopBar].
class JoNavLink {
  const JoNavLink({required this.label, required this.onTap, this.active = false});

  final String label;
  final VoidCallback onTap;
  final bool active;
}

/// Top bar (64px): mascot at rest, app name followed by the blinking amber
/// caret, optional links (web/tablet) and trailing actions.
class JoTopBar extends StatelessWidget implements PreferredSizeWidget {
  const JoTopBar({
    super.key,
    this.title = 'Joachim',
    this.links = const [],
    this.actions = const [],
    this.leading,
    this.showMascot = true,
  });

  final String title;
  final List<JoNavLink> links;
  final List<Widget> actions;

  /// Replaces the mascot, e.g. a back [JoIconButton].
  final Widget? leading;
  final bool showMascot;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Material(
      color: jo.bg,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s5),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: jo.line))),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: JoachimSpace.s2)]
              else if (showMascot) ...[
                const JoachimMascot(pose: JoachimPose.repos, size: 36, decorative: true, animate: false),
                const SizedBox(width: JoachimSpace.s2),
              ],
              Semantics(
                header: true,
                child: Text(title,
                    style: JoachimTypeScale.titleS.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4, color: jo.ink)),
              ),
              const Padding(padding: EdgeInsets.only(left: 4, top: 12), child: JoCaret()),
              if (links.isNotEmpty) ...[
                const SizedBox(width: JoachimSpace.s6),
                for (final l in links)
                  Padding(
                    padding: const EdgeInsets.only(right: JoachimSpace.s1),
                    child: JoPressable(
                      onTap: l.onTap,
                      semanticLabel: l.label,
                      selected: l.active,
                      scaleOnPress: false,
                      builder: (context, s) => AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s3, vertical: 10),
                        decoration: BoxDecoration(
                          color: l.active || s.hovered ? jo.surface2 : jo.surface2.withValues(alpha: 0),
                          borderRadius: JoachimShapes.pill,
                        ),
                        child: Text(l.label,
                            style: JoachimTypeScale.body.copyWith(
                                fontWeight: FontWeight.w600, color: l.active || s.hovered ? jo.ink : jo.inkMuted)),
                      ),
                    ),
                  ),
              ],
              const Spacer(),
              for (final (i, a) in actions.indexed) ...[if (i > 0) const SizedBox(width: JoachimSpace.s2), a],
            ],
          ),
        ),
      ),
    );
  }
}

/// The blinking amber terminal caret.
class JoCaret extends StatefulWidget {
  const JoCaret({super.key});

  @override
  State<JoCaret> createState() => _JoCaretState();
}

class _JoCaretState extends State<JoCaret> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.joReduceMotion) {
      _c.stop();
      _c.value = 0;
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
    final bar = Container(
      width: 9,
      height: 3,
      decoration: BoxDecoration(color: context.jo.amber, borderRadius: BorderRadius.circular(2)),
    );
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        child: bar,
        builder: (context, child) => Opacity(opacity: _c.value < 0.5 ? 1 : 0, child: child),
      ),
    );
  }
}

/// One destination of [JoTabBar].
class JoTabBarItem<T> {
  const JoTabBarItem({required this.value, required this.label, required this.icon, this.badge = false});

  final T value;
  final String label;
  final JoachimIcons icon;
  final bool badge;
}

/// Mobile bottom navigation, 3 to 5 destinations, always labelled.
class JoTabBar<T> extends StatelessWidget {
  const JoTabBar({super.key, required this.items, required this.value, required this.onChanged});

  final List<JoTabBarItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Material(
      color: jo.surface1,
      child: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: jo.line))),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: JoachimSpace.s2),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(JoachimSpace.s2, JoachimSpace.s2, JoachimSpace.s2, 0),
            child: Row(
              children: [
                for (final it in items)
                  Expanded(
                    child: JoPressable(
                      onTap: () => onChanged(it.value),
                      semanticLabel: it.label,
                      selected: it.value == value,
                      borderRadius: JoachimShapes.md,
                      scaleOnPress: false,
                      builder: (context, s) {
                        final on = it.value == value;
                        return ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedContainer(
                                  duration: context.joReduceMotion ? Duration.zero : const Duration(milliseconds: 220),
                                  width: 56,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: on ? jo.amberSoft : jo.amberSoft.withValues(alpha: 0),
                                    borderRadius: JoachimShapes.pill,
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      JoIcon(it.icon, size: 22, color: on ? jo.amberText : jo.inkMuted),
                                      if (it.badge)
                                        Positioned(top: 4, right: 14, child: JoDot(color: jo.amber, ring: jo.surface1)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(it.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: JoachimTypeScale.caption
                                        .copyWith(letterSpacing: 0, color: on ? jo.ink : jo.inkMuted)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
