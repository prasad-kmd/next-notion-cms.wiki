# ⚡ Performance Optimization

This guide covers actionable strategies to optimize bundle size, render performance, ISR caching, asset delivery, and database queries for `next-notion-cms`. Target: Core Web Vitals A+ scores.

> ⏱️ **Implementation time**: ~1-2 hours  
> 🎯 **Metrics**: LCP < 2.5s, CLS < 0.1, INP < 200ms, TTFB < 800ms

---

## 📊 Performance Architecture

```mermaid
graph TD
    A[User Request] --> B[Vercel Edge]
    B --> C{Cache Hit?}
    C -->|Yes| D[Serve Static HTML]
    C -->|No| E[Next.js Server]
    E --> F[Fetch Notion Content]
    F --> G[Transform Blocks → React]
    G --> H[Stream to Client]
    H --> I[Hydrate Client Components]
    D --> J[Instant Load]
```

---

## 📦 Build & Bundle Optimization

### Turbopack & Tree-Shaking
- ✅ Next.js 16 uses Turbopack by default in dev
- ✅ Remove unused exports: `export { func }` not `export default`
- ✅ Analyze bundle: `pnpm analyze` → target < 150KB initial JS

### Code Splitting Strategy
```tsx
// Dynamic import for heavy components
const KaTeXRenderer = dynamic(() => import('@/components/math/katex'), {
  loading: () => <Skeleton className="h-8 w-full" />,
  ssr: true, // Render on server, hydrate client
});

const ShikiCode = dynamic(() => import('@/components/code/shiki'), {
  ssr: true,
  loading: () => <div className="bg-muted p-4 rounded">Loading code...</div>,
});
```

---

## 🖥️ Rendering Optimization

### Server vs Client Boundary
| ✅ Server Component | ✅ Client Component |
|-------------------|-------------------|
| Data fetching | Interactivity (hooks, events) |
| Static content | State management |
| SEO-critical HTML | Real-time updates |
| Heavy computation | DOM manipulation |

### Streaming & Suspense
```tsx
import { Suspense } from 'react';
import { ArticleContent } from '@/components/content/article-content';
import { LoadingSkeleton } from '@/components/ui/skeleton';

export default async function ArticlePage({ params }) {
  return (
    <Suspense fallback={<LoadingSkeleton />}>
      <ArticleContent slug={params.slug} />
    </Suspense>
  );
}
```

---

## ⏱️ ISR & Caching Strategy

### Per-Route Revalidation
```tsx
export const revalidate = 3600; // 1 hour
```

### On-Demand Revalidation
```typescript
// app/api/revalidate/route.ts
export async function POST(req: Request) {
  const { searchParams } = new URL(req.url);
  const secret = searchParams.get('secret');
  const path = searchParams.get('path');

  if (secret !== process.env.REVALIDATION_SECRET) {
    return new Response('Invalid secret', { status: 401 });
  }

  await revalidatePath(path!);
  return new Response('Revalidated', { status: 200 });
}
```

### Cache Headers
```typescript
// next.config.ts
async headers() {
  return [{
    source: '/:path*',
    headers: [
      { key: 'Cache-Control', value: 's-maxage=3600, stale-while-revalidate=86400' }
    ]
  }];
}
```

---

## 🖼️ Asset Optimization

### Images
- ✅ Use `next/image` with `remotePatterns` allowlist
- ✅ Set `priority` for LCP images only (hero, logo)
- ✅ Use `sizes="100vw"` for responsive full-width images

### Fonts
```tsx
// Preload critical fonts
const inter = Inter({ subsets: ['latin'], variable: '--font-sans', display: 'swap' });
```

### Shiki & KaTeX
- Lazy-load language bundles
- Precompile common themes
- Use `React.cache()` to avoid re-highlighting

---

## 🗄️ Database & Query Optimization

### Drizzle Best Practices
- ✅ Index frequently queried columns: `slug`, `status`, `createdAt`
- ✅ Use `LIMIT` + pagination for list pages
- ✅ Cache results in memory/Redis for high-traffic routes
- ✅ Avoid `SELECT *` → specify columns

### Connection Pooling
```env
# Use Supabase pooler for Vercel serverless
DIRECT_URL=postgresql://...?pgbouncer=true
```

---

## 📈 Monitoring & Profiling

### Vercel Analytics
- Track Real Experience Score (REX)
- Monitor Core Web Vitals per route
- Set alerts for LCP > 3s

### Lighthouse CI
```yaml
# .github/workflows/lighthouse.yml
jobs:
  lighthouse:
    runs-on: ubuntu-latest
    steps:
      - uses: treosh/lighthouse-ci-action@v10
        with:
          urls: |
            https://your-domain.com
            https://your-domain.com/blog
```

---

## 🚨 Performance Regression Checklist

| Check | Tool | Target |
|-------|------|--------|
| Bundle size increase | `pnpm analyze` | < 10% change |
| LCP degradation | Lighthouse | < 2.5s |
| CLS spikes | DevTools | < 0.1 |
| DB query time | Drizzle logs | < 50ms |
| Notion API latency | Network tab | < 300ms |
| Client hydration time | Performance tab | < 100ms |

---

## 💡 Pro Optimization Tips

1. **Preload critical routes**: `<link rel="preload" href="/blog" as="fetch">`
2. **Defer non-critical JS**: `strategy="lazyOnload"` for analytics
3. **Use `React.memo` sparingly**: Only for expensive re-renders
4. **Avoid inline styles**: Use Tailwind utilities for cacheability
5. **Compress Notion payloads**: Cache transformed JSON, not raw API responses

> 📊 **Target**: 90+ Performance score on Lighthouse for all routes.

---

*➡️ Next: Deploy securely in [[Vercel Deployment Guide]]*