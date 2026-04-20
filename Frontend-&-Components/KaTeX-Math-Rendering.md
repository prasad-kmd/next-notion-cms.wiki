# 📐 KaTeX Math Rendering

KaTeX renders LaTeX math expressions with high performance and pixel-perfect typography. `next-notion-cms` integrates KaTeX via `rehype-katex` for seamless Notion → React transformation.

> ⏱️ **Setup time**: ~5 minutes  
> 📦 **Dependencies**: `katex`, `rehype-katex`, `rehype-stringify`

---

## 📐 Integration Architecture

```mermaid
graph LR
    A[Notion Block Parser] --> B[rehype pipeline]
    B --> C[rehype-katex]
    C --> D[Render HTML + CSS]
    D --> E[Next.js Server Component]
    E --> F[Client Hydration]
    F --> G[Responsive + Dark Mode Ready]
```

**Why KaTeX over MathJax?**
- ✅ Faster rendering (no DOM manipulation)
- ✅ Smaller bundle (~60KB vs ~300KB)
- ✅ Works in SSR environments
- ✅ Better TypeScript support

---

## ⚙️ Configuration (`lib/katex.ts`)

```typescript
import katex from "katex";
import "katex/dist/katex.min.css";

export function renderMath(latex: string, options: katex.KatexOptions = {}): string {
  return katex.renderToString(latex, {
    throwOnError: false,
    displayMode: options.displayMode || false,
    output: "html",
    trust: true, // Allow \url, \href
    ...options,
  });
}

// Inline vs Block
export const renderInlineMath = (latex: string) => renderMath(latex);
export const renderBlockMath = (latex: string) => renderMath(latex, { displayMode: true });
```

---

## 📝 Notion Syntax Guide

### Inline Math
```markdown
The probability is $P(X) = \frac{1}{\sigma\sqrt{2\pi}} e^{-\frac{(x-\mu)^2}{2\sigma^2}}$
```
✅ Renders inside text flow.

### Block Math
```markdown
$$
\mathcal{L}(\theta) = \sum_{i=1}^n \log p(y_i \mid x_i, \theta)
$$
```
✅ Renders centered, full-width, with proper spacing.

### Common LaTeX Tokens Supported
| Feature | Syntax | Example |
|---------|--------|---------|
| Fractions | `\frac{a}{b}` | $\frac{3}{4}$ |
| Subscripts/Superscripts | `x_i`, `y^2` | $x_i$, $y^2$ |
| Greek letters | `\alpha`, `\beta`, `\Delta` | $\alpha, \beta, \Delta$ |
| Operators | `\sum`, `\int`, `\partial` | $\sum \int \partial$ |
| Matrices | `\begin{pmatrix} ... \end{pmatrix}` | $\begin{pmatrix} 1 & 2 \\ 3 & 4 \end{pmatrix}$ |

> 📖 **Full reference**: [KaTeX Supported Functions](https://katex.org/docs/supported.html)

---

## 🎨 Styling & Dark Mode

KaTeX inherits CSS variables for seamless theming:

```css
@theme {
  --katex-font: var(--font-mono);
  --katex-color: var(--color-foreground);
}

.katex {
  font-family: var(--katex-font);
  color: var(--katex-color);
}

@media (prefers-color-scheme: dark) {
  .katex { filter: invert(0.9) hue-rotate(180deg); }
}
```

> 💡 **Pro tip**: KaTeX's default CSS includes `@font-face` for math symbols. Disable duplicate loads in PostCSS.

---

## ⚡ Performance Optimization

| Technique | Impact |
|-----------|--------|
| **Preload CSS** | `<link rel="preload" href="/katex.min.css" as="style">` |
| **Server-side render** | Zero client JS for static math |
| **Tree-shake unused macros** | Only load `\frac`, `\sum`, etc. as needed |
| **Avoid complex LaTeX** | Simplify nested matrices for faster parse |
| **Cache rendered HTML** | Store in Redis or ISR cache |

> 📊 **Bundle impact**: ~15KB gzipped (CSS) + ~45KB (JS for edge cases). Most pages only load CSS.

---

## 🚨 Troubleshooting KaTeX

| Symptom | Cause | Fix |
|---------|-------|-----|
| Raw `$...$` showing | Missing `rehype-katex` plugin | Add to `rehype` pipeline before stringify |
| Broken equations | Syntax error in LaTeX | Use `\(` instead of `$` for inline if needed |
| Font mismatch | CSS override conflict | Check `font-family` cascade, use `var(--font-mono)` |
| Slow render | Complex nested macros | Simplify, pre-render, or use `\smash` for spacing |
| Dark mode inversion | CSS filter breaking layout | Remove `filter` override, use `color: var(--katex-color)` |

> 💡 **Pro tip**: Test equations in [KaTeX Playground](https://katex.org/) before pasting into Notion.

---

*➡️ Next: Add interactive knowledge checks in [[Interactive Quizzes Guide]]*