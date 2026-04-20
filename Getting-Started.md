# Getting Started

## Prerequisites
- Node.js 20+ recommended
- pnpm recommended

## Install
```bash
git clone https://github.com/prasad-kmd/next-notion-cms.git
cd next-notion-cms
pnpm install

# Create local data directory if missing
mkdir -p public/data
```

## Minimal setup (Notion CMS only)
1. Create a Notion integration + databases (see [[Notion CMS Setup|Notion-CMS-Setup]])
2. Create `.env.local` (you can copy from `.env.local.example`)
3. Add at least:
   - `NOTION_AUTH_TOKEN`
   - `NOTION_BLOG_ID`, `NOTION_ARTICLES_ID`, `NOTION_TUTORIALS_ID`,
     `NOTION_PROJECTS_ID`, `NOTION_WIKI_ID`, `NOTION_AUTHORS_ID`

## Run dev server
```bash
pnpm dev
```

Open:
- http://localhost:3000

## Useful commands
From `package.json`:
```bash
pnpm build
pnpm start
pnpm lint
pnpm db:push     # push Drizzle schema to DB (optional)
pnpm db:studio   # Drizzle Studio (optional)
```

## Content fallback behavior (important)
If Notion IDs are missing or Notion fetch fails, the app is designed to fall back to files under `content/`.