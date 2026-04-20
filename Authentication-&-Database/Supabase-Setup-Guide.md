# 🗄️ Supabase Setup Guide

Supabase provides the PostgreSQL database backend for Better Auth sessions, user accounts, and preference storage. This guide covers project creation, connection strings, RLS setup, and integration with Drizzle ORM.

> ⏱️ **Setup time**: ~15 minutes  
> 🔧 **Prerequisites**: Supabase account, Better Auth config ready

---

## 📐 Step 1: Create Supabase Project

1. Go to [supabase.com](https://supabase.com) → **New Project**
2. Configure:
   - **Name**: `next-notion-cms-db`
   - **Database Password**: Save securely (use password manager)
   - **Region**: Closest to your users/Vercel deployment
3. Wait for provisioning (~2 minutes)

✅ **Project created** → Dashboard loads

---

## 🔗 Step 2: Connection Strings

Supabase provides two connection strings. Use them correctly:

| Type | Format | Use Case |
|------|--------|----------|
| **Direct** | `postgresql://postgres.[PROJECT_REF]:[PASSWORD]@[HOST]:5432/postgres` | Drizzle migrations, admin tasks |
| **Pooler (Transaction)** | `postgresql://postgres.[PROJECT_REF]:[PASSWORD]@[HOST]:6543/postgres?pgbouncer=true` | Runtime queries, serverless functions |

> ⚠️ **Never use direct connection in production serverless environments** → connection exhaustion.

### Add to `.env.local`
```env
# For Drizzle migrations
DATABASE_URL="postgresql://postgres.[PROJECT_REF]:[PASSWORD]@[HOST]:5432/postgres"

# For runtime (Better Auth/Drizzle queries)
DIRECT_URL="postgresql://postgres.[PROJECT_REF]:[PASSWORD]@[HOST]:6543/postgres?pgbouncer=true"
```

---

## 🗃️ Step 3: Initialize Database Schema

Better Auth + Drizzle will create these tables automatically during migration:

| Table | Purpose | Columns (Auto) |
|-------|---------|----------------|
| `user` | Core user accounts | `id`, `name`, `email`, `emailVerified`, `image`, `createdAt`, `updatedAt` |
| `session` | Active sessions | `id`, `userId`, `expiresAt`, `token`, `createdAt`, `updatedAt` |
| `account` | OAuth connections | `id`, `userId`, `accountId`, `providerId`, `provider`, `accessToken`, `refreshToken`, `expiresAt` |
| `verification` | Email verification tokens | `id`, `identifier`, `value`, `expiresAt` |

### Run Initial Migration
```bash
# Generate schema from code
pnpm drizzle-kit generate

# Apply to Supabase
pnpm drizzle-kit migrate
```

✅ Verify tables appear in Supabase Dashboard → **Table Editor**

---

## 🛡️ Step 4: Row Level Security (RLS) Setup

Enable RLS to isolate user data:

1. Go to Supabase → **Authentication** → **Policies**
2. For `user`, `session`, `account` tables → **Enable RLS**
3. Add policies:
   ```sql
   -- Allow users to read own data
   CREATE POLICY "Users can view own data"
   ON "user" FOR SELECT
   USING (auth.uid() = id);

   -- Allow Better Auth to manage sessions
   CREATE POLICY "Auth service manages sessions"
   ON "session" FOR ALL
   USING (true);
   ```

> 💡 **Note**: Better Auth adapter handles most permissions. Only enable RLS if you expose custom user APIs.

---

## 🌐 Step 5: Verify Connection

### Test Script (`scripts/test-db.ts`)
```typescript
import { db } from "@/db";
import { sql } from "drizzle-orm";

async function testConnection() {
  try {
    const result = await db.execute(sql`SELECT version()`);
    console.log("✅ Connected to Supabase:", result[0].version);
  } catch (err) {
    console.error("❌ Connection failed:", err);
    process.exit(1);
  }
}

testConnection();
```

Run: `pnpm tsx scripts/test-db.ts`

---

## 📊 Supabase Dashboard Integration

| Feature | Location | Purpose |
|---------|----------|---------|
| **SQL Editor** | Dashboard → SQL Editor | Run manual queries, test policies |
| **Logs** | Dashboard → Logs | Monitor query performance, errors |
| **API Keys** | Dashboard → Project Settings → API | Public anon key (optional for JS SDK) |
| **Database** | Dashboard → Database → Tables | View schema, export/import CSV |

> 🔑 **Best Practice**: Use `DATABASE_URL` only in CI/migrations. Use pooler in Vercel deployments.

---

## 🚨 Troubleshooting Supabase Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| `connection refused` | Wrong port or pooler URL | Use `5432` for direct, `6543` for pooler |
| `password authentication failed` | Typo or reset password | Reset via Dashboard → Database Settings |
| `SSL error` | Local env missing cert | Add `?sslmode=require` to URL |
| `too many connections` | Direct URL in serverless | Switch to `DIRECT_URL` (pooler) |
| `RLS blocks insert` | Missing policy | Disable RLS temporarily for testing, then add correct policy |

> 💡 **Pro tip**: Enable **Query Logging** in Supabase to debug slow queries during auth flows.

---

*➡️ Next: Manage schema changes with [[Drizzle ORM Migrations]]*