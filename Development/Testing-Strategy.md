# 🧪 Testing Strategy

`next-notion-cms` follows the testing pyramid: fast unit tests, focused integration tests, and critical-path E2E tests. This guide covers tooling, setup, mocking strategies, and CI integration.

> ⏱️ **Setup time**: ~20 minutes  
> 📦 **Stack**: Vitest + React Testing Library + Playwright + MSW

---

## 📐 Testing Pyramid

```mermaid
graph TD
    A[E2E Tests ~10%] --> B[Critical user journeys, auth, checkout]
    B --> C[Integration ~30%] --> D[Components + API routes]
    D --> E[Unit ~60%] --> F[Pure functions, utils, schema validation]
```

---

## 🛠️ Tooling Configuration

### Vitest (`vitest.config.ts`)
```typescript
import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  test: {
    environment: 'jsdom',
    globals: true,
    setupFiles: ['./tests/setup.ts'],
    coverage: {
      provider: 'v8',
      reporter: ['text', 'json', 'html'],
    },
  },
});
```

### Playwright (`playwright.config.ts`)
- Tests run on Chromium, Firefox, WebKit
- Base URL: `http://localhost:3000`
- Auto-captures screenshots/videos on failure

---

## 🧩 Unit Testing Examples

### Utility Function
```typescript
// tests/lib/utils.test.ts
import { describe, it, expect } from 'vitest';
import { slugify } from '@/lib/utils';

describe('slugify', () => {
  it('converts spaces to hyphens', () => {
    expect(slugify('Hello World')).toBe('hello-world');
  });
  it('removes special characters', () => {
    expect(slugify('Next.js & TypeScript!')).toBe('nextjs--typescript');
  });
});
```

### Schema Validation
```typescript
describe('Zod Contact Schema', () => {
  it('rejects invalid email', () => {
    expect(() => contactSchema.parse({ email: 'invalid', message: 'hi' })).toThrow();
  });
  it('accepts valid payload', () => {
    const result = contactSchema.parse({ email: 'test@example.com', message: 'Hello' });
    expect(result).toHaveProperty('email');
  });
});
```

---

## 🔌 Integration Testing (Components)

```tsx
// tests/components/article-card.test.tsx
import { render, screen } from '@testing-library/react';
import { ArticleCard } from '@/components/content/article-card';

describe('ArticleCard', () => {
  const mockPost = {
    id: '1', title: 'Test Post', slug: 'test', date: new Date(),
    description: 'Short desc', authors: [], tags: []
  };

  it('renders title and description', () => {
    render(<ArticleCard post={mockPost} />);
    expect(screen.getByText('Test Post')).toBeInTheDocument();
    expect(screen.getByText('Short desc')).toBeInTheDocument();
  });

  it('links to correct slug', () => {
    render(<ArticleCard post={mockPost} />);
    expect(screen.getByRole('link')).toHaveAttribute('href', '/blog/test');
  });
});
```

---

## 🌐 E2E Testing (Playwright)

```typescript
// tests/e2e/home.spec.ts
import { test, expect } from '@playwright/test';

test('homepage loads and shows content', async ({ page }) => {
  await page.goto('/');
  await expect(page).toHaveTitle(/Engineering Workspace/);
  
  // Verify navigation
  await page.getByRole('link', { name: 'Blog' }).click();
  await expect(page).toHaveURL(/\/blog/);
});

test('auth flow works', async ({ page }) => {
  await page.goto('/auth/signin');
  await page.getByLabel('Email').fill('test@example.com');
  await page.getByLabel('Password').fill('password123');
  await page.getByRole('button', { name: 'Sign In' }).click();
  await expect(page).toHaveURL(/\/dashboard/);
});
```

---

## 🎭 Mocking Strategy

| Target | Tool | Why |
|--------|------|-----|
| **Notion API** | MSW or `__mocks__/@notionhq/client` | Avoid live calls, test error handling |
| **Supabase/Drizzle** | In-memory SQLite or `drizzle-orm/pg-core` mock | Fast, isolated DB tests |
| **Auth Session** | Mock `headers()` + `auth.api.getSession` | Test protected routes without tokens |
| **External Images** | `jest-image-snapshot` or Playwright `route.fulfill` | Consistent visual tests |

---

## 🚀 CI/CD Integration

```yaml
# .github/workflows/test.yml
name: Test & Lint
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v3
      - run: pnpm install
      - run: pnpm typecheck
      - run: pnpm lint
      - run: pnpm test:unit
      - run: pnpm test:e2e
        env:
          DATABASE_URL: postgresql://localhost/testdb
          NOTION_AUTH_TOKEN: mock_token
```

---

## 🚨 Troubleshooting Tests

| Symptom | Cause | Fix |
|---------|-------|-----|
| `ReferenceError: window is not defined` | Testing server code in JSDOM | Move to `server` environment or mock `globalThis` |
| E2E fails on CI but passes locally | Race condition or missing env | Add `await page.waitForSelector()`, seed test DB |
| Coverage drops unexpectedly | New untested code path | Write focused unit test for branch |
| MSW intercepts wrong route | RegExp mismatch in handlers | Verify URL pattern, use `http.get('/api/*')` |
| Playwright timeout | Slow dev server or heavy assets | Use `pnpm build && pnpm start` for E2E |

> 💡 **Pro tip**: Run `pnpm test:ui` for interactive Vitest dashboard. Great for debugging failing cases.

---

*➡️ Next: Fix issues faster with [[Debugging Tips]]*