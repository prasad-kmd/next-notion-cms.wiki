# 📔 Notion API Issues

The Notion API is powerful but has strict limits, pagination rules, and schema requirements. This guide covers connection errors, rate limits, property mismatches, block parsing failures, and sync/revalidation problems.

> ⏱️ **Read time**: ~15 minutes  
> 📦 **API Version**: `2024-04-01` (ensure headers match)

---

## 🔗 Connection & Authentication Errors

| Error | Response Code | Cause | Fix |
|-------|--------------|-------|-----|
| `unauthorized` | `401` | Invalid/expired token or wrong token type | Verify token starts with `secret_`, regenerate if rotated |
| `forbidden` | `403` | Database not shared with integration | Open DB → `•••` → Connections → Add integration |
| `object_not_found` | `404` | Wrong DB ID or deleted database | Extract ID from URL, verify in Notion UI |
| `validation_error` | `400` | Malformed request or unsupported property type | Check payload structure, match `rich_text`/`select` schemas |

### Quick Connection Test
```bash
curl -s -o /dev/null -w "%{http_code}" \
  -H "Authorization: Bearer $NOTION_AUTH_TOKEN" \
  -H "Notion-Version: 2024-04-01" \
  "https://api.notion.com/v1/databases/$NOTION_BLOG_ID"
# Expected: 200
```

---

## 📄 Pagination & Query Limits

Notion returns max 100 items per request. Missing items usually mean unhandled pagination.

### Correct Pagination Pattern
```typescript
export async function getAllPublishedPosts(dbId: string) {
  let results = [];
  let hasMore = true;
  let cursor: string | undefined;

  while (hasMore) {
    const res = await notion.databases.query({
      database_id: dbId,
      filter: { property: 'Status', select: { equals: 'Published' } },
      start_cursor: cursor,
    });
    results.push(...res.results);
    hasMore = res.has_more;
    cursor = res.next_cursor || undefined;
  }
  return results;
}
```

> ⚠️ **Never** use `while(true)` without `has_more` check → infinite loop → rate limit ban.

---

## 🧱 Block Parsing & Transformation Failures

| Symptom | Cause | Fix |
|---------|-------|-----|
| `TypeError: Cannot read properties of undefined (reading 'type')` | Missing block type in response | Add fallback: `block.type || 'unsupported'` |
| Code blocks render as plain text | `rich_text` array empty or language missing | Check Notion block structure, ensure code language is set |
| Images 404 after render | Notion proxy URL expired or blocked | Use `next/image` with `remotePatterns: [{ hostname: "www.notion.so" }]` |
| Synced blocks crash | Nested structure exceeds transformer depth | Flatten or replace with reusable components |

### Debug Raw Block Structure
```typescript
// lib/notion/debug.ts
export function logBlockStructure(blocks: BlockObjectResponse[]) {
  blocks.forEach((b, i) => {
    console.log(`[${i}] ${b.type}:`, JSON.stringify(b[b.type as keyof typeof b], null, 2));
  });
}
```

---

## ⏱️ Rate Limits & Throttling

| Limit | Value | Behavior |
|-------|-------|----------|
| **Free Tier** | 3 requests/sec | `429 Too Many Requests` if exceeded |
| **Burst** | ~100 req/min | Temporary slowdown, not hard ban |
| **Retry-After** | Header in `429` response | Wait specified seconds before retrying |

### Exponential Backoff Implementation
```typescript
async function fetchWithRetry(fn: () => Promise<any>, retries = 3) {
  for (let i = 0; i < retries; i++) {
    try { return await fn(); }
    catch (err: any) {
      if (err?.status === 429 && i < retries - 1) {
        const delay = Math.pow(2, i) * 1000 + Math.random() * 1000;
        await new Promise(res => setTimeout(res, delay));
      } else throw err;
    }
  }
}
```

---

## 🔄 Sync & Revalidation Problems

| Issue | Cause | Fix |
|-------|-------|-----|
| Content not updating after Notion edit | ISR timer not expired | Trigger `/api/revalidate` or wait 1h |
| Webhook not firing | Notion webhooks not configured or URL blocked | Verify endpoint, check Vercel logs for `200 OK` |
| Stale-while-revalidate serving old data | CDN cache not purged | Use `Cache-Control: s-maxage=0` for auth routes |
| Duplicate pages appearing | `Status` filter missing or misnamed | Ensure `filter: { Status: { equals: 'Published' } }` |

> 💡 **Pro tip**: Add `console.log({ dbId, filter, resultsCount })` in fetchers to verify query accuracy.

---

## 🚨 Troubleshooting Checklist

- [ ] Token valid & starts with `secret_`
- [ ] All databases shared with integration
- [ ] Property names exactly match fetcher expectations (case-sensitive)
- [ ] Pagination handles `has_more` and `next_cursor`
- [ ] Rate limits respected (add backoff if needed)
- [ ] ISR revalidation endpoint working
- [ ] Block transformer covers all used Notion block types
- [ ] `Notion-Version` header matches `2024-04-01`

> ❓ **Still stuck?** 
> - Check Notion's [API Changelog](https://developers.notion.com/reference/changelog)
> - Verify against [[Database Schema Reference]]
> - Open issue with raw API response + fetcher code

---

*➡️ Next: Debug authentication in [[Auth Flow Problems]]*