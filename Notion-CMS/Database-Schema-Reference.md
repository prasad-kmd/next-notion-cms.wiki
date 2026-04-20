# 🗂️ Notion Database Schema Reference

This document defines the exact property structure required for all content databases in `next-notion-cms`. Following this schema ensures seamless data fetching, routing, SEO generation, and UI rendering.

> ⏱️ **Setup time**: ~20 minutes for all databases  
> 🔧 **Prerequisites**: Notion workspace + Internal Integration created

---

## 📐 Core Database Structure

All content databases (`Blog`, `Articles`, `Tutorials`, `Projects`, `Wiki`) share a **base schema** with type-specific extensions.

### 🔑 Base Properties (Required for All Types)

| Property Name | Type | Configuration | Purpose | Example |
|--------------|------|--------------|---------|---------|
| `Name` | Title | Default | Page title & H1 rendering | `Building a Notion CMS` |
| `Slug` | Text | Unique, required | URL routing (`/type/slug`) | `building-notion-cms` |
| `Status` | Select | `Published`, `Draft` | Content visibility & ISR inclusion | `Published` |
| `Date` | Date | Format: `YYYY-MM-DD` | Sorting, RSS, JSON-LD `datePublished` | `2026-04-20` |
| `Description` | Text | 150-160 chars recommended | Meta description, card preview, OpenGraph | `Step-by-step guide to...` |
| `Authors` | Relation | Linked to `Authors` DB | Attribution, profile pages, JSON-LD | `@prasad-kmd` |
| `Tags` | Multi-select | Freeform | Filtering, related content, internal search | `nextjs`, `notion`, `cms` |

### 🎯 Type-Specific Properties

| Content Type | Additional Properties | Usage |
|--------------|----------------------|-------|
| **Blog** | `Featured` (Checkbox), `Series` (Relation) | Highlight on homepage, group multi-part posts |
| **Articles** | `Reading Time` (Number), `Difficulty` (Select: `Beginner`/`Intermediate`/`Advanced`) | Reader expectations, filtering |
| **Tutorials** | `Prerequisites` (Text), `Estimated Time` (Number), `Code Repo` (URL) | Learning paths, project linking |
| **Projects** | `Live Demo` (URL), `Tech Stack` (Multi-select), `GitHub Repo` (URL) | Portfolio showcase, tech filtering |
| **Wiki** | `Category` (Select: `Reference`/`Guide`/`FAQ`), `Version` (Text) | Documentation hierarchy, version tracking |

> 💡 **Pro tip**: Keep property names **exactly** as specified. The fetcher uses exact string matching (`page.properties.Slug?.rich_text?.[0]?.plain_text`).

---

## 👥 Authors Database Schema

| Property | Type | Configuration | Purpose |
|----------|------|--------------|---------|
| `Name` | Title | Default | Display name on cards/profiles |
| `Slug` | Text | Unique | Profile URL (`/authors/slug`) |
| `Role` | Text | e.g., `Engineer`, `Writer` | Badge on author cards |
| `Biography` | Text | Short (280 chars max) | Tooltip & profile summary |
| `Avatar` | Files & media | 1 image max | Profile picture, OG fallback |
| `Status` | Select | `Published`, `Hidden` | Control visibility in author lists |
| `Twitter` | Text | Username only (no `@`) | Social link generation |
| `GitHub` | Text | Username only | GitHub profile link |
| `LinkedIn` | Text | Public profile slug | LinkedIn link |
| `Website` | URL | Full URL | Personal/portfolio site |

> ⚠️ **Critical**: The `Authors` DB must be shared with your integration, and every content page must link to at least one author. Missing authors cause rendering fallbacks.

---

## 🔗 Relation & Rollup Setup

### How to Configure Relations
1. In your content DB (e.g., `Blog`), add property → `Relation`
2. Search & select `Authors` database
3. ✅ Check `Show on Authors` (bi-directional)
4. Name: `Authors` (plural)

### Optional Rollups (Advanced)
If you want aggregated stats:
- `Total Posts` (Rollup on `Blog` → `Count all`)
- `Last Updated` (Rollup on `Blog` → `Date` → `Latest`)
- `Avg Reading Time` (Rollup on `Articles` → `Number` → `Average`)

> 💡 Rollups are optional and **not required** for the CMS to function. They're useful for dashboard metrics.

---

## 🆔 Finding Database IDs

Each Notion database has a unique 32-character ID used in API calls.

### Method 1: From URL
```
https://www.notion.so/workspace/abc123def456...?v=xyz
                          ↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑
                          Copy this segment
```

### Method 2: From Notion UI
1. Open database
2. Click `•••` → `Copy link to view`
3. Extract the ID before `?v=`

### Method 3: API Verification
```bash
curl -H "Authorization: Bearer $NOTION_AUTH_TOKEN" \
     -H "Notion-Version: 2022-06-28" \
     https://api.notion.com/v1/databases/YOUR_DB_ID
# ✅ 200 OK = Valid ID
# ❌ 404 = Invalid or unshared
```

---

## 📋 Environment Mapping

Your `.env.local` must map database IDs to content types:

```env
NOTION_BLOG_ID=your_blog_db_id
NOTION_ARTICLES_ID=your_articles_db_id
NOTION_TUTORIALS_ID=your_tutorials_db_id
NOTION_PROJECTS_ID=your_projects_db_id
NOTION_WIKI_ID=your_wiki_db_id
NOTION_AUTHORS_ID=your_authors_db_id
```

> 🔄 **ID rotation**: If you recreate a database, update `.env.local` and restart `pnpm dev`. The CMS does not auto-detect new IDs.

---

## 🚨 Schema Validation Checklist

Before going live, verify:

- [ ] All property names match **exactly** (case-sensitive)
- [ ] `Slug` property exists in every content DB
- [ ] `Status` has `Published` and `Draft` options
- [ ] `Authors` relation points to correct DB
- [ ] Each database is **shared** with the integration
- [ ] `.env.local` contains correct IDs for all 6 databases
- [ ] Test page exists in each DB with `Status = Published`

> 🔍 **Run schema validator** (if implemented in your repo):
> ```bash
> pnpm validate:schema
> # Outputs: ✅ All databases valid
> # or       ❌ Missing property 'Slug' in Articles
> ```

---

## 🛠️ Troubleshooting Schema Issues

| Symptom | Likely Cause | Fix |
|---------|-------------|-----|
| `Cannot read properties of undefined (reading 'rich_text')` | Missing or renamed property | Rename in Notion to exact expected name |
| `Database ID invalid` | DB not shared with integration | Go to DB → `•••` → Connections → Add integration |
| `No content appears` | All pages are `Draft` | Change at least one to `Published` |
| `Author card shows "Unknown"` | Broken relation or missing author | Verify relation links to published author |
| `Slug generates invalid URLs` | Spaces/special chars in slug | Use only lowercase, hyphens, numbers |

> ❓ **Still stuck?** Check [[Notion API Issues]] or open a [GitHub Issue](https://github.com/prasad-kmd/next-notion-cms/issues).

---

*➡️ Next: Learn when to use each content type in [[Content Types Guide]]*