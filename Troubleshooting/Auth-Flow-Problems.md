# 🔐 Auth Flow Problems

Better Auth + Supabase provides a secure, type-safe authentication layer, but misconfigurations, cookie policies, or adapter mismatches can break sign-in, sessions, or OAuth callbacks. This guide covers systematic debugging for all auth-related issues.

> ⏱️ **Read time**: ~15 minutes  
> 🔧 **Prerequisites**: `BETTER_AUTH_SECRET` set, Supabase DB connected

---

## 🔍 Common Auth Symptoms & Fixes

| Symptom | Likely Cause | Fix |
|---------|-------------|-----|
| `401 Unauthorized` on protected route | Cookie missing, expired, or `BETTER_AUTH_URL` mismatch | Verify `BETTER_AUTH_URL` matches exact deployment domain |
| OAuth callback loop / `redirect_uri mismatch` | Provider URL not whitelisted or `BETTER_AUTH_URL` wrong | Add exact callback to Google/GitHub dashboard, verify env var |
| Session expires immediately | Server clock skew, wrong `expiresIn`, or cookie `secure` flag on HTTP | Sync server time, ensure `secure: process.env.NODE_ENV === "production"` |
| `Database adapter error` | Drizzle schema mismatch or missing tables | Run `pnpm drizzle-kit generate && pnpm drizzle-kit migrate` |
| `CSRF token invalid` | Cross-site form submission or cookie `sameSite` misconfigured | Set `sameSite: "lax"`, ensure POST requests include credentials |

---

## 🍪 Cookie & Session Debugging

### 1. Inspect Cookies in DevTools
- Open **Application** → **Cookies** → `your-domain.com`
- Look for `better-auth.session-token`
- Verify:
  - `HttpOnly` ✅ (prevents XSS)
  - `Secure` ✅ (production only)
  - `SameSite=Lax` ✅
  - `Path=/` ✅

### 2. Validate Session Server-Side
```typescript
"use server";
import { auth } from "@/lib/auth";
import { headers } from "next/headers";

export async function debugSession() {
  const session = await auth.api.getSession({ headers: await headers() });
  console.log("🔍 Session:", JSON.stringify(session, null, 2));
  return session;
}
```

### 3. Common Cookie Issues
| Problem | Fix |
|---------|-----|
| Cookie not set on localhost | Ensure `BETTER_AUTH_URL=http://localhost:3000` |
| Cookie blocked by browser | Disable third-party cookie blocking for dev |
| Cookie persists across users | Clear cookies manually or use incognito for testing |

---

## 🔌 OAuth Provider Troubleshooting

### Google OAuth
1. Verify `redirect_uri` matches exactly: `https://yourdomain.com/api/auth/callback/google`
2. Ensure **Authorized JavaScript origins** includes your domain
3. Enable **Email API** in Google Cloud Console if `profile.email` missing

### GitHub OAuth
1. Set **Homepage URL**: `https://yourdomain.com`
2. Set **Authorization callback URL**: `https://yourdomain.com/api/auth/callback/github`
3. Enable `user:email` scope if email is missing in callback

### Debug Callback Flow
```typescript
// lib/auth.ts
export const auth = betterAuth({
  // ...
  onCallbackError: (error) => {
    console.error("🔐 Auth callback error:", error);
    // Log to monitoring service
  },
});
```

---

## 🗄️ Supabase + Drizzle Adapter Issues

| Error | Cause | Fix |
|-------|-------|-----|
| `relation "user" does not exist` | Migration not run | `pnpm drizzle-kit migrate` |
| `column "email_verified" does not exist` | Schema drift | Regenerate: `pnpm drizzle-kit generate` |
| `Unique violation on email` | Duplicate registration attempt | Catch `ZodError` or Drizzle unique constraint, show friendly message |
| `Connection timeout during auth` | Direct URL used in Vercel serverless | Switch to pooler `?pgbouncer=true` |

---

## 🛡️ Security & Session Best Practices

| Practice | Implementation |
|----------|---------------|
| **Rotate secrets** | Regenerate `BETTER_AUTH_SECRET` every 90 days, invalidate sessions |
| **Secure cookies** | `secure: true` in prod, `httpOnly: true`, `sameSite: "lax"` |
| **Limit session lifetime** | `expiresIn: 604800` (7 days), `updateAge: 86400` (1 day refresh) |
| **Validate on every request** | Middleware checks `auth.api.getSession()` before protected routes |
| **Log auth failures** | Track `401/403` in Vercel Analytics or Sentry for abuse detection |

---

## 🚨 Quick Auth Diagnostic Commands

```bash
# Check if auth endpoint responds
curl -I https://yourdomain.com/api/auth/session

# Clear local auth cookies (macOS/Linux)
curl -v -b "" https://yourdomain.com

# Test OAuth callback locally
# Use ngrok to expose localhost for provider verification
ngrok http 3000
```

> ❓ **Still stuck?** 
> - Enable debug mode: `DEBUG=better-auth:*` in `.env.local`
> - Check Supabase Auth logs for provider errors
> - Review [[Environment Variables Reference]] for auth-specific vars

---

*➡️ Next: Optimize load times in [[Performance Debugging]]*