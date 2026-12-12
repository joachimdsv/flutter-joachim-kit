import 'package:material_ui/material_ui.dart';

import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';
import '../mascot/mascot.dart';
import 'actions.dart';

/// Dialog for an important decision. The mascot (88px) overflows the top
/// edge when [pose] is set. Buttons say what they do ("Supprimer le
/// projet"), the destructive one in red with [danger].
///
/// Usually shown with [showJoDialog].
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
  });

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

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final hasMascot = pose != null;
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
          if (cancelLabel != null || confirmLabel != null) ...[
            const SizedBox(height: JoachimSpace.s6),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: JoachimSpace.s2,
              runSpacing: JoachimSpace.s2,
              children: [
                if (cancelLabel != null)
                  JoButton(label: cancelLabel!, variant: JoButtonVariant.ghost, onPressed: onCancel),
                if (confirmLabel != null)
                  JoButton(
                    label: confirmLabel!,
                    variant: danger ? JoButtonVariant.danger : JoButtonVariant.primary,
                    onPressed: onConfirm,
                    autofocus: !danger,
                  ),
              ],
            ),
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
}

/// Shows a [JoDialog] and returns `true` when confirmed, `false` when
/// cancelled and `null` when dismissed (scrim tap, back, Escape).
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
  final jo = context.jo;
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: cancelLabel ?? MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: jo.scrim,
    transitionDuration: context.joReduceMotion ? Duration.zero : const Duration(milliseconds: 260),
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(JoachimSpace.s5),
          child: Material(
            type: MaterialType.transparency,
            child: JoDialog(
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
          ),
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

/// Content of a bottom sheet: grip, optional title, body. Usually shown
/// with [showJoBottomSheet].
class JoBottomSheet extends StatelessWidget {
  const JoBottomSheet({super.key, this.title, required this.child});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Container(
      constraints: const BoxConstraints(maxWidth: 560),
      width: double.infinity,
      decoration: BoxDecoration(color: jo.surface1, borderRadius: JoachimShapes.sheet, boxShadow: jo.shadow3),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(JoachimSpace.s5, JoachimSpace.s2, JoachimSpace.s5, JoachimSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              DefaultTextStyle.merge(style: JoachimTypeScale.body.copyWith(color: jo.ink), child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows a modal [JoBottomSheet].
Future<T?> showJoBottomSheet<T>(
  BuildContext context, {
  String? title,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final jo = context.jo;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: jo.scrim,
    elevation: 0,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: JoBottomSheet(title: title, child: Builder(builder: builder)),
    ),
  );
}
