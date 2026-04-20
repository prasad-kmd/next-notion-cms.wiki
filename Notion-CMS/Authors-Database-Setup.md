# 👥 Authors Database Setup

The `Authors` database powers profile pages, attribution cards, social links, and JSON-LD author schema. Proper setup ensures consistent branding, SEO credits, and multi-author workflows.

> ⏱️ **Setup time**: ~10 minutes  
> 🔧 **Prerequisites**: Integration created, content databases ready

---

## 📐 Step 1: Create the Authors Database

1. In Notion, click **+ New** → **Database → Table**
2. Name it: `Authors`
3. Delete default properties (`Tags`, `Status` if present)
4. Add the following properties **exactly**:

| Property Name | Type | Configuration | Notes |
|--------------|------|--------------|-------|
| `Name` | Title | Default | Display name |
| `Slug` | Text | Unique | URL path (`/authors/john-doe`) |
| `Role` | Text | Freeform | e.g., `Lead Engineer`, `Technical Writer` |
| `Biography` | Text | 280 chars max | Appears in tooltips & profile summary |
| `Avatar` | Files & media | 1 image max | Square recommended, 400×400px |
| `Status` | Select | `Published`, `Hidden` | Controls visibility |
| `Twitter` | Text | Username only | No `@`, e.g., `prasad_kmd` |
| `GitHub` | Text | Username only | e.g., `prasad-kmd` |
| `LinkedIn` | Text | Public slug | e.g., `in/prasad-kmd` |
| `Website` | URL | Full URL | Portfolio, blog, or personal site |

---

## 🔗 Step 2: Relate to Content Databases

### For Each Content DB (`Blog`, `Articles`, etc.):
1. Open database → `+ Add a property`
2. Select `Relation`
3. Search & choose `Authors`
4. ✅ Check `Show on Authors`
5. Name it `Authors` (plural)
6. Save

### Verify Bi-Directional Linking:
- Open an author page → should show `Blog`, `Articles`, etc. as related databases
- Open a content page → should allow selecting 1+ authors

> 💡 **Multi-author support**: The relation supports multiple selections. Perfect for co-authored posts.

---

## 🖼️ Step 3: Author Avatar Guidelines

Notion proxies images for optimization, but follow these best practices:

| Aspect | Recommendation |
|--------|---------------|
| **Format** | PNG, WebP, or JPG |
| **Size** | 400×400px (square) |
| **Background** | Transparent or solid |
| **File size** | < 200KB for fast loading |
| **Alt text** | Set in Notion image block (e.g., `Photo of Jane Doe`) |

> ⚠️ **Avoid**: External image URLs, animated GIFs, low-resolution pics, or inconsistent aspect ratios.

---

## 🌐 Step 4: Profile Page Generation

The app auto-generates author profile pages at `/authors/[slug]`. Each includes:
- ✅ Author card with avatar & role
- ✅ Biography section
- ✅ Social links (auto-formatted icons)
- ✅ Published content list (filtered by author relation)
- ✅ JSON-LD `Person` schema for SEO

### Example Profile URL:
```
https://your-domain.com/authors/jane-smith
```

> 🔄 **Auto-sync**: Profile updates when Notion page is edited + ISR revalidates (~60s).

---

## 🧩 Step 5: Multi-Author Workflow

### Co-Authored Content:
1. In content page → `Authors` property → select 2+ authors
2. Primary author appears first in UI & JSON-LD
3. All authors get credit on profile pages

### Guest Authors:
- Create author record with `Status = Published`
- Set `Role = Guest Contributor`
- Add bio & social links
- Link to content → automatically credited

### Hidden Authors (Internal/Staff):
- Set `Status = Hidden`
- Still linkable for attribution
- Won't appear in `/authors` directory

---

## 📊 Author Directory (`/authors`)

Auto-generated index page showing:
- Grid of published authors
- Content count per author
- Filter by role/category (if implemented)
- Search by name

> 📝 **Customization**: Modify `app/authors/page.tsx` to add sorting, pagination, or featured authors.

---

## 🔍 Troubleshooting Author Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| Author card shows "Unknown" | Broken relation or missing author | Verify relation links to valid author |
| Social icons not rendering | Incorrect username format | Remove `@`, `https://`, trailing slashes |
| Avatar broken/missing | Invalid URL or unsupported format | Re-upload via Notion's native image block |
| Profile page 404 | Slug mismatch or `Status = Hidden` | Check slug matches URL, set `Published` |
| Multiple authors not showing | Relation not multi-select enabled | Ensure `Authors` relation allows multiple values |

> 💡 **Pro tip**: Use Notion's `Template` for authors to enforce consistent bio length, avatar size, and social format.

---

## 📈 SEO & JSON-LD Author Schema

Automatically generated for each content page:
```json
{
  "@type": "Person",
  "name": "Prasad KMD",
  "url": "https://your-domain.com/authors/prasad-kmd",
  "sameAs": [
    "https://twitter.com/prasad_kmd",
    "https://github.com/prasad-kmd",
    "https://linkedin.com/in/prasad-kmd"
  ],
  "jobTitle": "Full-Stack Engineer"
}
```

✅ **No manual work required** — populated from `Authors` DB properties.

---

*➡️ Next: Learn how Notion blocks render on your site in [[Notion Block Support]]*