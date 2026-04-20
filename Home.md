# ⚡ Next Notion CMS — Wiki

> A modern, high-performance technical documentation platform built with **Next.js 16**, **Tailwind CSS 4**, and **Notion as a Headless CMS**.

[![Next.js](https://img.shields.io/badge/Next.js-16-black?style=for-the-badge&logo=nextdotjs)](https://nextjs.org)
[![Notion](https://img.shields.io/badge/Notion-CMS-000000?style=for-the-badge&logo=notion)](https://notion.so)
[![Better Auth](https://img.shields.io/badge/Auth-Better%20Auth-4F46E5?style=for-the-badge)](https://better-auth.com)
[![License](https://img.shields.io/github/license/prasad-kmd/next-notion-cms?style=for-the-badge)](LICENSE)
![Static Badge](https://img.shields.io/badge/AI_Enhanced-WIKI-blue?style=for-the-badge&logo=githubcopilot&labelColor=black)
![Static Badge](https://img.shields.io/badge/Vibe_Code-WIKI-purple?style=for-the-badge&logo=googlejules&labelColor=black)

> [!CAUTION] This WIKI is a work in progress and is AI-generated. The documentation is incomplete and may contain errors. You've been warned !

---

## 🎯 I'm here to...

| If you are... | Start Here | Time |
|--------------|-----------|------|
| 🆕 **First-time user** | [[Quick Start Guide]] | ~15 min |
| 🔧 **Developer** | [[Project Structure Deep Dive]] | ~30 min |
| ✍️ **Content creator** | [[Content Types Guide]] | ~10 min |
| 🔐 **Setting up auth** | [[Better Auth Configuration]] | ~20 min |
| 🌐 **Deploying to production** | [[Vercel Deployment Guide]] | ~25 min |
| ❓ **Troubleshooting** | [[Common Errors & Fixes]] | Varies |

---

## 🌟 Platform Capabilities

### 📔 Content Management
- ✅ **Multi-type content**: Blog, Articles, Tutorials, Projects, Wiki pages
- ✅ **Notion-native editing**: Write once in Notion, publish everywhere
- ✅ **Rich media support**: Code blocks (Shiki), math (KaTeX), GitHub alerts, quizzes
- ✅ **Author system**: Multi-author support with profile pages & social links
- ✅ **SEO-ready**: Auto-generated metadata, JSON-LD, OpenGraph, sitemaps

### 🔐 Authentication & Data
- ✅ **Better Auth**: Secure, provider-agnostic authentication layer
- ✅ **Supabase + Drizzle**: PostgreSQL backend with type-safe ORM
- ✅ **OAuth providers**: Google, GitHub, + extensible architecture
- ✅ **User preferences**: Save reading progress, theme, dashboard settings

### ⚡ Performance & DX
- ✅ **ISR caching**: Content revalidates hourly without full rebuilds
- ✅ **Edge-ready**: Deploy globally with Vercel Edge Functions
- ✅ **Lazy loading**: Shiki, images, and heavy components load on-demand
- ✅ **TypeScript first**: Full end-to-end type safety

### 🛡️ Security
- ✅ **Zod validation**: Runtime type checking for all inputs
- ✅ **CSP headers**: Content Security Policy configured by default
- ✅ **Rate limiting**: API routes protected against abuse
- ✅ **Server-side secrets**: No sensitive data exposed to client

---

## 🗺️ System Architecture

```mermaid
graph TD
    subgraph Client["🌐 Client (Next.js App Router)"]
        A[App Router Pages] --> B[Server Components]
        A --> C[Client Components]
        B --> D[Notion API Fetcher]
        B --> E[Supabase via Drizzle]
    end

    subgraph Services["🔧 Backend Services"]
        D --> F[Notion CMS API]
        E --> G[Supabase PostgreSQL]
        H[Better Auth] --> G
        H --> I[OAuth Providers]
    end

    subgraph Deployment["🚀 Vercel Platform"]
        J[Edge Network] --> A
        K[ISR Revalidation] --> B
        L[Environment Variables] --> Services
    end

    style Client fill:#292929,stroke:#1976d2
    style Services fill:#5e5e5e,stroke:#388e3c
    style Deployment fill:#292929,stroke:#f57c00
```

> 💡 **Data Flow**: User request → Vercel Edge → Next.js Server Component → Notion/Supabase → Rendered HTML + Hydration

---

## 📦 Tech Stack Reference

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Framework** | Next.js 16 (App Router) | SSR, ISR, routing, optimization |
| **Styling** | Tailwind CSS 4 + `@tailwindcss/postcss` | Utility-first responsive design |
| **CMS** | Notion API + `@notionhq/client` | Headless content management |
| **Auth** | Better Auth + Supabase Adapter | Secure authentication & sessions |
| **Database** | Supabase PostgreSQL + Drizzle ORM | Type-safe data persistence |
| **Validation** | Zod + `env.ts` pattern | Runtime config & input validation |
| **Syntax Highlighting** | Shiki (lazy-loaded) | Beautiful code blocks with theme support |
| **Math Rendering** | KaTeX + `rehype-katex` | LaTeX equation rendering |
| **Markdown** | `@notionhq/client` + custom transformers | Notion blocks → React components |
| **Deployment** | Vercel (Edge + ISR) | Global CDN, auto-SSL, preview deployments |

---

## 🔄 Content Update Flow

```mermaid
sequenceDiagram
    participant Editor as ✍️ Content Editor (Notion)
    participant Notion as 📔 Notion API
    participant NextJS as ⚡ Next.js App
    participant Vercel as 🌐 Vercel CDN
    participant User as 👤 End User

    Editor->>Notion: Update page in Notion DB
    Notion-->>Editor: ✅ Saved
    NextJS->>Notion: Fetch content (ISR, hourly)
    Notion-->>NextJS: 📦 JSON response
    NextJS->>NextJS: Transform blocks → React
    NextJS->>Vercel: Generate static HTML + JSON
    Vercel-->>User: 🚀 Serve cached page
    Note right of Vercel: Revalidates every 3600s<br/>or on-demand via webhook
```

> 🔄 **Real-time updates?** Enable Notion webhooks + on-demand ISR for instant revalidation (see [[Custom Content Transformers]]).

---

## 🗂️ Wiki Navigation

### 🚀 Getting Started
- [[Prerequisites]] — What you need before you begin
- [[Installation]] — Clone, install, configure
- [[Quick Start Guide]] — From zero to local dev in 15 minutes
- [[First Content]] — Publish your first Notion-powered page

### 📔 Notion CMS
- [[Database Schema Reference]] — Property types, relations, examples
- [[Content Types Guide]] — Blog vs Articles vs Tutorials: when to use what
- [[Authors Database Setup]] — Configure multi-author support
- [[Notion Block Support]] — Which Notion blocks render how

### 🔐 Auth & Database
- [[Better Auth Configuration]] — Setup, providers, sessions
- [[Supabase Setup Guide]] — Project creation, connection strings
- [[Drizzle ORM Migrations]] — Schema design, versioning, sync
- [[User Preferences Sync]] — Save theme, reading progress, dashboard

### ⚙️ Configuration
- [[Environment Variables Reference]] — All `.env` variables documented
- [[Next.js Config Options]] — `next.config.ts` deep dive
- [[Tailwind Customization]] — Extend theme, add plugins, dark mode
- [[Security Headers & CSP]] — Harden your deployment

### 🎨 Frontend & Components
- [[Component Library]] — Reusable UI components with props docs
- [[Shiki Syntax Highlighting]] — Themes, languages, lazy loading
- [[KaTeX Math Rendering]] — Write LaTeX, render beautiful equations
- [[Interactive Quizzes Guide]] — Add knowledge checks to tutorials

### 🛠️ Development
- [[Project Structure Deep Dive]] — Where everything lives
- [[Adding New Features]] — Workflow for new routes, components, types
- [[Testing Strategy]] — Unit, integration, E2E testing approach
- [[Debugging Tips]] — Console, React DevTools, Notion API logs

### 🌐 Deployment
- [[Vercel Deployment Guide]] — One-click deploy, env vars, preview URLs
- [[Custom Domain Setup]] — DNS, SSL, redirect www → non-www
- [[ISR & Caching Strategy]] — Revalidation, stale-while-revalidate, webhooks
- [[Rollback Procedures]] — How to revert a bad deploy safely

### 🔍 Troubleshooting
- [[Common Errors & Fixes]] — "Database ID invalid", "Auth callback failed", etc.
- [[Notion API Issues]] — Rate limits, permissions, pagination
- [[Auth Flow Problems]] — OAuth redirect loops, session expiry
- [[Performance Debugging]] — Lighthouse, bundle analysis, waterfalls

### 📚 Advanced Topics
- [[Custom Content Transformers]] — Extend Notion block rendering
- [[Extending the Authors System]] — Add co-authors, guest posts, teams
- [[Adding New OAuth Providers]] — GitLab, LinkedIn, custom OIDC
- [[Custom Block Renderers]] — Build your own Notion → React components

### 🤝 Contributing
- [[Code Style Guide]] — ESLint, Prettier, commit conventions
- [[Pull Request Process]] — Branch naming, reviews, merge strategy
- [[Issue Reporting Template]] — How to file effective bug reports
- [[Documentation Guidelines]] — How to update this wiki

### 🔄 Changelog & Roadmap
- [[Version History]] — Semantic versioning, release notes
- [[Upcoming Features]] — What's next on the roadmap
- [[Breaking Changes]] — Migration guides for major updates

---

## 💬 Community & Support

- 🐛 **Bug Reports**: [GitHub Issues](https://github.com/prasad-kmd/next-notion-cms/issues)
- 💡 **Feature Requests**: Use the `enhancement` label on Issues
- 💬 **Discussions**: [GitHub Discussions](https://github.com/prasad-kmd/next-notion-cms/discussions)
- 📧 **Direct Contact**: Via the site's contact form (requires Telegram setup)

> 🙏 **Contributions welcome!** See [Contributing Guidelines](https://github.com/prasad-kmd/next-notion-cms/blob/main/CONTRIBUTING.md) to get started.

---

## 📜 License & Attribution

This project is open-source under the [AGPL-v3.0 License](https://github.com/prasad-kmd/next-notion-cms/blob/main/LICENSE). 

Built with ❤️ by [prasad-kmd](https://github.com/prasad-kmd) and contributors.

*Notion is a registered trademark of Notion Labs, Inc. This project is not affiliated with or endorsed by Notion.*

