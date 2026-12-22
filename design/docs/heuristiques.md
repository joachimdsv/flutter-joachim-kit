# Heuristiques

Les 10 heuristiques d'utilisabilité de Jakob Nielsen, traduites en règles concrètes pour Joachim. Chaque règle nomme le composant ou le token qui la porte. Une revue de conception passe ces dix points dans l'ordre.

## 1. Visibilité de l'état du système

*L'utilisateur sait toujours ce qui se passe, rapidement.*

- **< 100 ms** : retour visuel immédiat sur toute pression (Button scale .97, survols).
- **100 ms – 1 s** : rien de plus ; ne fais pas clignoter de spinner.
- **1 – 2 s** : Button `loading` ou Skeleton à la forme du contenu.
- **2 – 10 s** : Mascot `state="loading"` (ou `thinking`, `searching`) + une phrase qui dit ce qui se passe.
- **> 10 s** : TailProgress déterminée avec pourcentage, et l'utilisateur peut quitter l'écran.
- Toute action sans effet visible sur place est confirmée par un Toast.
- Où suis-je ? Onglet actif de TabBar (pilule d'accent), lien actif de TopBar (`aria-current`), titre d'écran toujours visible.
- Hors ligne : Banner persistante + Mascot `offline` dans les zones vides.

## 2. Correspondance avec le monde réel

*Les mots et les concepts de l'utilisateur, pas ceux du système.*

- Langage courant et tutoiement (voir Voix et ton). « Envoyer », pas « Soumettre ». « Corbeille », pas « Archive logique ».
- Dates relatives (« il y a 2 min », « hier »), nombres formatés à la française (1 234,5 ; 12 %).
- Les poses de la mascotte sont des métaphores universelles : elle dort quand c'est vide, cherche à la loupe quand on cherche, fait la fête quand on réussit.
- Icônes du jeu standard (maison, loupe, cloche) : pas d'icône inventée pour une action courante.

## 3. Contrôle et liberté

*Une sortie de secours clairement indiquée.*

- **Annuler plutôt que confirmer** : après une suppression, un Toast « 3 fichiers supprimés · Annuler » pendant 6 s. La confirmation préalable (Dialog) est réservée à l'irréversible.
- Chaque Dialog et BottomSheet se ferme par Échap, un tap sur le voile, le geste retour ou un glissement vers le bas.
- Les flux en plusieurs étapes ont un retour à chaque étape et conservent la saisie.
- Les bulles de la mascotte et les astuces sont toujours fermables.
- Le bouton retour du système (Android, navigateur) fait toujours ce qu'on attend.

## 4. Cohérence et standards

*Une même chose s'appelle et se comporte de la même façon partout.*

- Une seule action ambrée par écran, toujours à la même place (en bas sur mobile, à droite des actions sur le web).
- Les états système passent par `Mascot state=…`, jamais par une pose choisie à la main : la même situation montre toujours la même pose.
- Même vocabulaire d'un écran à l'autre (un « projet » ne devient pas un « espace » ailleurs).
- Conventions de plateforme respectées : TabBar en bas sur mobile, TopBar en haut sur le web, gestes natifs, `⌘` sur macOS et `Ctrl` sur Windows.
- Les tokens sont la seule source des couleurs, espacements et rayons : jamais de valeur en dur.

## 5. Prévention des erreurs

*Mieux vaut empêcher l'erreur que bien la signaler.*

- Contraintes plutôt qu'avertissements : sélecteurs de date, SegmentedControl, claviers adaptés (`type="email"`, `inputmode="numeric"`).
- Le placeholder montre le format attendu ; l'aide de champ prévient avant la saisie (« 8 caractères minimum »).
- Valeurs par défaut sûres ; action dangereuse jamais en action principale par défaut.
- Dialog `tone="danger"` : l'objet est nommé dans le titre, la conséquence est chiffrée (« Les 24 fichiers… »), le bouton porte le verbe exact.
- Brouillons enregistrés automatiquement ; avertissement avant de quitter un formulaire modifié.

## 6. Reconnaître plutôt que se souvenir

*Ne pas obliger l'utilisateur à mémoriser.*

- Labels de champ toujours visibles (TextField), jamais remplacés par le placeholder.
- TabBar avec libellés, pas seulement des icônes.
- PromptInput : recherches et commandes récentes affichées au focus.
- Filtres actifs (Chip sélectionnées) visibles au-dessus des résultats.
- Les réglages montrent leur valeur actuelle dans la ListItem (`trailing`).

## 7. Flexibilité et efficacité

*Des accélérateurs pour les experts, invisibles pour les novices.*

- `⌘K` / `Ctrl K` ouvre le PromptInput partout sur le web ; il accepte du texte libre et des commandes.
- Raccourcis clavier affichés dans les infobulles et les menus (`kbd`).
- Mobile : gestes de balayage sur les ListItem (archiver, supprimer), appui long pour les actions contextuelles, toujours doublés d'un accès visible.
- Actions groupées sur les listes (sélection multiple).
- L'onboarding se passe en un tap ; on peut le retrouver dans l'aide.

## 8. Esthétique et design minimaliste

*Chaque élément en plus fait concurrence aux éléments utiles.*

- Une idée par écran, une action principale, une mascotte au maximum.
- Surfaces calmes (Sable ou Sous-bois) : la couleur est réservée à l'action (Sève / Sous-bois) et aux statuts.
- Hiérarchie par la typographie et l'espace avant les traits et les ombres. Pas de carte dans une carte.
- La mascotte disparaît des écrans de travail intense.
- Pas de dégradés décoratifs, pas d'emoji, pas de bordure colorée à gauche des cartes.

## 9. Reconnaître, diagnostiquer et réparer les erreurs

*Messages en langage clair, qui indiquent la solution.*

- Formule : **ce qui s'est passé + quoi faire**, avec une action. « Paiement refusé. Ta carte a expiré le 30/11. [Mettre à jour] »
- Erreur de champ : contour `danger`, icône alerte et message sous le champ, avec un exemple valide (« Essaie « mon-projet » »). Focus déplacé sur le premier champ en erreur.
- Erreur système : Toast `tone="danger"` persistant avec « Réessayer », ou EmptyState `state="error"` (Joachim fait « oups ») si la page entière est touchée.
- Jamais de code d'erreur seul ; jamais de faute rejetée sur l'utilisateur.

## 10. Aide et documentation

*Une aide contextuelle, au moment où on en a besoin.*

- MascotBubble `state="tip"` pour les astuces au moment pertinent (premier usage d'une fonction), une seule fois, fermable.
- EmptyState : chaque écran vide explique ce qui apparaîtra et comment commencer.
- Aides de champ et infobulles plutôt qu'une page d'aide séparée.
- Centre d'aide accessible depuis le PromptInput (« > aide … ») ; la pose `lecture` illustre la documentation.
