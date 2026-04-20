# 👥 Extending the Authors System

The base `Authors` database supports single/multi-author posts. This guide covers scaling to editorial teams, guest contributors, role-based permissions, author analytics, and workflow automation.

> ⏱️ **Implementation time**: ~30 minutes  
> 🔧 **Prerequisites**: Base `Authors` DB setup complete, Notion API connected

---

## 📐 Extended Architecture

```mermaid
graph TD
    A[Content DB] --> B[Authors Relation]
    B --> C[Author DB]
    C --> D[Team/Group DB]
    C --> E[Role/Permission Layer]
    C --> F[Analytics/Activity Log]
    F --> G[Dashboard & Insights]
    D --> C
```

---

## 🗃️ Step 1: Database Schema Extensions

Add these properties to the `Authors` database:

| Property | Type | Purpose | Example |
|----------|------|---------|---------|
| `Role` | Select | Editorial hierarchy | `Editor`, `Writer`, `Reviewer`, `Guest` |
| `Team` | Relation | Group authors by department | `Frontend`, `Backend`, `DevRel` |
| `Guest Email` | Email | Invite-only guest access | `guest@company.com` |
| `Approval Status` | Select | Workflow gating | `Pending`, `Approved`, `Archived` |
| `Content Count` | Rollup | Track published posts | Auto-calculated from `Blog` relation |
| `Social Proof` | URL | External portfolio/LinkedIn | `https://linkedin.com/in/...` |

---

## 🔐 Step 2: Role-Based Access & Workflows

### Editorial Review Pipeline
1. Guest submits draft → `Status: Draft`, `Approval Status: Pending`
2. Editor reviews in Notion → Comments/edits
3. Editor changes `Approval Status: Approved`
4. Automation (Zapier/Make or custom webhook) sets `Status: Published`

### Implementing in Next.js
```typescript
// lib/notion/transformers/author.ts
export function filterAuthorsByRole(authors: Author[], role: string) {
  return authors.filter(a => a.role === role && a.status === 'Published');
}

// In route: /authors/editors
export default async function EditorsPage() {
  const allAuthors = await getPublishedAuthors();
  const editors = filterAuthorsByRole(allAuthors, 'Editor');
  return <AuthorGrid authors={editors} />;
}
```

---

## 📊 Step 3: Author Analytics & Dashboards

Track engagement per author using lightweight server actions:

```typescript
// app/api/analytics/author/route.ts
import { NextResponse } from 'next/server';
import { db } from '@/db';
import { authorViews } from '@/db/schema';
import { eq } from 'drizzle-orm';

export async function POST(req: Request) {
  const { authorId, pageUrl } = await req.json();
  
  await db.insert(authorViews).values({
    authorId,
    pageUrl,
    viewedAt: new Date(),
  });
  
  return NextResponse.json({ success: true });
}
```

Display in dashboard:
```typescript
// lib/analytics.ts
export async function getAuthorStats(authorId: string) {
  return db.select({ count: count() })
    .from(authorViews)
    .where(eq(authorViews.authorId, authorId));
}
```

> 💡 **Privacy note**: Store only anonymous aggregates. Never log PII or IP addresses without consent.

---

## 🎨 Step 4: Frontend Enhancements

### Team Page Layout
```tsx
// app/team/page.tsx
export default async function TeamPage() {
  const authors = await getPublishedAuthors();
  const teams = groupBy(authors, a => a.team); // Custom util
  
  return (
    <section className="space-y-12">
      {Object.entries(teams).map(([teamName, members]) => (
        <div key={teamName}>
          <h2 className="text-2xl font-bold">{teamName}</h2>
          <div className="grid gap-6 md:grid-cols-3">
            {members.map(m => <AuthorCard key={m.id} author={m} />)}
          </div>
        </div>
      ))}
    </section>
  );
}
```

### Guest Contributor Badge
```tsx
{author.role === 'Guest' && (
  <span className="ml-2 rounded bg-yellow-100 px-2 py-0.5 text-xs text-yellow-800">
    Guest Contributor
  </span>
)}
```

---

## 🛡️ Security & Moderation

| Concern | Mitigation |
|---------|------------|
| Unauthorized authors publishing | Require `Approval Status: Approved` before render |
| Guest email harvesting | Never expose `Guest Email` in API responses |
| Role escalation | Validate roles server-side, not client-only |
| Spam content | Add `Content Filter` property + automated moderation webhook |

---

## 🚨 Troubleshooting Author Extensions

| Symptom | Cause | Fix |
|---------|-------|-----|
| Rollup not updating | Notion rollup delay or wrong relation | Check relation direction, refresh DB |
| Team grouping broken | Missing/typo in `Team` property | Standardize team names in Notion |
| Analytics missing data | CORS blocked or action not called | Verify `POST` endpoint, check browser console |
| Guest authors visible publicly | `Approval Status` not filtered | Add `where(a.status === 'Approved')` to query |

> ❓ **Still stuck?** Review [[Database Schema Reference]] or check Notion relation settings.

---

*➡️ Next: Integrate more social logins in [[Adding New OAuth Providers]]*