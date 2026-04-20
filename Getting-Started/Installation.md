# ⚙️ Installation Guide

Get `next-notion-cms` running locally in ~10 minutes.

> ⏱️ **Time estimate**: 10 minutes (after completing [[Prerequisites]])

---

## 📥 Step 1: Clone the Repository

```bash
# Clone via HTTPS
git clone https://github.com/prasad-kmd/next-notion-cms.git

# OR via SSH (if you have keys set up)
git clone git@github.com:prasad-kmd/next-notion-cms.git

# Navigate into project
cd next-notion-cms
```

✅ **Verify structure**:
```bash
ls -la
# Should show: app/, components/, lib/, types/, package.json, etc.
```

---

## 📦 Step 2: Install Dependencies

```bash
# Install with pnpm (recommended)
pnpm install

# Alternative: npm or yarn (not recommended — may cause lockfile conflicts)
# npm install
# yarn install
```

> 💡 **Why pnpm?** 
> - Faster installs via content-addressable storage
> - Disk-efficient (no duplicate packages)
> - Strict `node_modules` structure prevents phantom dependencies

✅ **Verify installation**:
```bash
pnpm list --depth=0
# Should show: next, react, @notionhq/client, better-auth, drizzle-orm, etc.
```

---

## 🔐 Step 3: Configure Environment Variables

1. **Copy the example file**:
   ```bash
   cp .env.local.example .env.local
   ```

2. **Edit `.env.local`** with your values:
   ```env
   # 📔 Notion CMS
   NOTION_AUTH_TOKEN=secret_xxx
   NOTION_BLOG_ID=your_database_id
   NOTION_ARTICLES_ID=your_database_id
   NOTION_TUTORIALS_ID=your_database_id
   NOTION_PROJECTS_ID=your_database_id
   NOTION_WIKI_ID=your_database_id
   NOTION_AUTHORS_ID=your_database_id

   # 🔐 Auth & Database
   DATABASE_URL=postgresql://postgres:[PASSWORD]@[HOST]:[PORT]/postgres?pgbouncer=true
   BETTER_AUTH_SECRET=generate_a_32_char_random_string
   BETTER_AUTH_URL=http://localhost:3000

   # 📬 Optional: Telegram for contact form
   TELEGRAM_TOKEN=your_bot_token
   TELEGRAM_CHAT_ID=your_chat_id
   ```

> 🔑 **Generate `BETTER_AUTH_SECRET`**:
> ```bash
> node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
> ```

> 📋 **Full variable reference**: See [[Environment Variables Reference]]

---

## 🗄️ Step 4: Initialize Database Schema

```bash
# Push Drizzle schema to Supabase (development only)
pnpm db:push

# ✅ Success message:
# "🚀 Schema pushed to database"
```

> ⚠️ **Production note**: Use migrations (`pnpm db:generate` + `pnpm db:migrate`) for production deployments. See [[Drizzle ORM Migrations]].

✅ **Verify tables created** in Supabase Dashboard:
- `user`
- `session` 
- `account`
- `preference` (for user settings)

---

## 🧪 Step 5: Run Development Server

```bash
# Start Next.js dev server
pnpm dev

# ✅ Expected output:
#   ▲ Next.js 16.x
#   - Local: http://localhost:3000
#   - Environments: .env.local
#   ✓ Ready in 2.3s
```

🌐 **Open in browser**: [http://localhost:3000](http://localhost:3000)

✅ **You should see**:
- Homepage with your Notion content (if databases are populated)
- Functional navigation
- No console errors in DevTools

---

## 🔍 Step 6: Verify Core Integrations

### ✅ Notion Content Loading
1. Visit `/blog` or `/wiki`
2. Confirm content appears from your Notion databases
3. Check browser DevTools → Network tab for `api.notion.com` requests

### ✅ Authentication Flow
1. Click "Sign In" (top right)
2. Verify Better Auth modal appears
3. Test with a test user (no OAuth needed for local dev)

### ✅ Database Connection
1. Sign in as a user
2. Visit `/dashboard` (if implemented) or check browser console
3. Confirm no Drizzle/Supabase connection errors

---

## 🛠️ Optional: Enable Debug Logging

For troubleshooting, add to `.env.local`:
```env
# Enable verbose logging
DEBUG=notion-cms:*
NEXT_PUBLIC_DEBUG=true

# Log Notion API requests
NOTION_LOG_REQUESTS=true
```

Then restart dev server:
```bash
pnpm dev
```

> 📝 Logs appear in terminal and browser console (if `NEXT_PUBLIC_DEBUG` is set).

---

## 🧹 Cleanup & Best Practices

### 🗑️ Remove Example Content (Optional)
If you want a blank slate:
1. Empty your Notion databases (keep schema)
2. Or delete sample pages via Notion UI

### 🔒 Secure Your `.env.local`
- ✅ Already gitignored — good!
- ❌ Never commit real secrets to version control
- 💡 Use Vercel Environment Variables for production (see [[Vercel Deployment Guide]])

### 🔄 Keep Dependencies Updated
```bash
# Check for outdated packages
pnpm outdated

# Update safely (review changelogs first!)
pnpm update

# Major version upgrades require testing
pnpm update next@latest @notionhq/client@latest
```

---

## 🚨 Common Installation Issues

| Error | Likely Cause | Solution |
|-------|-------------|----------|
| `Error: Invalid Notion API token` | Token typo or integration not shared | Re-copy token from [Notion Integrations](https://www.notion.so/my-integrations); re-share databases |
| `Database ID is invalid` | Wrong ID or database not shared | Verify ID from Notion URL; check database `Connections` |
| `Drizzle: connection failed` | Wrong `DATABASE_URL` format | Use **Transaction Pooler** string from Supabase; ensure `?pgbouncer=true` |
| `Better Auth: invalid secret` | `BETTER_AUTH_SECRET` too short or missing | Generate 32+ char hex string; restart dev server |
| `Port 3000 already in use` | Another Next.js app running | Kill process: `lsof -ti:3000 | xargs kill -9` (macOS/Linux) |

> ❓ **Still stuck?** 
> 1. Check [[Common Errors & Fixes]]
> 2. Search [GitHub Issues](https://github.com/prasad-kmd/next-notion-cms/issues)
> 3. Open a new issue with: OS, Node version, error logs, steps to reproduce

---

## 🎉 Success! What's Next?

✅ You now have a local dev environment running.

➡️ **Next steps**:
1. [[Quick Start Guide]] — Publish your first content end-to-end
2. [[First Content]] — Step-by-step: Notion → Live site
3. [[Component Library]] — Customize the UI for your brand

> 💡 **Pro tip**: Keep this wiki open while you work — internal links (`[[Page Name]]`) let you jump between guides instantly.

---

*➡️ Next: [[Quick Start Guide]] — From empty Notion DB to live content in 15 minutes*