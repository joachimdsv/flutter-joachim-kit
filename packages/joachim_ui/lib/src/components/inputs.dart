import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../foundation/icons.dart';
import '../foundation/pressable.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// Labelled text field. The label is always visible (never a placeholder
/// only); [error] says what happened and what to do.
class JoTextField extends StatefulWidget {
  const JoTextField({
    super.key,
    required this.label,
    this.controller,
    this.placeholder,
    this.hint,
    this.error,
    this.icon,
    this.optional = false,
    this.optionalLabel = '(facultatif)',
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? placeholder;

  /// Help text under the field.
  final String? hint;

  /// Error message; replaces [hint] and turns the field red.
  final String? error;
  final JoachimIcons? icon;
  final bool optional;
  final String optionalLabel;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<JoTextField> createState() => _JoTextFieldState();
}

class _JoTextFieldState extends State<JoTextField> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(JoTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _own)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final hasError = widget.error != null && widget.error!.isNotEmpty;
    final focused = _focus.hasFocus;
    final help = hasError ? widget.error : widget.hint;

    return Opacity(
      opacity: widget.enabled ? 1 : 0.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(text: widget.label),
              if (widget.optional)
                TextSpan(
                  text: ' ${widget.optionalLabel}',
                  style: TextStyle(fontWeight: FontWeight.w400, color: jo.inkSubtle),
                ),
            ]),
            style: JoachimTypeScale.label.copyWith(fontSize: 13, color: jo.ink),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s4),
            decoration: BoxDecoration(
              color: jo.surface1,
              borderRadius: JoachimShapes.md,
              border: Border.all(color: hasError ? jo.danger : (focused ? jo.focus : jo.lineStrong)),
              boxShadow: focused ? [BoxShadow(color: jo.amberSoft, spreadRadius: 3)] : null,
            ),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  JoIcon(widget.icon!, size: 18, color: jo.inkMuted),
                  const SizedBox(width: JoachimSpace.s2),
                ],
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    enabled: widget.enabled,
                    obscureText: widget.obscureText,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    autofillHints: widget.autofillHints,
                    inputFormatters: widget.inputFormatters,
                    maxLength: widget.maxLength,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    cursorColor: jo.amber,
                    style: JoachimTypeScale.body.copyWith(color: jo.ink),
                    decoration: InputDecoration.collapsed(
                      hintText: widget.placeholder,
                      hintStyle: JoachimTypeScale.body.copyWith(color: jo.inkSubtle),
                    ).copyWith(counterText: '', labelText: null),
                  ),
                ),
              ],
            ),
          ),
          if (help != null) ...[
            const SizedBox(height: 6),
            Semantics(
              liveRegion: hasError,
              child: Row(
                children: [
                  if (hasError) ...[
                    JoIcon(JoachimIcons.alert, size: 14, color: jo.dangerText),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(help,
                        style: JoachimTypeScale.bodyS.copyWith(color: hasError ? jo.dangerText : jo.inkMuted)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Command / search field: starts with the amber `>` prompt in mono.
class JoPromptInput extends StatefulWidget {
  const JoPromptInput({
    super.key,
    this.controller,
    this.placeholder,
    this.shortcut,
    this.semanticLabel = 'Rechercher',
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String? placeholder;

  /// Keyboard shortcut shown on the right, e.g. `⌘K` (display only).
  final String? shortcut;
  final String semanticLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<JoPromptInput> createState() => _JoPromptInputState();
}

class _JoPromptInputState extends State<JoPromptInput> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final focused = _focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 48,
      padding: const EdgeInsets.only(left: JoachimSpace.s4, right: JoachimSpace.s3),
      decoration: BoxDecoration(
        color: jo.surface2,
        borderRadius: JoachimShapes.pill,
        border: Border.all(color: focused ? jo.focus : jo.line),
        boxShadow: focused ? [BoxShadow(color: jo.amberSoft, spreadRadius: 3)] : null,
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Text('>',
                style: JoachimTypeScale.mono.copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: jo.amberText)),
          ),
          const SizedBox(width: JoachimSpace.s2),
          Expanded(
            child: Semantics(
              label: widget.semanticLabel,
              textField: true,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                textInputAction: TextInputAction.search,
                cursorColor: jo.amber,
                style: JoachimTypeScale.mono.copyWith(fontSize: 15, color: jo.ink),
                decoration: InputDecoration.collapsed(
                  hintText: widget.placeholder,
                  hintStyle: JoachimTypeScale.mono.copyWith(fontSize: 15, color: jo.inkSubtle),
                ),
              ),
            ),
          ),
          if (widget.shortcut != null) JoKbd(widget.shortcut!),
        ],
      ),
    );
  }
}

/// Keyboard key cap (`kbd`).
class JoKbd extends StatelessWidget {
  const JoKbd(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: jo.surface3,
        borderRadius: BorderRadius.circular(JoachimRadius.xs),
        border: Border.all(color: jo.line),
      ),
      child: Text(text, style: JoachimTypeScale.mono.copyWith(fontSize: 12, height: 1.2, fontWeight: FontWeight.w600, color: jo.inkMuted)),
    );
  }
}

/// On/off switch for settings that apply immediately.
class JoSwitch extends StatelessWidget {
  const JoSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final reduce = context.joReduceMotion;
    final track = JoPressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      semanticLabel: label,
      toggled: value,
      scaleOnPress: false,
      builder: (context, s) => Opacity(
        opacity: s.enabled ? 1 : 0.45,
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : JoachimDurations.base,
          width: 48,
          height: 28,
          decoration: BoxDecoration(
            color: value ? jo.amber : jo.surface3,
            borderRadius: JoachimShapes.pill,
            border: Border.all(color: value ? jo.amber : jo.lineStrong),
          ),
          child: AnimatedAlign(
            duration: reduce ? Duration.zero : const Duration(milliseconds: 240),
            curve: JoachimCurves.bounce,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: AnimatedContainer(
                duration: reduce ? Duration.zero : JoachimDurations.base,
                width: 20,
                height: 20,
                decoration: BoxDecoration(color: value ? jo.onAmber : jo.inkMuted, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
      ),
    );
    if (label == null) return track;
    return _Labelled(
      control: track,
      label: label!,
      description: description,
      onTap: onChanged == null ? null : () => onChanged!(!value),
    );
  }
}

/// Checkbox with its label (the whole row is tappable, min 44px high).
class JoCheckbox extends StatelessWidget {
  const JoCheckbox({super.key, required this.value, required this.onChanged, required this.label});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final box = JoPressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      semanticLabel: label,
      isButton: false,
      toggled: value,
      borderRadius: BorderRadius.circular(JoachimRadius.xs),
      builder: (context, s) => Opacity(
        opacity: s.enabled ? 1 : 0.45,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: value ? jo.amber : Colors.transparent,
            borderRadius: BorderRadius.circular(JoachimRadius.xs),
            border: Border.all(color: value ? jo.amber : jo.lineStrong, width: 1.5),
          ),
          child: value ? Center(child: JoIcon(JoachimIcons.check, size: 14, weight: 2.6, color: jo.onAmber)) : null,
        ),
      ),
    );
    return _Labelled(control: box, label: label, onTap: onChanged == null ? null : () => onChanged!(!value));
  }
}

class _Labelled extends StatelessWidget {
  const _Labelled({required this.control, required this.label, this.description, this.onTap});

  final Widget control;
  final String label;
  final String? description;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              control,
              const SizedBox(width: JoachimSpace.s3),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: JoachimTypeScale.body.copyWith(color: jo.ink)),
                    if (description != null)
                      Text(description!, style: JoachimTypeScale.bodyS.copyWith(color: jo.inkMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One option of a [JoSegmentedControl].
class JoSegment<T> {
  const JoSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final JoachimIcons? icon;
}

/// 2 to 4 mutually exclusive options; the change applies immediately.
class JoSegmentedControl<T> extends StatelessWidget {
  const JoSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final List<JoSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: jo.surface2,
          borderRadius: JoachimShapes.pill,
          border: Border.all(color: jo.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, seg) in segments.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              JoPressable(
                onTap: onChanged == null ? null : () => onChanged!(seg.value),
                semanticLabel: seg.label,
                selected: seg.value == value,
                scaleOnPress: false,
                builder: (context, s) {
                  final on = seg.value == value;
                  final fg = on ? jo.ink : jo.inkMuted;
                  return AnimatedContainer(
                    duration: context.joReduceMotion ? Duration.zero : JoachimDurations.base,
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s4),
                    decoration: BoxDecoration(
                      color: on ? jo.surface1 : jo.surface1.withValues(alpha: 0),
                      borderRadius: JoachimShapes.pill,
                      boxShadow: on ? jo.shadow1 : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (seg.icon != null) ...[JoIcon(seg.icon!, size: 16, color: fg), const SizedBox(width: 6)],
                        Text(seg.label, style: JoachimTypeScale.label.copyWith(height: 1, color: fg)),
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
