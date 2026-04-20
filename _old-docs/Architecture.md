# Architecture

## System diagram (Mermaid)
GitHub wikis support Mermaid diagrams, so this should render:

```mermaid
graph TD
  A[Next.js App] --> B[Notion CMS]
  A --> C[Local Markdown]
  A --> D[Vercel Edge Network]
  B --> E[Notion API]
  C --> F[File System]
  A --> G[Telegram API - Server-side]
```

## Content flow
1. Listing pages query Notion databases (Blog/Articles/etc.)
2. Individual pages render Notion blocks → Markdown → HTML
3. If Notion is misconfigured/unavailable, fallback content can be read from `content/`

## Project structure (high level)
- `app/` — Next.js routes, server actions, API
- `components/` — UI
- `content/` — fallback Markdown/HTML
- `lib/` — Notion client, transformers, env validation, config
- `types/` — shared TypeScript types