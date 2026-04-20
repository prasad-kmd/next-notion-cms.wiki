# 🔄 Custom Content Transformers

Content transformers convert raw Notion API responses into typed, optimized data structures for Next.js. This guide explains how to extend the default pipeline, handle complex relations, add custom metadata mapping, and optimize transformer performance.

> ⏱️ **Implementation time**: ~20 minutes  
> 🔧 **Prerequisites**: Familiarity with `@notionhq/client` response types & TypeScript

---

## 📐 Transformer Pipeline Architecture

```mermaid
graph LR
    A[Notion API Response] --> B[Type Guard Validation]
    B --> C[Base Transformer]
    C --> D{Custom Override?}
    D -->|Yes| E[Apply Custom Mapping]
    D -->|No| F[Default Mapping]
    E --> G[Serialize for Next.js Cache]
    F --> G
    G --> H[React Server Component]
    H --> I[Render UI]
```

---

## 📦 Default Transformer Structure

The base transformer normalizes Notion properties into predictable shapes:

```typescript
// lib/notion/transformers/base.ts
import type { PageObjectResponse, RichTextItemResponse } from '@notionhq/client/build/src/api-endpoints';

export function transformPage(page: PageObjectResponse) {
  const props = page.properties;
  
  return {
    id: page.id,
    title: extractTitle(props.Name),
    slug: extractText(props.Slug),
    date: extractDate(props.Date),
    status: extractSelect(props.Status),
    description: extractText(props.Description),
    tags: extractMultiSelect(props.Tags),
    coverUrl: page.cover?.type === 'external' ? page.cover.external.url : null,
  };
}

// Helper extractors
function extractTitle(prop: any) {
  return prop?.title?.[0]?.plain_text || 'Untitled';
}
function extractText(prop: any) {
  return prop?.rich_text?.[0]?.plain_text || '';
}
function extractDate(prop: any) {
  return prop?.date?.start ? new Date(prop.date.start) : new Date();
}
function extractSelect(prop: any) {
  return prop?.select?.name || 'Unknown';
}
function extractMultiSelect(prop: any) {
  return prop?.multi_select?.map((t: any) => t.name) || [];
}
```

---

## 🔧 Step-by-Step: Adding a Custom Transformer

### 1. Identify Missing Data
Suppose you add a `Difficulty` select and `CodeRepo` URL property to Tutorials. The default transformer ignores them.

### 2. Create Type-Safe Extension
```typescript
// lib/notion/transformers/tutorial.ts
import { PageObjectResponse } from '@notionhq/client/build/src/api-endpoints';
import { transformPage } from './base';

export interface TransformedTutorial extends ReturnType<typeof transformPage> {
  difficulty: 'Beginner' | 'Intermediate' | 'Advanced';
  repoUrl: string | null;
  prerequisites: string[];
}

export function transformTutorial(page: PageObjectResponse): TransformedTutorial {
  const base = transformPage(page);
  const props = page.properties;

  return {
    ...base,
    difficulty: (props.Difficulty?.select?.name || 'Intermediate') as TransformedTutorial['difficulty'],
    repoUrl: props.CodeRepo?.url || null,
    prerequisites: extractMultiSelect(props.Prerequisites),
  };
}
```

### 3. Wire into Fetcher
```typescript
// lib/notion/fetchers.ts
import { transformTutorial } from '@/lib/notion/transformers/tutorial';

export async function getTutorials() {
  const response = await notion.databases.query({ database_id: env.NOTION_TUTORIALS_ID });
  return response.results.map(transformTutorial);
}
```

---

## 🎨 Advanced Patterns

### Handling Relations & Rollups
```typescript
function extractRelation(prop: any) {
  return prop?.relation?.map((r: any) => r.id) || [];
}

// Example: Link authors to posts
const authorIds = extractRelation(props.Authors);
// Resolve author data in parallel
const authors = await Promise.all(
  authorIds.map(id => notion.pages.retrieve({ page_id: id }))
);
```

### Custom Property Validation (Zod)
```typescript
import { z } from 'zod';

const tutorialSchema = z.object({
  slug: z.string().regex(/^[a-z0-9-]+$/),
  date: z.date(),
  difficulty: z.enum(['Beginner', 'Intermediate', 'Advanced']),
});

export function validateAndTransform(page: PageObjectResponse) {
  const raw = transformTutorial(page);
  return tutorialSchema.parse(raw); // Throws clear error if Notion schema drifts
}
```

---

## ⚡ Performance Optimization

| Technique | Impact | Implementation |
|-----------|--------|----------------|
| **Memoize extractors** | Faster repeated calls | `const extractText = memoize((prop) => ...)` |
| **Parallel resolution** | Cuts relation fetch time by ~60% | `Promise.allSettled()` |
| **Serialize before cache** | Reduces Next.js serialization overhead | `JSON.parse(JSON.stringify(transformed))` |
| **Skip unused properties** | Smaller payloads | Only map what UI consumes |

> 💡 **Pro tip**: Use `React.cache()` around fetchers that call transformers to avoid re-parsing identical Notion responses during a single request.

---

## 🚨 Troubleshooting Transformers

| Symptom | Cause | Fix |
|---------|-------|-----|
| `undefined is not an object` | Property name mismatch or missing block | Add optional chaining (`?.`) or fallback values |
| `Date invalid / NaN` | Notion stores relative dates incorrectly | Use `prop.date.start` directly, parse with `new Date()` |
| `Zod validation fails in prod` | Notion schema changed but transformer didn't | Run `pnpm validate:schema`, update extractors |
| Slow page load with many relations | Sequential API calls | Switch to `Promise.all()` or use Notion rollups |
| Hydration error after transform | Non-serializable data (Date, undefined) | Convert dates to ISO strings, remove `undefined` keys |

> ❓ **Still stuck?** Check [[Notion API Issues]] or log raw responses with `console.log(JSON.stringify(page, null, 2))`.

---

*➡️ Next: Scale content attribution in [[Extending the Authors System]]*