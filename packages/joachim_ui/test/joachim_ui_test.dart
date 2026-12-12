import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joachim_ui/joachim_ui.dart';

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
      theme: theme ?? JoachimTheme.dark(),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('tokens', () {
    test('dark is the reference theme and matches tokens.json', () {
      expect(JoachimTokens.dark.brightness, Brightness.dark);
      expect(JoachimTokens.dark.bg, const Color(0xFF141312));
      expect(JoachimTokens.light.bg, const Color(0xFFFBF7EF));
      expect(JoachimTokens.dark.amber, const Color(0xFFEDAE45));
      // #edae4529 in CSS order -> alpha 0x29 first in Flutter
      expect(JoachimTokens.dark.amberSoft, const Color(0x29EDAE45));
      expect(JoachimSpace.s4, 16);
      expect(JoachimRadius.lg, 20);
      expect(JoachimDurations.enter, const Duration(milliseconds: 280));
      expect(JoachimTypeScale.body.fontSize, 15);
    });

    test('lerp and copyWith keep every field', () {
      final mid = JoachimTokens.dark.lerp(JoachimTokens.light, 1);
      expect(mid.bg, JoachimTokens.light.bg);
      expect(JoachimTokens.dark.copyWith(amber: const Color(0xFF000000)).amber, const Color(0xFF000000));
    });

    testWidgets('context.jo reads the theme extension', (tester) async {
      late JoachimTokens seen;
      await tester.pumpWidget(_app(Builder(builder: (c) {
        seen = c.jo;
        return const SizedBox();
      }), theme: JoachimTheme.light()));
      expect(seen, same(JoachimTokens.light));
    });
  });

  group('mascot', () {
    test('every state maps to a pose and every pose has an asset', () {
      for (final s in JoachimMascotState.values) {
        expect(JoachimPose.values, contains(s.pose));
      }
      expect(JoachimPose.values.length, 16);
      for (final p in JoachimPose.values) {
        expect(File('assets/mascot/${p.name}.svg').existsSync(), isTrue, reason: p.name);
      }
    });

    testWidgets('has an accessible label unless decorative', (tester) async {
      await tester.pumpWidget(_app(const Column(children: [
        JoachimMascot(state: JoachimMascotState.success),
        JoachimMascot(pose: JoachimPose.oups, decorative: true),
      ])));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Joachim fait la fête'), findsOneWidget);
      expect(find.bySemanticsLabel('Joachim a fait une erreur'), findsNothing);
    });
  });

  group('components', () {
    testWidgets('JoButton calls onPressed, not while loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(Column(children: [
        JoButton.primary(label: 'Créer le projet', onPressed: () => taps++),
        JoButton(label: 'Envoyer', loading: true, onPressed: () => taps++),
      ])));
      await tester.tap(find.text('Créer le projet'));
      await tester.tap(find.text('Envoyer'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(taps, 1);
    });

    testWidgets('JoButton is activated with the keyboard', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(JoButton(label: 'Valider l’étape', autofocus: true, onPressed: () => taps++)));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('JoSwitch and JoCheckbox toggle', (tester) async {
      var sw = false;
      var cb = false;
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (c, set) => Column(mainAxisSize: MainAxisSize.min, children: [
          JoSwitch(value: sw, label: 'Notifications', onChanged: (v) => set(() => sw = v)),
          JoCheckbox(value: cb, label: 'J’accepte', onChanged: (v) => set(() => cb = v)),
        ]),
      )));
      await tester.tap(find.text('Notifications'));
      await tester.tap(find.text('J’accepte'));
      await tester.pumpAndSettle();
      expect(sw, isTrue);
      expect(cb, isTrue);
    });

    testWidgets('JoTextField shows its error', (tester) async {
      await tester.pumpWidget(_app(const SizedBox(
        width: 320,
        child: JoTextField(label: 'E-mail', error: 'Adresse invalide. Vérifie le @.'),
      )));
      expect(find.text('E-mail'), findsOneWidget);
      expect(find.text('Adresse invalide. Vérifie le @.'), findsOneWidget);
    });

    testWidgets('JoSegmentedControl and JoTabs report the new value', (tester) async {
      String? seg;
      String? tab;
      await tester.pumpWidget(_app(Column(mainAxisSize: MainAxisSize.min, children: [
        JoSegmentedControl<String>(
          segments: const [JoSegment(value: 'j', label: 'Jour'), JoSegment(value: 's', label: 'Semaine')],
          value: 'j',
          onChanged: (v) => seg = v,
        ),
        SizedBox(
          width: 300,
          child: JoTabs<String>(
            tabs: const [JoTab(value: 'a', label: 'Actifs', count: 3), JoTab(value: 'b', label: 'Archivés')],
            value: 'a',
            onChanged: (v) => tab = v,
          ),
        ),
      ])));
      await tester.tap(find.text('Semaine'));
      await tester.tap(find.text('Archivés'));
      expect(seg, 's');
      expect(tab, 'b');
    });

    testWidgets('showJoDialog returns the choice', (tester) async {
      bool? result;
      await tester.pumpWidget(_app(Builder(
        builder: (c) => JoButton(
          label: 'Supprimer',
          onPressed: () async => result = await showJoDialog(c,
              title: 'Supprimer le projet ?',
              message: 'Cette action est définitive.',
              pose: JoachimPose.surpris,
              danger: true,
              cancelLabel: 'Annuler',
              confirmLabel: 'Supprimer le projet'),
        ),
      )));
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer le projet ?'), findsOneWidget);
      await tester.tap(find.text('Supprimer le projet'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('showJoToast displays then hides', (tester) async {
      await tester.pumpWidget(_app(Builder(
        builder: (c) => JoButton(
          label: 'Go',
          onPressed: () => showJoToast(c, title: 'Projet créé.', tone: JoTone.success, duration: const Duration(seconds: 1)),
        ),
      )));
      await tester.tap(find.text('Go'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Projet créé.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Projet créé.'), findsNothing);
    });

    testWidgets('every component renders in both themes', (tester) async {
      for (final theme in [JoachimTheme.dark(), JoachimTheme.light()]) {
        await tester.pumpWidget(MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: const JoTopBar(title: 'Atelier'),
            bottomNavigationBar: JoTabBar<int>(
              items: const [
                JoTabBarItem(value: 0, label: 'Accueil', icon: JoachimIcons.home),
                JoTabBarItem(value: 1, label: 'Alertes', icon: JoachimIcons.bell, badge: true),
              ],
              value: 0,
              onChanged: (_) {},
            ),
            body: ListView(padding: const EdgeInsets.all(16), children: [
              const JoachimMascotBubble(state: JoachimMascotState.tip, title: 'Astuce', message: 'Tape > pour chercher.'),
              Wrap(spacing: 8, children: [
                JoIconButton(icon: JoachimIcons.settings, semanticLabel: 'Réglages', onPressed: () {}, badge: true),
                const JoChip(label: 'Récents', selected: true),
                const JoBadge('Nouveau', tone: JoTone.warning, dot: true),
                const JoAvatar(name: 'Joachim Da Silva', presence: JoPresence.online),
              ]),
              const JoPromptInput(placeholder: 'deploy --prod', shortcut: '⌘K'),
              const JoBanner(tone: JoTone.danger, title: 'Envoi impossible', message: 'Vérifie ta connexion et réessaie.'),
              const JoToast(title: 'Message envoyé.'),
              const JoTailProgress(value: 0.6, label: 'Synchronisation'),
              const JoTailProgress(label: 'Chargement'),
              const JoSkeleton(width: 120),
              const JoCard(eyebrow: 'Étape 2 / 3', title: 'Synchronisation', child: Text('Joachim garde un œil.')),
              JoListItem(title: 'Profil', subtitle: 'Nom, e-mail', icon: JoachimIcons.user, onTap: () {}),
              const JoDialog(title: 'Tout est prêt', message: 'On y va ?', pose: JoachimPose.fete, confirmLabel: 'Commencer'),
              const JoBottomSheet(title: 'Partager', child: Text('Lien copié.')),
              const SizedBox(height: 400, child: JoEmptyState(title: 'Rien ici pour l’instant', actionLabel: 'Créer un projet')),
            ]),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
      }
    });
  });
}
