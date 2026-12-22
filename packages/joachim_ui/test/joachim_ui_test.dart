import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joachim_ui/joachim_ui.dart';

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
      theme: theme ?? JoachimTheme.dark(),
      home: Scaffold(body: Center(child: child)),
    );

/// French app: the default labels of the components are in French.
Widget _appFr(Widget child) => MaterialApp(
      theme: JoachimTheme.dark(),
      locale: const Locale('fr'),
      supportedLocales: JoachimLocalizations.supportedLocales,
      localizationsDelegates: const [...GlobalMaterialLocalizations.delegates, JoachimLocalizations.delegate],
      home: Scaffold(body: Center(child: child)),
    );

Finder _iconButtonLabelled(String label) =>
    find.byWidgetPredicate((w) => w is JoIconButton && w.semanticLabel == label);

/// System font sizes to support: 100 %, then the large accessibility sizes.
const _textScales = [1.0, 1.3, 1.5, 2.0];

Widget _scaled(double scale, {required Widget home, ThemeData? theme}) => MaterialApp(
      theme: theme ?? JoachimTheme.dark(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    );

/// Text cut vertically by a box too short for it (overflow the framework
/// does not report: a fixed-height container clips its text silently).
List<String> _clippedTexts(WidgetTester tester) {
  final clipped = <String>[];
  for (final o in tester.renderObjectList<RenderParagraph>(find.byType(RichText, skipOffstage: false))) {
    if (!o.hasSize || o.size.width == 0) continue;
    final needed = o.getMinIntrinsicHeight(o.size.width);
    if (needed > o.size.height + 0.5) {
      clipped.add('"${o.text.toPlainText()}" needs ${needed.toStringAsFixed(1)}, has ${o.size.height.toStringAsFixed(1)}');
    }
  }
  return clipped;
}

void main() {
  group('tokens', () {
    test('oakim palette matches tokens.json', () {
      expect(JoachimTokens.dark.brightness, Brightness.dark);
      expect(JoachimTokens.dark.bg, const Color(0xFF072621));
      expect(JoachimTokens.light.bg, const Color(0xFFFFF1DA)); // Sable
      expect(JoachimTokens.dark.amber, const Color(0xFFFFC23D)); // Sève
      expect(JoachimTokens.light.amber, const Color(0xFF0E4437)); // Sous-bois
      expect(JoachimTokens.light.sousBois, const Color(0xFF0E4437));
      // #ffc23d29 in CSS order -> alpha 0x29 first in Flutter
      expect(JoachimTokens.dark.amberSoft, const Color(0x29FFC23D));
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
                JoTabBarItem(value: 0, label: 'Accueil', icon: JoIcon(JoachimIcons.home)),
                JoTabBarItem(value: 1, label: 'Alertes', icon: JoIcon(JoachimIcons.bell), badge: true),
              ],
              value: 0,
              onChanged: (_) {},
            ),
            body: ListView(padding: const EdgeInsets.all(16), children: [
              const JoachimMascotBubble(state: JoachimMascotState.tip, title: 'Astuce', message: 'Tape > pour chercher.'),
              Wrap(spacing: 8, children: [
                JoIconButton(icon: const JoIcon(JoachimIcons.settings), semanticLabel: 'Réglages', onPressed: () {}, badge: true),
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
              JoListItem(title: 'Profil', subtitle: 'Nom, e-mail', icon: const JoIcon(JoachimIcons.user), onTap: () {}),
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

  group('0.2.0', () {
    testWidgets('Material icons work in every icon slot', (tester) async {
      await tester.pumpWidget(_app(Column(mainAxisSize: MainAxisSize.min, children: [
        JoButton(label: 'Partager', icon: const Icon(Icons.share), onPressed: () {}),
        JoIconButton(icon: const Icon(Icons.save), semanticLabel: 'Enregistrer', onPressed: () {}),
        const JoChip(label: 'Dossier', icon: Icon(Icons.folder)),
        JoListItem(title: 'Corbeille', icon: const Icon(Icons.delete), onTap: () {}),
      ])));
      expect(find.byIcon(Icons.share), findsOneWidget);
      expect(find.byIcon(Icons.folder), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('JoIconButton shows a count', (tester) async {
      await tester.pumpWidget(_app(JoIconButton(
          icon: const JoIcon(JoachimIcons.bell), semanticLabel: 'Alertes', count: 120, onPressed: () {})));
      expect(find.text('99+'), findsOneWidget);
    });

    for (final scale in _textScales) {
      testWidgets('nothing overflows at 360 dp, text scale $scale', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final theme in [JoachimTheme.dark(), JoachimTheme.light()]) {
          await tester.pumpWidget(_scaled(
            scale,
            theme: theme,
            home: Scaffold(
              // Scrollable: at 2.0 the whole column is taller than the screen,
              // only the components themselves must not overflow.
              body: SingleChildScrollView(
                child: Column(children: [
                  JoTopBar(
                    title: 'Un titre de projet vraiment très long',
                    subtitle: 'branche feature/une-branche-tres-longue',
                    showBack: true,
                    actions: [
                      JoIconButton(icon: const JoIcon(JoachimIcons.share), semanticLabel: 'Partager', onPressed: () {}),
                      JoIconButton(icon: const JoIcon(JoachimIcons.moreVertical), semanticLabel: 'Plus', onPressed: () {}),
                    ],
                  ),
                  const SizedBox(width: 120, child: JoBadge('Un badge au libellé très long')),
                  JoSegmentedControl<int>(
                    value: 0,
                    onChanged: (_) {},
                    segments: const [
                      JoSegment(value: 0, label: 'Modifications'),
                      JoSegment(value: 1, label: 'Historique complet'),
                      JoSegment(value: 2, label: 'Branches distantes'),
                    ],
                  ),
                  JoBanner(
                    title: 'Connexion perdue',
                    message: 'Les modifications seront synchronisées plus tard.',
                    actionLabel: 'Réessayer la synchronisation maintenant',
                    onAction: () {},
                  ),
                  JoButton(label: 'Un bouton au libellé beaucoup trop long pour l’écran', onPressed: () {}),
                ]),
              ),
            ),
          ));
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: '${theme.brightness.name} ×$scale');
          expect(_clippedTexts(tester), isEmpty, reason: '${theme.brightness.name} ×$scale');
        }
      });

      testWidgets('every component fits at 360 dp, text scale $scale', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final theme in [JoachimTheme.dark(), JoachimTheme.light()]) {
          await tester.pumpWidget(_scaled(
            scale,
            theme: theme,
            home: Scaffold(
              appBar: JoTopBar(
                title: 'Atelier',
                subtitle: 'main',
                showBack: true,
                actions: [
                  JoIconButton(icon: const JoIcon(JoachimIcons.bell), semanticLabel: 'Alertes', count: 120, onPressed: () {}),
                ],
              ),
              bottomNavigationBar: JoTabBar<int>(
                items: const [
                  JoTabBarItem(value: 0, label: 'Accueil', icon: JoIcon(JoachimIcons.home)),
                  JoTabBarItem(value: 1, label: 'Recherche', icon: JoIcon(JoachimIcons.search)),
                  JoTabBarItem(value: 2, label: 'Notifications', icon: JoIcon(JoachimIcons.bell), count: 3),
                  JoTabBarItem(value: 3, label: 'Profil', icon: JoIcon(JoachimIcons.user), badge: true),
                ],
                value: 0,
                onChanged: (_) {},
              ),
              body: ListView(padding: const EdgeInsets.all(16), children: [
                Wrap(spacing: 8, runSpacing: 8, children: [
                  JoButton.primary(label: 'Créer', icon: const JoIcon(JoachimIcons.plus), onPressed: () {}),
                  JoButton(label: 'Envoyer', size: JoButtonSize.sm, loading: true, onPressed: () {}),
                  JoButton(label: 'Continuer', size: JoButtonSize.lg, iconRight: const JoIcon(JoachimIcons.arrowRight), onPressed: () {}),
                  const JoChip(label: 'Récents', selected: true),
                  const JoChip(label: 'Dossier', icon: JoIcon(JoachimIcons.folder)),
                  const JoBadge('Nouveau', tone: JoTone.warning, dot: true),
                  const JoAvatar(name: 'Joachim Da Silva', presence: JoPresence.online),
                ]),
                JoButton(label: 'Un bouton plein écran', expand: true, onPressed: () {}),
                const JoChip(label: 'Une puce au libellé beaucoup trop long pour la largeur de l’écran'),
                const JoBadge('Un badge au libellé beaucoup trop long pour la largeur de l’écran', dot: true),
                JoSegmentedControl<int>(
                  value: 1,
                  expand: true,
                  onChanged: (_) {},
                  segments: const [
                    JoSegment(value: 0, label: 'Jour', icon: JoIcon(JoachimIcons.calendar)),
                    JoSegment(value: 1, label: 'Semaine'),
                    JoSegment(value: 2, label: 'Mois'),
                  ],
                ),
                JoTabs<int>(
                  tabs: const [
                    JoTab(value: 0, label: 'Actifs', count: 3),
                    JoTab(value: 1, label: 'Archivés'),
                    JoTab(value: 2, label: 'Partagés avec moi', count: 12),
                  ],
                  value: 0,
                  onChanged: (_) {},
                ),
                const JoTextField(label: 'Adresse e-mail', hint: 'toi@exemple.fr', error: 'Adresse invalide. Vérifie le @.'),
                const JoTextField(label: 'Jeton', obscureText: true, obscureToggle: true),
                const JoPromptInput(placeholder: 'deploy --prod', shortcut: '⌘K'),
                JoSwitch(value: true, label: 'Notifications push', onChanged: (_) {}),
                JoCheckbox(value: true, label: 'J’accepte les conditions d’utilisation', onChanged: (_) {}),
                JoSlider(value: .4, label: 'Volume', onChanged: (_) {}),
                const JoachimMascotBubble(state: JoachimMascotState.tip, title: 'Astuce', message: 'Tape > pour chercher.'),
                const JoBanner(tone: JoTone.danger, title: 'Envoi impossible', message: 'Vérifie ta connexion et réessaie.'),
                const JoToast(title: 'Message envoyé.', message: 'Joachim te prévient à la réponse.'),
                const JoTailProgress(value: 0.6, label: 'Synchronisation'),
                const JoLinearProgress(value: .4),
                const JoCard(eyebrow: 'Étape 2 / 3', title: 'Synchronisation', child: Text('Joachim garde un œil.')),
                JoListItem(
                  title: 'Profil et informations personnelles',
                  subtitle: 'Nom, e-mail, mot de passe',
                  icon: const JoIcon(JoachimIcons.user),
                  onTap: () {},
                ),
                const JoDialog(title: 'Tout est prêt', message: 'On y va ?', pose: JoachimPose.fete, confirmLabel: 'Commencer'),
                const JoBottomSheet(title: 'Partager', child: Text('Lien copié.')),
                const JoEmptyState(title: 'Rien ici pour l’instant', message: 'Crée ton premier projet.', actionLabel: 'Créer un projet'),
              ]),
            ),
          ));
          await tester.pump(const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: '${theme.brightness.name} ×$scale');
          expect(_clippedTexts(tester), isEmpty, reason: '${theme.brightness.name} ×$scale');
        }
      });

      testWidgets('JoTopBar with links fits at 800 dp, text scale $scale', (tester) async {
        tester.view.physicalSize = const Size(800, 600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final subtitle in [null, 'main']) {
          await tester.pumpWidget(_scaled(
            scale,
            home: Scaffold(
              appBar: JoTopBar(
                title: 'Atelier',
                subtitle: subtitle,
                links: [
                  JoNavLink(label: 'Projets', active: true, onTap: () {}),
                  JoNavLink(label: 'Équipe', onTap: () {}),
                ],
                actions: [JoIconButton(icon: const JoIcon(JoachimIcons.search), semanticLabel: 'Chercher', onPressed: () {})],
              ),
            ),
          ));
          expect(tester.takeException(), isNull, reason: 'subtitle: $subtitle ×$scale');
          expect(_clippedTexts(tester), isEmpty, reason: 'subtitle: $subtitle ×$scale');
        }
      });
    }

    testWidgets('components grow with the text scale instead of clipping', (tester) async {
      Future<Size> sizeOf(double scale, Widget w) async {
        await tester.pumpWidget(_scaled(scale, home: Scaffold(body: Center(child: w))));
        return tester.getSize(find.byWidget(w));
      }

      for (final w in <Widget>[
        JoButton(label: 'Valider', onPressed: () {}),
        const JoChip(label: 'Récents'),
        const JoBadge('Nouveau'),
      ]) {
        final normal = await sizeOf(1, w);
        final big = await sizeOf(2, w);
        expect(big.height, greaterThan(normal.height), reason: '${w.runtimeType}');
      }
      // At 1.0 the design sizes are kept.
      expect(await sizeOf(1, JoButton(label: 'Valider', onPressed: () {})), predicate<Size>((s) => s.height == 44));
      expect(await sizeOf(1, const JoChip(label: 'Récents')), predicate<Size>((s) => s.height == 36));
      expect(await sizeOf(1, const JoBadge('Nouveau')), predicate<Size>((s) => s.height == 24));
    });

    testWidgets('showJoChoiceDialog returns a value among three actions', (tester) async {
      String? result;
      await tester.pumpWidget(_app(Builder(
        builder: (c) => JoButton(
          label: 'Fermer',
          onPressed: () async {
            result = await showJoChoiceDialog<String>(c, title: 'Fichier non enregistré', actions: const [
              JoDialogAction(label: 'Annuler', value: 'cancel', variant: JoButtonVariant.ghost),
              JoDialogAction(label: 'Abandonner', value: 'discard', variant: JoButtonVariant.danger),
              JoDialogAction(label: 'Enregistrer', value: 'save', variant: JoButtonVariant.primary),
            ]);
          },
        ),
      )));
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      expect(find.text('Abandonner'), findsOneWidget);
      await tester.tap(find.text('Abandonner'));
      await tester.pumpAndSettle();
      expect(result, 'discard');
    });

    testWidgets('JoMenuButton reports the chosen item', (tester) async {
      String? chosen;
      await tester.pumpWidget(_app(JoMenuButton<String>(
        onSelected: (v) => chosen = v,
        items: const [
          JoMenuItem(value: 'copy', label: 'Copier', icon: JoIcon(JoachimIcons.copy)),
          JoMenuDivider(),
          JoMenuItem(value: 'delete', label: 'Supprimer', destructive: true),
        ],
      )));
      await tester.tap(find.byType(JoMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(chosen, 'delete');
    });

    testWidgets('toast is removed with its screen and its timer cancelled', (tester) async {
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(MaterialApp(navigatorKey: nav, theme: JoachimTheme.dark(), home: const Scaffold()));
      nav.currentState!.push(MaterialPageRoute<void>(
        builder: (c) => Scaffold(body: JoButton(label: 'Toast', onPressed: () => showJoToast(c, title: 'Copié'))),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Toast'));
      await tester.pump();
      expect(find.text('Copié'), findsOneWidget);
      nav.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('Copié'), findsNothing);
      // No pending timer may remain: the test framework fails otherwise.
    });

    testWidgets('JoPromptInput clears its text', (tester) async {
      var cleared = false;
      await tester.pumpWidget(_appFr(JoPromptInput(onSubmitted: (_) {}, onCleared: () => cleared = true)));
      await tester.enterText(find.byType(TextField), 'bonjour');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Effacer'));
      await tester.pump();
      expect(find.text('bonjour'), findsNothing);
      expect(cleared, isTrue);
    });

    testWidgets('JoTextField multiline and obscure toggle', (tester) async {
      await tester.pumpWidget(_appFr(const Column(mainAxisSize: MainAxisSize.min, children: [
        JoTextField(label: 'Message', maxLines: null, minLines: 3),
        JoTextField(label: 'Jeton', obscureText: true, obscureToggle: true),
      ])));
      final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
      expect(fields[0].maxLines, isNull);
      expect(fields[1].obscureText, isTrue);
      await tester.tap(find.bySemanticsLabel('Afficher'));
      await tester.pump();
      expect(tester.widgetList<TextField>(find.byType(TextField)).last.obscureText, isFalse);
    });

    testWidgets('disabled JoListItem ignores taps, long press works', (tester) async {
      var taps = 0, longs = 0;
      await tester.pumpWidget(_app(Column(mainAxisSize: MainAxisSize.min, children: [
        JoListItem(title: 'Off', enabled: false, onTap: () => taps++),
        JoListItem(title: 'On', destructive: true, onTap: () {}, onLongPress: () => longs++),
        JoCard(title: 'Carte', destructive: true, onLongPress: () => longs++),
      ])));
      await tester.tap(find.text('Off'));
      await tester.longPress(find.text('On'));
      await tester.longPress(find.text('Carte'));
      expect(taps, 0);
      expect(longs, 2);
    });

    testWidgets('JoSlider and JoLinearProgress', (tester) async {
      double v = 0.2;
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (c, set) => Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 300, child: JoSlider(value: v, onChanged: (n) => set(() => v = n), label: 'Volume')),
          const SizedBox(width: 300, child: JoLinearProgress(value: .4)),
        ]),
      )));
      await tester.tap(find.byType(Slider));
      await tester.pump();
      expect(v, closeTo(.5, .05));
    });
  });

  group('0.2.2 localizations', () {
    test('forLocale: English for en, French otherwise', () {
      expect(JoachimLocalizations.forLocale(const Locale('en')), same(JoachimLocalizations.en));
      expect(JoachimLocalizations.forLocale(const Locale('en', 'GB')), same(JoachimLocalizations.en));
      expect(JoachimLocalizations.forLocale(const Locale('fr')), same(JoachimLocalizations.fr));
      expect(JoachimLocalizations.forLocale(const Locale('de')), same(JoachimLocalizations.fr));
      expect(JoachimLocalizations.forLocale(null), same(JoachimLocalizations.fr));
      expect(JoachimLocalizations.delegate.isSupported(const Locale('en')), isTrue);
      expect(JoachimLocalizations.delegate.isSupported(const Locale('fr', 'CA')), isTrue);
      // Any locale: French for the others, and no "locale not supported" warning.
      expect(JoachimLocalizations.delegate.isSupported(const Locale('de')), isTrue);
    });

    testWidgets('of() without Localizations falls back to French', (tester) async {
      late JoachimLocalizations seen;
      await tester.pumpWidget(Builder(builder: (c) {
        seen = JoachimLocalizations.of(c);
        return const SizedBox();
      }));
      expect(seen, same(JoachimLocalizations.fr));
    });

    // Every component with a default label, the prompt input with text so
    // its clear button shows. Not in a ListView: its items merge their
    // semantics into one label.
    Widget components() => Scaffold(
          appBar: const JoTopBar(title: 'Atelier', showBack: true),
          body: SingleChildScrollView(child: Column(children: [
            JoToast(title: 'Projet créé.', onClose: () {}),
            const JoTailProgress(value: .4),
            const JoLinearProgress(value: .4),
            const JoTextField(label: 'Jeton', optional: true, obscureText: true),
            JoPromptInput(controller: TextEditingController(text: 'bonjour')),
            JoMenuButton<String>(items: const [JoMenuItem(value: 'a', label: 'A')], onSelected: (_) {}),
          ])),
        );

    Future<void> expectLabels(WidgetTester tester, JoachimLocalizations l) async {
      await tester.pump();
      for (final label in [l.back, l.show, l.clear, l.moreActions]) {
        expect(find.bySemanticsLabel(label), findsWidgets, reason: label);
      }
      // The prompt input's label is merged with its text field.
      expect(find.bySemanticsLabel(RegExp('^${RegExp.escape(l.search)}\\b')), findsOneWidget);
      // The toast is one live region: its close button is merged into it.
      expect(_iconButtonLabelled(l.close), findsOneWidget);
      expect(find.bySemanticsLabel(l.progress), findsNWidgets(2));
      expect(find.textContaining('Jeton ${l.optional}', findRichText: true), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l.show));
      await tester.pump();
      expect(find.bySemanticsLabel(l.hide), findsWidgets);
    }

    final cases = <String, (Widget Function(Widget), JoachimLocalizations)>{
      'en, delegate registered': (
        (w) => MaterialApp(
              theme: JoachimTheme.dark(),
              locale: const Locale('en'),
              supportedLocales: JoachimLocalizations.supportedLocales,
              localizationsDelegates: const [...GlobalMaterialLocalizations.delegates, JoachimLocalizations.delegate],
              home: w,
            ),
        JoachimLocalizations.en,
      ),
      'fr, delegate registered': (
        (w) => MaterialApp(
              theme: JoachimTheme.dark(),
              locale: const Locale('fr'),
              supportedLocales: JoachimLocalizations.supportedLocales,
              localizationsDelegates: const [...GlobalMaterialLocalizations.delegates, JoachimLocalizations.delegate],
              home: w,
            ),
        JoachimLocalizations.fr,
      ),
      // Apps that never heard of JoachimLocalizations.
      'en, no delegate (MaterialApp defaults)': (
        (w) => MaterialApp(theme: JoachimTheme.dark(), home: w),
        JoachimLocalizations.en,
      ),
      'fr, no delegate': (
        (w) => MaterialApp(
              theme: JoachimTheme.dark(),
              locale: const Locale('fr', 'FR'),
              supportedLocales: const [Locale('fr', 'FR')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: w,
            ),
        JoachimLocalizations.fr,
      ),
      'unsupported language (de) falls back to French': (
        (w) => MaterialApp(
              theme: JoachimTheme.dark(),
              locale: const Locale('de'),
              supportedLocales: const [Locale('de')],
              localizationsDelegates: const [...GlobalMaterialLocalizations.delegates, JoachimLocalizations.delegate],
              home: w,
            ),
        JoachimLocalizations.fr,
      ),
    };
    for (final MapEntry(key: name, value: (app, l)) in cases.entries) {
      testWidgets('default labels: $name', (tester) async {
        await tester.pumpWidget(app(components()));
        await expectLabels(tester, l);
      });
    }

    testWidgets('explicit labels still win over the translations', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: JoachimTheme.dark(),
        home: Scaffold(
          appBar: const JoTopBar(title: 'Atelier', showBack: true, backLabel: 'Précédent'),
          body: SingleChildScrollView(child: Column(children: [
            JoToast(title: 'Projet créé.', onClose: () {}, closeLabel: 'Ignorer'),
            const JoTailProgress(value: .4, semanticLabel: 'Import'),
            const JoLinearProgress(value: .4, semanticLabel: 'Envoi'),
            const JoTextField(
                label: 'Jeton', optional: true, optionalLabel: '(si tu veux)', obscureText: true, showLabel: 'Voir'),
            JoPromptInput(
                controller: TextEditingController(text: 'bonjour'), semanticLabel: 'Commande', clearLabel: 'Vider'),
            JoMenuButton<String>(
                items: const [JoMenuItem(value: 'a', label: 'A')], onSelected: (_) {}, semanticLabel: 'Options'),
          ])),
        ),
      ));
      await tester.pump();
      expect(_iconButtonLabelled('Ignorer'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Commande')), findsOneWidget);
      for (final label in ['Précédent', 'Import', 'Envoi', 'Voir', 'Vider', 'Options']) {
        expect(find.bySemanticsLabel(label), findsWidgets, reason: label);
      }
      expect(find.textContaining('Jeton (si tu veux)', findRichText: true), findsOneWidget);
      for (final label in ['Back', 'Progress', 'Show', 'Clear', 'More actions']) {
        expect(find.bySemanticsLabel(label), findsNothing, reason: label);
      }
      expect(find.bySemanticsLabel(RegExp('Search|Close')), findsNothing);
    });
  });
}
