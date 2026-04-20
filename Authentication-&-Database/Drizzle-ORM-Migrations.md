# 🗄️ Drizzle ORM Migrations Guide

Drizzle ORM provides type-safe SQL queries and a robust migration system. This guide covers schema definition, migration workflows, environment strategies, and rollback procedures.

> ⏱️ **Time to learn**: ~25 minutes  
> 🔧 **Prerequisites**: Supabase connected, `drizzle-kit` installed

---

## 📐 Schema Definition (`db/schema.ts`)

```typescript
import { pgTable, text, timestamp, boolean } from "drizzle-orm/pg-core";

export const user = pgTable("user", {
  id: text("id").primaryKey(),
  name: text("name"),
  email: text("email").unique(),
  emailVerified: boolean("email_verified").default(false),
  image: text("image"),
  createdAt: timestamp("created_at").defaultNow(),
  updatedAt: timestamp("updated_at").defaultNow(),
});

// Add custom tables (e.g., preferences, posts, analytics)
export const userPreferences = pgTable("user_preferences", {
  id: text("id").primaryKey(),
  userId: text("user_id").references(() => user.id),
  theme: text("theme").default("system"),
  readingProgress: boolean("reading_progress").default(true),
  dashboardLayout: text("dashboard_layout").default("grid"),
  updatedAt: timestamp("updated_at").defaultNow(),
});
```

---

## 🔁 Migration Workflow

```mermaid
graph LR
    A[Edit Schema] --> B[Run Generate]
    B --> C[Review SQL]
    C --> D[Run Migrate]
    D --> E[Deploy]
    F[Rollback?] --> G[Run Down Migration]
    G --> E
```

### Commands Reference
| Command | Purpose | Environment |
|---------|---------|-------------|
| `pnpm drizzle-kit generate` | Creates `drizzle/` folder with SQL files | Local/CI |
| `pnpm drizzle-kit migrate` | Applies pending migrations to DB | Local/Prod |
| `pnpm drizzle-kit push` | Directly applies schema (skips migrations) | **Dev only** |
| `pnpm drizzle-kit studio` | Opens local DB UI | Local |

> ⚠️ **Never use `push` in production**. Always use `generate` + `migrate` for version control & rollback safety.

---

## 📦 Migration File Structure

```
drizzle/
├── meta/
│   ├── _journal.json      # Tracks applied migrations
│   └── 0000_snapshot.json # Schema snapshot
├── 0000_create_users.sql  # Generated SQL
└── relations.ts           # Auto-generated relations
```

Each migration is idempotent & timestamped. Committed to Git for team sync.

---

## 🌐 Production Deployment Strategy

```yaml
# vercel.json or CI pipeline
steps:
  - name: Install dependencies
    run: pnpm install
  - name: Generate migrations
    run: pnpm drizzle-kit generate
  - name: Apply migrations
    run: pnpm drizzle-kit migrate
    env:
      DATABASE_URL: ${{ secrets.DATABASE_URL }}
  - name: Build & Deploy
    run: pnpm build
```

> 🔒 **Security**: Run migrations in a separate CI job or pre-deploy hook. Never expose `DATABASE_URL` to frontend builds.

---

## 🔄 Rollback Procedures

If a migration causes issues:

1. **Identify faulty migration**: Check `drizzle/meta/_journal.json`
2. **Create down migration**:
   ```sql
   -- 0001_add_column.down.sql
   ALTER TABLE user DROP COLUMN IF EXISTS new_column;
   ```
3. **Apply manually**:
   ```bash
   psql $DATABASE_URL -f drizzle/0001_add_column.down.sql
   ```
4. **Update journal**: Remove entry from `_journal.json` or reset if needed

> 💡 **Pro tip**: Always wrap migrations in transactions. Drizzle does this by default for PostgreSQL.

---

## 🛡️ Best Practices

| Practice | Why |
|----------|-----|
| ✅ Commit `drizzle/` to Git | Team sync, CI/CD reproducibility |
| ✅ Review generated SQL before `migrate` | Catch destructive changes (`DROP`, `ALTER`) |
| ✅ Test migrations on staging first | Prevent production downtime |
| ✅ Use `defaultNow()` instead of app logic | DB handles timestamps consistently |
| ✅ Add `NOT NULL` constraints carefully | Prevents migration failures on existing rows |
| ✅ Index frequently queried columns | `email`, `userId`, `createdAt` |

---

## 🚨 Common Migration Errors

| Error | Cause | Fix |
|-------|-------|-----|
| `relation "X" does not exist` | Missing table or wrong order | Check dependency order in schema |
| `column "X" already exists` | Duplicate migration applied | Verify `_journal.json`, skip or rollback |
| `cannot drop column with data` | `DROP COLUMN` on populated table | Use `ALTER TABLE ... ALTER COLUMN ... SET NULL` first |
| `SSL connection required` | Missing `?sslmode=require` | Add to `DATABASE_URL` |
| `drizzle-kit: invalid config` | `db.ts` path wrong or missing export | Ensure `export const db = drizzle(...)` |

---

*➡️ Next: Add social logins in [[OAuth Providers Setup]]*