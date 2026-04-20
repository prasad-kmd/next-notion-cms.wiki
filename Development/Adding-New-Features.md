# 🛠️ Adding New Features: Developer Guide

This document outlines the standardized workflow for adding routes, components, APIs, and content types to `next-notion-cms`. Following this process ensures consistency, testability, and smooth CI/CD integration.

> ⏱️ **Workflow time**: Varies by complexity  
> 🔧 **Prerequisites**: Local dev environment running (`pnpm dev`)

---

## 🧭 Feature Development Workflow

```mermaid
graph LR
    A[Ideation] --> B[Create Issue/Spec]
    B --> C[Branch: feature/xyz]
    C --> D[Implement + Test]
    D --> E[Update Docs/Wiki]
    E --> F[PR + Review]
    F --> G[Merge → Preview Deploy]
    G --> H[Production Release]
```

### Branch Naming Convention
```bash
feature/add-gallery-route
fix/auth-session-refresh
docs/update-schema-reference
chore/bump-nextjs-to-16
```

---

## 📁 Where to Add Code

| Feature Type | Location | Example |
|--------------|----------|---------|
| **New Page Route** | `app/[route]/page.tsx` | `app/gallery/page.tsx` |
| **Dynamic Detail Route** | `app/[type]/[slug]/page.tsx` | Reuse existing layout, add new `type` |
| **API Endpoint** | `app/api/[name]/route.ts` | `app/api/newsletter/route.ts` |
| **Reusable UI** | `components/ui/` | `components/ui/StatsCard.tsx` |
| **Domain Component** | `components/content/` | `components/content/GalleryGrid.tsx` |
| **Data Fetcher** | `lib/[domain]/fetchers.ts` | `lib/notion/fetchers.ts` |
| **Type Definition** | `types/[domain].ts` | `types/notion.ts` |
| **Server Action** | `app/[route]/actions.ts` | Co-located with route |

---

## 📦 Step-by-Step: Adding a New Content Type (e.g., `Gallery`)

### 1. Notion Setup
- Create database in Notion with required properties (`Slug`, `Status`, `Date`, `Authors`)
- Share with integration, copy `NOTION_GALLERY_ID`
- Update `.env.local`

### 2. TypeScript Types
```typescript
// types/notion.ts
export interface GalleryItem {
  id: string;
  title: string;
  slug: string;
  images: string[];
  description?: string;
  date: Date;
  status: 'Published' | 'Draft';
  authors: Author[];
}
```

### 3. Fetcher Implementation
```typescript
// lib/notion/fetchers.ts
export async function getGalleryItems() {
  const response = await notion.databases.query({
    database_id: env.NOTION_GALLERY_ID,
    filter: { property: 'Status', select: { equals: 'Published' } },
    sorts: [{ property: 'Date', direction: 'descending' }],
  });
  return mapToGallery(response.results);
}
```

### 4. App Router Page
```tsx
// app/gallery/page.tsx
import { GalleryGrid } from '@/components/content/gallery-grid';
import { getGalleryItems } from '@/lib/notion/fetchers';

export const revalidate = 3600;

export default async function GalleryPage() {
  const items = await getGalleryItems();
  return <GalleryGrid items={items} />;
}
```

### 5. Navigation & Sitemap
- Add to `components/layout/header.tsx` nav links
- Update `app/sitemap.ts` to include `/gallery/*`

---

## 🔌 Adding a New API Route

```typescript
// app/api/contact/route.ts
import { NextResponse } from 'next/server';
import { z } from 'zod';

const contactSchema = z.object({
  email: z.string().email(),
  message: z.string().min(10),
});

export async function POST(req: Request) {
  try {
    const body = await req.json();
    const validated = contactSchema.parse(body);
    
    // Process (e.g., send to Telegram/Email)
    await sendContactEmail(validated);
    
    return NextResponse.json({ success: true });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json({ error: error.errors }, { status: 400 });
    }
    return NextResponse.json({ error: 'Internal error' }, { status: 500 });
  }
}
```

✅ **Best Practices**:
- Always validate input with Zod
- Return consistent JSON responses
- Add rate limiting if public-facing
- Log errors (no stack traces to client)

---

## 🧪 Development Checklist

Before opening a PR:
- [ ] TypeScript compiles (`pnpm typecheck`)
- [ ] Linting passes (`pnpm lint`)
- [ ] Tests pass (`pnpm test`)
- [ ] Environment variables documented
- [ ] Wiki updated (if public API/content changed)
- [ ] No `console.log` or debug code committed
- [ ] Responsive on mobile/tablet/desktop
- [ ] Accessibility verified (keyboard, screen reader)

---

## 🚨 Common Development Pitfalls

| Mistake | Impact | Fix |
|---------|--------|-----|
| Fetching in client components | Hydration mismatch, SEO loss | Move to server component or `use server` action |
| Hardcoding environment URLs | Breaks preview/production | Use `process.env.NEXT_PUBLIC_SITE_URL` |
| Missing `generateStaticParams` | Slow first load, poor SEO | Pre-render slugs at build time |
| Unbounded API queries | Rate limits, timeout | Add pagination, cache, or `limit` |
| Forgetting `revalidate` | Stale content forever | Set per-route `export const revalidate = N` |

> 💡 **Pro tip**: Use `pnpm dev --turbo` to leverage Turbopack's faster hot reloading.

---

*➡️ Next: Validate your changes with [[Testing Strategy]]*