# 🔄 Migration from Git-Based CMS

Moving from a Git-based CMS (e.g., MDX, Contentful headless MD, Forestry, Netlify CMS, or plain Markdown folders) to Notion unlocks real-time editing, visual authoring, and team collaboration. This guide provides a safe, structured migration path.

> ⏱️ **Time estimate**: 1–3 hours (depends on content volume)  
> 🎯 **Prerequisites**: Notion workspace ready, local dev environment running

---

## 📊 Why Migrate? Pros & Cons

| Aspect | Git-Based CMS | Notion CMS |
|--------|--------------|------------|
| **Editing** | Code editor, PR workflow | Visual, WYSIWYG, real-time |
| **Team Collaboration** | Merge conflicts, review bottlenecks | Live comments, @mentions, roles |
| **Media Handling** | Manual optimization, CDN setup | Auto-proxied, lazy-loaded, optimized |
| **Version Control** | Git history, branching | Notion page history (no branch logic) |
| **Developer Control** | Full TS/JS/MDX freedom | Block-limited, transformer-dependent |
| **Best For** | Dev-heavy teams, strict CI/CD | Content creators, rapid iteration, portfolios |

> 💡 **Hybrid approach**: Keep critical config/docs in Git, move publishing content to Notion.

---

## 🗺️ Migration Pipeline

```mermaid
graph LR
    A[Export Markdown/MDX] --> B[Parse Frontmatter]
    B --> C[Map to Notion Schema]
    C --> D[Create Pages via API/UI]
    D --> E[Migrate Assets]
    E --> F[Update Slugs & Redirects]
    F --> G[Validate & Test]
    G --> H[Deploy & Monitor]
```

---

## 📥 Step 1: Export Existing Content

### Option A: Git Repository (Markdown/MDX)
```bash
# Find all content files
find src/content -name "*.md" -o -name "*.mdx"

# Export metadata
grep -r "^title:" src/content/
grep -r "^date:" src/content/
```

### Option B: Headless CMS (Contentful, Sanity, etc.)
- Use native export tools or API scripts
- Export to JSON/CSV first, then map to Notion schema

> 💡 **Pro tip**: Create a `migration/` folder in your repo to track progress.

---

## 🔗 Step 2: Map Frontmatter to Notion Properties

| Frontmatter Key | Notion Property | Transformation |
|----------------|----------------|----------------|
| `title` | `Name` | Direct copy |
| `slug` | `Slug` | Direct copy (validate format) |
| `date` / `publishedAt` | `Date` | Convert to `YYYY-MM-DD` |
| `description` / `excerpt` | `Description` | Truncate to 160 chars if needed |
| `tags` / `categories` | `Tags` / `Categories` | Split commas, multi-select |
| `author` / `authors` | `Authors` | Match by name/email → link to DB |
| `draft` | `Status` | `true` → `Draft`, `false` → `Published` |
| `readingTime` | (Optional) | Calculate or ignore |

### Example Mapping Script (Node.js)
```typescript
// migration/map-frontmatter.ts
import fs from 'fs';
import matter from 'gray-matter';

const file = fs.readFileSync('src/content/blog/old-post.md', 'utf8');
const { data, content } = matter(file);

console.log({
  Name: data.title,
  Slug: data.slug,
  Date: new Date(data.date).toISOString().split('T')[0],
  Description: data.description?.slice(0, 160),
  Status: data.draft ? 'Draft' : 'Published',
  Content: content
});
```

---

## 📤 Step 3: Import to Notion

### Method 1: Manual Copy-Paste (Recommended for <50 pages)
1. Create page in correct Notion DB
2. Fill properties from mapped frontmatter
3. Paste content into body (Notion auto-parses Markdown)
4. Set `Status = Draft` initially
5. Review & publish later

### Method 2: Notion API Script (For 50+ pages)
```typescript
// migration/import-to-notion.ts
import { Client } from '@notionhq/client';
import matter from 'gray-matter';

const notion = new Client({ auth: process.env.NOTION_AUTH_TOKEN });

async function importPost(file: string) {
  const { data, content } = matter(fs.readFileSync(file, 'utf8'));
  
  await notion.pages.create({
    parent: { database_id: process.env.NOTION_BLOG_ID! },
    properties: {
      Name: { title: [{ text: { content: data.title } }] },
      Slug: { rich_text: [{ text: { content: data.slug } }] },
      Date: { date: { start: new Date(data.date).toISOString().split('T')[0] } },
      Status: { select: { name: data.draft ? 'Draft' : 'Published' } }
    },
    children: [
      {
        object: 'block',
        type: 'paragraph',
        paragraph: { rich_text: [{ text: { content: content } }] }
      }
    ]
  });
}
```

> ⚠️ **API limits**: Notion allows 3 req/s free tier. Use `p-limit` or batching for bulk imports.

---

## 🖼️ Step 4: Migrate Assets & Media

| Asset Type | Git Location | Notion Location | Action |
|------------|--------------|----------------|--------|
| Images | `/public/images/` | Notion native image block | Re-upload via drag/drop |
| PDFs | `/public/docs/` | Notion PDF block | Re-upload |
| Videos | External links | Notion embed/video block | Update URL |
| Icons/SVGs | Component library | Keep in Git | No migration needed |

### Auto-Optimization Pipeline
1. Notion proxies images → `next/image` optimizes
2. Lazy loading + blur placeholders auto-applied
3. WebP conversion handled by Vercel CDN
4. Alt text preserved from Markdown `![alt](url)`

> 💡 **Pro tip**: Rename images to descriptive, lowercase, hyphenated names before uploading (e.g., `architecture-diagram-v2.png`).

---

## 🔗 Step 5: Preserve URLs & Redirects

### Slug Validation
- Ensure all slugs match `^[a-z0-9-]+$`
- Remove dates, stop words, or duplicates
- Test routing locally: `/blog/[slug]`

### Redirect Mapping
Create `next.config.ts` redirects:
```typescript
export default {
  async redirects() {
    return [
      { source: '/old-blog/:slug', destination: '/blog/:slug', permanent: true },
      { source: '/posts/:slug', destination: '/articles/:slug', permanent: true },
    ];
  }
};
```

> 🌐 **SEO impact**: 301 redirects preserve link equity, prevent 404s, maintain rankings.

---

## 🧪 Step 6: Validate & Test

### Pre-Launch Checklist
- [ ] All properties mapped correctly
- [ ] Content renders without broken blocks
- [ ] Images load, alt text preserved
- [ ] Slugs match expected URLs
- [ ] Internal links resolve
- [ ] SEO meta tags generate correctly
- [ ] JSON-LD schema valid (Rich Results Test)
- [ ] Redirects work (check `curl -I /old-url`)
- [ ] ISR updates within 60s

### Automated Validation
```bash
# Test all slugs
for slug in $(cat slugs.txt); do
  curl -s -o /dev/null -w "%{http_code}" https://localhost:3000/blog/$slug
done

# Check for broken links
pnpm dlx linkinator http://localhost:3000
```

---

## 🔄 Step 7: Deploy & Monitor

1. Push redirects & config to `main`
2. Deploy to Vercel
3. Verify production URLs
4. Monitor 404s in Vercel Analytics / Google Search Console
5. Set up webhook for on-demand revalidation (optional)
6. Announce migration to stakeholders

### Rollback Plan
If issues arise:
1. Keep Git content as backup
2. Revert to old routing temporarily
3. Fix Notion schema/content
4. Re-deploy after validation

> 📈 **Post-migration metrics to track**: Page load time, bounce rate, content update frequency, editor satisfaction.

---

## 🚨 Common Migration Pitfalls

| Pitfall | Impact | Prevention |
|---------|--------|------------|
| Unmapped frontmatter keys | Missing metadata in UI | Audit schema before import |
| Broken internal links | 404s, poor UX | Use link checker, update paths |
| Image 404s | Poor Lighthouse score | Re-upload via Notion, not external URLs |
| Duplicate slugs | Routing collisions | Validate uniqueness before publish |
| Mixed `Status` values | Drafts appearing live | Filter `Published` in fetcher |
| Forgetting redirects | SEO loss | Map old URLs → new URLs with 301 |

---

## 📦 Migration Template Repository

Use this structure to track progress:
```
migration/
├── README.md              # Team instructions
├── mapping.csv            # Frontmatter → Notion property map
├── slugs.txt              # All new slugs (validated)
├── redirects.json         # Old → new URL mappings
├── assets/                # Optimized images ready for upload
└── logs/                  # Import success/failure logs
```

> 💡 **Pro tip**: Run migration in batches (10–20 posts at a time) to catch issues early.

---

*➡️ Next: Optimize content delivery in [[ISR & Caching Strategy]] or customize rendering in [[Custom Block Renderers]]*