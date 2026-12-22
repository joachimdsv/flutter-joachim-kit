# Changelog

Toutes les évolutions notables de `joachim_ui`. Format : [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), versions : [SemVer](https://semver.org/lang/fr/).

## [Non publié]

## [0.3.0] - 2026-12-22

### Modifié (visuel)
- Le kit adopte l'identité **oakim**. Thème clair : texte et actions Sous-bois `#0E4437` sur Sable `#FFF1DA`. Thème sombre : Sous-bois profond, texte Sable, actions Sève `#FFC23D`. Contrastes revérifiés (texte ≥ 4.5:1, contours et focus ≥ 3:1).
- Titres en **Outfit** SemiBold (interlettrage -2 %) à la place de Bricolage Grotesque. `JoachimFonts.display` vaut désormais `Outfit`.
- Les badges et bannières `JoTone.warning` utilisent Soleil (`warning-soft`, `warning-text`) au lieu de l'accent.
- La mascotte Joachim et toute l'API restent inchangées : aucune modification de code n'est nécessaire dans les apps.

### Ajouté
- Couleurs de la palette oakim dans les tokens : `context.jo.sousBois`, `.sable`, `.seve`, `.soleil`, `.feuille`, `.braise`, `.baie`, plus `warning`, `warningText`, `warningSoft`.

## [0.2.0] - 2026-12-12

### Modifié (cassant)
- Migration vers `package:material_ui` : `package:flutter/material.dart` est déprécié depuis Flutter 3.47.
- Versions minimales : **Flutter 3.47** et Dart 3.13. Les apps sur une version plus ancienne doivent rester sur `ref: v0.1.0`.
- Les paramètres d'icône (`icon`, `iconRight`, `actionIcon`) de `JoButton`, `JoIconButton`, `JoChip`, `JoListItem`, `JoTextField`, `JoSegment`, `JoTabBarItem` et `JoEmptyState` prennent désormais un `Widget`. Migration : `icon: JoachimIcons.plus` → `icon: const JoIcon(JoachimIcons.plus)` ; `Icon(Icons.…)` de Material fonctionne aussi.

### Ajouté
- 31 icônes de plus (50 au total) : rétablir, enregistrer, dossier, fichier, cadenas, partage, corbeille, copier, modifier, télécharger, filtre, calendrier, menu, etc.
- `JoTopBar` : `subtitle`, bouton retour automatique (`showBack`, `onBack`), titre tronqué, liens masqués sous 600 dp.
- `JoTextField` : multiligne (`maxLines: null`, `minLines`), bouton afficher / masquer pour les secrets (`obscureToggle`), `suffix`, `readOnly`, `textCapitalization`. Nouveau `JoFieldAction`.
- `JoPromptInput` : bouton « Effacer » (`showClear`, `onCleared`).
- `showJoChoiceDialog<T>()` et `JoDialogAction<T>` : autant d'actions que nécessaire, valeur de retour typée ; `JoDialog.actions` empile les boutons quand la place manque.
- `showJoBottomSheet` : `scrollable`, `isDismissible`, `enableDrag`, `maxHeightFactor`.
- Menu contextuel : `showJoMenu<T>()`, `JoMenuButton<T>`, `JoMenuItem`, `JoMenuDivider`.
- `JoListItem` : `enabled`, `destructive`, `onLongPress`. `JoCard` : `destructive`, `onLongPress`.
- `JoIconButton.count` et `JoTabBarItem.count` (`JoCountBadge`, 99+).
- `JoSlider`, `JoLinearProgress`, `hideJoToast()`.
- JetBrains Mono italique (400 et 600).

### Corrigé
- `showJoToast` : le minuteur est annulé et le toast retiré quand l'écran disparaît ; un nouveau toast remplace le précédent.
- Débordements à 360 dp : `JoTopBar` avec deux actions, `JoBadge`, `JoSegmentedControl`, bouton de `JoBanner` (passe sous le texte), libellés de `JoButton` et `JoChip`.

## [0.1.0] - 2026-12-12

### Ajouté
- Tokens générés depuis `design/tokens.json` : 28 couleurs en thèmes sombre (référence) et clair, 3 ombres, espacements, rayons, durées, échelle typographique.
- `JoachimTheme.dark()` / `.light()` et l'extension `context.jo`.
- Polices embarquées : Bricolage Grotesque, Figtree, JetBrains Mono (OFL).
- La mascotte : `JoachimMascot` (16 poses, 16 états système), `JoachimMascotBubble`.
- 19 icônes au trait (`JoIcon`).
- Composants : `JoButton`, `JoIconButton`, `JoChip`, `JoTextField`, `JoPromptInput`, `JoSwitch`, `JoCheckbox`, `JoSegmentedControl`, `JoBadge`, `JoToast`, `JoBanner`, `JoTailProgress`, `JoSkeleton`, `JoEmptyState`, `JoCard`, `JoListItem`, `JoAvatar`, `JoTabs`, `JoTopBar`, `JoTabBar`, `JoDialog`, `JoBottomSheet`, plus `showJoToast`, `showJoDialog`, `showJoBottomSheet`.
- Galerie d'exemple (`example/`).
