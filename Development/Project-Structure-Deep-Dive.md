# 🏗️ Project Structure Deep Dive

This guide explains the architecture, folder boundaries, and routing conventions of `next-notion-cms`. Understanding this structure accelerates onboarding, prevents architectural drift, and ensures consistent feature development.

> ⏱️ **Time to review**: ~15 minutes  
> 🔧 **Prerequisites**: Familiarity with Next.js App Router & TypeScript

---

## 📐 High-Level Directory Tree

```
next-notion-cms/
├── app/                  # Next.js App Router (routes, layouts, pages)
├── components/           # Reusable React components
│   ├── ui/               # Primitives (Button, Badge, Alert)
│   ├── layout/           # Structural (Header, Footer, Sidebar)
│   └── content/          # Domain-specific (ArticleCard, AuthorCard, TOC)
├── lib/                  # Core utilities & business logic
│   ├── notion/           # Notion API fetchers, transformers, cache
│   ├── auth/             # Better Auth setup, middleware, helpers
│   ├── db/               # Drizzle schema, queries, migrations
│   └── utils/            # Shared helpers (slugify, date format, cn)
├── types/                # Global TypeScript interfaces
├── public/               # Static assets (favicon, robots.txt, opengraph)
├── styles/               # Global CSS, Tailwind v4 tokens, overrides
├── scripts/              # Maintenance, migration, validation tools
├── tests/                # Vitest unit tests, Playwright E2E specs
├── drizzle/              # Generated migration files
├── next.config.ts        # Framework config (headers, images, redirects)
├── tsconfig.json         # TypeScript strict settings, path aliases
└── package.json          # Dependencies, scripts, metadata
```

---

## 🗺️ App Router Architecture (`app/`)

Next.js 16 uses file-system routing with co-located server components.

| Path | Purpose | Data Strategy |
|------|---------|---------------|
| `app/layout.tsx` | Root layout, fonts, providers, metadata | Server-only, shared across all routes |
| `app/page.tsx` | Homepage | Fetches featured posts, ISR revalidated |
| `app/[type]/page.tsx` | List pages (`/blog`, `/wiki`, etc.) | Parallel routes, pagination, filtering |
| `app/[type]/[slug]/page.tsx` | Detail pages | `generateStaticParams`, `revalidate = 3600` |
| `app/api/` | Serverless endpoints (webhooks, auth, revalidate) | Route handlers, rate-limited, Zod validated |
| `app/auth/` | Sign-in, sign-up, callback routes | Better Auth UI, session management |
| `app/dashboard/` | Protected user area | Middleware-gated, client-heavy |

> 💡 **Routing Rule**: All dynamic routes use `[type]` and `[slug]` to reuse list/detail layouts. No hardcoded content-type pages.

---

## 🔗 Core Libraries (`lib/`)

### `lib/notion/`
- `client.ts`: Notion API initialization with error handling
- `fetchers.ts`: Typed query functions (`getPostsByType`, `getAuthors`)
- `transformers.ts`: Block → React component mapping
- `cache.ts`: ISR + Redis/Node cache layer

### `lib/auth/`
- `index.ts`: Better Auth instance, session types
- `middleware.ts`: Route protection, redirect logic
- `actions.ts`: Server actions for profile updates, preferences

### `lib/db/`
- `schema.ts`: Drizzle table definitions (users, sessions, preferences)
- `index.ts`: Drizzle client initialization
- `queries.ts`: Type-safe query helpers

---

## 🧩 Component Architecture (`components/`)

```mermaid
graph TD
    A[App Pages] --> B[Layout Components]
    A --> C[Section Components]
    B --> D[Header, Footer, Container]
    C --> E[CardGrid, TOC, AuthorProfile]
    C --> F[Notion Block Renderers]
    F --> G[CodeBlock, Callout, Quiz, Math]
    D --> H[UI Primitives]
    H --> I[Button, Badge, Modal, Toggle]
```

**Boundary Rules**:
- ✅ `ui/` = Stateless, theme-aware, accessible primitives
- ✅ `content/` = Business-aware, data-bound, layout-specific
- ✅ `layout/` = Structural, wrapper components, global context
- ❌ Never put API calls in `ui/` or `layout/`

---

## 📝 TypeScript & Path Aliases

`tsconfig.json` configures strict type checking and clean imports:

```json
{
  "compilerOptions": {
    "strict": true,
    "paths": {
      "@/*": ["./*"],
      "@/components/*": ["components/*"],
      "@/lib/*": ["lib/*"],
      "@/types/*": ["types/*"]
    }
  }
}
```

> 💡 **Convention**: Always use `@/` aliases. Avoid relative `../../` paths.

---

## 🚨 Common Structural Pitfalls

| Anti-Pattern | Impact | Fix |
|--------------|--------|-----|
| API calls in client components | Hydration errors, bundle bloat | Move to server components or React Server Actions |
| Mixing `ui/` and `content/` | Tight coupling, hard to test | Extract data props, keep primitives generic |
| Hardcoded slugs in routes | Broken ISR, SEO cannibalization | Use `[type]/[slug]` pattern with `generateStaticParams` |
| Missing `export` in `lib/` | Tree-shaking fails, larger bundle | Use named exports, avoid `export *` for large modules |
| Inline styles or Tailwind overrides | Theme inconsistency | Use `@utility` in CSS, extend via design tokens |

---

*➡️ Next: Learn how to safely extend this structure in [[Adding New Features]]*