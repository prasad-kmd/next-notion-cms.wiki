# 🧱 Notion Block Support Reference

This page documents how Notion blocks transform into React components in `next-notion-cms`. Understanding block support helps you write content that renders predictably and leverages advanced features like syntax highlighting, math rendering, and interactive elements.

> 📦 **Transformation pipeline**: Notion API → Block JSON → Custom Transformers → React Components → HTML/CSS

---

## ✅ Fully Supported Blocks

| Notion Block | Renders As | Features | Example |
|--------------|-----------|----------|---------|
| `paragraph` | `<p>` | Rich text, inline code, links, emojis | Standard text |
| `heading_1/2/3` | `<h1>`/`<h2>`/`<h3>` | Auto-anchors, TOC generation | `## Installation` |
| `bulleted_list` | `<ul><li>` | Nested lists, indentation | • Item 1<br>  • Subitem |
| `numbered_list` | `<ol><li>` | Auto-numbering, nested | 1. Step one<br>  2. Step two |
| `to_do` | `<input type="checkbox">` | Interactive, stateless | ☑️ Task complete |
| `toggle` | `<details><summary>` | Collapsible, accessible | `> 🔽 Expand for details` |
| `quote` | `<blockquote>` | Styled border, italic | `> "Code is poetry"` |
| `divider` | `<hr>` | Semantic separator | Horizontal rule |
| `callout` | `<div class="callout">` | Icons, alerts, GitHub style | `> [!NOTE] Important` |
| `code` | `<pre><code>` | Shiki highlighting, copy button | ````ts<br>const x = 1;```` |
| `equation` | KaTeX rendered | Inline & block math | `$$E = mc^2$$` |
| `image` | `<img>` with optimization | Lazy load, blur placeholder, responsive | `![Alt](url)` |
| `video` | `<video>` or embed | Auto-play muted, controls | Notion native video |
| `embed` | `<iframe>` | YouTube, CodeSandbox, Figma, etc. | `https://youtu.be/...` |
| `table` | `<table>` | Styled headers, responsive scroll | Markdown-style tables |
| `synced_block` | Duplicated content | Cross-post updates, reusable snippets | Template blocks |
| `pdf` | `<iframe>` viewer | Scrollable, zoomable | Uploaded PDFs |

---

## ⚠️ Partially Supported Blocks

| Block | Behavior | Workaround |
|-------|----------|------------|
| `bookmark` | Shows URL preview | Use `embed` for full iframe preview |
| `link_to_page` | Renders as text link | Use standard links or copy content |
| `child_page` | Inline embed | Move to `/wiki/` or link externally |
| `audio` | Basic `<audio>` tag | Use `embed` with SoundCloud/Spotify |
| `file` | Download link | Host externally, link in text |
| `column` / `column_list` | Flattened to linear | Use tables or manual spacing |
| `breadcrumb` | Ignored | Use site navigation instead |

> 💡 **Why partial?**: Notion's API returns complex nested structures. The CMS prioritizes stability & performance over experimental blocks.

---

## 🎨 GitHub-Style Alerts (Callout Transformation)

Notion callouts starting with `> [!TYPE]` are automatically transformed:

```markdown
> [!NOTE]
> Standard information, tips, or context.

> [!TIP]
> Helpful advice or best practices.

> [!WARNING]
> Potential issues or important cautions.

> [!CAUTION]
> Critical steps that could break something.

> [!IMPORTANT]
> Key takeaways or requirements.
```

✅ **Renders as**: Styled callout with icon, semantic `<aside>`, accessible `aria-label`.

> 🔄 **Custom alert types**: Add to `lib/transformers/callout.ts` to support project-specific labels.

---

## 📝 Code Block Features

### Language Detection
```markdown
```ts      → TypeScript
```py      → Python
```sh      → Shell/Bash
```json    → JSON
```jsx     → React JSX
```css     → CSS
```md      → Markdown
```rust    → Rust
```go      → Go
```

### Advanced Features
- ✅ Syntax highlighting via `shiki` (lazy-loaded)
- ✅ Copy-to-clipboard button
- ✅ Line numbers (toggle via `lib/config.ts`)
- ✅ Diff highlighting (`+`/`-` lines)
- ✅ Title support: ````ts title="config.ts"````
- ✅ Theme switching (light/dark/system)

> ⚠️ **Limitation**: Shiki loads on demand. First code block may flash unstyled until bundle loads.

---

## 🔢 Math & KaTeX Rendering

### Inline Math
```markdown
The probability density is $f(x) = \frac{1}{\sigma\sqrt{2\pi}} e^{-\frac{(x-\mu)^2}{2\sigma^2}}$
```

### Block Math
```markdown
$$
\int_0^\infty e^{-x} dx = 1
$$
```

✅ **Features**:
- Auto-rendered via `rehype-katex`
- Responsive scaling
- Dark mode compatible
- Accessibility via MathML fallback

> 🐛 **Common error**: Unescaped `&`, `<`, `>` in LaTeX → render breaks. Use `\&`, `\lt`, `\gt`.

---

## 🧩 Interactive Elements

### Quizzes (Tutorial Enhancement)
```markdown
> [!QUIZ question="What does ISR stand for?"]
> - [ ] Incremental Static Regeneration ✅
> - [ ] Integrated Server Rendering
> - [ ] Instant Site Reload
> 
> > [!ANSWER]
> > **Incremental Static Regeneration** allows updating static content after build.
```

✅ **Renders as**: Accessible, keyboard-navigable quiz with instant feedback.

### Progress Trackers
- Reading progress bar (auto-calculated from content height)
- Code block line highlighting (`{1-3,5}`)
- Anchor navigation for headings

---

## 🔄 Custom Block Transformers

Extend rendering by modifying `lib/transformers/blocks.ts`:

```typescript
export function renderCustomBlock(block: BlockObjectResponse) {
  if (block.type === 'unsupported') {
    return <div className="notice">⚠️ Unsupported block: {block.type}</div>;
  }
  // Add custom renderers for synced blocks, breadcrumbs, etc.
}
```

> 📦 **Plugin architecture**: Each block type maps to a React component. Override in `components/notion/blocks/`.

---

## 📊 Block Support Matrix

| Block | Text | Code | Math | Media | Interactive | Status |
|-------|------|------|------|-------|-------------|--------|
| Paragraph | ✅ | ❌ | ✅ | ✅ | ❌ | Stable |
| Heading | ✅ | ❌ | ✅ | ❌ | ❌ | Stable |
| List | ✅ | ❌ | ❌ | ❌ | ✅ | Stable |
| Code | ✅ | ✅ | ❌ | ❌ | ❌ | Stable |
| Callout | ✅ | ❌ | ✅ | ✅ | ❌ | Stable |
| Equation | ❌ | ❌ | ✅ | ❌ | ❌ | Stable |
| Image | ❌ | ❌ | ❌ | ✅ | ❌ | Stable |
| Toggle | ✅ | ❌ | ✅ | ✅ | ✅ | Stable |
| Quiz | ❌ | ❌ | ✅ | ❌ | ✅ | Experimental |
| Synced | ✅ | ✅ | ✅ | ✅ | ❌ | Beta |

---

## 🚨 Troubleshooting Block Rendering

| Issue | Cause | Fix |
|-------|-------|-----|
| Code blocks not highlighted | Missing language specifier | Add ````ts`, ````py`, etc. |
| Math shows raw LaTeX | KaTeX CSS not loaded | Check `rehype-katex` import |
| Callout not styled | Missing `> [!TYPE]` prefix | Use exact GitHub alert syntax |
| Images broken | External URL or deleted | Re-upload via Notion native block |
| Toggle not collapsible | Custom CSS conflict | Remove `display: none` overrides |
| Quiz not interactive | Client component hydration error | Ensure `use client` in wrapper |

> 💡 **Pro tip**: Use Notion's `Preview` mode before publishing to verify block rendering locally.

---

*➡️ Next: Migrate existing Markdown content to Notion in [[Migration from Git-Based CMS]]*