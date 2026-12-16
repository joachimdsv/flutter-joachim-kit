// Renders the gallery with the real fonts. Run with
//   flutter test --update-goldens test/screenshot_test.dart
// to refresh the screenshots in test/goldens/.
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joachim_ui_example/main.dart';

Future<void> _loadFonts() async {
  final dir = Directory('../fonts');
  final families = <String, FontLoader>{};
  for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
    final family = f.uri.pathSegments.last.split('-').first;
    final loader = families.putIfAbsent(family, () => FontLoader('packages/joachim_ui/$family'));
    final bytes = f.readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  for (final l in families.values) {
    await l.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final mode in [ThemeMode.dark, ThemeMode.light]) {
    testWidgets('gallery ${mode.name}', (tester) async {
      tester.view.physicalSize = const Size(780, 4800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(GalleryApp(initialMode: mode));
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await expectLater(find.byType(GalleryApp), matchesGoldenFile('goldens/gallery_${mode.name}.png'));
    });
  }

  // Large system font size (accessibility): text ×2, reference theme.
  testWidgets('gallery dark, text scale 2.0', (tester) async {
    tester.view.physicalSize = const Size(780, 6400); // taller: the whole gallery at ×2
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const GalleryApp());
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump(const Duration(milliseconds: 400));
    }
    await expectLater(find.byType(GalleryApp), matchesGoldenFile('goldens/gallery_dark_text_scale_2.png'));
  });
}
