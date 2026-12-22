import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../foundation/icons.dart';
import '../foundation/localizations.dart';
import '../foundation/pressable.dart';
import '../foundation/theme.dart';
import '../foundation/tokens.g.dart';

/// Compact 36px icon action placed inside a field (clear, show / hide…).
class JoFieldAction extends StatelessWidget {
  const JoFieldAction({super.key, required this.icon, required this.semanticLabel, required this.onPressed});

  final Widget icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    return JoPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      tooltip: semanticLabel,
      borderRadius: JoachimShapes.pill,
      builder: (context, s) => AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: s.hovered ? jo.surface3 : jo.surface3.withValues(alpha: 0),
          shape: BoxShape.circle,
        ),
        child: Center(child: JoIconSlot(icon, size: 18, color: jo.inkMuted)),
      ),
    );
  }
}

/// Labelled text field. The label is always visible (never a placeholder
/// only); [error] says what happened and what to do.
///
/// - Several lines: set [maxLines] (`null` grows without limit) and
///   optionally [minLines], e.g. a commit message.
/// - Secrets: [obscureText] adds a show / hide button (disable it with
///   `obscureToggle: false`).
/// - [suffix]: any trailing widget, typically a [JoFieldAction].
class JoTextField extends StatefulWidget {
  const JoTextField({
    super.key,
    required this.label,
    this.controller,
    this.placeholder,
    this.hint,
    this.error,
    this.icon,
    this.suffix,
    this.optional = false,
    this.optionalLabel,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.obscureToggle = true,
    this.showLabel,
    this.hideLabel,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
  }) : assert(!obscureText || maxLines == 1, 'Obscured fields cannot be multiline.');

  final String label;
  final TextEditingController? controller;
  final String? placeholder;

  /// Help text under the field.
  final String? hint;

  /// Error message; replaces [hint] and turns the field red.
  final String? error;

  /// Leading icon widget (`JoIcon(...)`, `Icon(...)`).
  final Widget? icon;

  /// Trailing widget, after the show / hide button if any.
  final Widget? suffix;
  final bool optional;

  /// Defaults to [JoachimLocalizations.optional] (« (facultatif) », “(optional)”).
  final String? optionalLabel;
  final bool enabled;
  final bool readOnly;
  final bool obscureText;

  /// Adds a show / hide button when [obscureText] is true.
  final bool obscureToggle;

  /// Default to [JoachimLocalizations.show] and [JoachimLocalizations.hide].
  final String? showLabel;
  final String? hideLabel;

  /// 1 = single line (default). `null` = grows with the content.
  final int? maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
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
  bool _revealed = false;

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
    final multiline = widget.maxLines != 1;
    final toggle = widget.obscureText && widget.obscureToggle;
    final l10n = JoachimLocalizations.of(context);

    final trailing = <Widget>[
      if (toggle)
        JoFieldAction(
          icon: JoIcon(_revealed ? JoachimIcons.eyeOff : JoachimIcons.eye),
          semanticLabel: _revealed ? (widget.hideLabel ?? l10n.hide) : (widget.showLabel ?? l10n.show),
          onPressed: widget.enabled ? () => setState(() => _revealed = !_revealed) : null,
        ),
      if (widget.suffix != null) widget.suffix!,
    ];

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
                  text: ' ${widget.optionalLabel ?? l10n.optional}',
                  style: TextStyle(fontWeight: FontWeight.w400, color: jo.inkSubtle),
                ),
            ]),
            style: JoachimTypeScale.label.copyWith(fontSize: 13, color: jo.ink),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: const BoxConstraints(minHeight: 48),
            padding: EdgeInsets.only(
              left: JoachimSpace.s4,
              right: trailing.isEmpty ? JoachimSpace.s4 : JoachimSpace.s1,
              top: multiline ? 13 : 0,
              bottom: multiline ? 13 : 0,
            ),
            decoration: BoxDecoration(
              color: jo.surface1,
              borderRadius: JoachimShapes.md,
              border: Border.all(color: hasError ? jo.danger : (focused ? jo.focus : jo.lineStrong)),
              boxShadow: focused ? [BoxShadow(color: jo.amberSoft, spreadRadius: 3)] : null,
            ),
            child: Row(
              crossAxisAlignment: multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Padding(
                    padding: EdgeInsets.only(top: multiline ? 2 : 0),
                    child: JoIconSlot(widget.icon!, size: 18, color: jo.inkMuted),
                  ),
                  const SizedBox(width: JoachimSpace.s2),
                ],
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: widget.autofocus,
                    enabled: widget.enabled,
                    readOnly: widget.readOnly,
                    obscureText: widget.obscureText && !_revealed,
                    maxLines: widget.maxLines,
                    minLines: widget.minLines,
                    keyboardType: widget.keyboardType ?? (multiline ? TextInputType.multiline : null),
                    textInputAction: widget.textInputAction ?? (multiline ? TextInputAction.newline : null),
                    textCapitalization: widget.textCapitalization,
                    autocorrect: widget.autocorrect && !widget.obscureText,
                    enableSuggestions: widget.enableSuggestions && !widget.obscureText,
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
                    ).copyWith(counterText: ''),
                  ),
                ),
                for (final t in trailing) ...[const SizedBox(width: JoachimSpace.s1), t],
              ],
            ),
          ),
          if (help != null) ...[
            const SizedBox(height: 6),
            Semantics(
              liveRegion: hasError,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasError) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: JoIcon(JoachimIcons.alert, size: 14, color: jo.dangerText),
                    ),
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

/// Command / search field: starts with the amber `>` prompt in mono, and
/// shows a clear button as soon as there is text.
class JoPromptInput extends StatefulWidget {
  const JoPromptInput({
    super.key,
    this.controller,
    this.placeholder,
    this.shortcut,
    this.semanticLabel,
    this.clearLabel,
    this.showClear = true,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.focusNode,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String? placeholder;

  /// Keyboard shortcut shown on the right while empty, e.g. `⌘K` (display only).
  final String? shortcut;

  /// Defaults to [JoachimLocalizations.search] (« Rechercher », “Search”).
  final String? semanticLabel;

  /// Defaults to [JoachimLocalizations.clear] (« Effacer », “Clear”).
  final String? clearLabel;
  final bool showClear;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Called after the clear button emptied the field.
  final VoidCallback? onCleared;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<JoPromptInput> createState() => _JoPromptInputState();
}

class _JoPromptInputState extends State<JoPromptInput> {
  FocusNode? _ownFocus;
  TextEditingController? _ownController;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  TextEditingController get _controller => widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(JoPromptInput old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_rebuild);
      _focus.addListener(_rebuild);
    }
  }

  void _rebuild() => setState(() {});

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.removeListener(_rebuild);
    _controller.removeListener(_rebuild);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final focused = _focus.hasFocus;
    final hasText = _controller.text.isNotEmpty;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.only(left: JoachimSpace.s4, right: hasText && widget.showClear ? 6 : JoachimSpace.s3),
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
              label: widget.semanticLabel ?? JoachimLocalizations.of(context).search,
              textField: true,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                cursorColor: jo.amber,
                style: JoachimTypeScale.mono.copyWith(fontSize: 15, color: jo.ink),
                decoration: InputDecoration.collapsed(
                  hintText: widget.placeholder,
                  hintStyle: JoachimTypeScale.mono.copyWith(fontSize: 15, color: jo.inkSubtle),
                ),
              ),
            ),
          ),
          if (hasText && widget.showClear)
            JoFieldAction(icon: const JoIcon(JoachimIcons.x), semanticLabel: widget.clearLabel ?? JoachimLocalizations.of(context).clear, onPressed: _clear)
          else if (widget.shortcut != null)
            JoKbd(widget.shortcut!),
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
      child: Text(text,
          style: JoachimTypeScale.mono.copyWith(fontSize: 12, height: 1.2, fontWeight: FontWeight.w600, color: jo.inkMuted)),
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

  /// Any icon widget.
  final Widget? icon;
}

/// 2 to 4 mutually exclusive options; the change applies immediately.
///
/// On a narrow screen the segments shrink and their labels are truncated
/// instead of overflowing. [expand] makes it fill the width with equal
/// segments (recommended on phones).
class JoSegmentedControl<T> extends StatelessWidget {
  const JoSegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.expand = false,
  });

  final List<JoSegment<T>> segments;
  final T value;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;
  final bool expand;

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
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            for (final (i, seg) in segments.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Flexible(
                fit: expand ? FlexFit.tight : FlexFit.loose,
                child: JoPressable(
                  onTap: onChanged == null ? null : () => onChanged!(seg.value),
                  semanticLabel: seg.label,
                  selected: seg.value == value,
                  scaleOnPress: false,
                  builder: (context, s) {
                    final on = seg.value == value;
                    final fg = on ? jo.ink : jo.inkMuted;
                    return AnimatedContainer(
                      duration: context.joReduceMotion ? Duration.zero : JoachimDurations.base,
                      constraints: const BoxConstraints(minHeight: 36),
                      padding: const EdgeInsets.symmetric(horizontal: JoachimSpace.s3, vertical: 6),
                      decoration: BoxDecoration(
                        color: on ? jo.surface1 : jo.surface1.withValues(alpha: 0),
                        borderRadius: JoachimShapes.pill,
                        boxShadow: on ? jo.shadow1 : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (seg.icon != null) ...[JoIconSlot(seg.icon!, size: 16, color: fg), const SizedBox(width: 6)],
                          Flexible(
                            child: Text(seg.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                                style: JoachimTypeScale.label.copyWith(height: 1, color: fg)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Slider to pick a value in a range. Amber track, optional label and
/// value read-out in mono (`valueLabel` formats it).
class JoSlider extends StatelessWidget {
  const JoSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.valueLabel,
    this.onChangeEnd,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;

  /// Number of discrete steps; `null` = continuous.
  final int? divisions;
  final String? label;

  /// Formats the value shown next to the label and read by screen readers.
  final String Function(double value)? valueLabel;

  @override
  Widget build(BuildContext context) {
    final jo = context.jo;
    final text = valueLabel?.call(value) ?? value.toStringAsFixed(divisions == null ? 2 : 0);
    final slider = SliderTheme(
      data: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: jo.amber,
        inactiveTrackColor: jo.surface3,
        thumbColor: jo.amber,
        overlayColor: jo.amberSoft,
        activeTickMarkColor: jo.onAmber.withValues(alpha: 0.4),
        inactiveTickMarkColor: jo.lineStrong,
        disabledActiveTrackColor: jo.lineStrong,
        disabledInactiveTrackColor: jo.surface3,
        disabledThumbColor: jo.lineStrong,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10, elevation: 0, pressedElevation: 0),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
        trackShape: const RoundedRectSliderTrackShape(),
        showValueIndicator: ShowValueIndicator.never,
      ),
      child: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
        semanticFormatterCallback: (v) => valueLabel?.call(v) ?? v.toStringAsFixed(divisions == null ? 2 : 0),
      ),
    );
    if (label == null) return slider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text(label!,
                    style: JoachimTypeScale.bodyS.copyWith(fontWeight: FontWeight.w600, color: jo.ink)),
              ),
              Text(text, style: JoachimTypeScale.mono.copyWith(fontSize: 13, color: jo.inkMuted)),
            ],
          ),
        ),
        Semantics(label: label, child: slider),
      ],
    );
  }
}
