# 📚 Documentation Guidelines

Great documentation is as important as great code. This guide ensures the `next-notion-cms` wiki stays accurate, searchable, and contributor-friendly.

> ⏱️ **Read time**: ~10 minutes  
> 📖 **Philosophy**: Write for the reader, not the author.

---

## 🗺️ Wiki Structure & Hierarchy

The wiki follows a logical, task-oriented hierarchy:

```
🏠 Home
├── 🚀 Getting Started/
├── 📔 Notion CMS/
├── 🔐 Auth & Database/
├── ⚙️ Configuration/
├── 🎨 Frontend & Components/
├── 🛠️ Development/
├── 🌐 Deployment/
├── 🔍 Troubleshooting/
├── 📚 Advanced Topics/
└── 🤝 Contributing/
```

**Rules**:
- One concept per page
- Use folders for related topics
- Keep page titles under 40 characters
- Avoid nested pages > 3 levels deep

---

## ✍️ Writing Style & Tone

| Guideline | Example |
|-----------|---------|
| **Active voice** | ✅ "Run `pnpm dev` to start." ❌ "`pnpm dev` should be run." |
| **Concise** | ✅ "Configure `.env.local`." ❌ "In order to properly configure the environment variables..." |
| **Action-oriented** | Use verbs: Create, Configure, Verify, Test, Deploy |
| **Inclusive** | "They/them" or "You", avoid gendered terms |
| **Version-aware** | Note breaking changes: `v2.0+ requires...` |

> 📝 **Tone**: Professional, encouraging, and technically precise. Assume intermediate JS/Next.js knowledge.

---

## 🔗 Linking & Cross-References

### Internal Wiki Links
Use GitHub Wiki syntax:
```markdown
[[Page Name]]
[[Folder/Page Name]]
```
✅ Auto-resolves to correct URL. Case-sensitive. Hyphens for spaces.

### External Links
Always use full URLs with descriptive anchor text:
```markdown
✅ [Better Auth Documentation](https://better-auth.com/docs)
❌ Click here or [here](url)
```

### Source Code Links
Use permalinks to specific commits/branches:
```markdown
[lib/notion.ts](https://github.com/prasad-kmd/next-notion-cms/blob/main/lib/notion.ts)
```

---

## 🖼️ Screenshots, Diagrams & Code Blocks

### Screenshots
- Use PNG/WebP, < 200KB
- Add `alt` text describing what's shown
- Host in repo `/public/wiki/` or attach to PR
- Annotate with arrows/callouts if complex

### Mermaid Diagrams
GitHub Wiki renders natively:
````markdown
```mermaid
graph TD
  A[Start] --> B{Decision}
  B -->|Yes| C[Action]
  B -->|No| D[End]
```
````

### Code Blocks
Always specify language. Use callouts for context:
````markdown
```ts title="lib/auth.ts"
export const auth = betterAuth({ /* ... */ });
```

> [!NOTE]
> This requires `BETTER_AUTH_SECRET` in `.env.local`
````

---

## 🔄 Maintenance & Freshness

### Ownership Model
- Each page has an implicit "owner" (usually PR author)
- Contributors can suggest edits via PR or wiki edit
- Reviewers verify accuracy before merge

### Update Triggers
Update docs when:
- API changes or env vars added/removed
- Routing structure modified
- New feature or deprecation
- User reports confusion or broken steps

### "Last Updated" Footer
Add to bottom of frequently changing pages:
```markdown
> 🗓️ Last updated: 2026-04-20 • [[Edit this page]]
```

---

## 🛠️ Contributing to Documentation

### Wiki Edits (Quick Fixes)
1. Click "Edit" on wiki page
2. Make changes
3. Add commit message: `docs(wiki): fix typo in installation steps`
4. ✅ Publish

### PR-Driven Docs (Major Updates)
1. Edit markdown in `docs/` folder (if repo mirrors wiki)
2. Open PR with label `docs`
3. Follow [[Pull Request Process]]
4. Maintainer syncs to wiki after merge

> 💡 **Pro tip**: Use `git checkout gh-pages` to test wiki locally if repo mirrors wiki structure.

---

## 🚨 Common Documentation Pitfalls

| Pitfall | Impact | Fix |
|---------|--------|-----|
| Assuming prior knowledge | New users stuck | Add prerequisites or "Learn more" links |
| Outdated screenshots | Confusion, mistrust | Replace or remove, note version |
| Broken internal links | Dead ends | Test `[[Page Name]]` resolves |
| Overly verbose steps | Skipped reading | Use checklists, collapse advanced sections |
| No troubleshooting section | Repeated issues | Add "Common Errors" table per guide |

---

## 📋 Doc Quality Checklist

Before publishing:
- [ ] Title matches content exactly
- [ ] Prerequisites listed upfront
- [ ] Steps are numbered, actionable, and tested
- [ ] Code blocks copy-paste ready
- [ ] Internal/external links verified
- [ ] Screenshots current & annotated
- [ ] Troubleshooting/common errors included
- [ ] Tone consistent, jargon minimized

> 🤝 **Thank you for contributing!** Clear docs make `next-notion-cms` accessible to everyone.

---

*➡️ Next: Explore the project architecture in [[Architecture]] or review [[Changelog]] for recent updates*