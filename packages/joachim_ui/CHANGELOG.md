# Changelog

Toutes les évolutions notables de `joachim_ui`. Format : [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), versions : [SemVer](https://semver.org/lang/fr/).

## [Non publié]

### Modifié (cassant)
- Migration vers `package:material_ui` : `package:flutter/material.dart` est déprécié depuis Flutter 3.47.
- Versions minimales : **Flutter 3.47** et Dart 3.13. Les apps sur une version plus ancienne doivent rester sur `ref: v0.1.0`.

## [0.1.0] - 2026-12-12

### Ajouté
- Tokens générés depuis `design/tokens.json` : 28 couleurs en thèmes sombre (référence) et clair, 3 ombres, espacements, rayons, durées, échelle typographique.
- `JoachimTheme.dark()` / `.light()` et l'extension `context.jo`.
- Polices embarquées : Bricolage Grotesque, Figtree, JetBrains Mono (OFL).
- La mascotte : `JoachimMascot` (16 poses, 16 états système), `JoachimMascotBubble`.
- 19 icônes au trait (`JoIcon`).
- Composants : `JoButton`, `JoIconButton`, `JoChip`, `JoTextField`, `JoPromptInput`, `JoSwitch`, `JoCheckbox`, `JoSegmentedControl`, `JoBadge`, `JoToast`, `JoBanner`, `JoTailProgress`, `JoSkeleton`, `JoEmptyState`, `JoCard`, `JoListItem`, `JoAvatar`, `JoTabs`, `JoTopBar`, `JoTabBar`, `JoDialog`, `JoBottomSheet`, plus `showJoToast`, `showJoDialog`, `showJoBottomSheet`.
- Galerie d'exemple (`example/`).
