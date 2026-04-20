# 📋 Prerequisites

Before installing `next-notion-cms`, ensure you have the following tools and accounts ready.

> ⏱️ **Time estimate**: 10-15 minutes to gather prerequisites

---

## 🔧 Required Software

### 🟢 Node.js & Package Manager
| Tool | Minimum Version | Recommended | Why |
|------|----------------|-------------|-----|
| **Node.js** | `20.x` | `22.x LTS` | Next.js 16 requires modern JS features |
| **pnpm** | `9.x` | `10.x` | Faster, disk-efficient package management |

✅ **Verify installation**:
```bash
node --version  # v20.0.0 or higher
pnpm --version  # 9.0.0 or higher
```

> 💡 **Install Node.js**: Use [nvm](https://github.com/nvm-sh/nvm) for easy version management:
> ```bash
> nvm install 22
> nvm use 22
> ```

### 🟢 Git
- Required for cloning the repo and version control
- [Download Git](https://git-scm.com/downloads)

✅ **Verify**:
```bash
git --version  # 2.30.0 or higher recommended
```

---

## 🌐 Required Accounts & Services

### 📔 Notion Account + Integration
1. **Sign up / Log in**: [notion.so](https://www.notion.so)
2. **Create a new workspace** (or use existing) for your content
3. **Create an Integration**:
   - Go to [https://www.notion.so/my-integrations](https://www.notion.so/my-integrations)
   - Click **+ New integration**
   - Name: `next-notion-cms` (or your preference)
   - Workspace: Select your content workspace
   - ✅ Save & copy the **Internal Integration Token** (`secret_...`)

4. **Prepare Databases**:
   - Create 6 databases: `Blog`, `Articles`, `Tutorials`, `Projects`, `Wiki`, `Authors`
   - Follow the schema in [[Database Schema Reference]]
   - Share each database with your integration (critical step!)

> ⚠️ **Common pitfall**: Forgetting to share databases with the integration → "Database ID invalid" errors. See [[Troubleshooting/Notion API Issues]].

### 🔐 Supabase Account
1. **Sign up**: [supabase.com](https://supabase.com)
2. **Create a new project**:
   - Name: `next-notion-cms-auth` (or similar)
   - Region: Choose closest to your users
   - Database password: Save securely (you'll need it)
3. **Get Connection String**:
   - Go to Project Settings → Database
   - Copy the **Transaction Pooler** connection string (for Drizzle)
   - Format: `postgresql://postgres:[PASSWORD]@[HOST]:[PORT]/postgres`

### 🎯 Better Auth Setup (No account needed)
- Better Auth is a library, not a service — no signup required
- You'll configure it via environment variables (see [[Environment Variables Reference]])

---

## 🌐 Optional (But Recommended) Services

### 🚀 Vercel Account (for deployment)
- [Sign up](https://vercel.com/signup) with GitHub
- Enables one-click deploys, preview URLs, edge functions
- Free tier is generous for personal projects

### 📬 Telegram Bot (for contact form)
1. Message [@BotFather](https://t.me/BotFather) on Telegram
2. Send `/newbot`, follow prompts
3. Save the **HTTP API Token**
4. Start a chat with your new bot, send any message
5. Get your **Chat ID**: `https://api.telegram.org/bot<TOKEN>/getUpdates`

> 📝 Contact form is optional — the site works without it.

---

## 🧠 Knowledge Prerequisites

| Skill | Why It Helps | Learn If Needed |
|-------|-------------|-----------------|
| **Basic React/Next.js** | Understand component structure, App Router | [Next.js Learn](https://nextjs.org/learn) |
| **TypeScript fundamentals** | Read types, understand props, avoid errors | [TS Handbook](https://www.typescriptlang.org/docs/) |
| **Notion basics** | Create databases, properties, relations | [Notion Guides](https://www.notion.so/help/guides) |
| **Environment variables** | Manage config securely across environments | [12-Factor App](https://12factor.net/config) |
| **Git workflow** | Clone, branch, commit, push changes | [Git Immersion](https://gitimmersion.com/) |

> 💡 **Don't know all of these?** You can still follow along — we link to resources as needed.

---

## ✅ Pre-Flight Checklist

Before moving to [[Installation]], confirm:

- [ ] Node.js ≥ 20 installed (`node --version`)
- [ ] pnpm ≥ 9 installed (`pnpm --version`)
- [ ] Git installed (`git --version`)
- [ ] Notion account + integration created
- [ ] Notion databases created + shared with integration
- [ ] Supabase project created + connection string copied
- [ ] (Optional) Vercel account ready
- [ ] (Optional) Telegram bot token + chat ID

> 🎯 **Pro tip**: Create a `.env.local.example` file as you go to track which variables you've collected.

---

## 🚨 Troubleshooting Prerequisites

| Issue | Solution |
|-------|----------|
| `node: command not found` | Install via [nvm](https://github.com/nvm-sh/nvm) or [NodeSource](https://nodesource.com/) |
| `pnpm: command not found` | Run `npm install -g pnpm` |
| Notion integration can't access database | Re-check: Database → `•••` → Connections → Add your integration |
| Supabase connection fails | Ensure you're using the **Transaction Pooler** string, not direct connection |
| Firewall blocks Notion API | Allow outbound connections to `api.notion.com:443` |

> ❓ **Still stuck?** Check [[Common Errors & Fixes]] or open a [GitHub Issue](https://github.com/prasad-kmd/next-notion-cms/issues).

---

*➡️ Next: [[Installation]] — Clone the repo and install dependencies*