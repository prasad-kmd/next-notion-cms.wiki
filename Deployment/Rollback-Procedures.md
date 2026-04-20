# 🔄 Rollback Procedures

When a deployment introduces bugs, breaks content, or corrupts data, a safe rollback minimizes downtime and user impact. This guide covers Vercel UI rollbacks, database reversals, environment changes, and incident response.

> ⏱️ **Execution time**: 1-5 minutes (Vercel), 10-30 mins (DB)  
> 🛡️ **Principle**: Roll forward when possible, rollback when critical

---

## 📐 Rollback Decision Matrix

| Severity | Impact | Action |
|----------|--------|--------|
| 🔴 Critical | Site down, auth broken, data loss | Immediate Vercel rollback + DB freeze |
| 🟠 High | UI broken, missing content, slow performance | Rollback or hotfix within 15 mins |
| 🟡 Medium | Minor bugs, styling issues, warnings | Hotfix via new deploy |
| 🟢 Low | Typos, analytics misconfig, non-breaking | Schedule fix in next sprint |

---

## 🌐 Step 1: Vercel Instant Rollback

Vercel preserves previous deployments. Roll back in seconds:

1. Go to Project → **Deployments**
2. Find last known good deployment (check status & metrics)
3. Click `•••` → **Rollback**
4. ✅ Vercel instantly promotes previous build to production
5. **Verify**: Site loads, content matches expectations

> ⚠️ **Limitation**: Rollback reverts code & static assets only. Database & env vars remain unchanged.

---

## 🗄️ Step 2: Database Rollback (Drizzle)

If a migration caused schema/data issues:

### Option A: Down Migration (Preferred)
```bash
# Generate down script if available
pnpm drizzle-kit down --name 0003_add_column

# Apply to Supabase
pnpm drizzle-kit migrate
```

### Option B: Manual SQL Reversal
1. Export current state: `pg_dump $DIRECT_URL > backup.sql`
2. Run reversal query:
   ```sql
   ALTER TABLE user DROP COLUMN IF EXISTS temp_field;
   ```
3. Verify with Drizzle Studio or Supabase Table Editor

### Option C: Full Restore (Emergency)
1. Supabase Dashboard → **Database** → **Restores**
2. Select point-in-time backup (up to 7 days on free/pro)
3. ⚠️ Warning: Overwrites all data since backup timestamp

---

## 🔑 Step 3: Environment Variable Rollback

If bad env vars broke auth or Notion fetching:

1. Vercel Dashboard → **Settings** → **Environment Variables**
2. Edit changed variable → Revert to previous value
3. Click **Redeploy** to apply (env changes require new build)
4. ✅ Verify auth, Notion connection, and revalidation work

> 💡 **Pro tip**: Use Vercel's **Environment Variable History** (Pro/Enterprise) to track changes.

---

## 📝 Step 4: Incident Response Workflow

```mermaid
graph LR
    A[Alert Detected] --> B[Assess Severity]
    B --> C{Rollback Needed?}
    C -->|Yes| D[Execute Vercel Rollback]
    C -->|No| E[Deploy Hotfix]
    D --> F[Freeze Deploys]
    F --> G[Debug Root Cause]
    G --> H[Implement Fix]
    H --> I[Test in Preview]
    I --> J[Deploy to Production]
    J --> K[Post-Mortem]
```

### Communication Template
```
🚨 Incident: [Brief Description]
📉 Impact: [Affected users/routes]
🔄 Action: [Rollback applied at HH:MM UTC]
✅ Status: [Resolved/Monitoring]
📅 ETA Fix: [Time]
🔗 Updates: [Link to issue/discussion]
```

---

## 🛡️ Prevention & Best Practices

| Practice | Implementation |
|----------|---------------|
| **Preview deployments** | Test all PRs before merge |
| **Database backups** | Enable Supabase PITR (Point-in-Time Recovery) |
| **Migration reviews** | Require 2 approvals for `drizzle/` changes |
| **Env var validation** | Zod runtime checks crash early, not in prod |
| **Feature flags** | Wrap risky features in `NEXT_PUBLIC_ENABLE_X` |
| **Automated rollbacks** | Use Vercel + GitHub Actions on health check failure |

---

## 🚨 Troubleshooting Rollback Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| Rollback still shows broken UI | CDN cache stale | Force purge: Vercel → Settings → Cache → Purge |
| DB rollback fails | Active connections or constraints | Disable triggers temporarily, retry |
| Env var not applying | Missing redeploy after change | Env vars bind at build time, not runtime |
| Data loss after restore | Backup taken post-corruption | Check PITR timeline, contact Supabase support |
| Users see mixed content | Partial deployment race | Wait 2 mins, clear browser cache, verify ISR |

> 💡 **Pro tip**: Add a `/health` endpoint that returns `{"status": "ok", "version": "1.2.3"}` for automated monitoring & rollback triggers.

---

*➡️ Next: Explore advanced topics in [[Custom Content Transformers]] or contribute via [[Contributing Guidelines]]*