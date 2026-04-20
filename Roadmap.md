# 🗺️ Project Roadmap

This document outlines the vision, upcoming features, and release timeline for `next-notion-cms`. Contributions and feedback are welcome—see [[Contributing Guidelines]] to get involved.

> 📅 **Last updated**: April 2026  
> 🔄 **Review cycle**: Quarterly (Q1, Q2, Q3, Q4)

---

## 🎯 Vision Statement

> Build the most developer-friendly, Notion-native CMS for technical content—combining the editing experience of Notion with the performance of Next.js and the flexibility of modern auth/database stacks.

**Core Principles**:
- ✍️ **Writer-first**: Notion as the single source of truth
- ⚡ **Performance-first**: ISR, edge caching, lazy loading by default
- 🔐 **Secure-by-default**: Zod validation, CSP headers, RLS policies
- 🧩 **Extensible**: Plugin architecture for blocks, auth providers, transformers
- 🤝 **Community-driven**: Open source, documented, contributor-friendly

---

## 📊 Current Version: v2.0 (Stable)

### ✅ Shipped Features
| Feature | Status | Version |
|---------|--------|---------|
| Notion CMS integration (Blog, Articles, Tutorials, Projects, Wiki) | ✅ Stable | v1.0 |
| Better Auth + Supabase authentication | ✅ Stable | v1.2 |
| Drizzle ORM + PostgreSQL schema | ✅ Stable | v1.2 |
| Shiki syntax highlighting + KaTeX math | ✅ Stable | v1.5 |
| Interactive quizzes & GitHub-style alerts | ✅ Stable | v1.5 |
| ISR caching + on-demand revalidation | ✅ Stable | v1.8 |
| Tailwind CSS 4 + OKLCH theming | ✅ Stable | v2.0 |
| Multi-author support + profile pages | ✅ Stable | v2.0 |

### 🐛 Known Limitations
| Limitation | Workaround | Planned Fix |
|------------|------------|-------------|
| Notion webhooks require external service (Zapier/Make) | Use ISR polling (1h) | Native webhook handler in v2.2 |
| No built-in analytics dashboard | Integrate Vercel Analytics / GA4 | Custom dashboard in v3.0 |
| Limited block support (partial for synced blocks) | Use fallback renderer | Expand transformer library in v2.3 |
| OAuth setup manual per provider | Follow [[OAuth Providers Setup]] | Admin UI for provider config in v2.5 |

---

## 🚀 Upcoming Releases

### 🟡 v2.1 (Q2 2026) — "Developer Experience"
| Feature | Description | Priority |
|---------|-------------|----------|
| 🔍 Full-text search | Algolia/Meilisearch integration for content discovery | High |
| 📱 PWA support | Offline reading, install prompt, manifest.json | Medium |
| 🧪 Playwright E2E suite | Automated critical path testing | High |
| 📦 Docker support | `docker-compose.yml` for local Supabase + app | Medium |
| 🎛️ Admin dashboard | Basic UI for managing authors, content status | Low |

### 🟢 v2.2 (Q3 2026) — "Content Creator Tools"
| Feature | Description | Priority |
|---------|-------------|----------|
| 🔄 Native Notion webhooks | Instant revalidation without polling | High |
| ✏️ In-Notion preview | "Preview on site" button via Notion button block | Medium |
| 📊 Content analytics | Page views, read time, engagement per post | Medium |
| 🌍 i18n framework | Next.js i18n routing + Notion multi-language support | Low |
| 🧩 Block marketplace | Community-contributed custom block renderers | Low |

### 🔵 v3.0 (Q4 2026) — "Enterprise Ready"
| Feature | Description | Priority |
|---------|-------------|----------|
| 🔐 SSO / OIDC support | Enterprise auth via custom provider | High |
| 🗂️ Content workflows | Draft → Review → Publish approval pipeline | High |
| 📦 Multi-tenant support | Isolated workspaces for teams/agencies | Medium |
| 🤖 AI assistant | Notion → content suggestions, SEO optimization | Experimental |
| 📈 Advanced analytics | Custom dashboard with filters, exports, alerts | Medium |

---

## 🧭 Long-Term Vision (2027+)

| Initiative | Goal | Status |
|------------|------|--------|
| 🌐 Federated content | Pull from multiple Notion workspaces | Research |
| 🧠 AI-powered summarization | Auto-generate excerpts, tags, related content | Exploratory |
| 📱 Mobile app | React Native companion for on-the-go editing | Concept |
| 🤝 Plugin API | Public API for third-party extensions | Design Phase |
| 🏢 Self-hosted option | Docker/K8s deployment for air-gapped environments | Backlog |

---

## 📅 Release Process

```mermaid
graph LR
    A[Feature Complete] --> B[Beta Release]
    B --> C[Community Testing]
    C --> D[RC + Docs Finalized]
    D --> E[Stable Release]
    E --> F[Deprecation Notices for Old Versions]
```

### Versioning Policy
- **Semantic Versioning** (`MAJOR.MINOR.PATCH`)
- **Breaking changes** → `MAJOR` bump + migration guide in [[Changelog]]
- **New features** → `MINOR` bump, backward compatible
- **Bug fixes** → `PATCH` bump

### Deprecation Timeline
| Version | End of Life | Notes |
|---------|-------------|-------|
| v1.x | Dec 31, 2026 | Security fixes only after Q3 2026 |
| v2.0 | TBD | Supported for 12 months after v3.0 release |

---

## 💡 How to Influence the Roadmap

1. **Vote on features**: React 👍 to [GitHub Discussions](https://github.com/prasad-kmd/next-notion-cms/discussions/categories/ideas)
2. **Submit RFCs**: Open a discussion with `[RFC]` prefix for major proposals
3. **Contribute code**: See [[Adding New Features]] for implementation guidelines
4. **Report pain points**: File issues with `enhancement` label + user impact description

> 🗳️ **Current top-voted requests**:
> 1. Full-text search (#42)
> 2. Native Notion webhooks (#38)
> 3. Admin dashboard UI (#51)

---

## 🚨 Roadmap Changes & Communication

- Major changes announced via:
  - GitHub Discussions → `Announcements` category
  - `@next-notion-cms` Twitter/X account (coming soon)
  - Email newsletter (opt-in via site footer)
- Breaking changes include:
  - `MIGRATION.md` guide in release notes
  - Deprecation warnings in console for 1 minor version
  - Wiki updates to [[Changelog]] and affected guides

---

*➡️ Have questions? Check [[FAQ]] or start a [[Discussion]](https://github.com/prasad-kmd/next-notion-cms/discussions)*