# ✍️ Creating Your First Production Content

> **Goal**: Learn best practices for creating high-quality, SEO-optimized content in Notion that renders beautifully on your site.

This guide covers:
- 📐 Content structure & metadata
- 🎨 Rich media: code, math, images, quizzes
- 🔍 SEO optimization in Notion
- 🔄 Publishing workflow (Draft → Published)
- ♿ Accessibility considerations

> ⏱️ **Time estimate**: 20 minutes  
> 🎯 **Prerequisites**: Completed [[Quick Start Guide]]

---

## 📐 Step 1: Plan Your Content Structure

### 1.1 Choose the Right Content Type
| Type | Best For | URL Pattern | Example |
|------|----------|-------------|---------|
| **Blog** | Short updates, news, opinions | `/blog/slug` | "Q2 Engineering Update" |
| **Articles** | Long-form technical deep dives | `/articles/slug` | "Understanding React Server Components" |
| **Tutorials** | Step-by-step guides with code | `/tutorials/slug` | "Build a Notion CMS in 30 Minutes" |
| **Projects** | Portfolio pieces, case studies | `/projects/slug` | "Real-time Analytics Dashboard" |
| **Wiki** | Reference docs, glossaries, FAQs | `/wiki/slug` | "API Authentication Patterns" |

> 💡 **Tip**: Use `Tutorials` for "how-to" content with code; use `Articles` for conceptual explanations.

### 1.2 Draft Your Metadata in Notion
Before writing content, fill these **critical properties**:

| Property | Why It Matters | Best Practice |
|----------|---------------|---------------|
| `Name` | Page title + H1 | Keep under 60 chars for SEO |
| `Slug` | URL path | Use kebab-case: `my-awesome-post` |
| `Description` | Meta description + card preview | 150-160 chars; include primary keyword |
| `Tags` | Filtering + related content | 3-5 specific tags: `nextjs`, `notion`, `cms` |
| `Categories` | High-level organization | Use sparingly: `Tutorial`, `Guide`, `Reference` |
| `Authors` | Attribution + author pages | Link to published author records |
| `Date` | Sorting + RSS feeds | Set to intended publish date |
| `Status` | Workflow control | Start with `Draft`, switch to `Published` when ready |

> 📝 **Example**:
> ```
> Name: Building a Notion-Powered CMS with Next.js 16
> Slug: building-notion-cms-nextjs-16
> Description: Step-by-step guide to creating a high-performance documentation site using Notion as a headless CMS, with ISR caching and Better Auth.
> Tags: nextjs, notion, cms, tutorial, typescript
> Categories: Tutorial
> Authors: @prasad-kmd
> Date: 2026-04-20
> Status: Draft
> ```

---

## 🎨 Step 2: Write Rich, Engaging Content

### 2.1 Use Supported Notion Blocks Effectively
Your content transforms Notion blocks → React components. Here's what works best:

#### ✅ Code Blocks (Shiki)
````markdown
```ts
// lib/content/notion.ts
export async function getPageBySlug(slug: string) {
  const response = await notion.databases.query({
    database_id: env.NOTION_BLOG_ID,
    filter: {
      property: 'Slug',
      rich_text: { equals: slug }
    }
  });
  return response.results[0] as PageObjectResponse;
}
```
````

> 💡 **Pro tips**:
> - Always specify language (`ts`, `py`, `sh`, `json`) for syntax highlighting
> - Use `// comments` or `# comments` for clarity
> - Keep lines under 80 chars for mobile readability

#### ✅ Math Equations (KaTeX)
```markdown
Inline math: The probability is $P(X) = \frac{1}{\sigma\sqrt{2\pi}} e^{-\frac{(x-\mu)^2}{2\sigma^2}}$

Block equation:
$$
\mathcal{L}(\theta) = \sum_{i=1}^n \log p(y_i \mid x_i, \theta)
$$
```

✅ Renders with proper LaTeX formatting, responsive sizing, and dark mode support.

#### ✅ GitHub-Style Alerts
```markdown
> [!NOTE]
> This feature requires Notion API v2024-04-01

> [!TIP]
> Use `pnpm dev` for local development with hot reload

> [!WARNING]
> Never commit `.env.local` to version control

> [!CAUTION]
> ISR revalidation has a 1-hour default cache — plan accordingly
```

✅ Transforms to styled callouts with icons and semantic HTML.

#### ✅ Interactive Quizzes (Tutorial Enhancement)
```markdown
> [!QUIZ question="What does ISR stand for?"]
> - [ ] Incremental Static Regeneration ✅
> - [ ] Integrated Server Rendering
> - [ ] Instant Site Reload
> 
> > [!ANSWER]
> > **Incremental Static Regeneration** allows updating static content after build without rebuilding the entire site.
```

✅ Renders as an interactive, accessible quiz with instant feedback.

### 2.2 Image Handling Best Practices
Notion images are proxied for optimization:

```markdown
![Architecture Diagram](https://notion.so/image.png)
```

✅ **Automatic enhancements**:
- Lazy loading with blur-up placeholder
- Responsive `srcset` for different screen sizes
- WebP conversion where supported
- Alt text enforced for accessibility

> ⚠️ **Avoid**: Embedding images via external URLs — use Notion's native image block for optimization.

### 2.3 Internal Linking Strategy
Link to other content in your workspace:

```markdown
For authentication setup, see [[Better Auth Configuration]].

Related tutorial: [Building a Notion CMS](/tutorials/building-notion-cms)
```

✅ **Benefits**:
- Improves SEO via internal link graph
- Helps readers discover related content
- Enables automatic "Related Posts" sections

> 💡 **Pro tip**: Use relative paths (`/tutorials/slug`) for site links; use `[[Wiki Page]]` syntax for wiki cross-references.

---

## 🔍 Step 3: Optimize for SEO & Discoverability

### 3.1 Metadata Checklist in Notion
Before publishing, verify:

- [ ] `Name` is compelling and keyword-rich (under 60 chars)
- [ ] `Description` summarizes value proposition (150-160 chars)
- [ ] `Slug` is clean, readable, and keyword-inclusive
- [ ] `Tags` include 1-2 primary keywords + 2-3 secondary
- [ ] First paragraph contains primary keyword naturally
- [ ] Images have descriptive `alt` text in Notion
- [ ] Content uses proper heading hierarchy (H2 → H3 → H4)

### 3.2 Structured Data (Auto-Generated)
Your site automatically adds JSON-LD schema:

```json
{
  "@context": "https://schema.org",
  "@type": "TechArticle",
  "headline": "Building a Notion-Powered CMS with Next.js 16",
  "description": "Step-by-step guide to creating...",
  "author": { "@type": "Person", "name": "Prasad KMD" },
  "datePublished": "2026-04-20",
  "inLanguage": "en-US",
  "codeRepository": "https://github.com/prasad-kmd/next-notion-cms"
}
```

✅ **No action needed** — populated from Notion properties automatically.

### 3.3 Social Preview Optimization
When shared on Twitter/LinkedIn:

- ✅ OpenGraph image auto-generated from first image or default
- ✅ Title + description pulled from Notion properties
- ✅ Site name and author attribution included

> 🎨 **Custom OG image?** Add an `OGImage` Files property to your database (advanced).

---

## 🔄 Step 4: Publishing Workflow

### 4.1 Draft → Review → Publish
1. **Create in `Draft` status**: Work privately in Notion
2. **Share preview link** with reviewers (Notion's native sharing)
3. **Incorporate feedback** directly in Notion
4. **Switch `Status` to `Published`**:
   - ✅ Content appears on site within ~60 seconds (ISR)
   - ✅ Added to sitemap.xml
   - ✅ Included in RSS feed (if enabled)

### 4.2 Updating Published Content
1. Edit the Notion page
2. Save changes
3. ✅ Site updates automatically within 1 hour (ISR revalidation)

> ⚡ **Need instant updates?** 
> - Enable Notion webhooks + on-demand revalidation (see [[ISR & Caching Strategy]])
> - Or manually trigger: `curl -X POST https://yoursite.com/api/revalidate?secret=...&path=/blog/slug`

### 4.3 Unpublishing / Archiving
1. Change `Status` to `Draft`
2. ✅ Page returns 404 (not indexed)
3. ✅ Removed from sitemap and RSS
4. ✅ Existing links show "Content not found" (configurable)

> 💡 **Soft delete?** Add an `Archived` checkbox property for reversible unpublishing.

---

## ♿ Step 5: Accessibility & Inclusivity Checks

### 5.1 Content-Level Accessibility
- ✅ **Headings**: Use Notion's heading blocks (H1/H2/H3) — not bold text
- ✅ **Lists**: Use native bullet/numbered lists — not manual dashes
- ✅ **Links**: Descriptive link text ("Read the Next.js docs" vs "click here")
- ✅ **Images**: Always add alt text in Notion's image block
- ✅ **Code**: Include comments and context for screen readers

### 5.2 Auto-Enhancements (No Action Needed)
Your site automatically:
- Adds `skip to content` link
- Ensures sufficient color contrast (Tailwind's accessible palette)
- Supports keyboard navigation for interactive elements
- Adds ARIA labels to code copy buttons
- Provides focus indicators for all interactive elements

> 🧪 **Test yourself**: 
> - Navigate with `Tab` key — is focus visible?
> - Use browser's accessibility inspector (Chrome DevTools → Lighthouse)
> - Try screen reader (VoiceOver, NVDA) for critical flows

---

## 🧪 Step 6: Preview & Validate

### 6.1 Local Preview
1. Ensure `Status = Published` in Notion
2. Wait ~60 seconds for ISR revalidation
3. Visit `http://localhost:3000/[type]/[slug]`
4. ✅ Verify:
   - Content renders correctly
   - Code blocks highlighted
   - Math equations formatted
   - Author card appears (if linked)
   - Meta tags in `<head>` (view page source)

### 6.2 SEO Validation Tools
- 🔍 **Google Rich Results Test**: [search.google.com/test/rich-results](https://search.google.com/test/rich-results)
- 📱 **Mobile-Friendly Test**: [search.google.com/test/mobile-friendly](https://search.google.com/test/mobile-friendly)
- ♿ **Lighthouse Audit**: Chrome DevTools → Lighthouse → Run audit

### 6.3 Social Preview Checkers
- 🐦 **Twitter Card Validator**: [cards-dev.twitter.com](https://cards-dev.twitter.com/validator)
- 💼 **LinkedIn Post Inspector**: [linkedin.com/post-inspector](https://www.linkedin.com/post-inspector/)

> 💡 **Pro tip**: Share your local URL via ngrok for external preview testing:
> ```bash
> pnpm install -g ngrok
> ngrok http 3000
> # Use the https:// URL for social preview testing
> ```

---

## 🎯 First Content Checklist

- [ ] Chose appropriate content type (Blog/Article/Tutorial/etc.)
- [ ] Filled all critical metadata properties in Notion
- [ ] Used supported blocks: code, math, alerts, quizzes
- [ ] Added descriptive alt text to images
- [ ] Structured content with proper heading hierarchy
- [ ] Optimized title/description for SEO
- [ ] Set `Status = Published` in Notion
- [ ] Verified content loads locally with all enhancements
- [ ] Tested accessibility basics (keyboard nav, alt text)
- [ ] Validated SEO/social previews (optional but recommended)

✅ **Congratulations!** Your first production-ready content is live.

---

## ➡️ Level Up Your Content

| Skill | Guide |
|-------|-------|
| 🎨 Custom block renderers | [[Custom Block Renderers]] |
| 📊 Adding analytics to content | Coming soon |
| 🌍 Multi-language content strategy | [[Advanced Topics/Content Localization]] |
| 🤖 AI-assisted content workflows | [[Advanced Topics/AI Content Tools]] |
| 📈 Measuring content performance | [[Advanced Topics/Content Analytics]] |

> 💡 **Pro tip**: Keep a "Content Playbook" Notion page with your team's style guide, tag taxonomy, and publishing checklist.

---

## 🚨 Content Troubleshooting

| Issue | Solution |
|-------|----------|
| Content not appearing after publishing | 1. Verify `Status = Published`<br>2. Check database is shared with integration<br>3. Wait 60s for ISR or trigger manual revalidation |
| Code blocks not highlighted | Ensure language is specified (`ts`, `py`, etc.); check browser console for Shiki errors |
| Math equations showing raw LaTeX | Verify KaTeX CSS is loading; check for syntax errors in `$$` delimiters |
| Images not loading | Ensure images are uploaded via Notion (not external URLs); check proxy service status |
| Author card missing | Confirm author record has `Status = Published` and is related to the post |

> ❓ **Still stuck?** 
> - Check [[Common Errors & Fixes]]
> - Search [GitHub Issues](https://github.com/prasad-kmd/next-notion-cms/issues)
> - Open a new issue with: content type, slug, Notion DB ID, error screenshots

---

*➡️ Next: Explore advanced content strategies in [[Content Types Guide]] or customize the UI in [[Tailwind Customization]]*