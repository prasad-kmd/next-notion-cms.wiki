# 🚀 Quick Start Guide

> **Goal**: Go from zero to published content in ~15 minutes.

This guide walks you through the minimal steps to:
1. Set up a test Notion database
2. Connect it to your local dev environment
3. Publish your first page
4. See it live on `localhost:3000`

> ⏱️ **Time estimate**: 15 minutes  
> 🎯 **Prerequisites**: Completed [[Prerequisites]] + [[Installation]]

---

## 🎯 Phase 1: Prepare a Test Notion Database (5 min)

### 1.1 Create a Minimal Blog Database
1. In Notion, create a new **Database → Table**
2. Name it: `Blog - Test`
3. Add these **minimal required properties**:

| Property Name | Type | Configuration |
|--------------|------|--------------|
| `Name` | Title | (default) |
| `Slug` | Text | Required for URL routing |
| `Authors` | Relation | Link to Authors DB (create one if needed) |
| `Date` | Date | Publication date |
| `Status` | Select | Options: `Published`, `Draft` |

> 💡 **Don't have an Authors DB yet?** Skip the relation for now — you can add it later.

### 1.2 Add a Test Page
1. Click **+ New** in your `Blog - Test` database
2. Fill in:
   - **Name**: `Hello World from Notion CMS`
   - **Slug**: `hello-world`
   - **Date**: Today
   - **Status**: `Published`
3. Add content in the page body:
   ```markdown
   ## 🎉 It works!
   
   This is my first post powered by:
   - ✅ Notion CMS
   - ✅ Next.js 16
   - ✅ Tailwind CSS 4
   
   ```ts
   console.log("Hello, Engineering Workspace!");
   ```
   
   > [!TIP]
   > GitHub-style alerts like this one are supported!
   ```

### 1.3 Share Database with Integration
1. Click `•••` (top right of database) → **Connections**
2. Search for your integration name (e.g., `next-notion-cms`)
3. ✅ Select it → **Confirm**

> ⚠️ **Critical**: Without this step, the API returns "Database ID invalid".

### 1.4 Copy Database ID
1. Open your database in Notion
2. Look at the URL:
   ```
   https://www.notion.so/workspace/abc123def456?v=xyz789
                          ↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑↑
                          This is your DATABASE_ID
   ```
3. Copy the 32-character hex string: `abc123def456...`

---

## ⚙️ Phase 2: Configure Local Environment (3 min)

### 2.1 Update `.env.local`
Add your test database ID to `.env.local`:
```env
# 📔 Notion CMS - Test Database
NOTION_BLOG_ID=abc123def456...  # ← Your test DB ID
```

> 💡 **Only set `NOTION_BLOG_ID` for now** — other content types can be added later.

### 2.2 Restart Dev Server
```bash
# Stop current server (Ctrl+C), then:
pnpm dev
```

> 🔄 **Why restart?** Environment variables are loaded at startup.

---

## 🌐 Phase 3: Verify Content Loads (2 min)

### 3.1 Visit the Blog Route
Open: [http://localhost:3000/blog](http://localhost:3000/blog)

✅ **Expected result**:
- Page loads without errors
- Your "Hello World" post appears in the list
- Clicking the post shows full content with:
  - Code block with syntax highlighting
  - GitHub-style callout (`> [!TIP]`)
  - Proper typography and spacing

### 3.2 Check Browser DevTools
1. Open DevTools → **Network** tab
2. Refresh the page
3. Filter by `notion`
4. ✅ Confirm successful API call to `api.notion.com/v1/query`

> 🐛 **Not seeing content?** See [[Troubleshooting/Notion API Issues]].

---

## ✨ Phase 4: Customize & Extend (5 min)

### 4.1 Edit Content in Notion → See Live Updates
1. Go back to Notion
2. Edit your "Hello World" post:
   - Add a new paragraph
   - Insert an image
   - Add a KaTeX equation: `$$E = mc^2$$`
3. Save changes in Notion

🔄 **Wait ~60 seconds** (ISR revalidation interval)

✅ Refresh `localhost:3000/blog/hello-world` — changes appear!

> ⚡ **Want instant updates?** Enable on-demand revalidation (see [[ISR & Caching Strategy]]).

### 4.2 Try Advanced Notion Blocks
Edit your post to include:
- ✅ **Code block** with language selector (`ts`, `py`, `sh`)
- ✅ **Math equation** using LaTeX (`$$\int_0^\infty e^{-x} dx = 1$$`)
- ✅ **Toggle list** for collapsible content
- ✅ **Callout blocks** with `> [!NOTE]`, `> [!WARNING]`, etc.

✅ All render beautifully with Shiki + KaTeX + custom transformers.

### 4.3 Add Author Information (Optional)
1. Create an `Authors` database (see [[Authors Database Setup]])
2. Add yourself as an author
3. Relate your blog post to your author record
4. ✅ Author card now appears on the post page with:
   - Avatar
   - Bio
   - Social links (Twitter, GitHub, LinkedIn)

---

## 🧪 Bonus: Test Authentication Flow

Even without OAuth providers configured, you can test the auth UI:

1. Click **Sign In** (top right)
2. Choose "Credentials" (email/password)
3. Register a test user: `test@example.com` / `password123`
4. ✅ You're signed in — check browser console for session token

> 🔐 **Real OAuth?** Add Google/GitHub later via [[OAuth Providers Setup]].

---

## 🎯 Quick Start Checklist

- [ ] Created test Notion database with minimal schema
- [ ] Added and published a test page in Notion
- [ ] Shared database with integration
- [ ] Updated `.env.local` with `NOTION_BLOG_ID`
- [ ] Restarted dev server
- [ ] Verified content loads at `/blog`
- [ ] Edited Notion → saw updates on localhost
- [ ] (Optional) Tested auth flow

✅ **Congratulations!** You've successfully published Notion-powered content.

---

## ➡️ What's Next?

| Goal | Guide |
|------|-------|
| 📚 Add more content types (Articles, Tutorials, etc.) | [[Content Types Guide]] |
| 👥 Set up multi-author support | [[Authors Database Setup]] |
> 🎨 Customize the design | [[Tailwind Customization]] |
| 🔐 Add Google/GitHub login | [[OAuth Providers Setup]] |
| 🌐 Deploy to production | [[Vercel Deployment Guide]] |
| 🧪 Write tests for new features | [[Testing Strategy]] |

> 💡 **Pro tip**: Bookmark this wiki — internal links like `[[Page Name]]` let you jump between guides instantly.

---

## 🚨 Quick Troubleshooting

| Symptom | Quick Fix |
|---------|-----------|
| `/blog` shows "No content found" | 1. Check `Status` = `Published` in Notion<br>2. Verify `NOTION_BLOG_ID` in `.env.local`<br>3. Confirm database is shared with integration |
| Code blocks not highlighted | Ensure Shiki is lazy-loaded correctly — check browser console for `shiki` bundle errors |
| Math equations not rendering | Verify `rehype-katex` plugin is active; check for LaTeX syntax errors |
| Auth redirect loop | Ensure `BETTER_AUTH_URL` matches your dev URL (`http://localhost:3000`) |

> ❓ **Still stuck?** 
> - Check [[Common Errors & Fixes]]
> - Search [GitHub Issues](https://github.com/prasad-kmd/next-notion-cms/issues)
> - Open a new issue with: OS, browser, error screenshots, steps to reproduce

---

*➡️ Next: [[First Content]] — A detailed walkthrough of creating production-ready content in Notion*