# ⏱️ ISR & Caching Strategy

`next-notion-cms` uses Incremental Static Regeneration (ISR) to serve fast, cached content while automatically updating when Notion changes. This guide explains caching layers, revalidation triggers, and performance tuning.

> ⏱️ **Read time**: ~15 minutes  
> 🎯 **Goal**: < 200ms TTFB, instant updates without full rebuilds

---

## 📐 Caching Architecture

```mermaid
graph TD
    A[User Request] --> B{CDN Cache Hit?}
    B -->|Yes| C[Serve Cached HTML]
    B -->|No| D[Next.js Server]
    D --> E{Route Revalidate?}
    E -->|Yes| F[Fetch Notion + Supabase]
    F --> G[Generate HTML + JSON]
    G --> H[Update CDN Cache]
    H --> I[Serve Response]
    J[Notion Edit] --> K[Webhook/Timer]
    K --> L[revalidatePath]
    L --> H
```

---

## 🔑 Caching Layers

| Layer | Mechanism | TTL | Purpose |
|-------|-----------|-----|---------|
| **CDN (Vercel Edge)** | `Cache-Control: s-maxage, stale-while-revalidate` | 1h / 24h | Global fast delivery |
| **ISR (Next.js)** | `export const revalidate = 3600` | 1h per route | Server-side regeneration |
| **Browser** | `max-age` headers, service worker (optional) | Session | Repeat visits |
| **Memory** | React `cache()`, Node Map | Request cycle | Prevent duplicate DB/Notion calls |
| **Database** | Supabase query cache, connection pooler | Connection | Reduce query overhead |

---

## ⚙️ ISR Configuration

### Route-Level Revalidation
```tsx
// app/blog/page.tsx
export const revalidate = 3600; // Regenerate every 1 hour
```

### On-Demand Revalidation (Instant Updates)
```tsx
// app/api/revalidate/route.ts
import { revalidatePath } from 'next/cache';
import { NextResponse } from 'next/server';

export async function POST(req: Request) {
  const { searchParams } = new URL(req.url);
  const secret = searchParams.get('secret');
  const path = searchParams.get('path');

  if (secret !== process.env.REVALIDATION_SECRET) {
    return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
  }

  await revalidatePath(path!);
  return NextResponse.json({ revalidated: true, now: Date.now() });
}
```

Trigger from webhook or Notion automation:
```bash
curl -X POST "https://yourdomain.com/api/revalidate?secret=YOUR_SECRET&path=/blog/hello-world"
```

---

## 🌐 Cache Headers & Strategy

Add to `next.config.ts`:
```typescript
async headers() {
  return [{
    source: '/:path*',
    headers: [
      { key: 'Cache-Control', value: 'public, s-maxage=3600, stale-while-revalidate=86400' },
    ],
  }];
}
```

| Directive | Meaning |
|-----------|---------|
| `public` | Cacheable by CDNs |
| `s-maxage=3600` | CDN cache for 1 hour |
| `stale-while-revalidate=86400` | Serve stale for 24h while updating in background |

---

## 🔗 Notion Webhook Integration (Optional)

For instant updates instead of 1-hour polling:
1. Use [Notion Webhooks](https://developers.notion.com/reference/webhooks) or third-party service (Zapier/Make)
2. Trigger Vercel revalidation API on `page.updated`
3. Invalidate specific path → content refreshes in < 5 seconds

> 💡 **Fallback**: If webhooks fail, ISR timer ensures consistency within 1 hour.

---

## 🧪 Debugging Cache & ISR

| Tool | Usage |
|------|-------|
| `curl -I` | Check `x-vercel-cache` header (`HIT`, `MISS`, `STALE`) |
| Vercel Logs | Filter by `revalidatePath` calls |
| Browser DevTools | Network → Disable cache → Verify `Age` header |
| `next/cache` | Use `unstable_cache` for custom data caching |

---

## 🚨 Troubleshooting Caching Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| Content not updating after Notion edit | ISR timer not expired | Trigger manual revalidation or wait |
| `x-vercel-cache: STALE` indefinitely | Background regeneration failing | Check server logs for Notion/DB errors |
| Old assets loading | Browser cache aggressive | Append query param or use `v2` filenames |
| High memory usage | Uncached repeated API calls | Wrap fetchers in `React.cache()` |
| Revalidation 401 | Wrong `REVALIDATION_SECRET` | Match env var exactly, restart |

> 💡 **Pro tip**: Use `Cache-Control: no-cache` for authenticated routes to prevent user data leakage.

---

*➡️ Next: Learn how to safely revert changes in [[Rollback Procedures]]*