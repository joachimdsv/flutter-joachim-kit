import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Joachim stroke icon set: 24px grid, stroke 1.8, round caps and joins.
///
/// Every component icon slot takes a [Widget], so you can mix these with
/// Material icons: `icon: JoIcon(JoachimIcons.save)` or `icon: Icon(Icons.folder)`.
enum JoachimIcons {
  home('M4 11 12 4l8 7M6 9.5V20h12V9.5'),
  search('M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14ZM20 20l-4-4'),
  bell('M6 16V11a6 6 0 1 1 12 0v5l1.5 2h-15L6 16ZM10 20.5a2 2 0 0 0 4 0'),
  user('M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM4.5 20a7.5 7.5 0 0 1 15 0'),
  plus('M12 5v14M5 12h14'),
  minus('M5 12h14'),
  check('m5 12.5 4.5 4.5L19 7.5'),
  x('M6 6l12 12M18 6 6 18'),
  chevronRight('m9 5 7 7-7 7'),
  chevronLeft('m15 5-7 7 7 7'),
  chevronDown('m5 9 7 7 7-7'),
  chevronUp('m5 15 7-7 7 7'),
  arrowLeft('M19 12H5M11 6l-6 6 6 6'),
  arrowRight('M5 12h14M13 6l6 6-6 6'),
  settings(
      'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6ZM19 12a7 7 0 0 0-.1-1.2l2-1.6-2-3.4-2.4 1a7 7 0 0 0-2-1.2L14 3h-4l-.5 2.6a7 7 0 0 0-2 1.2l-2.4-1-2 3.4 2 1.6A7 7 0 0 0 5 12c0 .4 0 .8.1 1.2l-2 1.6 2 3.4 2.4-1a7 7 0 0 0 2 1.2L10 21h4l.5-2.6a7 7 0 0 0 2-1.2l2.4 1 2-3.4-2-1.6c.1-.4.1-.8.1-1.2Z'),
  alert('M12 4 2.5 20h19L12 4ZM12 10v4.5M12 17.5v.01'),
  info('M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18ZM12 11v5.5M12 7.5v.01'),
  heart('M12 20s-7.5-4.6-7.5-10A4.3 4.3 0 0 1 12 7.4 4.3 4.3 0 0 1 19.5 10c0 5.4-7.5 10-7.5 10Z'),
  star('M12 3.5l2.6 5.3 5.9.9-4.2 4.1 1 5.8-5.3-2.8-5.3 2.8 1-5.8-4.2-4.1 5.9-.9Z'),
  send('M21 3 10 14M21 3l-7 18-4-7-7-4 18-7Z'),
  share('M18 8a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5ZM6 14.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5ZM18 21a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5ZM8.2 13.3l7.6 4.4M15.8 6.3l-7.6 4.4'),
  sparkle('M12 3c.6 4.4 1.9 6.4 6 7-4.1.6-5.4 2.6-6 7-.6-4.4-1.9-6.4-6-7 4.1-.6 5.4-2.6 6-7Z'),
  terminal('m5 7 5 5-5 5M12 18h7'),
  code('m8 7-5 5 5 5M16 7l5 5-5 5'),
  branch('M6 3v12M18 9a3 3 0 1 0 0-6 3 3 0 0 0 0 6ZM6 21a3 3 0 1 0 0-6 3 3 0 0 0 0 6ZM18 9a9 9 0 0 1-9 9'),
  undo('M9 14 4 9l5-5M4 9h10.5a5.5 5.5 0 0 1 0 11H11'),
  redo('M15 14l5-5-5-5M20 9H9.5a5.5 5.5 0 0 0 0 11H13'),
  refresh('M20 11a8 8 0 0 0-14.3-4.9L4 8M4 4v4h4M4 13a8 8 0 0 0 14.3 4.9L20 16M20 20v-4h-4'),
  save('M5 4h11l3 3v13H5zM8 4v5h7V4M8 20v-6h8v6'),
  file('M6 3h8l4 4v14H6zM14 3v4h4'),
  folder('M3.5 7.5A1.5 1.5 0 0 1 5 6h4l2 2h8a1.5 1.5 0 0 1 1.5 1.5v8A1.5 1.5 0 0 1 19 19H5a1.5 1.5 0 0 1-1.5-1.5Z'),
  copy('M9 9h11v11H9zM5 15H4V4h11v1'),
  edit('M4 20h4L19 9l-4-4L4 16v4ZM13.5 6.5l4 4'),
  trash('M4 7h16M9 7V4.5h6V7M6.5 7l1 13h9l1-13M10 11v5M14 11v5'),
  download('M12 4v11M7 10.5l5 5 5-5M5 20h14'),
  upload('M12 16V5M7 9.5l5-5 5 5M5 20h14'),
  external('M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5'),
  lock('M6 11h12v9H6zM8.5 11V8a3.5 3.5 0 0 1 7 0v3'),
  unlock('M6 11h12v9H6zM8.5 11V8a3.5 3.5 0 0 1 6.8-1.2'),
  eye('M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12ZM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6Z'),
  eyeOff('M4 4l16 16M10.6 6A9.6 9.6 0 0 1 12 5.5c6 0 9.5 6.5 9.5 6.5a17 17 0 0 1-2.6 3.4M6.6 7.6C4 9.4 2.5 12 2.5 12S6 18.5 12 18.5c1.6 0 3-.4 4.2-1.1M9.9 9.9a3 3 0 0 0 4.2 4.2'),
  filter('M4 5h16l-6 7.5V19l-4 1.5v-8Z'),
  calendar('M4 6h16v14H4zM4 10h16M8 3.5V7M16 3.5V7'),
  clock('M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18ZM12 7v5l3 2'),
  logout('M10 4H5v16h5M15 8l4 4-4 4M19 12H9'),
  menu('M4 7h16M4 12h16M4 17h16'),
  grid('M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z'),
  more('M5 12h.01M12 12h.01M19 12h.01'),
  moreVertical('M12 5h.01M12 12h.01M12 19h.01');

  const JoachimIcons(this.path);

  /// SVG path data on a 24×24 grid.
  final String path;
}

/// A stroke icon from [JoachimIcons]. Inherits its color and size from
/// [IconTheme] unless set. A lone icon needs a [semanticLabel].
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

/// Renders any icon widget ([JoIcon], Material [Icon], an SVG…) at the size
/// and color a component expects, by providing them through [IconTheme].
class JoIconSlot extends StatelessWidget {
  const JoIconSlot(this.icon, {super.key, required this.size, required this.color});

  final Widget icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconTheme.merge(
      data: IconThemeData(size: size, color: color),
      child: SizedBox.square(dimension: size, child: Center(child: icon)),
    );
  }
}
