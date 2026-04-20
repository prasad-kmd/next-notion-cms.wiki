# 💻 Shiki Syntax Highlighting

Shiki generates beautiful, theme-accurate code blocks using VS Code's TextMate grammar. `next-notion-cms` implements lazy-loaded, SSR-friendly highlighting with dynamic theme switching.

> ⏱️ **Setup time**: ~10 minutes  
> 📦 **Dependency**: `shiki@^1.0` (bundled automatically)

---

## 📐 Architecture & Loading Strategy

```mermaid
graph LR
    A[Notion API] --> B[Block Parser]
    B --> C{Code Block?}
    C -->|Yes| D[Dynamic Import Shiki]
    C -->|No| E[Skip]
    D --> F[Highlight on Server]
    F --> G[Inject HTML to Client]
    G --> H[Copy Button + Line Numbers]
```

**Why Shiki over Highlight.js?**
- ✅ VS Code-accurate themes
- ✅ Tree-shakable language bundles
- ✅ Zero runtime JS (HTML-only output)
- ✅ Dark/light theme switching without re-render

---

## ⚙️ Configuration (`lib/shiki.ts`)

```typescript
import { createHighlighter, type Highlighter } from "shiki";
import { cache } from "react";

export const getHighlighter = cache(async (): Promise<Highlighter> => {
  return await createHighlighter({
    themes: ["github-dark", "vitesse-light", "tokyo-night"],
    langs: ["typescript", "javascript", "python", "bash", "json", "css", "mdx", "rust", "go"],
  });
});

export async function highlightCode(code: string, lang: string, theme: string = "github-dark") {
  const highlighter = await getHighlighter();
  if (!highlighter.getLoadedLanguages().includes(lang)) {
    await highlighter.loadLanguage(lang as any);
  }
  return highlighter.codeToHtml(code, { lang, theme });
}
```

> 💡 `cache()` prevents re-initializing Shiki on every request. First call takes ~200ms, subsequent calls are instant.

---

## 🎨 Theme Switching Strategy

Themes are resolved at request time using client preferences or system default:

```tsx
// components/notion/code-block.tsx
export async function CodeBlock({ code, lang }: { code: string; lang: string }) {
  const theme = await getUserTheme(); // "github-dark" | "vitesse-light"
  const html = await highlightCode(code, lang, theme);
  
  return (
    <div className="relative group">
      <div dangerouslySetInnerHTML={{ __html: html }} />
      <CopyButton code={code} />
    </div>
  );
}
```

### Theme Mapping
| Theme | Light Mode | Dark Mode | Purpose |
|-------|------------|-----------|---------|
| `github-dark` | `github-light` | `github-dark` | Default, high contrast |
| `vitesse-light` | `vitesse-light` | `vitesse-dark` | Soft, modern |
| `tokyo-night` | `tokyo-night-day` | `tokyo-night` | Developer favorite |

---

## 🔧 Advanced Features

### Line Highlighting

```markdown
ts {2,4-6}
const a = 1;
const b = 2; // highlighted
const c = 3;
const d = 4; // highlighted
const e = 5; // highlighted
```
✅ Rendered via custom transformer adding `data-line` attributes + CSS `::before` styling.

### Diff Support

```diff
- console.log("old");
+ console.log("new");
```
✅ `+`/`-` lines styled with `bg-green-500/10` / `bg-red-500/10`.

### Titles & File Names

```ts title="lib/config.ts"
export const PORT = 3000;
```

✅ Renders as sticky header above code block.

---

## ⚡ Performance Optimization

| Technique | Impact |
|-----------|--------|
| **Lazy loading** | Shiki bundle only loads when page contains code |
| **Language splitting** | `import("shiki/langs/typescript")` on demand |
| **HTML-only output** | Zero client JS for syntax highlighting |
| **Cache highlighter** | `react.cache()` avoids re-parsing grammar |
| **Preload common langs** | Eager load TS/JS/MDX, lazy load niche langs |

> 📊 **Bundle impact**: ~15KB gzipped for core + 2 common languages. Full set ~120KB (split).

---

## 🚨 Troubleshooting Shiki

| Symptom | Cause | Fix |
|---------|-------|-----|
| Code not highlighted | Language not loaded | Add to `langs` array or call `loadLanguage()` |
| Theme mismatch | Client/server theme conflict | Sync theme via cookie or `next/headers` |
| Slow initial render | Shiki initializing on critical path | Use `React.lazy` or defer to `onReady` |
| Missing grammar | Typo in lang name | Use VS Code lang identifiers (`typescript`, not `ts`) |
| Copy button broken | HTML structure mismatch | Ensure `dangerouslySetInnerHTML` wraps correctly |

> 💡 **Pro tip**: Test with `NOTION_LOG_REQUESTS=true` to inspect raw code blocks before transformation.

---

*➡️ Next: Render math equations in [[KaTeX Math Rendering]]*