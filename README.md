# Joachim Kit

Le design system **Joachim** (le petit ouistiti, ses 16 poses, les thèmes sombre et clair, 25 composants), sous forme de librairie installable dans tous tes projets.

| Paquet | Langage | Contenu |
|---|---|---|
| [`packages/joachim_ui`](packages/joachim_ui) | Flutter | Thème, tokens, mascotte, 25 composants, galerie d'exemple |
| [`packages/joachim_tokens_css`](packages/joachim_tokens_css) | CSS | Variables CSS (`--amber`, `--space-4`…) pour le web |

<p align="center">
  <img src="packages/joachim_ui/example/test/goldens/gallery_dark.png" width="360" alt="Galerie Joachim, thème sombre">
  <img src="packages/joachim_ui/example/test/goldens/gallery_light.png" width="360" alt="Galerie Joachim, thème clair">
</p>

---

## Installer dans un projet Flutter

Dans le `pubspec.yaml` de ton app :

```yaml
dependencies:
  joachim_ui:
    git:
      url: https://github.com/joachimdsv/flutter-joachim-kit.git
      path: packages/joachim_ui
      ref: v0.1.0 # une version taguée : tes builds restent reproductibles
```

Puis :

```bash
flutter pub get
```

> **Prérequis : Flutter 3.47 ou plus.** Le kit utilise `package:material_ui` (le nouveau paquet Material, sorti du SDK depuis Flutter 3.47). Ajoute-le aussi à ton app : `flutter pub add material_ui`.

Et dans ton code :

```dart
import 'package:material_ui/material_ui.dart';
import 'package:joachim_ui/joachim_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JoachimMascot.precacheAll(); // facultatif : la mascotte s'affiche sans délai
  runApp(MaterialApp(
    theme: JoachimTheme.light(),
    darkTheme: JoachimTheme.dark(), // thème de référence
    themeMode: ThemeMode.system,
    home: const Scaffold(
      body: JoEmptyState(
        title: 'Rien ici pour l’instant',
        message: 'Crée ton premier projet, Joachim s’occupe du reste.',
        actionLabel: 'Créer un projet',
      ),
    ),
  ));
}
```

Les polices (Bricolage Grotesque, Figtree, JetBrains Mono) et les 16 SVG de la mascotte sont **embarqués** dans le paquet : rien d'autre à configurer, ça marche hors ligne.

> **Dépôt privé ?** `pub` utilise ton git local. Si `https://` te demande un mot de passe, utilise l'URL SSH : `url: git@github.com:joachimdsv/flutter-joachim-kit.git`. Sur la CI de tes apps, ajoute une *deploy key* (lecture seule) de ce dépôt.

## Mettre à jour

1. Regarde le [CHANGELOG](packages/joachim_ui/CHANGELOG.md) ou les *Releases* GitHub.
2. Change le `ref:` dans le `pubspec.yaml` de ton app (`v0.1.0` → `v0.2.0`).
3. Lance `flutter pub upgrade joachim_ui`.

Tu préfères toujours avoir la dernière version sans changer de tag ? Mets `ref: main`, puis `flutter pub upgrade joachim_ui` récupère le dernier commit. C'est pratique en développement, moins sûr en production (la version change sans que tu le décides).

Les versions suivent [SemVer](https://semver.org/lang/fr/) : `0.x.Y` = corrections, `0.X.0` = nouveautés, éventuellement cassantes tant qu'on est en 0.x ; à partir de `1.0.0`, seule une version majeure peut casser l'API.

---

## Comment c'est organisé

```
design/                      ← LA source de vérité, indépendante de tout langage
  tokens.json                  couleurs (sombre + clair), typo, espacements, rayons, ombres, durées
  mascot/*.svg                 les 16 poses
  fonts/*.ttf                  polices (licence OFL)
  docs/                        brand book, heuristiques, règles UX
tool/generate.dart           ← génère chaque paquet à partir de design/
packages/
  joachim_ui/                  Flutter (lib/src/foundation/tokens.g.dart est généré)
  joachim_tokens_css/          CSS (généré)
```

On ne modifie **jamais** un fichier généré à la main. On modifie `design/`, puis :

```bash
dart run tool/generate.dart          # régénère Flutter + CSS, copie SVG et polices
dart run tool/generate.dart --check  # vérifie que tout est à jour (lancé par la CI)
```

### Ajouter un autre langage plus tard

Le générateur n'utilise que le SDK Dart. Pour une nouvelle cible (Swift/SwiftUI, Kotlin/Compose, React, Tailwind…) :

1. Ajoute une fonction `_swift(tokens)` (par exemple) dans `tool/generate.dart`, sur le modèle de `_css`.
2. Appelle-la dans `main()` avec `_emit('packages/joachim_swift/…', …)`.
3. Crée le paquet autour (`Package.swift`, `build.gradle`, `package.json`…). Les apps l'installent ensuite via git, comme le paquet Flutter (Swift Package Manager, Gradle, npm acceptent tous une URL git + tag).

Les SVG de `design/mascot/` et les polices se copient de la même façon (`_mirror`).

---

## Publier une nouvelle version (côté kit)

```bash
# 1. fais tes changements, puis complète la section « Non publié » de packages/joachim_ui/CHANGELOG.md
# 2. prépare la version : met à jour pubspec + CHANGELOG, commit, tag
tool/release.sh 0.2.0
# 3. publie
git push && git push origin v0.2.0
```

La CI (`.github/workflows/release.yml`) vérifie que le tag correspond au `pubspec.yaml` et crée la *Release* GitHub avec les notes du CHANGELOG.

### Aller plus loin : pub.dev

Si un jour tu veux `joachim_ui: ^1.0.0` au lieu d'une URL git (mises à jour avec `flutter pub upgrade` et Dependabot), retire `publish_to: none` de `packages/joachim_ui/pubspec.yaml` et lance `flutter pub publish`. Attention : pub.dev est public.

## Développer le kit

```bash
cd packages/joachim_ui
flutter test                       # tests des composants
cd example && flutter run          # galerie interactive (mobile, web, macOS)
flutter test --update-goldens test/screenshot_test.dart   # régénère les captures
```
