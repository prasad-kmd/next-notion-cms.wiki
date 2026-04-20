# ❓ Frequently Asked Questions

Quick answers to common questions about `next-notion-cms`. Can't find what you need? Search [[Troubleshooting]] or start a [GitHub Discussion](https://github.com/prasad-kmd/next-notion-cms/discussions).

> 🔍 **Tip**: Use `Ctrl+F` (or `Cmd+F`) to search this page.

---

## 🚀 Getting Started

### Q: Do I need a paid Notion plan?
**A**: No! The free Notion plan works perfectly. You only need:
- A Notion account
- An Internal Integration (free)
- Databases shared with the integration

Paid plans unlock team collaboration features, but aren't required for the CMS.

### Q: Can I use this without Supabase?
**A**: Currently, **no**. Better Auth requires a database adapter, and we've standardized on Supabase + Drizzle for type safety and ease of use. Future versions may support additional adapters.

### Q: How long does setup take?
**A**: 
- ⏱️ **Basic setup** (local dev + sample content): ~30 minutes
- ⏱️ **Production deploy** (Vercel + custom domain): ~15 minutes additional
- ⏱️ **Full customization** (theming, auth providers, blocks): 1-3 hours

See [[Quick Start Guide]] for a step-by-step walkthrough.

### Q: Is this suitable for a production blog?
**A**: ✅ Yes! The project is built with production in mind:
- ISR caching for fast, scalable content delivery
- Security headers, CSP, and Zod validation
- Vercel-optimized build configuration
- Type-safe data fetching and rendering

Many users run personal blogs, company docs, and portfolio sites on this stack.

---

## 📔 Notion CMS

### Q: What happens if I change a Notion database schema?
**A**: The CMS validates required properties at runtime via Zod. If a required property is missing or renamed:
1. Dev server crashes with a clear error message
2. Production returns a 500 error (with logging)
3. Fix: Update the database in Notion to match [[Database Schema Reference]], or update the transformer in code.

> 💡 **Pro tip**: Test schema changes in a staging Notion workspace first.

### Q: Can I use multiple Notion workspaces?
**A**: Not natively in v2.0, but you can:
- Use a single workspace with multiple databases (recommended)
- Fork the repo and run multiple instances with different `NOTION_AUTH_TOKEN` values
- Wait for v3.0's multi-tenant support (see [[Roadmap]])

### Q: How do I migrate existing Markdown content?
**A**: Follow [[Migration from Git-Based CMS]] for a step-by-step guide. Key steps:
1. Export frontmatter + content
2. Map to Notion properties
3. Import via script or manual copy-paste
4. Set up redirects for old URLs

### Q: Why isn't my content updating after editing in Notion?
**A**: ISR revalidates every 1 hour by default. To see changes faster:
- Trigger manual revalidation: `curl -X POST "https://yoursite.com/api/revalidate?secret=...&path=/blog/slug"`
- Enable Notion webhooks (see [[ISR & Caching Strategy]])
- For local dev: Restart `pnpm dev` to bypass cache

---

## 🔐 Authentication & Security

### Q: Can users register without OAuth?
**A**: Yes! Email/password registration is enabled by default via Better Auth. OAuth providers (Google, GitHub, etc.) are optional additions.

### Q: How are passwords stored?
**A**: Better Auth hashes passwords with Argon2 before storing in Supabase. Raw passwords are never logged, transmitted, or accessible.

### Q: Is my content secure from unauthorized edits?
**A**: ✅ Yes. The Notion integration token has **read-only** permissions by default. Content editing happens entirely in Notion—your site only fetches published content.

> 🔐 **Best practice**: Rotate your `NOTION_AUTH_TOKEN` every 90 days via [Notion Integrations](https://www.notion.so/my-integrations).

### Q: How do I add rate limiting to API routes?
**A**: Use Vercel's built-in rate limiting or add a middleware:
```typescript
// lib/rate-limit.ts
import { Ratelimit } from "@upstash/ratelimit";
import { Redis } from "@upstash/redis";

export const rateLimit = new Ratelimit({
  redis: Redis.fromEnv(),
  limiter: Ratelimit.slidingWindow(10, "10 s"), // 10 requests per 10s
});
```

---

## 🎨 Design & Customization

### Q: How do I change the color scheme?
**A**: Edit `app/globals.css` and update the `@theme` block:
```css
@theme {
  --color-primary: oklch(0.6 0.25 260); /* New blue */
  --color-background: oklch(0.98 0 0);   /* Light mode bg */
}
```
Dark mode auto-adjusts via `@media (prefers-color-scheme: dark)`.

See [[Tailwind Customization]] and [[Design System & Theming]] for advanced theming.

### Q: Can I use my own fonts?
**A**: Yes! Use `next/font` for optimization:
```tsx
import { Inter, Fira_Code } from "next/font/google";

const inter = Inter({ subsets: ["latin"], variable: "--font-sans" });
const fira = Fira_Code({ subsets: ["latin"], variable: "--font-mono" });

// In layout.tsx:
<html className={`${inter.variable} ${fira.variable}`}>
```

### Q: How do I add a new page to the navigation?
**A**: 
1. Create the route: `app/my-page/page.tsx`
2. Add to header: `components/layout/header.tsx`
3. Update sitemap: `app/sitemap.ts`
4. (Optional) Add to wiki: [[Home]] quick links

---

## 🌐 Deployment & Performance

### Q: Can I deploy to platforms other than Vercel?
**A**: Yes! The project is framework-agnostic. For other platforms:
- **Netlify**: Use `next-on-netlify` adapter
- **Cloudflare Pages**: Use `@cloudflare/next-on-pages`
- **Self-hosted**: `pnpm build && pnpm start` with Node 20+

> ⚠️ Vercel is recommended for zero-config ISR, edge functions, and analytics.

### Q: Why is my Lighthouse score low?
**A**: Common fixes:
- ✅ Add `priority` to LCP images
- ✅ Preload critical fonts with `next/font`
- ✅ Defer non-essential JS with `dynamic()`
- ✅ Ensure all images have `width`/`height` to prevent CLS
- ✅ Run `pnpm analyze` to identify bundle bloat

See [[Performance Optimization]] for a full checklist.

### Q: How do I enable analytics?
**A**: 
1. Add `NEXT_PUBLIC_GA_ID` to `.env.local`
2. Install `@vercel/analytics` or `web-vitals`
3. Wrap root layout with `<Analytics />` component
4. View data in Vercel Dashboard → Analytics

---

## 🤝 Contributing & Support

### Q: How do I report a bug?
**A**: 
1. Search existing [issues](https://github.com/prasad-kmd/next-notion-cms/issues)
2. If not found, open a new issue using the [[Issue Reporting Template]]
3. Include: OS, Node/pnpm versions, steps to reproduce, error logs

### Q: Can I contribute without coding?
**A**: Absolutely! We welcome:
- 📝 Documentation improvements
- 🎨 Design suggestions
- 🧪 Testing on different devices/browsers
- 💬 Community support in Discussions

See [[Contributing Guidelines]] for all ways to help.

### Q: Is there a Discord/Slack community?
**A**: Not yet—but we're planning one for v2.2! In the meantime:
- Use [GitHub Discussions](https://github.com/prasad-kmd/next-notion-cms/discussions) for Q&A
- Tag `@prasad-kmd` in issues for maintainer attention
- Check [[Troubleshooting]] for common fixes

---

## 🔍 Still Stuck?

1. Search this FAQ + [[Troubleshooting]] wiki pages
2. Run diagnostics:
   ```bash
   pnpm typecheck && pnpm lint && pnpm test
   ```
3. Open a [GitHub Discussion](https://github.com/prasad-kmd/next-notion-cms/discussions) with:
   - What you're trying to do
   - What you've tried
   - Error messages or unexpected behavior

> 💬 **We're here to help!** The community and maintainers monitor issues and discussions regularly.

---

*➡️ Explore technical terms in [[Glossary]] or review recent changes in [[Changelog]]*