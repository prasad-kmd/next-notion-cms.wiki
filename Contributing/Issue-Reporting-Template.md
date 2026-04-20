# 🐛 Issue Reporting Template

Well-structured issues help maintainers triage, reproduce, and fix problems faster. Use these templates to ensure your report gets attention.

> ⏱️ **Read time**: ~5 minutes  
> 🔍 **Rule**: Search existing issues before creating a new one.

---

## 🔍 Before Filing

1. Search [open/closed issues](https://github.com/prasad-kmd/next-notion-cms/issues?q=)
2. Check [[Common Errors & Fixes]] and [[Troubleshooting]] wiki pages
3. Verify your local environment matches [[Prerequisites]]
4. Reproduce on `main` branch, not a fork

---

## 🐛 Bug Report Template

```markdown
## 📋 Bug Description
<!-- Clear, concise description of what the bug is -->

## 🔁 Steps to Reproduce
1. Go to `...`
2. Click `...`
3. Observe `...`
4. Error appears: `...`

## 📸 Expected vs Actual Behavior
- **Expected**: `...`
- **Actual**: `...`

## 💻 Environment
- OS: `macOS 15 / Windows 11 / Ubuntu 24`
- Node: `v22.x.x`
- pnpm: `10.x.x`
- Browser: `Chrome 124 / Firefox 125`
- Deployment: `Local / Vercel Preview / Production`

## 📝 Additional Context
<!-- Logs, screenshots, network tabs, `.env` snippets (NO SECRETS) -->
```

---

## 💡 Feature Request Template

```markdown
## 📋 Problem Statement
<!-- What limitation or friction does this solve? -->

## 💡 Proposed Solution
<!-- How should it work? Include UX flow or API shape if applicable -->

## 🔄 Alternatives Considered
<!-- What other approaches did you think about? Why rejected? -->

## 📊 Impact & Priority
- **User Impact**: High/Medium/Low
- **Complexity**: Easy/Medium/Hard
- **Dependencies**: `Better Auth`, `Notion API v2025`, etc.

## 📎 References / Mockups
<!-- Figma, screenshots, similar open-source implementations -->
```

---

## 📖 Documentation Issue Template

```markdown
## 📄 Page/Section
<!-- Link to wiki page or file path -->

## 📝 Issue Type
- [ ] Typo / Grammar
- [ ] Outdated Info
- [ ] Missing Step
- [ ] Broken Link
- [ ] Unclear Explanation

## ✍️ Current vs Suggested
- **Current**: `...`
- **Suggested**: `...`

## 🌐 Screenshot/Context
<!-- Highlight the confusing part -->
```

---

## 🏷️ Triage & Response Process

| Label | Meaning | Response Time |
|-------|---------|---------------|
| `bug` | Reproducable defect | 24-48 hrs |
| `enhancement` | New feature/improvement | 3-5 days |
| `question` | Usage help needed | 48 hrs |
| `docs` | Wiki/README updates | 5 days |
| `needs-reproduction` | Missing steps/env info | Author pinged |
| `wontfix` | Out of scope or duplicate | Closed with explanation |

> 💡 **Pro tip**: Add `good first issue` label to your report if you're willing to mentor a first-time contributor.

---

*➡️ Next: Learn how to write and maintain docs in [[Documentation Guidelines]]*