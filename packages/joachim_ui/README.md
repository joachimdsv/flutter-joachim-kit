# joachim_ui

Le design system Joachim pour Flutter. Installation et mises à jour : voir le [README du dépôt](../../README.md).

```dart
MaterialApp(theme: JoachimTheme.light(), darkTheme: JoachimTheme.dark());
```

## Fondations

| API | Rôle |
|---|---|
| `JoachimTheme.dark()` / `.light()` / `.fromTokens(t)` | `ThemeData` Material câblé sur les tokens (ColorScheme, TextTheme, curseur d'accent…) |
| `context.jo` | Tous les tokens du thème courant : `context.jo.amber`, `.surface2`, `.inkMuted`, `.shadow3`… |
| `JoachimSpace.s4` | Espacements (grille de 4px) : `s1` 4 → `s16` 64 |
| `JoachimRadius.lg` | Rayons : `xs` 6 · `sm` 10 · `md` 14 · `lg` 20 · `xl` 28 · `pill` |
| `JoachimShapes.bubble` | Le **coin bulle** : trois grands coins, le bas-gauche replié |
| `JoachimTypeScale.titleM` | Échelle typo : `displayXl`, `displayL`, `titleL/M/S`, `bodyL`, `body`, `bodyS`, `label`, `caption`, `mono`, `eyebrow` |
| `JoachimDurations.enter`, `JoachimCurves.enter` | Mouvement : rapide, léger rebond |
| `JoIcon(JoachimIcons.search)` | Les 50 icônes au trait (grille 24, trait 1.8). Tous les emplacements d'icône (`icon:`) acceptent n'importe quel `Widget` : `JoIcon` ou `Icon(Icons.…)` de Material |
| `context.joReduceMotion` | Vrai si l'utilisateur a demandé moins d'animations (tous les composants le respectent) |

## Mascotte

```dart
JoachimMascot(state: JoachimMascotState.loading, size: 140) // préfère `state` à `pose`
JoachimMascotBubble(state: JoachimMascotState.tip, title: 'Astuce', message: 'Tape > pour chercher.')
```

| state | pose | Moment |
|---|---|---|
| `welcome` | salut | Onboarding, premier lancement |
| `idle` | repos | Rien ne se passe |
| `loading` | travail | Traitement de plus de 1 s |
| `thinking` | reflexion | Calcul, génération, IA |
| `searching` | recherche | Recherche en cours ou sans résultat |
| `success` | fete | Objectif atteint |
| `done` | content | Action simple réussie |
| `sent` | envoi | Message, formulaire envoyés |
| `error` | oups | Erreur récupérable |
| `offline` | triste | Hors ligne |
| `empty` | sommeil | Liste vide |
| `tip` | idee | Astuce, nouveauté |
| `surprise` | surpris | Avertissement |
| `reading` | lecture | Aide, documentation |
| `paused` | cafe | Pause, maintenance |
| `playful` | clin | Easter eggs |

Une seule mascotte par écran, jamais sous 32px. Elle a un libellé accessible par défaut ; passe `decorative: true` quand un texte voisin dit déjà la même chose.

## Composants

| Famille | Widgets |
|---|---|
| Actions | `JoButton` (`primary`, `secondary`, `ghost`, `danger` ; `sm/md/lg` ; `loading`), `JoIconButton` (`badge`, `count`), `JoCountBadge`, `JoChip` |
| Saisie | `JoTextField` (`maxLines: null` multiligne, `obscureToggle`, `suffix`, `readOnly`), `JoFieldAction`, `JoPromptInput` (bouton effacer), `JoSwitch`, `JoCheckbox`, `JoSegmentedControl` (`expand`), `JoSlider` |
| Retours | `JoBadge`, `JoToast` + `showJoToast()` / `hideJoToast()`, `JoBanner`, `JoLinearProgress` (barre fine), `JoTailProgress` (la queue annelée), `JoSkeleton`, `JoEmptyState` |
| Conteneurs | `JoCard` (`destructive`, `onLongPress`), `JoListItem` (`enabled`, `destructive`, `onLongPress`), `JoAvatar` |
| Navigation | `JoTopBar` (`subtitle`, bouton retour automatique), `JoTabBar` (`count`), `JoTabs` |
| Fenêtres | `JoDialog` + `showJoDialog()` / `showJoChoiceDialog<T>()`, `JoBottomSheet` + `showJoBottomSheet()` (`scrollable`, `isDismissible`), `showJoMenu<T>()` + `JoMenuButton<T>` (menu contextuel) |

```dart
final ok = await showJoDialog(
  context,
  title: 'Supprimer le projet ?',
  message: 'Les 12 fichiers seront supprimés définitivement.',
  pose: JoachimPose.surpris,
  danger: true,
  cancelLabel: 'Garder le projet',
  confirmLabel: 'Supprimer le projet',
);
if (ok == true) showJoToast(context, title: 'Projet supprimé.', actionLabel: 'Annuler', onAction: undo);

// Plus de deux actions, avec une valeur de retour :
final choix = await showJoChoiceDialog<String>(context, title: 'Enregistrer main.dart ?', actions: const [
  JoDialogAction(label: 'Annuler', value: 'annuler', variant: JoButtonVariant.ghost),
  JoDialogAction(label: 'Abandonner', value: 'abandonner', variant: JoButtonVariant.danger),
  JoDialogAction(label: 'Enregistrer', value: 'enregistrer', variant: JoButtonVariant.primary),
]);

// Menu contextuel :
JoMenuButton<String>(
  onSelected: (v) {},
  items: const [
    JoMenuItem(value: 'copier', label: 'Copier', icon: JoIcon(JoachimIcons.copy), shortcut: '⌘C'),
    JoMenuDivider(),
    JoMenuItem(value: 'supprimer', label: 'Supprimer', destructive: true),
  ],
);
```

Le toast disparaît avec son écran (minuteur annulé), un seul toast à la fois. Les libellés longs sont tronqués (`…`) au lieu de déborder, testés à 360 dp.

Les composants suivent la taille de police du système (accessibilité) : les hauteurs (`JoButton`, `JoChip`, `JoBadge`, `JoSegmentedControl`, `JoTabs`, champs) sont des minimums, ils grandissent avec le texte au lieu de le couper. Testé à 360 dp aux échelles 1.0, 1.3, 1.5 et 2.0, dans les deux thèmes. `JoTopBar` garde ses 64 px : son texte suit jusqu'à ×2 (×1.5 avec un sous-titre). Les initiales de `JoAvatar` ne grossissent pas (image de taille fixe, le nom reste lu par le lecteur d'écran) ; les compteurs (`JoCountBadge`) s'arrêtent à ×1.5.

Les libellés par défaut (bouton retour, fermer, afficher / masquer, effacer, « (facultatif) », « Plus d'actions », progression) sont en français et en anglais (`JoachimLocalizations`) et suivent la locale de l'app, sans configuration : `en` → anglais, sinon français. Une app française doit donc déclarer sa locale (une app sans configuration est en `en_US`) :

```dart
MaterialApp(
  locale: const Locale('fr'),
  supportedLocales: JoachimLocalizations.supportedLocales,
  localizationsDelegates: const [
    ...GlobalMaterialLocalizations.delegates, // fourni par material_ui
    JoachimLocalizations.delegate,
  ],
);
```

Chaque libellé reste surchargeable (`backLabel`, `closeLabel`, `semanticLabel`…).

Tous les composants interactifs gèrent le survol, la pression (scale .97), le clavier (Entrée/Espace) et l'anneau de focus (Sève en sombre, Feuille en clair). Les règles de rédaction (tutoiement, « verbe + objet » sur les boutons, erreurs = ce qui s'est passé + quoi faire) sont dans [`design/docs`](../../design/docs).

La galerie complète est dans [`example/`](example) : `cd example && flutter run`.
