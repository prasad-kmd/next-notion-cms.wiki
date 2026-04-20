# 🔐 Better Auth Configuration

Better Auth provides a type-safe, adapter-based authentication layer for Next.js. This guide covers core setup, session management, middleware integration, and security hardening for `next-notion-cms`.

> ⏱️ **Setup time**: ~20 minutes  
> 🔧 **Prerequisites**: Supabase project ready, `DATABASE_URL` configured

---

## 📐 Architecture Overview

```mermaid
graph LR
    A[Client] --> B[Next.js Middleware]
    B --> C{Authenticated?}
    C -->|Yes| D[Server Component]
    C -->|No| E[Sign In Page]
    D --> F[Better Auth Server]
    F --> G[Drizzle Adapter]
    G --> H[Supabase DB]
    F --> I[JWT/Session Cookie]
    I --> A
```

---

## 🔑 Required Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `BETTER_AUTH_SECRET` | 32+ char hex string for signing | `a1b2c3d4e5f6...` |
| `BETTER_AUTH_URL` | Base URL for callbacks & cookies | `http://localhost:3000` |
| `DATABASE_URL` | Supabase direct connection (for migrations) | `postgresql://...` |
| `DIRECT_URL` (optional) | Direct DB connection for Drizzle | Same as `DATABASE_URL` |

> 🔑 **Generate secret**: `node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"`

---

## ⚙️ Core Configuration (`lib/auth.ts`)

```typescript
import { betterAuth } from "better-auth";
import { drizzleAdapter } from "better-auth/adapters/drizzle";
import { db } from "@/db";

export const auth = betterAuth({
  database: drizzleAdapter(db, {
    provider: "pg",
    schema: {
      user: "user",
      session: "session",
      account: "account",
      verification: "verification",
    },
  }),
  emailAndPassword: {
    enabled: true,
    requireEmailVerification: false, // Set to true in production
  },
  session: {
    cookieCache: {
      enabled: true,
      maxAge: 5 * 60, // 5 minutes
    },
    expiresIn: 60 * 60 * 24 * 7, // 7 days
    updateAge: 60 * 60 * 24, // 1 day
  },
  advanced: {
    defaultCookieAttributes: {
      httpOnly: true,
      secure: process.env.NODE_ENV === "production",
      sameSite: "lax",
      path: "/",
    },
  },
});

export type Session = typeof auth.$Infer.Session;
```

---

## 🛡️ Security & Session Defaults

| Setting | Value | Why |
|---------|-------|-----|
| `secure` | `process.env.NODE_ENV === "production"` | HTTPS-only cookies in prod |
| `sameSite` | `lax` | CSRF protection, allows top-level nav |
| `httpOnly` | `true` | Prevents JS access (XSS mitigation) |
| `maxAge` | `7 days` | Balance between UX & security |
| `cookieCache` | `5 min` | Reduces DB hits during page navigation |

> ⚠️ **Never expose** `BETTER_AUTH_SECRET` or session tokens in client components. Always fetch via server actions or API routes.

---

## 🌐 Middleware Integration (`middleware.ts`)

```typescript
import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { auth } from "@/lib/auth";

export async function middleware(request: NextRequest) {
  const session = await auth.api.getSession({
    headers: request.headers,
  });

  // Protect dashboard routes
  if (request.nextUrl.pathname.startsWith("/dashboard")) {
    if (!session) {
      const signInUrl = new URL("/auth/signin", request.url);
      signInUrl.searchParams.set("callbackUrl", request.url);
      return NextResponse.redirect(signInUrl);
    }
  }

  return NextResponse.next();
}

export const config = {
  matcher: ["/dashboard/:path*", "/api/admin/:path*"],
};
```

---

## 🧪 Testing the Auth Flow

1. **Local Dev**: Visit `http://localhost:3000/auth/signin`
2. **Credentials**: Register with email/password
3. **Session Check**: 
   ```bash
   curl -I http://localhost:3000/api/auth/session
   # Should return 200 with set-cookie header
   ```
4. **Protected Route**: Visit `/dashboard` → should redirect if unauthenticated

---

## 🔄 Session Lifecycle

```mermaid
sequenceDiagram
    participant C as Client
    participant M as Middleware
    participant B as Better Auth
    participant D as DB

    C->>M: Request /dashboard
    M->>B: getSession()
    B->>D: Query session table
    D-->>B: Session row (or null)
    B-->>M: Session data / null
    M->>C: 200 OK + HTML or 302 Redirect
    Note over C,D: Cookie auto-refreshes on updateAge
```

---

## 🚨 Troubleshooting Auth Issues

| Symptom | Likely Cause | Fix |
|---------|-------------|-----|
| `Invalid secret` error | `BETTER_AUTH_SECRET` missing/short | Generate 32+ hex char, restart server |
| Cookies not persisting | `secure: true` on HTTP dev | Ensure `NODE_ENV !== "production"` locally |
| `Callback URL mismatch` | OAuth provider config wrong | Verify exact URL in provider dashboard |
| Session expires instantly | Clock skew or wrong timezone | Sync server time, check `expiresIn` config |
| `401 on server action` | Missing headers in fetch | Pass `await headers()` from server component |

> ❓ **Still stuck?** Check [[OAuth Providers Setup]] for provider-specific issues or [[Common Errors & Fixes]].

---

*➡️ Next: Set up your Supabase database in [[Supabase Setup Guide]]*