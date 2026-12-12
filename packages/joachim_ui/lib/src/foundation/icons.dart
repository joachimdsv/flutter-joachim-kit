import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Joachim stroke icon set: 24px grid, stroke 1.8, round caps and joins.
enum JoachimIcons {
  home('M4 11 12 4l8 7M6 9.5V20h12V9.5'),
  search('M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14ZM20 20l-4-4'),
  bell('M6 16V11a6 6 0 1 1 12 0v5l1.5 2h-15L6 16ZM10 20.5a2 2 0 0 0 4 0'),
  user('M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM4.5 20a7.5 7.5 0 0 1 15 0'),
  plus('M12 5v14M5 12h14'),
  check('m5 12.5 4.5 4.5L19 7.5'),
  x('M6 6l12 12M18 6 6 18'),
  chevronRight('m9 5 7 7-7 7'),
  chevronLeft('m15 5-7 7 7 7'),
  settings(
      'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6ZM19 12a7 7 0 0 0-.1-1.2l2-1.6-2-3.4-2.4 1a7 7 0 0 0-2-1.2L14 3h-4l-.5 2.6a7 7 0 0 0-2 1.2l-2.4-1-2 3.4 2 1.6A7 7 0 0 0 5 12c0 .4 0 .8.1 1.2l-2 1.6 2 3.4 2.4-1a7 7 0 0 0 2 1.2L10 21h4l.5-2.6a7 7 0 0 0 2-1.2l2.4 1 2-3.4-2-1.6c.1-.4.1-.8.1-1.2Z'),
  alert('M12 4 2.5 20h19L12 4ZM12 10v4.5M12 17.5v.01'),
  info('M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18ZM12 11v5.5M12 7.5v.01'),
  heart('M12 20s-7.5-4.6-7.5-10A4.3 4.3 0 0 1 12 7.4 4.3 4.3 0 0 1 19.5 10c0 5.4-7.5 10-7.5 10Z'),
  send('M21 3 10 14M21 3l-7 18-4-7-7-4 18-7Z'),
  sparkle('M12 3c.6 4.4 1.9 6.4 6 7-4.1.6-5.4 2.6-6 7-.6-4.4-1.9-6.4-6-7 4.1-.6 5.4-2.6 6-7Z'),
  terminal('m5 7 5 5-5 5M12 18h7'),
  undo('M9 14 4 9l5-5M4 9h10.5a5.5 5.5 0 0 1 0 11H11'),
  grid('M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z'),
  more('M5 12h.01M12 12h.01M19 12h.01');

  const JoachimIcons(this.path);

  /// SVG path data on a 24×24 grid.
  final String path;
}

/// A stroke icon from [JoachimIcons]. Inherits its color from [IconTheme]
/// unless [color] is set. A lone icon needs a [semanticLabel].
class JoIcon extends StatelessWidget {
  const JoIcon(this.icon, {super.key, this.size, this.weight = 1.8, this.color, this.semanticLabel});

  final JoachimIcons icon;
  final double? size;
  final double weight;
  final Color? color;
  final String? semanticLabel;

  static final Map<String, String> _cache = {};

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 20;
    final c = color ?? theme.color ?? const Color(0xFF000000);
    final key = '${icon.name}@$weight';
    final svg = _cache[key] ??= '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="#000" stroke-width="$weight" stroke-linecap="round" stroke-linejoin="round">'
        '<path d="${icon.path}"/></svg>';
    final picture = SvgPicture.string(
      svg,
      width: s,
      height: s,
      colorFilter: ColorFilter.mode(c, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
    if (semanticLabel == null) return ExcludeSemantics(child: picture);
    return Semantics(label: semanticLabel, image: true, child: picture);
  }
}
