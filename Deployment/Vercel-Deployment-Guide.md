# 🚀 Vercel Deployment Guide

Vercel is the recommended deployment platform for `next-notion-cms`. It provides zero-config Next.js optimization, Edge/Serverless functions, automatic ISR, preview deployments, and global CDN distribution.

> ⏱️ **Setup time**: ~10 minutes  
> 🔧 **Prerequisites**: Git repository, Vercel account, Supabase & Notion configured

---

## 📐 Deployment Architecture

```mermaid
graph LR
    A[GitHub Push] --> B[Vercel Build]
    B --> C{Branch?}
    C -->|main| D[Production Deploy]
    C -->|feature/*| E[Preview Deploy]
    D --> F[Vercel Edge Network]
    F --> G[Global Users]
    D --> H[ISR Revalidation]
    D --> I[Vercel Analytics]
```

---

## 📥 Step 1: Connect Repository

1. Log in to [Vercel Dashboard](https://vercel.com)
2. Click **Add New...** → **Project**
3. Import your GitHub repository
4. ✅ Vercel auto-detects Next.js 16 & configures build settings

---

## ⚙️ Step 2: Configure Environment Variables

Vercel isolates environment variables by deployment environment. Map your `.env.local` values:

| Variable | Scope | Notes |
|----------|-------|-------|
| `NOTION_AUTH_TOKEN` | All | Secret, never expose to client |
| `NOTION_*_ID` (6 vars) | All | Database IDs for content fetching |
| `DATABASE_URL` | Production/Preview | Supabase **direct** connection (migrations) |
| `DIRECT_URL` | All | Supabase **pooler** connection (runtime) |
| `BETTER_AUTH_SECRET` | All | 32+ char hex, rotate if leaked |
| `BETTER_AUTH_URL` | All | Must match `https://your-domain.com` |
| `TELEGRAM_TOKEN` | Optional | Contact form bot |
| `TELEGRAM_CHAT_ID` | Optional | Message destination |

> 💡 **Pro tip**: Use Vercel's `vercel env pull .env.local` CLI command to sync vars locally.

---

## 🛠️ Step 3: Build & Deploy Settings

Vercel auto-detects optimal settings. Verify in **Project Settings → Build & Development**:

| Setting | Value | Why |
|---------|-------|-----|
| **Framework Preset** | `Next.js` | Enables routing, ISR, image optimization |
| **Build Command** | `next build` | Default for App Router |
| **Output Directory** | `.next` | Standard Next.js output |
| **Install Command** | `pnpm install` | Matches local workflow |
| **Serverless Function Region** | `Closest to users` | Reduces latency for auth/DB calls |

✅ Click **Deploy**

---

## 🔍 Step 4: Post-Deployment Verification

| Check | How to Verify | Expected Result |
|-------|--------------|-----------------|
| **HTTPS** | Visit `https://your-project.vercel.app` | Valid SSL, HSTS header |
| **Content Loads** | Navigate to `/blog`, `/wiki` | Notion content renders |
| **Auth Flow** | Click Sign In → Register | Session cookie created |
| **ISR Working** | Edit Notion → Wait 60s → Refresh | Content updates automatically |
| **Analytics** | Vercel Dashboard → Analytics | Traffic & Web Vitals tracking |

---

## 📦 Preview Deployments

Every push to a non-`main` branch creates a **preview deployment**:
- Unique URL: `feature-branch-git-hash.vercel.app`
- Isolated environment & env vars
- Perfect for QA, stakeholder review, or testing Notion content changes
- Auto-deletes on branch merge/close

> 💡 **Workflow**: Open PR → Vercel posts preview link → Review → Merge → Auto-promote to production.

---

## 🚨 Troubleshooting Deployment Issues

| Symptom | Likely Cause | Fix |
|---------|-------------|-----|
| `Build failed: Module not found` | Missing dependency or wrong import path | Run `pnpm install`, verify `@/` aliases |
| `Runtime error: Invalid env` | Missing production env var | Add to Vercel Dashboard → Redeploy |
| `Database connection timeout` | Using direct URL in serverless | Switch to `DIRECT_URL` (pooler) |
| `ISR not revalidating` | Cache conflict or stale tag | Trigger manual revalidation API |
| `Auth callback 404` | `BETTER_AUTH_URL` mismatch | Update to exact Vercel domain |

> ❓ **Still stuck?** Check [[Common Errors & Fixes]] or view build logs in Vercel Dashboard → **Deployments → Logs**.

---

*➡️ Next: Point your custom domain in [[Custom Domain Setup]]*