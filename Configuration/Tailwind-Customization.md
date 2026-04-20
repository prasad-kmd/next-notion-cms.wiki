# 🎨 Tailwind Customization

`next-notion-cms` uses **Tailwind CSS 4** with CSS-first configuration, `@tailwindcss/postcss`, and design tokens for consistent, performant styling. This guide covers theme extension, dark mode, custom utilities, and framework integration.

> ⏱️ **Setup time**: ~10 minutes  
> 🔧 **Prerequisites**: Tailwind v4 installed, PostCSS configured

---

## 📐 CSS-First Configuration (Tailwind v4)

v4 moves config from `tailwind.config.js` to CSS via `@theme` and `@utility`:

```css
/* app/globals.css */
@import "tailwindcss";

@theme {
  /* Colors */
  --color-primary: oklch(0.55 0.2 250);
  --color-primary-foreground: oklch(0.98 0 0);
  --color-muted: oklch(0.95 0 0);
  --color-border: oklch(0.85 0 0);

  /* Typography */
  --font-sans: "Inter", system-ui, sans-serif;
  --font-mono: "JetBrains Mono", monospace;

  /* Spacing & Layout */
  --container-max: 1200px;
  --radius-md: 0.5rem;
  --radius-lg: 0.75rem;
}

/* Dark mode overrides */
@media (prefers-color-scheme: dark) {
  :root {
    --color-primary: oklch(0.65 0.2 250);
    --color-muted: oklch(0.2 0 0);
    --color-border: oklch(0.3 0 0);
  }
}
```

> ✅ **No JS config needed** → smaller bundle, faster builds, native CSS cascade.

---

## 🌗 Dark Mode Strategy

### Class vs Media Query
- **Default**: `@media (prefers-color-scheme: dark)` (system sync)
- **Manual override**: Add `class="dark"` to `<html>` + JS toggle
- **Implementation**:
  ```tsx
  // components/theme-provider.tsx
  export function ThemeToggle() {
    const toggle = () => document.documentElement.classList.toggle("dark");
    return <button onClick={toggle}>Toggle Theme</button>;
  }
  ```

### Component-Level Dark Tokens
```css
@layer base {
  .card {
    @apply bg-white dark:bg-zinc-900 border border-border;
  }
}
```

---

## 🧩 Custom Utilities & Variants

### Utility Creation
```css
@utility prose-custom {
  @apply prose prose-zinc max-w-none
    prose-headings:font-semibold prose-a:text-primary
    dark:prose-invert;
}
```

Usage: `<article className="prose-custom">`

### Component Variants
```css
@variant hover {
  @media (hover: hover) {
    &:hover { @apply bg-primary/10; }
  }
}
```

---

## 🔌 Framework Integration

### Next.js Font Optimization
```tsx
// app/layout.tsx
import { Inter, JetBrains_Mono } from "next/font/google";

const inter = Inter({ subsets: ["latin"], variable: "--font-sans" });
const jetbrains = JetBrains_Mono({ subsets: ["latin"], variable: "--font-mono" });

export default function RootLayout({ children }) {
  return (
    <html className={`${inter.variable} ${jetbrains.variable}`}>
      <body className="font-sans antialiased">{children}</body>
    </html>
  );
}
```

### Shiki & KaTeX Theming
```css
@theme {
  --shiki-bg: var(--color-muted);
  --shiki-text: var(--color-foreground);
  --katex-font: var(--font-mono);
}
```

---

## ⚡ Performance Optimization

| Optimization | Implementation |
|--------------|----------------|
| **Content scanning** | Auto-scans `app/`, `components/`, `lib/` |
| **Unused CSS** | Purged automatically in production |
| **CSS minification** | Enabled via PostCSS `@tailwindcss/postcss` |
| **Font subsetting** | `next/font` handles preload & subset |
| **Critical CSS** | Inline above-the-fold via Next.js streaming |

> 💡 **Pro tip**: Run `pnpm analyze` to audit CSS bundle size. Keep under 15KB gzipped.

---

## 🚨 Troubleshooting Styling Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| Classes not applying | Missing `@import "tailwindcss"` | Add to `globals.css` top |
| Dark mode broken | Missing `@media` or class toggle | Verify `prefers-color-scheme` or `html.dark` |
| Font fallback flashes | `next/font` not applied to `<html>` | Add `variable` to class list |
| Custom utility ignored | Typo in `@utility` name | Use kebab-case, match usage exactly |
| Slow dev reload | Heavy CSS or circular `@apply` | Split into modules, reduce nesting |

> ❓ **Still stuck?** Check Tailwind v4 migration guide or run `pnpm tailwindcss --help`.

---

*➡️ Next: Harden your deployment in [[Security Headers & CSP]]*