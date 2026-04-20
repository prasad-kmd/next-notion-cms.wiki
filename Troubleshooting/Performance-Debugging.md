# ⚡ Performance Debugging

Identify, measure, and fix performance bottlenecks in `next-notion-cms`. This guide covers Core Web Vitals optimization, bundle analysis, server/client boundaries, data fetching latency, and ISR cache debugging.

> ⏱️ **Read time**: ~15 minutes  
> 🎯 **Targets**: LCP < 2.5s, CLS < 0.1, INP < 200ms, TTFB < 800ms

---

## 📊 Profiling Workflow

```mermaid
graph TD
    A[Run Lighthouse] --> B{Fails Metric?}
    B -->|LCP| C[Optimize images, preload fonts, defer JS]
    B -->|CLS| D[Reserve media space, use explicit dimensions]
    B -->|INP| E[Defer heavy client logic, use `useTransition`]
    B -->|TTFB| F[Cache data, optimize DB queries, enable ISR]
    C --> G[Verify with Web Vitals extension]
    D --> G
    E --> G
    F --> G
```

---

## 📦 Bundle & Code Splitting Debugging

### 1. Analyze Bundle Size
```bash
# Install analyzer
pnpm add -D @next/bundle-analyzer

# Run analysis
ANALYZE=true pnpm build
# Opens interactive tree in browser
```

### 2. Identify Heavy Imports
| Symptom | Fix |
|---------|-----|
| `shiki` loaded on every page | Use `dynamic(() => import(...), { ssr: true })` |
| `katex` bloating client bundle | Preload CSS, lazy-load JS for complex equations |
| `@notionhq/client` in client component | Move to server component or API route |

### 3. Code Splitting Strategy
```tsx
// Load heavy component only when needed
const InteractiveQuiz = dynamic(() => import('@/components/quizzes/quiz'), {
  ssr: true,
  loading: () => <Skeleton className="h-40 w-full" />,
});
```

---

## 🖥️ Server vs Client Boundary Optimization

| Rule | Implementation |
|------|---------------|
| **Fetch in server** | `async function getPosts() { ... }` in page/component |
| **Keep client light** | Only interactivity, state, or browser APIs need `use client` |
| **Avoid prop drilling** | Pass serialized data, not functions or large objects |
| **Memoize carefully** | `React.memo` only when re-renders are measurable |

### Anti-Pattern Example
```tsx
// ❌ Client component fetching data (breaks ISR, causes hydration mismatch)
"use client";
import { useEffect, useState } from "react";

export function BadPostList() {
  const [posts, setPosts] = useState([]);
  useEffect(() => { fetch('/api/posts').then(r => r.json()).then(setPosts); }, []);
  return <div>{posts.map(...)}</div>;
}
```

✅ **Fix**: Move to server component, pass as props.

---

## 🗄️ Data Fetching & Database Latency

### 1. Log Slow Queries
```typescript
// lib/db/index.ts
import { drizzle } from 'drizzle-orm/postgres-js';
import { sql } from 'drizzle-orm';

const db = drizzle(process.env.DIRECT_URL!, {
  logger: { logQuery: (query, params) => {
    if (process.env.NODE_ENV === 'development') {
      console.log('🐌 Query:', query, 'Params:', params);
    }
  }}
});
```

### 2. Optimize Notion Fetches
| Problem | Fix |
|---------|-----|
| Repeated identical queries | Wrap fetcher in `React.cache()` |
| Full DB scan on list page | Add `filter: { Status: { equals: 'Published' } }` |
| Blocking main thread | Use `Promise.allSettled()` for parallel content fetches |

---

## ⏱️ ISR & Cache Debugging

### 1. Verify Cache Behavior
```bash
curl -I https://yourdomain.com/blog
# Look for:
# x-vercel-cache: HIT / MISS / STALE
# Cache-Control: s-maxage=3600, stale-while-revalidate=86400
```

### 2. Common Cache Issues
| Symptom | Fix |
|---------|-----|
| `x-vercel-cache: MISS` on every load | Route missing `export const revalidate = N` |
| `STALE` forever | Background regeneration failing → check server logs |
| Mixed old/new content | CDN edge vs origin mismatch → purge cache in Vercel |
| Slow TTFB after deployment | Cold start on Vercel serverless → keep warm with cron/ping |

### 3. Revalidation Debugging
```typescript
// app/api/revalidate/route.ts
import { revalidatePath } from 'next/cache';
import { NextResponse } from 'next/server';

export async function POST(req: Request) {
  const { searchParams } = new URL(req.url);
  const path = searchParams.get('path');
  
  console.log(`🔄 Revalidating: ${path} at ${new Date().toISOString()}`);
  await revalidatePath(path!);
  return NextResponse.json({ success: true });
}
```

---

## 🛠️ Performance Checklist (PR Review)

- [ ] LCP images use `priority={true}` and explicit `width/height`
- [ ] No `console.log` or debug code in production
- [ ] Heavy components wrapped in `dynamic()`
- [ ] Data fetched in server components, not `useEffect`
- [ ] `revalidate` set for content routes
- [ ] Bundle size increase < 10%
- [ ] Lighthouse score ≥ 90 on mobile
- [ ] CLS < 0.1 (reserved space for images/embeds)

---

## 🚨 Quick Diagnostic Commands

```bash
# Check Core Web Vitals in real-time
npx lighthouse http://localhost:3000 --output=json --output-path=./lhr.json

# Analyze network waterfall
# Chrome DevTools → Network → Disable cache → Reload → Inspect "Blocking" time

# Test server response time
curl -w "TTFB: %{time_starttransfer}s\n" -o /dev/null -s https://yourdomain.com

# Verify cache headers
curl -I https://yourdomain.com | grep -i cache
```

> ❓ **Still stuck?** 
> - Use `@vercel/analytics` or `web-vitals` npm package for real-user monitoring
> - Check Vercel → **Speed Insights** for route-level breakdowns
> - Review [[ISR & Caching Strategy]] for advanced tuning

---

*➡️ Next: Deploy safely with [[Vercel Deployment Guide]] or roll back if needed via [[Rollback Procedures]]*