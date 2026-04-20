# 🎛️ User Preferences Sync

Store and sync user preferences (theme, reading progress, dashboard layout) across devices using Supabase + Better Auth. This guide covers schema design, client implementation, sync strategies, and privacy compliance.

> ⏱️ **Setup time**: ~20 minutes  
> 🔧 **Prerequisites**: Auth working, Supabase connected

---

## 📐 Database Schema

```typescript
import { pgTable, text, boolean, timestamp } from "drizzle-orm/pg-core";
import { user } from "./user";

export const userPreferences = pgTable("user_preferences", {
  id: text("id").primaryKey(),
  userId: text("user_id").references(() => user.id).notNull(),
  theme: text("theme").default("system"), // "light" | "dark" | "system"
  readingProgress: boolean("reading_progress").default(true),
  dashboardLayout: text("dashboard_layout").default("grid"),
  language: text("language").default("en"),
  notifications: boolean("notifications").default(true),
  updatedAt: timestamp("updated_at").defaultNow(),
});
```

Run: `pnpm drizzle-kit generate && pnpm drizzle-kit migrate`

---

## 🔄 Sync Architecture

```mermaid
graph TD
    A[Client App] --> B{Change Preference?}
    B -->|Yes| C[Debounce 300ms]
    C --> D[Server Action: updatePreferences]
    D --> E[Supabase DB]
    E --> F[Row Updated]
    F --> G[Cache Invalidation]
    G --> H[All Tabs Synced]
```

---

## 💻 Client Implementation

### 1. Preference Hook (`hooks/use-preferences.ts`)
```typescript
"use client";
import { useState, useEffect, useCallback } from "react";
import { updatePreferences } from "@/actions/preferences";

export function usePreferences(initial: { theme: string }) {
  const [theme, setTheme] = useState(initial.theme);
  const [loading, setLoading] = useState(false);

  const save = useCallback(async (newTheme: string) => {
    setLoading(true);
    try {
      await updatePreferences({ theme: newTheme });
      setTheme(newTheme);
    } catch (err) {
      console.error("Failed to save preference:", err);
    } finally {
      setLoading(false);
    }
  }, []);

  // Auto-save on change (debounced in real impl)
  useEffect(() => {
    const timer = setTimeout(() => save(theme), 300);
    return () => clearTimeout(timer);
  }, [theme, save]);

  return { theme, setTheme, loading };
}
```

### 2. Server Action (`actions/preferences.ts`)
```typescript
"use server";
import { auth } from "@/lib/auth";
import { db } from "@/db";
import { userPreferences } from "@/db/schema";
import { eq } from "drizzle-orm";
import { headers } from "next/headers";

export async function updatePreferences(data: Partial<typeof userPreferences.$inferSelect>) {
  const session = await auth.api.getSession({ headers: await headers() });
  if (!session?.user) throw new Error("Unauthorized");

  await db
    .insert(userPreferences)
    .values({ userId: session.user.id, ...data })
    .onConflictDoUpdate({
      target: userPreferences.userId,
      set: { ...data, updatedAt: new Date() },
    });

  return { success: true };
}
```

---

## 📊 Sync Strategy

| Scenario | Behavior | Implementation |
|----------|----------|----------------|
| **First visit** | Load from DB or fallback defaults | Server component fetch |
| **Tab 1 changes** | Debounce → Server Action → DB | `onConflictDoUpdate` |
| **Tab 2 open** | Poll/WS or cache revalidation | `revalidatePath("/dashboard")` |
| **Offline** | Queue changes, sync when online | `localStorage` + `navigator.onLine` |
| **Conflict** | Last write wins (timestamp) | `updatedAt` column comparison |

> 💡 **Performance tip**: Cache preferences in Next.js `unstable_cache` for 5 minutes to reduce DB hits.

---

## 🛡️ Privacy & Compliance

| Requirement | Implementation |
|-------------|----------------|
| **GDPR Right to Access** | `GET /api/preferences` returns all user data |
| **Right to Delete** | `DELETE /api/preferences` cascades on account deletion |
| **Opt-out Analytics** | `notifications: false` disables tracking |
| **Data Minimization** | Only store UI state, never personal content |
| **Export Format** | JSON export via dashboard |

> 📜 Add preference export/delete endpoints for full compliance.

---

## 🚨 Troubleshooting Preference Sync

| Symptom | Cause | Fix |
|---------|-------|-----|
| Preferences reset on refresh | Cache miss or server action failing | Check `onConflictDoUpdate` logic, verify `userId` |
| Theme not applying instantly | CSS class not updating | Use `document.documentElement.classList.toggle()` |
| Rate limit errors | Too many writes/second | Increase debounce, batch updates |
| `Unauthorized` in action | Missing session in server context | Pass `await headers()` to `auth.api.getSession()` |
| Cross-tab sync delay | No cache revalidation | Call `revalidatePath("/layout")` after update |

---

*➡️ Next: Secure your deployment in [[Security Headers & CSP]] or explore [[Component Library]]*