# 🚨 Common Errors & Fixes

A quick-reference guide for the most frequent issues across `next-notion-cms`. Use this as your first stop when encountering build failures, runtime crashes, or unexpected UI behavior.

> ⏱️ **Read time**: ~10 minutes  
> 🔍 **Strategy**: Identify category → Check symptom → Apply fix → Verify

---

## 📊 Error Lookup Matrix

| Category | Error / Symptom | Likely Cause | Quick Fix |
|----------|----------------|-------------|-----------|
| 🏗️ Build | `Module not found: Can't resolve '@/...'` | Path alias misconfigured or missing file | Verify `tsconfig.json` `paths`, run `pnpm install` |
| 🏗️ Build | `Error: Missing environment variable` | Zod validation failed at startup | Add missing var to `.env.local`, restart `pnpm dev` |
| 🌐 Runtime | `Hydration failed: Text content mismatch` | Server/client render difference | Wrap dynamic content in `useEffect` or `suppressHydrationWarning` |
| 📔 Notion | `APIError: Object not found` | Database not shared with integration | Open DB → `•••` → Connections → Add integration |
| 🔐 Auth | `Session expired / 401 on protected route` | Cookie missing, secret mismatch, or clock skew | Verify `BETTER_AUTH_SECRET`, sync server time, clear cookies |
| 🗄️ DB | `Connection refused / too many connections` | Direct URL used in serverless or pooler misconfigured | Use `DIRECT_URL` with `?pgbouncer=true` in runtime |
| 🎨 UI | `Tailwind classes not applying` | Missing `@import "tailwindcss"` or cache issue | Clear `.next/`, verify CSS import, restart dev server |
| 🌐 Deploy | `502 Bad Gateway / Edge function timeout` | Heavy sync operation or unbounded loop in route | Add `revalidate`, paginate queries, use `cache()` |

---

## 🔍 Diagnostic Workflow

When an error occurs, follow this systematic path:

```mermaid
graph TD
    A[Reproduce Error] --> B{Client or Server?}
    B -->|Client| C[Check Browser Console + Network]
    B -->|Server| D[Check Terminal / Vercel Logs]
    C --> E[Verify Props/State Hydration]
    D --> F[Check Env Vars & DB/Notion Connections]
    E --> G[Fix Client Boundary]
    F --> H[Fix Server/Config]
    G --> I[Test Locally]
    H --> I
    I --> J{Fixed?}
    J -->|No| K[Isolate Component/Route]
    J -->|Yes| L[Commit & Deploy]
```

---

## 🛠️ Step-by-Step Fixes

### 1. Environment Variable Validation Failures
**Symptom**: `ZodError: Invalid environment` on startup
**Fix**:
```bash
# Check which var is failing
pnpm dev 2>&1 | grep -i zod

# Verify .env.local has no extra quotes or whitespace
NOTION_BLOG_ID=abc123def456...  # ✅ No quotes
NOTION_BLOG_ID="abc123..."     # ❌ May cause parsing issues in some shells
```
> 💡 Run `node -e "console.log(process.env.NOTION_BLOG_ID)"` to verify Node reads it correctly.

### 2. Hydration Mismatch
**Symptom**: `Warning: Text content did not match. Server: "Loading..." Client: "Ready"`
**Fix**:
```tsx
"use client";
import { useState, useEffect } from "react";

export function ThemeAwareComponent() {
  const [mounted, setMounted] = useState(false);
  useEffect(() => setMounted(true), []);
  
  if (!mounted) return null; // or skeleton
  return <div>Client-only content</div>;
}
```

### 3. Database Connection Exhaustion
**Symptom**: `Error: Too many connections` during high traffic or ISR bursts
**Fix**:
```env
# .env.local / Vercel Dashboard
# Use transaction pooler for runtime
DIRECT_URL="postgresql://user:pass@db.proxy.supabase.co:6543/postgres?pgbouncer=true"
# Keep direct connection ONLY for migrations
DATABASE_URL="postgresql://user:pass@db.supabase.co:5432/postgres"
```

### 4. CSS/Tailwind Not Applying
**Symptom**: Page renders unstyled or uses default browser styles
**Fix**:
1. Verify `app/globals.css` contains exactly:
   ```css
   @import "tailwindcss";
   ```
2. Clear build cache: `rm -rf .next && pnpm dev`
3. Ensure `postcss.config.mjs` includes `@tailwindcss/postcss` (v4)

---

## 📞 Escalation Path

| Severity | Action |
|----------|--------|
| 🟡 Local dev only | Check console, clear cache, verify `.env.local` |
| 🟠 Preview deployment | Compare with `main`, check Vercel env vars, review PR diffs |
| 🔴 Production outage | Rollback via Vercel → Check DB/Notion status → Post incident update |

> ❓ **Still stuck?** 
> 1. Search [[Notion API Issues]] or [[Auth Flow Problems]]
> 2. Run `pnpm lint && pnpm typecheck`
> 3. Open [GitHub Issue](https://github.com/prasad-kmd/next-notion-cms/issues/new) with:
>    - Error log
>    - `node -v`, `pnpm -v`
>    - Steps to reproduce
>    - Screenshots (if UI-related)

---

*➡️ Next: Deep dive into CMS-specific errors in [[Notion API Issues]]*