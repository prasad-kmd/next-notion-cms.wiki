# 🔍 Debugging Tips

Debugging a full-stack Next.js app requires a systematic approach. This guide covers server vs. client debugging, Notion API troubleshooting, auth flow inspection, database query logging, and performance profiling.

> ⏱️ **Read time**: ~15 minutes  
> 🔧 **Tools**: Chrome DevTools, React DevTools, Next.js Logger, Drizzle Query Log

---

## 🧠 Debugging Workflow Mindset

```mermaid
graph LR
    A[Reproduce] --> B[Isolate]
    B --> C[Inspect]
    C --> D[Hypothesize]
    D --> E[Test Fix]
    E --> F[Verify]
    F --> A
```

**Rule**: Always debug in this order:
1. Console/Network → 2. Server Logs → 3. DB Queries → 4. Notion API → 5. Auth/Session

---

## 🖥️ Server vs. Client Debugging

| Context | Tool | Technique |
|---------|------|-----------|
| **Server Component** | Terminal logs, `console.log` | Runs on Node/Vercel Edge. Check `pnpm dev` output |
| **Client Component** | Chrome DevTools Console | Runs in browser. `use client` required for hooks |
| **Server Action** | Network tab → Headers/Payload | Triggered by form/button, returns `Response` |
| **API Route** | `curl` or Thunder Client | Test in isolation: `curl -X POST http://localhost:3000/api/...` |

> 💡 **Pro tip**: Use `console.log({ req, res, env })` in route handlers to inspect incoming data.

---

## 🔌 Notion API Debugging

### Enable Verbose Logging
```env
# .env.local
NOTION_LOG_REQUESTS=true
DEBUG=notion-cms:*
```

### Common Issues & Fixes
| Symptom | Likely Cause | Fix |
|---------|-------------|-----|
| `Database ID invalid` | Not shared with integration | DB → `•••` → Connections → Add integration |
| `Rate limit exceeded` | Too many concurrent requests | Add `sleep()`, cache results, use ISR |
| `Results missing properties` | Schema mismatch | Verify property names exactly match `fetcher` |
| `Pagination loop` | `has_more: true` not handled | Use `start_cursor` in recursive fetch |
| `Block transformation fails` | Unsupported block type | Add fallback renderer in `lib/notion/transformers.ts` |

### Quick Test Script
```bash
curl -H "Authorization: Bearer $NOTION_AUTH_TOKEN" \
     -H "Notion-Version: 2022-06-28" \
     https://api.notion.com/v1/databases/$NOTION_BLOG_ID | jq .
```

---

## 🔐 Auth & Session Debugging

### Inspect Cookies
1. DevTools → Application → Cookies → `better-auth.session-token`
2. Verify: `Secure` (prod), `HttpOnly`, `SameSite=Lax`

### Debug Server Actions
```typescript
"use server";
export async function debugAuth() {
  const session = await auth.api.getSession({ headers: await headers() });
  console.log("🔍 Session:", session);
  return session;
}
```

### Common Auth Issues
| Symptom | Fix |
|---------|-----|
| `Callback URL mismatch` | Ensure `BETTER_AUTH_URL` matches deployment exactly |
| `Session expires instantly` | Check server time sync, verify `expiresIn` config |
| `401 on protected route` | Pass `await headers()` to `auth.api.getSession()` |

---

## 🗄️ Database & Drizzle Debugging

### Enable Query Logging
```typescript
// lib/db/index.ts
import { drizzle } from 'drizzle-orm/node-postgres';
import { Pool } from 'pg';

const pool = new Pool({ connectionString: process.env.DATABASE_URL });
export const db = drizzle(pool, { logger: process.env.NODE_ENV === 'development' });
```

### Common Drizzle Issues
| Error | Cause | Fix |
|-------|-------|-----|
| `relation does not exist` | Missing migration | Run `pnpm drizzle-kit migrate` |
| `column does not exist` | Schema/code mismatch | Regenerate with `pnpm drizzle-kit generate` |
| `too many connections` | Using direct URL in serverless | Switch to pooler (`?pgbouncer=true`) |

---

## 🌐 Network & Performance Debugging

### Chrome DevTools Workflow
1. **Network Tab**: Filter by `Fetch/XHR`, disable cache, check Waterfall
2. **Performance Tab**: Record page load, look for long tasks (>50ms)
3. **Lighthouse**: Run audit, focus on CLS, LCP, INP
4. **Sources**: Set breakpoints in transformed code, inspect variables

### Key Metrics to Watch
| Metric | Target | Tool |
|--------|--------|------|
| **LCP** | < 2.5s | Lighthouse, Web Vitals extension |
| **CLS** | < 0.1 | DevTools → Rendering → Layout Shifts |
| **INP** | < 200ms | Performance tab → Main thread |
| **TTFB** | < 800ms | Network tab → Timing |

---

## 🛠️ Quick Debug Commands

```bash
# Clear Next.js build cache
rm -rf .next

# Force rebuild with debug output
NEXT_DEBUG=true pnpm dev

# Analyze bundle size
pnpm analyze

# Run DB migrations with verbose output
pnpm drizzle-kit migrate --verbose

# Check for broken links
pnpm dlx linkinator http://localhost:3000
```

---

*➡️ Next: Make it blazing fast with [[Performance Optimization]]*