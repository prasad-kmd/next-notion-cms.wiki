# 🧩 Custom Block Renderers

Notion blocks transform into React components via a registry pattern. This guide explains how to build, register, and style custom renderers for unsupported blocks, branded layouts, and interactive elements.

> ⏱️ **Implementation time**: ~20 minutes  
> 🔧 **Prerequisites**: Understanding of Notion block response types & Next.js RSC

---

## 📐 Renderer Architecture

```mermaid
graph TD
    A[Notion API Block] --> B[Block Type Router]
    B --> C{Registered?}
    C -->|Yes| D[Custom Renderer]
    C -->|No| E[Fallback Renderer]
    D --> F[Server/Client Component]
    E --> F
    F --> G[HTML Output]
    G --> H[Next.js Stream]
```

---

## 🛠️ Step 1: Renderer Registry Setup

```typescript
// lib/notion/renderers/registry.ts
import type { BlockObjectResponse } from '@notionhq/client/build/src/api-endpoints';
import type { ComponentType } from 'react';

export type NotionRenderer = ComponentType<{ block: BlockObjectResponse }>;

export const rendererRegistry: Record<string, NotionRenderer> = {
  paragraph: ParagraphRenderer,
  heading_1: HeadingRenderer,
  code: CodeRenderer,
  callout: CalloutRenderer,
  // Add custom renderers here
};
```

---

## 🎨 Step 2: Building a Custom Renderer

### Example: Branded Callout with Icons
```tsx
// components/notion/renderers/CustomCallout.tsx
"use client";
import { type BlockObjectResponse } from '@notionhq/client/build/src/api-endpoints';
import { useState } from 'react';

export function CustomCallout({ block }: { block: BlockObjectResponse }) {
  if (block.type !== 'callout') return null;
  
  const { icon, rich_text } = block.callout;
  const text = rich_text.map(t => t.plain_text).join('');
  
  const iconMap: Record<string, string> = {
    '🔔': '🔔', '⚠️': '⚠️', '💡': '💡', '✅': '✅'
  };

  return (
    <div className="my-4 rounded-lg border-l-4 border-primary bg-muted/30 p-4">
      <div className="flex items-start gap-3">
        <span className="text-xl">{iconMap[icon.emoji || ''] || '📌'}</span>
        <div className="flex-1">
          <p className="text-sm leading-relaxed">{text}</p>
        </div>
      </div>
    </div>
  );
}
```

### Register & Route
```typescript
// Add to registry
import { CustomCallout } from '@/components/notion/renderers/CustomCallout';

rendererRegistry.callout = CustomCallout;

// In transformer loop
const Renderer = rendererRegistry[block.type] || rendererRegistry.paragraph;
return <Renderer key={block.id} block={block} />;
```

---

## ⚡ Server vs Client Rendering

| Use Case | Strategy | Example |
|----------|----------|---------|
| **Static content** | Server Component | Headings, paragraphs, basic callouts |
| **Interactive elements** | Client Component (`"use client"`) | Quizzes, accordions, copy buttons |
| **Heavy libraries** | Dynamic Import | KaTeX, Shiki, video players |
| **SEO-critical** | Server + Client hydration | TOC, reading progress, schema |

### Dynamic Client Renderer
```tsx
import dynamic from 'next/dynamic';

const VideoPlayer = dynamic(() => import('@/components/notion/VideoPlayer'), {
  ssr: false,
  loading: () => <div className="aspect-video bg-muted animate-pulse" />,
});

rendererRegistry.video = ({ block }) => <VideoPlayer block={block} />;
```

---

## 🎨 Styling & Theme Integration

Custom renderers inherit CSS variables automatically:

```css
/* app/globals.css */
@utility callout-branded {
  @apply border-l-4 border-primary bg-primary/5;
}
@utility callout-warning {
  @apply border-l-4 border-yellow-500 bg-yellow-500/10;
}
```

Apply via class names or Tailwind `@apply`. Avoid inline styles for maintainability.

---

## 🧪 Testing Custom Renderers

1. **Unit**: Test with mocked Notion block objects
2. **Visual**: Use Storybook or `/notion-preview` dev route
3. **Accessibility**: Verify `aria-label`, contrast, keyboard nav
4. **Performance**: Check bundle impact with `@next/bundle-analyzer`

```typescript
// tests/renderers/CustomCallout.test.tsx
import { render, screen } from '@testing-library/react';
import { CustomCallout } from '@/components/notion/renderers/CustomCallout';

describe('CustomCallout', () => {
  it('renders emoji and text', () => {
    render(<CustomCallout block={mockCalloutBlock} />);
    expect(screen.getByText('Important note here')).toBeInTheDocument();
  });
});
```

---

## 🚨 Troubleshooting Renderers

| Symptom | Cause | Fix |
|---------|-------|-----|
| `Renderer not found` fallback | Block type not in registry | Add to `rendererRegistry` or implement wildcard handler |
| Hydration mismatch | Client/server output differs | Wrap interactive parts in `useEffect`, use `suppressHydrationWarning` |
| Styles not applying | Tailwind not scanning component | Add path to `tailwind.config.js` or use `@utility` |
| Slow render on large pages | Too many dynamic imports | Preload critical renderers, use `React.lazy` selectively |
| Missing block properties | Notion API changed or nested structure | Log `block[block.type]`, adjust accessor path |

> 💡 **Pro tip**: Create a `/debug/notion-blocks` route that renders raw block JSON for rapid iteration.

---

*➡️ Next: Contribute to the project in [[Contributing Guidelines]] or review [[Architecture]]*