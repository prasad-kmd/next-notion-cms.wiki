# 🔑 Environment Variables Reference

All configuration for `next-notion-cms` is managed via environment variables. This reference documents required, optional, and advanced variables, validation patterns, and secure management workflows.

> ⏱️ **Setup time**: ~10 minutes  
> 🔒 **Security**: Never commit `.env.local` to version control

---

## 📊 Variable Categories

### 🟢 Required (Core Functionality)
| Variable | Description | Example | Validation |
|----------|-------------|---------|------------|
| `NOTION_AUTH_TOKEN` | Notion Internal Integration token | `secret_xxx...` | `z.string().startsWith("secret_")` |
| `NOTION_BLOG_ID` | Blog database ID (32-char hex) | `a1b2c3d4...` | `z.string().length(32)` |
| `NOTION_ARTICLES_ID` | Articles database ID | `e5f6g7h8...` | `z.string().length(32)` |
| `NOTION_TUTORIALS_ID` | Tutorials database ID | `i9j0k1l2...` | `z.string().length(32)` |
| `NOTION_PROJECTS_ID` | Projects database ID | `m3n4o5p6...` | `z.string().length(32)` |
| `NOTION_WIKI_ID` | Wiki database ID | `q7r8s9t0...` | `z.string().length(32)` |
| `NOTION_AUTHORS_ID` | Authors database ID | `u1v2w3x4...` | `z.string().length(32)` |

### 🔐 Authentication & Database
| Variable | Description | Example | Notes |
|----------|-------------|---------|-------|
| `DATABASE_URL` | Supabase direct connection (migrations) | `postgresql://...` | Use for `drizzle-kit` |
| `DIRECT_URL` | Supabase pooler connection (runtime) | `postgresql://...?pgbouncer=true` | Used by Better Auth/Drizzle |
| `BETTER_AUTH_SECRET` | JWT/session signing key (32+ hex) | `a1b2c3d4...` | Generate via `crypto.randomBytes(32)` |
| `BETTER_AUTH_URL` | Base URL for auth callbacks | `http://localhost:3000` | Must match deployment URL exactly |

### 📬 Optional Features
| Variable | Description | Default | Purpose |
|----------|-------------|---------|---------|
| `TELEGRAM_TOKEN` | Bot token from @BotFather | `undefined` | Contact form submissions |
| `TELEGRAM_CHAT_ID` | Target chat/user ID | `undefined` | Where to deliver form messages |
| `NEXT_PUBLIC_SITE_URL` | Public site URL | `http://localhost:3000` | OG images, sitemaps, canonical URLs |
| `NEXT_PUBLIC_GA_ID` | Google Analytics 4 ID | `undefined` | Anonymous usage tracking |

### 🛠️ Advanced & Debug
| Variable | Description | Default | Use Case |
|----------|-------------|---------|----------|
| `NEXT_PUBLIC_DEBUG` | Enable verbose console logging | `false` | Local development troubleshooting |
| `NOTION_LOG_REQUESTS` | Log Notion API payloads | `false` | Debug block transformation |
| `ISR_REVALIDATE_SECONDS` | Cache duration for content | `3600` | Override default 1-hour ISR |
| `SHIKI_THEME` | Default code block theme | `github-dark` | `github-dark`, `vitesse-dark`, `tokyo-night` |

---

## 🔍 Validation Pattern (`lib/env.ts`)

All variables are validated at startup using Zod to prevent silent failures:

```typescript
import { z } from "zod";

const envSchema = z.object({
  NOTION_AUTH_TOKEN: z.string().startsWith("secret_"),
  NOTION_BLOG_ID: z.string().length(32),
  // ... other DB IDs
  DATABASE_URL: z.string().url(),
  BETTER_AUTH_SECRET: z.string().min(32),
  BETTER_AUTH_URL: z.string().url(),
});

export const env = envSchema.parse({
  NOTION_AUTH_TOKEN: process.env.NOTION_AUTH_TOKEN,
  // ...
});

if (process.env.NODE_ENV === "development") {
  console.log("✅ Environment validated successfully");
}
```

> 💡 **Fail-fast principle**: Invalid/missing variables crash the dev server with a clear error message instead of causing runtime bugs.

---

## 🔑 Generating Secure Values

### Better Auth Secret
```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

### Vercel Deployment Setup
1. Go to Project → **Settings** → **Environment Variables**
2. Add each variable with correct environment scope (`Development`, `Preview`, `Production`)
3. ✅ Redeploy to apply changes

> ⚠️ **Never use the same secret across environments**. Rotate secrets if compromised.

---

## 🛡️ Security Best Practices

| Practice | Implementation |
|----------|---------------|
| **Gitignore `.env*`** | Ensure `.env.local`, `.env.production` are in `.gitignore` |
| **Prefix client vars** | Only `NEXT_PUBLIC_*` are exposed to browser |
| **Rotate periodically** | Update Notion token & auth secret every 90 days |
| **Use Vercel Secrets** | Leverage `vercel env pull` for team sync |
| **Audit access** | Limit Notion integration to read-only where possible |

---

## 🚨 Troubleshooting Env Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| `ZodError: Invalid environment` | Missing/typo in `.env.local` | Check spelling, ensure no quotes around values |
| `Auth callback 404` | `BETTER_AUTH_URL` mismatch | Set to exact deployment URL (`https://...`) |
| `Database connection timeout` | Using direct URL in serverless | Switch to `DIRECT_URL` (pooler) |
| `Client component can't read secret` | Missing `NEXT_PUBLIC_` prefix | Server-only vars cannot be accessed in client |
| `Variables not updating after change` | Vercel caches env at build time | Trigger new deployment after adding/editing |

> ❓ **Still stuck?** Check [[Common Errors & Fixes]] or run `pnpm env:check` (if implemented).

---

*➡️ Next: Configure Next.js build behavior in [[Next.js Config Options]]*