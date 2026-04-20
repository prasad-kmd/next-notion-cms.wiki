# 💻 Code Style Guide

Consistent code style improves readability, reduces bugs, and accelerates onboarding. `next-notion-cms` enforces modern TypeScript, Next.js 16 App Router patterns, Tailwind CSS 4, and automated tooling.

> ⏱️ **Read time**: ~10 minutes  
> 🔧 **Tooling**: ESLint, Prettier, TypeScript strict, Conventional Commits

---

## 📐 Language & Formatting Standards

| Aspect | Rule | Example |
|--------|------|---------|
| **TypeScript** | `strict: true`, prefer `interface` for shapes, `type` for unions | `interface User { id: string; }` |
| **Indentation** | 2 spaces (Prettier) | `const x = () => { return y; }` |
| **Semicolons** | Always add (Prettier) | `import { db } from "@/db";` |
| **Quotes** | Single quotes for strings, double for JSX attributes | `const name = 'John'; <Icon className="..." />` |
| **Trailing Commas** | Always (ESNext) | `[a, b, c,]` |

> 💡 **Run formatter**: `pnpm format` before committing. CI fails on mismatch.

---

## 🔷 TypeScript Guidelines

### ✅ Do
- Use explicit return types for exported functions
- Prefer `const` over `let`
- Use `as const` for literal objects/arrays
- Handle `null`/`undefined` with optional chaining or nullish coalescing
- Define Zod schemas for runtime validation

### ❌ Don't
- Use `any` (use `unknown` + type guards instead)
- Ignore TypeScript errors with `// @ts-ignore`
- Export types with `export default` (use named exports)
- Mutate props or state directly

### Example: Clean TS Pattern
```typescript
export interface PostSummary {
  readonly id: string;
  readonly title: string;
  readonly slug: string;
  readonly publishedAt: Date;
}

export function formatPostDate(date: Date): string {
  return date.toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' });
}
```

---

## ⚛️ React & Next.js 16 Patterns

### Server vs Client Boundaries
| Context | When to Use | Rule |
|---------|-------------|------|
| **Server Component** | Data fetching, static UI, SEO, DB queries | Default. No `"use client"` |
| **Client Component** | Interactivity, hooks, browser APIs, state | Requires `"use client"` at top |
| **Server Action** | Form submissions, mutations, auth updates | `"use server"` + Zod validation |

### Naming Conventions
| Type | Convention | Example |
|------|-----------|---------|
| Components | PascalCase, `.tsx` | `ArticleCard.tsx` |
| Pages/Routes | `page.tsx`, `layout.tsx` | `app/blog/page.tsx` |
| API Routes | `route.ts` | `app/api/revalidate/route.ts` |
| Utils/Lib | camelCase, `.ts` | `lib/slugify.ts` |
| Tests | `.spec.ts` or `.test.tsx` | `tests/components/article-card.test.tsx` |

> 🚨 **Anti-pattern**: Mixing client hooks in server components. Move state to client boundary.

---

## 🎨 CSS & Tailwind v4 Guidelines

- **Utility-first**: Avoid custom CSS unless necessary. Use `@utility` for reusable patterns.
- **Responsive**: Mobile-first. `md:`, `lg:`, `xl:` breakpoints only.
- **Dark mode**: Use `dark:` variant or CSS variables. Never hardcode `bg-white`/`text-black`.
- **Accessibility**: Ensure contrast ratio ≥ 4.5:1. Use `aria-*` and `role` where needed.
- **File structure**: `app/globals.css` for base/theme, components use inline Tailwind or `@apply`.

```css
/* ✅ Good */
<div class="rounded-lg border bg-card p-4 dark:bg-zinc-900">

/* ❌ Bad */
<div class="custom-card-style">
/* app/custom.css */
.custom-card-style { background: white; border-radius: 8px; }
```

---

## 📝 Git Commit & Branch Strategy

### Conventional Commits
```
type(scope): description

type: feat, fix, docs, style, refactor, test, chore
scope: auth, cms, ui, db, perf, ci
```
**Examples**:
- `feat(cms): add tutorial block transformer`
- `fix(auth): resolve session cookie mismatch on mobile`
- `docs(wiki): update deployment guide with Vercel steps`

### Branch Naming
- `feat/add-dark-mode`
- `fix/typo-in-footer`
- `chore/bump-dependencies`

---

## 🛠️ Pre-Commit & CI Enforcement

```json
// package.json scripts
{
  "lint": "next lint",
  "typecheck": "tsc --noEmit",
  "format": "prettier --write .",
  "test": "vitest run",
  "pre-commit": "pnpm lint && pnpm typecheck && pnpm format"
}
```

CI will block merges if:
- ESLint warnings/errors exist
- TypeScript fails strict mode
- Bundle size increases > 10% without approval
- Tests fail or coverage drops below 70%

> 💡 **Pro tip**: Run `pnpm pre-commit` locally before pushing to save review cycles.

---

## 🚨 Common Style Violations

| Violation | Why It's Bad | Fix |
|-----------|-------------|-----|
| `any` types | Defeats TS safety | Use `unknown` + type guard or explicit interface |
| Nested ternaries | Hard to read/maintain | Use `if/else` or switch statements |
| Inline `style` props | Breaks Tailwind theming | Use utility classes or CSS variables |
| Missing `alt` on images | Fails accessibility | Add descriptive `alt=""` or `alt={title}` |
| `console.log` in prod | Clutters logs, exposes data | Remove or wrap in `process.env.NODE_ENV === 'development'` |

---

*➡️ Next: Submit your changes via [[Pull Request Process]]*