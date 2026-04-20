# Notion CMS Setup

This project uses Notion databases as the source for:
- Blog
- Articles
- Tutorials
- Projects
- Wiki
- Authors

## 1) Create a Notion integration
- Go to Notion → Settings → My integrations
- Create an integration and copy the **Internal Integration Token**
  - This becomes `NOTION_AUTH_TOKEN`

## 2) Create databases
Create databases in Notion for:
- Blog, Articles, Tutorials, Projects, Wiki, Authors

### Required schema (Blog/Articles/Tutorials/Projects/Wiki)
Properties:
- **Name (Title)** (Title)
- **Slug** (Text) — used in URLs
- **Authors** (Relation → Authors database)
- **Date** (Date)
- **Status** (Select: Published / Draft)
- **Description** (Text)
- **Tags** (Multi-select)
- **Categories** (Select)
Optional:
- **AIAssisted** (Checkbox)
- **Technical** (Multi-select)

### Required schema (Authors database)
Properties:
- **Name (Title)** (Title)
- **Slug** (Text)
- **Role** (Text)
- **Biography** (Text)
- **avatar** (Files & media)
- **twitter** (Text)
- **GitHub** (Text)
- **linkedin** (Text)
- **Status** (Select: Published / Draft)

## 3) Share each database with the integration
For each database:
- “…” menu → “Connect to” → select your integration

## 4) Get database IDs
Database ID is in the URL:
`https://www.notion.so/<workspace>/<DATABASE_ID>?v=...`

Put these in `.env.local`:
- `NOTION_BLOG_ID`, `NOTION_ARTICLES_ID`, `NOTION_TUTORIALS_ID`,
  `NOTION_PROJECTS_ID`, `NOTION_WIKI_ID`, `NOTION_AUTHORS_ID`

## Publishing rules (common gotchas)
- Only items with **Status = Published** should appear on the site.
- `Slug` must be unique per content type.

## Caching / ISR behavior (important)
This app is optimized to reduce Notion/API load:
- Notion responses cached for ~1 hour
- Pages use ISR revalidation (~1 hour)
- New pages can be generated on first visit (“dynamic params” behavior)

If you need an immediate update on production, trigger a manual redeploy.

## Rendering pipeline (high-level)
Notion blocks → Markdown (notion-to-md) → rendered as HTML via the existing renderer.