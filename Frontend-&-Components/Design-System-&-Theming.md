# 🎨 Design System & Theming

`next-notion-cms` uses a CSS-first, token-driven design system powered by Tailwind CSS 4, OKLCH color space, and semantic CSS variables. This guide covers tokens, dark mode, typography, and customization workflows.

> ⏱️ **Time to master**: ~25 minutes  
> 🔧 **Prerequisites**: Tailwind v4 installed, CSS variables understood

---

## 📐 Design Token Architecture

```mermaid
graph TD
    A[CSS Variables] --> B[Design Tokens]
    B --> C[Tailwind Utilities]
    C --> D[Components]
    D --> E[Pages]
    F[Theme Provider] --> G[Dark/Light/System]
    G --> A
```

**Why CSS-first?**
- ✅ Zero JS runtime for theming
- ✅ Native cascade & inheritance
- ✅ Tailwind v4 `@theme` auto-generates utilities
- ✅ Better performance & accessibility

---

## 🌈 Color System (OKLCH)

OKLCH provides perceptually uniform colors with consistent lightness across hues:

| Token | Light | Dark | Usage |
|-------|-------|------|-------|
| `--color-background` | `oklch(0.98 0 0)` | `oklch(0.15 0 0)` | Page background |
| `--color-foreground` | `oklch(0.2 0 0)` | `oklch(0.95 0 0)` | Primary text |
| `--color-muted` | `oklch(0.95 0 0)` | `oklch(0.2 0 0)` | Secondary backgrounds |
| `--color-primary` | `oklch(0.55 0.2 250)` | `oklch(0.65 0.2 250)` | Buttons, links, accents |
| `--color-border` | `oklch(0.85 0 0)` | `oklch(0.3 0 0)` | Dividers, inputs |

### CSS Implementation
```css
@theme {
  --color-background: oklch(0.98 0 0);
  --color-foreground: oklch(0.2 0 0);
  --color-muted: oklch(0.95 0 0);
  --color-primary: oklch(0.55 0.2 250);
  --color-border: oklch(0.85 0 0);
}

@media (prefers-color-scheme: dark) {
  :root {
    --color-background: oklch(0.15 0 0);
    --color-foreground: oklch(0.95 0 0);
    --color-muted: oklch(0.2 0 0);
    --color-primary: oklch(0.65 0.2 250);
    --color-border: oklch(0.3 0 0);
  }
}
```

> ✅ **Auto-contrast**: OKLCH maintains readability across light/dark without manual tweaking.

---

## 🔤 Typography Scale

| Role | Font | Size | Weight | Line Height |
|------|------|------|--------|-------------|
| `text-xs` | System | `0.75rem` | `400` | `1` |
| `text-sm` | System | `0.875rem` | `400` | `1.25` |
| `text-base` | System | `1rem` | `400` | `1.5` |
| `text-lg` | System | `1.125rem` | `400` | `1.75` |
| `h1` | Inter | `2.25rem` | `700` | `1.2` |
| `h2` | Inter | `1.875rem` | `600` | `1.3` |
| `h3` | Inter | `1.5rem` | `600` | `1.4` |

### Font Loading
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

---

## 🌗 Dark Mode Strategy

### 3 Modes Supported
| Mode | Behavior | Implementation |
|------|----------|----------------|
| `system` | Matches OS preference | `@media (prefers-color-scheme)` |
| `light` | Forces light theme | `document.documentElement.classList.add("light")` |
| `dark` | Forces dark theme | `document.documentElement.classList.add("dark")` |

### Toggle Component
```tsx
export function ThemeToggle() {
  const [theme, setTheme] = useState<"system" | "light" | "dark">("system");
  
  useEffect(() => {
    const root = document.documentElement;
    root.classList.remove("light", "dark");
    if (theme === "dark") root.classList.add("dark");
    else if (theme === "light") root.classList.add("light");
  }, [theme]);

  return (/* dropdown or buttons */);
}
```

---

## 🛠️ Customization Workflow

1. **Override tokens**: Edit `app/globals.css` `@theme` block
2. **Add utilities**: Use `@utility card-hover { @apply transition hover:shadow-lg; }`
3. **Test locally**: `pnpm dev` → inspect computed styles
4. **Validate contrast**: Use `oklch()` lightness values ≥ 0.4 for text
5. **Commit**: Track in `design-tokens.css` for team sync

---

## 🚨 Troubleshooting Theming

| Symptom | Cause | Fix |
|---------|-------|-----|
| Colors not updating | CSS cache or missing `@theme` | Clear `.next/cache`, verify `@import "tailwindcss"` |
| Dark mode flicker | Theme applied after hydration | Add `script` in `<head>` to set class before render |
| Font swap flashes | `next/font` preload missing | Add `font-display: swap` to CSS, check `preload` |
| Utility not generated | Tailwind v4 config typo | Run `pnpm tailwindcss --help`, verify `@theme` syntax |
| Contrast too low | OKLCH lightness mismatch | Use `0.55+` for dark text on light bg, `0.7+` for vice versa |

> 💡 **Pro tip**: Run `pnpm analyze:css` to audit variable usage and remove unused tokens.

---

*➡️ Next: Optimize build performance in [[Development/Performance Optimization]]*