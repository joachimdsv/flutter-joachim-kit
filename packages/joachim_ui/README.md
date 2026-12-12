# joachim_ui

Le design system Joachim pour Flutter. Installation et mises à jour : voir le [README du dépôt](../../README.md).

```dart
MaterialApp(theme: JoachimTheme.light(), darkTheme: JoachimTheme.dark());
```

## Fondations

| API | Rôle |
|---|---|
| `JoachimTheme.dark()` / `.light()` / `.fromTokens(t)` | `ThemeData` Material câblé sur les tokens (ColorScheme, TextTheme, curseur ambre…) |
| `context.jo` | Tous les tokens du thème courant : `context.jo.amber`, `.surface2`, `.inkMuted`, `.shadow3`… |
| `JoachimSpace.s4` | Espacements (grille de 4px) : `s1` 4 → `s16` 64 |
| `JoachimRadius.lg` | Rayons : `xs` 6 · `sm` 10 · `md` 14 · `lg` 20 · `xl` 28 · `pill` |
| `JoachimShapes.bubble` | Le **coin bulle** : trois grands coins, le bas-gauche replié |
| `JoachimTypeScale.titleM` | Échelle typo : `displayXl`, `displayL`, `titleL/M/S`, `bodyL`, `body`, `bodyS`, `label`, `caption`, `mono`, `eyebrow` |
| `JoachimDurations.enter`, `JoachimCurves.enter` | Mouvement : rapide, léger rebond |
| `JoIcon(JoachimIcons.search)` | Les 19 icônes au trait (grille 24, trait 1.8) |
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
| Actions | `JoButton` (`primary`, `secondary`, `ghost`, `danger` ; `sm/md/lg` ; `loading`), `JoIconButton`, `JoChip` |
| Saisie | `JoTextField`, `JoPromptInput` (le prompt `>`), `JoSwitch`, `JoCheckbox`, `JoSegmentedControl` |
| Retours | `JoBadge`, `JoToast` + `showJoToast()`, `JoBanner`, `JoTailProgress` (la queue annelée), `JoSkeleton`, `JoEmptyState` |
| Conteneurs | `JoCard`, `JoListItem`, `JoAvatar` |
| Navigation | `JoTopBar`, `JoTabBar`, `JoTabs` |
| Fenêtres | `JoDialog` + `showJoDialog()`, `JoBottomSheet` + `showJoBottomSheet()` |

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
```

Tous les composants interactifs gèrent le survol, la pression (scale .97), le clavier (Entrée/Espace) et l'anneau de focus ambre. Les règles de rédaction (tutoiement, « verbe + objet » sur les boutons, erreurs = ce qui s'est passé + quoi faire) sont dans [`design/docs`](../../design/docs).

La galerie complète est dans [`example/`](example) : `cd example && flutter run`.
