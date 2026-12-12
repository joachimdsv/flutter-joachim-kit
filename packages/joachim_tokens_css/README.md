# joachim_tokens_css

Les tokens Joachim en variables CSS, générés depuis `design/tokens.json` (ne pas modifier `joachim-tokens.css` à la main).

```html
<link rel="stylesheet" href="joachim-tokens.css">
<html data-theme="dark"> <!-- ou "light" ; sans attribut, suit prefers-color-scheme -->
```

```css
.card {
  background: var(--surface-1);
  color: var(--ink);
  padding: var(--space-5);
  border-radius: var(--radius-lg) var(--radius-lg) var(--radius-lg) var(--radius-xs); /* le coin bulle */
  font-family: var(--font-sans);
}
```

Récupérer une version précise sans npm :
`https://raw.githubusercontent.com/joachimdsv/flutter-joachim-kit/v0.1.0/packages/joachim_tokens_css/joachim-tokens.css`
(le dépôt doit être public pour ce lien ; sinon, copie le fichier ou ajoute un `package.json` pour l'installer via npm + git).

Les polices ne sont pas incluses : charge Bricolage Grotesque, Figtree et JetBrains Mono (Google Fonts ou `design/fonts/`).
