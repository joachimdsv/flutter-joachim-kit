# Règles UX

Mise en page, adaptation mobile et web, motifs d'écran et accessibilité.

## Grilles et points de rupture

| Format | Largeur | Colonnes | Marge | Gouttière | Navigation |
|---|---|---|---|---|---|
| Mobile | < 600px | 4 | `space-4` 16 | 16 | TabBar en bas |
| Tablette | 600–1023px | 8 | `space-6` 24 | 20 | TabBar ou rail latéral |
| Web | ≥ 1024px | 12 | `space-8` 32+ | 24 | TopBar en haut |

- Contenu web centré, largeur maximale 1200px ; texte de lecture limité à 68 caractères par ligne.
- Mobile : respecte les zones de sécurité (encoche, barre de gestes) ; le CTA principal est en bas, en `Button size="lg" block`.

## Cibles et ergonomie

- Cible tactile minimale **44×44** (iOS) / **48×48** (Android) ; espacement de 8px entre deux cibles.
- Zone du pouce : actions fréquentes dans le tiers bas de l'écran ; actions destructives hors de portée accidentelle.
- Sur le web, tout est accessible au clavier dans l'ordre visuel ; l'anneau de focus (`focus`, 2px, décalé de 2px) n'est jamais masqué.

## Motifs d'écran

- **Onboarding** : 3 écrans maximum. Joachim `welcome` en grand (200px+), une phrase par écran, « Passer » toujours visible en haut, bouton principal en bas.
- **Liste** : titre `title-l`, PromptInput ou recherche, Chip de filtre, ListItem ou Card ; EmptyState si vide ; Skeleton au chargement.
- **Détail** : retour en haut à gauche, titre, contenu, action principale en bas (mobile) ou en haut à droite (web).
- **Formulaire** : une colonne, labels au-dessus, champs groupés par sens, validation à la sortie du champ, bouton d'envoi en bas, désactivé seulement avec une raison visible.
- **Succès** : Mascot `success` (fête) pour les grands moments (premier projet, paiement), Toast `done` pour les petits.
- **Erreur pleine page** : EmptyState `state="error"` ou `offline`, avec « Réessayer » et un lien d'aide.

## Superpositions

- Toast : bas-centre mobile (au-dessus de la TabBar), bas-gauche web. Un seul à la fois.
- BottomSheet sur mobile ; sur le web, elle devient un menu ou un Dialog.
- Dialog : uniquement pour l'irréversible ou une décision bloquante. Focus piégé, retour au déclencheur.
- Jamais deux superpositions empilées.

## Thèmes

- Suis `prefers-color-scheme` par défaut ; propose Sombre / Clair / Système dans les réglages.
- Le sombre est la référence de conception : vérifie chaque écran dans les deux thèmes.
- Couleurs uniquement par tokens : un composant qui marche en sombre marche en clair.

## Accessibilité (WCAG 2.2 AA)

- Contrastes : texte 4.5:1, gros texte (24px+) et éléments graphiques 3:1. Les tokens sont déjà calibrés ; ne crée pas de couple hors tokens.
- Jamais la couleur seule : statut = couleur + icône ou texte.
- Tailles de texte dynamiques respectées jusqu'à 200 % sans perte de contenu.
- Toute image porteuse de sens a un texte alternatif (Mascot le génère depuis sa pose) ; les décoratives sont `decorative`.
- Annonces : Toast et MascotBubble `live` utilisent `role="status"`, les erreurs `role="alert"`.
- `prefers-reduced-motion` coupe les rebonds, les anneaux qui défilent, le caret qui clignote et le shimmer.

## Performance perçue

- Affiche la structure tout de suite (Skeleton), le contenu ensuite.
- Interface optimiste : applique l'action localement, confirme ou annule ensuite avec un Toast.
- Précharge l'écran suivant probable ; pas de spinner plein écran au démarrage, un splash avec Joachim `welcome` au maximum 1 s.
