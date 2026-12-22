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

## [0.2.2] - 2026-12-18

### Ajouté
- `JoachimLocalizations` : libellés par défaut des composants (lecteurs d'écran, infobulles) en français et en anglais, français par défaut. Constantes `JoachimLocalizations.fr` / `.en`, `forLocale()`, `of(context)`, `supportedLocales` et `delegate` (facultatif).

### Corrigé
- Les libellés par défaut n'étaient qu'en français : une app en anglais qui ne les surchargeait pas faisait entendre du français aux utilisateurs de TalkBack / VoiceOver. Ils suivent maintenant la langue de l'app, **sans rien changer côté app** : sans délégué enregistré, la langue vient de la locale (`Localizations.maybeLocaleOf`) ; `en` → anglais, toute autre langue (ou aucune) → français.
- Concernés : `JoTopBar.backLabel` (Retour / Back), `JoToast.closeLabel` (Fermer / Close), `semanticLabel` de `JoTailProgress` et `JoLinearProgress` (Progression / Progress), `JoTextField.showLabel` / `hideLabel` (Afficher / Show, Masquer / Hide) et `optionalLabel` ((facultatif) / (optional), visible), `JoPromptInput.semanticLabel` / `clearLabel` (Rechercher / Search, Effacer / Clear), `JoMenuButton.semanticLabel` (Plus d'actions / More actions).
- Ces paramètres deviennent optionnels (`String?`, `null` par défaut = libellé traduit). Passer un texte fonctionne comme avant et a toujours la priorité.

### À savoir
- Une app française qui n'a jamais configuré sa locale tourne en `en_US` (défaut de `MaterialApp`) et aura donc les libellés anglais. Pour garder le français : `locale: const Locale('fr')`, `supportedLocales` et `localizationsDelegates: [...GlobalMaterialLocalizations.delegates, JoachimLocalizations.delegate]` (voir le README), ou passer les libellés explicitement.
- La galerie (`example/`) est configurée en français : goldens inchangés.

### Tests
- Nouveaux tests : libellés par défaut en anglais et en français, avec et sans délégué, repli sur le français (allemand, aucune `Localizations`), priorité des libellés explicites. Les tests existants des boutons « Effacer » et « Afficher » tournent dans une app configurée en français.

## [0.2.1] - 2026-12-16

### Corrigé
- Accessibilité : les composants supportent les grandes tailles de police système (`TextScaler`). Plus de débordement ni de texte coupé à 360 dp aux échelles 1.3, 1.5 et 2.0, dans les deux thèmes. L'apparence à l'échelle 1.0 ne change pas.
- `JoButton`, `JoChip`, `JoBadge`, `JoSegmentedControl`, `JoTabs`, `JoTextField` (une ligne) et `JoPromptInput` : la hauteur (44, 36, 24, 36, 44, 48, 48 px) devient une hauteur minimale ; le composant grandit avec le texte au lieu de le couper.
- `JoTopBar` : garde ses 64 px (sa `preferredSize`) ; son texte suit la taille système jusqu'à ×2, ×1.5 avec un sous-titre (débordait à ×2). Les liens (≥ 600 dp) ne débordent plus non plus.
- `JoCountBadge` (compteurs de `JoIconButton` et `JoTabBar`) : hauteur minimale de 18 px, texte limité à ×1.5 (posé sur une icône de taille fixe).
- `JoAvatar` : les initiales ne suivent plus la taille système (elles étaient coupées dès ×1.5) ; le nom reste le libellé accessible.

### Tests
- Le test « nothing overflows at 360 dp » tourne aux échelles 1.0, 1.3, 1.5 et 2.0 dans les deux thèmes, et détecte aussi le texte coupé verticalement. Nouveaux tests : tous les composants à 360 dp, `JoTopBar` avec liens à 800 dp, croissance des hauteurs avec le texte.
- Nouveau golden de la galerie à l'échelle 2.0 (thème sombre) : `example/test/goldens/gallery_dark_text_scale_2.png`. Les goldens à 1.0 sont inchangés.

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
