# Joachim, aux couleurs d'oakim

**Le design system de la marque oakim, au caractère de terminal, porté par un petit ouistiti.** Il s'applique aux apps mobiles (iOS, Android) comme au web, avec un thème clair (Sable) et un thème sombre (Sous-bois).

Joachim n'est pas un logo posé dans un coin : c'est la voix du produit. Il réagit à ce que fait le système, il guide, il dédramatise les erreurs. Autour de lui, l'identité oakim : la forêt (Sous-bois, Feuille), le Sable, et la Sève, la couleur du code.

> Règles d'expérience détaillées : **Heuristiques** (les 10 heuristiques de Nielsen appliquées composant par composant) et **Règles UX** (mise en page, mobile/web, mouvement, accessibilité).

---

## Personnalité

| Joachim est… | …mais jamais |
|---|---|
| Chaleureux, curieux | Gnangnan, infantilisant |
| Précis, un brin geek (`>_`) | Jargonneux, froid |
| Encourageant quand ça rate | Moqueur ou culpabilisant |
| Discret quand on travaille | Envahissant, bavard |

## Voix et ton

- **Tutoiement**, phrases courtes, verbes d'action. « Crée ton premier projet », pas « Veuillez procéder à la création ».
- **Sentence case** partout : « Nouveau projet », jamais « Nouveau Projet ».
- **Boutons = verbe + objet** : « Supprimer le fichier », « Envoyer l'invitation ». Jamais « OK », « Oui », « Valider ».
- **Erreurs** : ce qui s'est passé, puis quoi faire. « Envoi impossible. Vérifie ta connexion et réessaie. » Jamais de code d'erreur seul, jamais « Une erreur est survenue ».
- **Succès** : bref, puis la suite. « Projet créé. Ouvrir ? »
- Joachim peut parler à la première personne dans les bulles et états vides (« Je m'en occupe »), jamais dans les boutons ni les labels.
- Pas d'emoji dans l'interface : c'est la mascotte qui porte l'émotion.
- Typographie française : espace insécable avant `: ; ! ? %` et guillemets « » ; apostrophe typographique ’.

---

## Les quatre signatures

Ce qui rend une app Joachim reconnaissable au premier coup d'œil, même sans la mascotte :

1. **Le coin bulle.** Cartes, toasts, dialogues et bulles ont trois coins larges (`radius-lg`, 20px) et le coin bas-gauche replié (`radius-xs`, 6px). L'interface a l'air de parler.
2. **Le prompt `>`.** La recherche-commande (PromptInput) commence par un chevron ambre en `font-mono`. Le caret des champs est ambre. Le nom de l'app dans la TopBar est suivi d'un caret qui clignote.
3. **Les anneaux de la queue.** La progression (TailProgress) est remplie de `sage` et rayée de `sage-ring`, comme la queue annelée de Joachim. Les anneaux défilent pendant l'attente.
4. **La mascotte comme indicateur d'état.** Chaque état système a une pose (voir le composant Mascot). On ne choisit pas une pose « parce qu'elle est mignonne ».

---

## Couleur

Palette oakim : **Sous-bois** `#0E4437` (couleur principale : titres, textes, grands fonds), **Sable** `#FFF1DA` (fond clair par défaut), **Sève** `#FFC23D` (le code : boutons, liens sur fond sombre), **Soleil** `#FF8A2E`, **Feuille** `#2E8B62`, **Braise** `#EE5B3A`, **Baie** `#C93A55` (illustrations, accents, alertes). Elles sont disponibles telles quelles : `sous-bois`, `sable`, `seve`, `soleil`, `feuille`, `braise`, `baie`.

Les deux thèmes en dérivent : **Clair** = texte Sous-bois sur Sable, actions Sous-bois ; **Sombre** = texte Sable sur Sous-bois profond, actions Sève. Chaque token de texte indique dans sa note les surfaces où il est lisible ; tous les couples texte/fond passent 4.5:1 dans les deux thèmes, les contours de contrôle et l'anneau de focus 3:1.

- **Surfaces** : `bg` → `surface-1` (cartes, champs) → `surface-2` (tonal, survol) → `surface-3` (le plus haut : toasts). En sombre, l'élévation s'exprime par la clarté de la surface, l'ombre ne fait que l'accompagner.
- **Texte** : `ink`, `ink-muted`, `ink-subtle`. `ink-subtle` ne va jamais sur `surface-3`.
- **Une seule couleur d'action** (tokens `amber*`, nom hérité de la v1) : Sève en sombre, Sous-bois en clair. `amber` pour les fonds (bouton principal, segment actif de TabBar, caret), toujours avec `on-amber` dessus. Pour du texte d'accent, `amber-text`. Une seule action principale par écran.
- **Feuille** (`sage*`) = succès et « en ligne » ; **Soleil** (`warning*`) = avertissement ; **danger** (Braise en sombre, Baie en clair) = erreurs et destruction ; **info** = bleu. Chaque statut a aussi son icône : la couleur ne porte jamais l'information seule.
- `fur` (pelage) et `cream` (touffes) : avatars et illustrations uniquement.

## Typographie

Trois familles, chargées depuis Google Fonts :

- **Outfit** (`--font-display`) : titres, en SemiBold (600), interlettrage -2 %, interligne 100 à 115 %. C'est la police du logo oakim.
- **Figtree** (`--font-sans`) : tout le texte d'interface. Ronde, très lisible, chaleureuse sans être enfantine.
- **JetBrains Mono** (`--font-mono`) : le prompt, les raccourcis, les chiffres, les eyebrows en majuscules. C'est la touche terminal.

Échelle : `display-xl` 56 · `display-l` 40 · `title-l` 28 · `title-m` 22 · `title-s` 20 · `body-l` 17 · `body` 15 (défaut) · `body-s` 13 · `label` 14 · `caption` 12 (minimum absolu) · `mono` 14 · `eyebrow` 12. Sur mobile, respecte la taille de texte système (Dynamic Type / échelle de police Android) : l'échelle est un point de départ, pas un plafond.

## Espacement, rayons, ombres

- Grille de **4px** : `space-1` 4 → `space-16` 64. Marges d'écran : 16 mobile, 24 tablette, 32+ web.
- Rayons : `radius-xs` 6 · `sm` 10 · `md` 14 (champs, bannières) · `lg` 20 (cartes) · `xl` 28 (dialogues, feuilles) · `pill` (boutons, chips, prompt).
- Ombres : `shadow-1` (segment actif), `shadow-2` (survol, FAB), `shadow-3` (toasts, dialogues). Jamais d'ombre sur une carte au repos.

## Mouvement

Rapide, avec un léger rebond, jamais bloquant. `duration-fast` 120ms (pression : scale .97), `duration-base` 200ms (survol, onglets), `duration-enter` 280ms (toasts, dialogues, mascotte qui « pop »), `duration-slow` 400ms (progression, écrans). Courbe d'entrée `cubic-bezier(.2,.9,.3,1.25)`. Tout mouvement est coupé sous `prefers-reduced-motion`.

---

## La mascotte

Seize poses lisses (dossier **Mascotte**), sur un pelage sable, des touffes crème et une queue sauge annelée.

- **Une seule mascotte par écran.** Elle commente l'état, elle ne décore pas.
- **Où elle apparaît** : onboarding, états vides, chargements de plus de 2 s, toasts, dialogues importants, succès majeurs, erreurs, hors ligne. **Où elle n'apparaît pas** : formulaires longs, tableaux de données, réglages, écrans de paiement.
- **Tailles** : 40 (toast) · 72 (bulle) · 88–96 (dialogue) · 140 (état vide) · 200+ (onboarding, splash). Jamais sous 32px ; pour une icône d'app ou un favicon, il faudra une version simplifiée.
- Elle est dessinée pour les fonds sombres. Sur `bg` clair, les touffes crème perdent du contraste : place-la sur `surface-2` ou `fur` à 20 %, ou prévois une variante avec contour.
- Ne pas la déformer, la recolorer, la pivoter, ni lui ajouter d'accessoires hors des poses fournies.

## Iconographie

Icônes au trait, grille 24px, trait 1.8, extrémités et jonctions rondes (composant Icon). Elles héritent de `currentColor`. Une icône seule a toujours un libellé accessible. Pas d'icônes pleines, pas d'emoji.

---

## Utiliser ce système

- Composants React 18 : `window.Joachim` (bundle `components/bundle.js` + `components/bundle.css`, qui importe les trois polices Google).
- Tokens : variables CSS `--<nom>` (`--amber`, `--space-4`, `--radius-lg`, `--font-display`…). Change de thème avec `data-theme="dark"` ou `data-theme="light"` sur `<html>` ; suis `prefers-color-scheme` par défaut et laisse l'utilisateur choisir.
- Mobile natif : reprends les mêmes tokens (valeurs en pt/dp identiques aux px) et les mêmes règles ; les composants web servent de référence de comportement.
