import 'package:material_ui/material_ui.dart';

import '../foundation/icons.dart';
import '../foundation/localizations.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';
import '../mascot/mascot.dart';
import 'actions.dart';

/// One button of a dialog shown with [showJoChoiceDialog].
class JoDialogAction<T> {
  const JoDialogAction({
    required this.label,
    required this.value,
    this.variant = JoButtonVariant.ghost,
    this.autofocus = false,
  });

  /// Verb + object: "Enregistrer", "Ne pas enregistrer", "Annuler".
  final String label;

  /// Returned by [showJoChoiceDialog] when this button is pressed.
  final T value;

  /// One `primary` (or `danger`) action at most; the others `ghost` or `secondary`.
  final JoButtonVariant variant;
  final bool autofocus;
}

/// Dialog for an important decision. The mascot (88px) overflows the top
/// edge when [pose] is set. Buttons say what they do ("Supprimer le
/// projet"), the destructive one in red with [danger].
///
/// Give either [cancelLabel] / [confirmLabel], or any number of [actions]
/// (buttons, left to right). Three actions or more, or a narrow screen,
/// stack them full width with the last (main) one on top.
///
/// Usually shown with [showJoDialog] or [showJoChoiceDialog].
class JoDialog extends StatelessWidget {
  const JoDialog({
    super.key,
    required this.title,
    this.message,
    this.child,
    this.pose,
    this.danger = false,
    this.cancelLabel,
    this.confirmLabel,
    this.onCancel,
    this.onConfirm,
    this.actions,
  }) : assert(actions == null || (cancelLabel == null && confirmLabel == null),
            'Use either actions or cancelLabel / confirmLabel.');

  final String title;
  final String? message;

  /// Extra content under the message.
  final Widget? child;
  final JoachimPose? pose;
  final bool danger;
  final String? cancelLabel;
  final String? confirmLabel;
  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  /// Custom buttons, left to right (usually [JoButton]s).
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final hasMascot = pose != null;
    final buttons = actions ??
        [
          if (cancelLabel != null) JoButton(label: cancelLabel!, variant: JoButtonVariant.ghost, onPressed: onCancel),
          if (confirmLabel != null)
            JoButton(
              label: confirmLabel!,
              variant: danger ? JoButtonVariant.danger : JoButtonVariant.primary,
              onPressed: onConfirm,
              autofocus: !danger,
            ),
        ];

    final box = Container(
      width: 400,
      padding: EdgeInsets.fromLTRB(JoachimSpace.s6, hasMascot ? 88 - JoachimSpace.s10 + JoachimSpace.s2 : JoachimSpace.s6,
          JoachimSpace.s6, JoachimSpace.s6),
      decoration: BoxDecoration(color: jo.surface1, borderRadius: JoachimShapes.dialog, boxShadow: jo.shadow3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: JoachimTypeScale.titleM.copyWith(color: jo.ink)),
          ),
          if (message != null) ...[
            const SizedBox(height: JoachimSpace.s2),
            Text(message!, style: JoachimTypeScale.body.copyWith(color: jo.inkMuted)),
          ],
          if (child != null) ...[
            const SizedBox(height: JoachimSpace.s2),
            DefaultTextStyle.merge(style: JoachimTypeScale.body.copyWith(color: jo.inkMuted), child: child!),
          ],
          if (buttons.isNotEmpty) ...[
            const SizedBox(height: JoachimSpace.s6),
            LayoutBuilder(builder: (context, c) {
              final stacked = buttons.length > 2 || c.maxWidth < 300;
              if (!stacked) {
                return Wrap(
                  alignment: WrapAlignment.end,
                  spacing: JoachimSpace.s2,
                  runSpacing: JoachimSpace.s2,
                  children: buttons,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, b) in buttons.reversed.indexed) ...[
                    if (i > 0) const SizedBox(height: JoachimSpace.s2),
                    b is JoButton ? _expanded(b) : b,
                  ],
                ],
              );
            }),
          ],
        ],
      ),
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: !hasMascot
            ? box
            : Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(padding: const EdgeInsets.only(top: JoachimSpace.s10), child: box),
                  Positioned(
                    left: JoachimSpace.s6,
                    top: 0,
                    child: JoachimMascot(pose: pose, size: 88, decorative: true),
                  ),
                ],
              ),
      ),
    );
  }

  static JoButton _expanded(JoButton b) => JoButton(
        key: b.key,
        label: b.label,
        onPressed: b.onPressed,
        variant: b.variant,
        size: b.size,
        icon: b.icon,
        iconRight: b.iconRight,
        loading: b.loading,
        expand: true,
        focusNode: b.focusNode,
        autofocus: b.autofocus,
      );
}

Future<T?> _showJoDialogRoute<T>(
  BuildContext context, {
  required bool barrierDismissible,
  required String barrierLabel,
  required Widget Function(BuildContext ctx) builder,
}) {
  final jo = context.jo;
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: jo.scrim,
    transitionDuration: context.joReduceMotion ? Duration.zero : const Duration(milliseconds: 260),
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(JoachimSpace.s5),
          child: Material(type: MaterialType.transparency, child: builder(ctx)),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) {
      final t = JoachimCurves.enter.transform(anim.value);
      return Opacity(
        opacity: anim.value,
        child: Transform.translate(
          offset: Offset(0, 6 * (1 - t)),
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
        ),
      );
    },
  );
}

/// Shows a [JoDialog] and returns `true` when confirmed, `false` when
/// cancelled and `null` when dismissed (scrim tap, back, Escape).
///
/// For more than two choices, use [showJoChoiceDialog].
Future<bool?> showJoDialog(
  BuildContext context, {
  required String title,
  String? message,
  Widget? child,
  JoachimPose? pose,
  bool danger = false,
  String? cancelLabel,
  required String confirmLabel,
  bool barrierDismissible = true,
}) {
  return _showJoDialogRoute<bool>(
    context,
    barrierDismissible: barrierDismissible,
    barrierLabel: cancelLabel ?? MaterialLocalizations.of(context).modalBarrierDismissLabel,
    builder: (ctx) => JoDialog(
      title: title,
      message: message,
      pose: pose,
      danger: danger,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      onCancel: () => Navigator.of(ctx).pop(false),
      onConfirm: () => Navigator.of(ctx).pop(true),
      child: child,
    ),
  );
}

/// Shows a [JoDialog] with any number of [actions] and returns the
/// [JoDialogAction.value] of the one pressed, or `null` when dismissed.
///
/// ```dart
/// enum Unsaved { save, discard, cancel }
/// final choice = await showJoChoiceDialog<Unsaved>(
///   context,
///   title: 'Enregistrer les modifications ?',
///   message: 'Sinon, elles seront perdues.',
///   actions: const [
///     JoDialogAction(label: 'Annuler', value: Unsaved.cancel),
///     JoDialogAction(label: 'Ne pas enregistrer', value: Unsaved.discard),
///     JoDialogAction(label: 'Enregistrer', value: Unsaved.save, variant: JoButtonVariant.primary),
///   ],
/// );
/// ```
Future<T?> showJoChoiceDialog<T>(
  BuildContext context, {
  required String title,
  String? message,
  Widget? child,
  JoachimPose? pose,
  required List<JoDialogAction<T>> actions,
  bool barrierDismissible = true,
}) {
  return _showJoDialogRoute<T>(
    context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    builder: (ctx) => JoDialog(
      title: title,
      message: message,
      pose: pose,
      actions: [
        for (final a in actions)
          JoButton(
            label: a.label,
            variant: a.variant,
            autofocus: a.autofocus,
            onPressed: () => Navigator.of(ctx).pop(a.value),
          ),
      ],
      child: child,
    ),
  );
}

/// Content of a bottom sheet: grip, optional title, body. Usually shown
/// with [showJoBottomSheet].
class JoBottomSheet extends StatelessWidget {
  const JoBottomSheet({super.key, this.title, required this.child, this.scrollable = false, this.showGrip = true});

  final String? title;
  final Widget child;

  /// Scrolls the body (the title stays) when it is taller than the space.
  final bool scrollable;
  final bool showGrip;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final body = DefaultTextStyle.merge(style: JoachimTypeScale.body.copyWith(color: jo.ink), child: child);
    return Container(
      constraints: const BoxConstraints(maxWidth: 560),
      width: double.infinity,
      decoration: BoxDecoration(color: jo.surface1, borderRadius: JoachimShapes.sheet, boxShadow: jo.shadow3),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              JoachimSpace.s5, showGrip ? JoachimSpace.s2 : JoachimSpace.s5, JoachimSpace.s5, scrollable ? 0 : JoachimSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showGrip)
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: JoachimSpace.s4),
                    decoration: BoxDecoration(color: jo.lineStrong, borderRadius: JoachimShapes.pill),
                  ),
                ),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: JoachimSpace.s3),
                  child: Semantics(
                    header: true,
                    child: Text(title!, style: JoachimTypeScale.titleS.copyWith(color: jo.ink)),
                  ),
                ),
              if (scrollable)
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: JoachimSpace.s6),
                    child: body,
                  ),
                )
              else
                body,
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a modal [JoBottomSheet].
///
/// - [scrollable]: the body scrolls, the sheet never exceeds [maxHeightFactor]
///   of the screen.
/// - [isDismissible] `false`: a tap on the scrim, back or a downward drag do
///   not close it (the content must offer a way out).
Future<T?> showJoBottomSheet<T>(
  BuildContext context, {
  String? title,
  required WidgetBuilder builder,
  bool scrollable = false,
  bool isDismissible = true,
  bool? enableDrag,
  double maxHeightFactor = 0.9,
}) {
  final jo = context.jo;
  final drag = enableDrag ?? isDismissible;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: drag,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: jo.scrim,
    elevation: 0,
    constraints: BoxConstraints(maxWidth: 560, maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor),
    builder: (ctx) => PopScope(
      canPop: isDismissible,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: JoBottomSheet(title: title, scrollable: scrollable, showGrip: drag, child: Builder(builder: builder)),
      ),
    ),
  );
}

/// An entry of a menu: [JoMenuItem] or [JoMenuDivider].
sealed class JoMenuEntry<T> {
  const JoMenuEntry();
}

/// One choice of a menu shown with [showJoMenu] or [JoMenuButton].
class JoMenuItem<T> extends JoMenuEntry<T> {
  const JoMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
    this.destructive = false,
    this.shortcut,
  });

  final T value;
  final String label;

  /// Any icon widget.
  final Widget? icon;
  final bool enabled;

  /// In `danger-text` ("Supprimer").
  final bool destructive;

  /// Shortcut hint shown on the right, e.g. `⌘S` (display only).
  final String? shortcut;
}

/// A separator between groups of [JoMenuItem]s.
class JoMenuDivider<T> extends JoMenuEntry<T> {
  const JoMenuDivider();
}

/// Shows a contextual menu and returns the value of the chosen item.
///
/// Anchored at [position] (global coordinates, e.g. a long-press point)
/// or, by default, under the widget that owns [context].
Future<T?> showJoMenu<T>(
  BuildContext context, {
  required List<JoMenuEntry<T>> items,
  Offset? position,
}) {
  final jo = context.jo;
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final RelativeRect rect;
  if (position != null) {
    rect = RelativeRect.fromRect(position & const Size(1, 1), Offset.zero & overlay.size);
  } else {
    final box = context.findRenderObject()! as RenderBox;
    final topLeft = box.localToGlobal(Offset(0, box.size.height + 4), ancestor: overlay);
    rect = RelativeRect.fromRect(topLeft & Size(box.size.width, 1), Offset.zero & overlay.size);
  }
  return showMenu<T>(
    context: context,
    position: rect,
    color: jo.surface2,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.black,
    elevation: 8,
    menuPadding: const EdgeInsets.symmetric(vertical: 6),
    constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
    shape: RoundedRectangleBorder(borderRadius: JoachimShapes.md, side: BorderSide(color: jo.line)),
    popUpAnimationStyle: context.joReduceMotion ? AnimationStyle.noAnimation : null,
    items: [
      for (final entry in items)
        switch (entry) {
          JoMenuDivider<T>() => PopupMenuDivider(height: 9, color: jo.line),
          final JoMenuItem<T> it => PopupMenuItem<T>(
              value: it.value,
              enabled: it.enabled,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s4),
              child: _MenuRow(item: it),
            ),
        },
    ],
  );
}

class _MenuRow<T> extends StatelessWidget {
  const _MenuRow({required this.item});

  final JoMenuItem<T> item;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final fg = item.destructive ? jo.dangerText : jo.ink;
    return Opacity(
      opacity: item.enabled ? 1 : 0.45,
      child: Row(
        children: [
          if (item.icon != null) ...[
            JoIconSlot(item.icon!, size: 18, color: item.destructive ? jo.dangerText : jo.inkMuted),
            const SizedBox(width: JoachimSpace.s3),
          ],
          Expanded(
            child: Text(item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: JoachimTypeScale.body.copyWith(fontWeight: FontWeight.w500, color: fg)),
          ),
          if (item.shortcut != null) ...[
            const SizedBox(width: JoachimSpace.s3),
            Text(item.shortcut!, style: JoachimTypeScale.mono.copyWith(fontSize: 12, color: jo.inkSubtle)),
          ],
        ],
      ),
    );
  }
}

/// Icon button (⋯ by default) that opens a [showJoMenu] under itself.
class JoMenuButton<T> extends StatelessWidget {
  const JoMenuButton({
    super.key,
    required this.items,
    required this.onSelected,
    this.icon = const JoIcon(JoachimIcons.moreVertical),
    this.semanticLabel,
    this.variant = JoIconButtonVariant.ghost,
  });

  final List<JoMenuEntry<T>> items;
  final ValueChanged<T> onSelected;
  final Widget icon;

  /// Defaults to [JoachimLocalizations.moreActions] (« Plus d’actions », “More actions”).
  final String? semanticLabel;
  final JoIconButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (ctx) => JoIconButton(
        icon: icon,
        semanticLabel: semanticLabel ?? JoachimLocalizations.of(ctx).moreActions,
        variant: variant,
        onPressed: () async {
          final v = await showJoMenu<T>(ctx, items: items);
          if (v != null) onSelected(v);
        },
      ),
    );
  }
}
