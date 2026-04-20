# 🧩 Component Library

`next-notion-cms` ships with a modular, accessible, and theme-aware component library. This guide documents core components, usage patterns, prop interfaces, and extension workflows.

> ⏱️ **Time to learn**: ~20 minutes  
> 🔧 **Prerequisites**: Familiarity with React Server Components & Tailwind CSS 4

---

## 📐 Architecture Overview

```mermaid
graph TD
    A[App Router Pages] --> B[Layout Components]
    A --> C[Section Components]
    A --> D[UI Primitives]
    B --> E[Header, Footer, Sidebar]
    C --> F[CardGrid, TOC, AuthorCard, Pagination]
    D --> G[Button, Badge, Alert, Modal, Toggle]
    F --> H[Notion Block Renderers]
    H --> I[CodeBlock, Callout, Quiz, MathRenderer]
```

All components follow:
- ✅ **Server-first** rendering (Client only when interactivity required)
- ✅ **Prop validation** via TypeScript interfaces
- ✅ **Accessible by default** (ARIA, keyboard nav, focus traps)
- ✅ **Theme-aware** (CSS variables + Tailwind v4 tokens)

---

## 📦 Core Components Reference

### 🏗️ Layout Components
| Component | Path | Props | Usage |
|-----------|------|-------|-------|
| `SiteHeader` | `components/layout/header.tsx` | `variant?: "default" \| "minimal"` | Global navigation, theme toggle, auth state |
| `SiteFooter` | `components/layout/footer.tsx` | `links?: Link[]` | Sitemap, legal, social links |
| `ContentLayout` | `components/layout/content-layout.tsx` | `toc?: TOCItem[]` | Sidebar TOC, reading progress, max-width container |

### 📚 Content Components
| Component | Path | Props | Usage |
|-----------|------|-------|-------|
| `ArticleCard` | `components/content/article-card.tsx` | `post: NotionPage` | Blog/article grid items, hover effects |
| `AuthorCard` | `components/content/author-card.tsx` | `author: Author` | Profile preview, social links, content count |
| `TagFilter` | `components/content/tag-filter.tsx` | `tags: string[]`, `active?: string` | URL-synced filtering, client-side state |
| `Pagination` | `components/content/pagination.tsx` | `page: number`, `total: number` | ISR-compatible, query string sync |

### 🎨 UI Primitives
| Component | Path | Props | Usage |
|-----------|------|-------|-------|
| `Button` | `components/ui/button.tsx` | `variant?: "default" \| "outline" \| "ghost"` | Accessible click target, loading state |
| `Badge` | `components/ui/badge.tsx` | `variant?: "default" \| "secondary" \| "destructive"` | Status, tags, AI-assisted indicators |
| `Alert` | `components/ui/alert.tsx` | `type?: "info" \| "warning" \| "error" \| "success"` | Callout rendering, form feedback |

---

## 📝 Component Usage Patterns

### Server Component Pattern
```tsx
// app/blog/page.tsx
import { ArticleCard } from "@/components/content/article-card";
import { getPublishedPosts } from "@/lib/notion";

export default async function BlogPage() {
  const posts = await getPublishedPosts();
  
  return (
    <section className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
      {posts.map(post => (
        <ArticleCard key={post.id} post={post} />
      ))}
    </section>
  );
}
```

### Client Component Pattern (When needed)
```tsx
"use client";

import { useState } from "react";
import { TagFilter } from "@/components/content/tag-filter";

export default function FilteredGrid({ posts }) {
  const [activeTag, setActiveTag] = useState<string | null>(null);
  
  const filtered = activeTag 
    ? posts.filter(p => p.tags.includes(activeTag))
    : posts;

  return (
    <>
      <TagFilter tags={getAllTags(posts)} active={activeTag} onChange={setActiveTag} />
      <div className="grid gap-6 md:grid-cols-2">{/* filtered posts */}</div>
    </>
  );
}
```

---

## ♿ Accessibility Guidelines

| Requirement | Implementation |
|-------------|----------------|
| **Keyboard navigation** | All interactive elements focusable with visible `:focus-visible` ring |
| **Screen readers** | Semantic HTML (`<nav>`, `<main>`, `<article>`), `aria-label` where needed |
| **Color contrast** | WCAG AA compliant via OKLCH tokens & Tailwind `contrast-safe` utilities |
| **Reduced motion** | Respects `prefers-reduced-motion` via `@media (prefers-reduced-motion: reduce)` |
| **Form inputs** | Labels linked via `htmlFor`, error states announced via `aria-live` |

> 🧪 **Test yourself**: Run Lighthouse Accessibility audit or use VoiceOver/NVDA for critical flows.

---

## 🔧 Extending the Library

### Adding a New Component
1. Create file in `components/ui/` or `components/content/`
2. Define TypeScript props interface
3. Export as named component
4. Add to barrel export: `components/index.ts`
5. Document in this page + add to Storybook (if used)

### Example: New `StatCard` Component
```tsx
// components/content/stat-card.tsx
export interface StatCardProps {
  label: string;
  value: string | number;
  icon: React.ReactNode;
  trend?: { value: number; positive: boolean };
}

export function StatCard({ label, value, icon, trend }: StatCardProps) {
  return (
    <div className="rounded-lg border bg-card p-4">
      <div className="flex items-center gap-2 text-muted-foreground">
        {icon} <span>{label}</span>
      </div>
      <div className="mt-2 text-2xl font-semibold">{value}</div>
      {trend && (
        <div className={`mt-1 text-sm ${trend.positive ? "text-green-500" : "text-red-500"}`}>
          {trend.positive ? "↑" : "↓"} {Math.abs(trend.value)}%
        </div>
      )}
    </div>
  );
}
```

---

## 🚨 Troubleshooting Components

| Symptom | Cause | Fix |
|---------|-------|-----|
| Hydration mismatch | Server/client render difference | Wrap dynamic parts in `useEffect`, use `suppressHydrationWarning` sparingly |
| Styles not applying | Missing CSS import or token conflict | Check `@import "tailwindcss"` in `globals.css` |
| Focus ring invisible | Browser override or missing `:focus-visible` | Add `outline-2 outline-offset-2 outline-primary` |
| Component not exported | Barrel export missing or typo | Verify `export * from "./component"` in `index.ts` |
| Props type error | Interface mismatch | Run `pnpm typecheck`, align with Notion schema |

> 💡 **Pro tip**: Use React DevTools → Highlight Updates to catch unnecessary re-renders in client components.

---

*➡️ Next: Configure code block rendering in [[Shiki Syntax Highlighting]]*