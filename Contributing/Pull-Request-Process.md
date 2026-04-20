# 📦 Pull Request Process

A standardized PR workflow ensures code quality, fast reviews, and smooth deployments. Follow this guide from branch creation to merge.

> ⏱️ **Read time**: ~8 minutes  
> 🔄 **Cycle**: Branch → Commit → PR → Review → CI → Merge → Deploy

---

## 🧭 PR Lifecycle

```mermaid
graph LR
    A[Create Feature Branch] --> B[Develop & Test Locally]
    B --> C[Commit with Conventional Format]
    C --> D[Push & Open PR]
    D --> E{CI Passes?}
    E -->|No| F[Fix & Force Push]
    E -->|Yes| G[Request Review]
    G --> H{Approved?}
    H -->|No| I[Address Feedback]
    H -->|Yes| J[Merge & Deploy]
```

---

## ✅ Required Checks Before Submission

Before opening a PR, verify:
- [ ] `pnpm typecheck` passes with zero errors
- [ ] `pnpm lint` shows no warnings
- [ ] `pnpm test` passes (or new tests added)
- [ ] `pnpm format` applied
- [ ] No `console.log` or debug code committed
- [ ] Environment variables documented in PR description
- [ ] Screenshots/GIFs for UI changes
- [ ] Wiki/docs updated if public API changed

---

## 📋 PR Template Structure

When opening a PR, fill this template:

```markdown
## 📝 Summary
<!-- Brief description of changes. What problem does this solve? -->

## 🔍 Changes Made
- [ ] Feature: Added X to Y
- [ ] Fix: Resolved Z crash on mobile
- [ ] Refactor: Extracted component logic to hook
- [ ] Docs: Updated [[Page Name]]

## 🧪 Testing Steps
1. `pnpm dev`
2. Navigate to `/route`
3. Verify X behavior
4. Run `pnpm test`

## 📸 Screenshots / Video
<!-- Drag & drop UI changes here -->

## ⚠️ Breaking Changes?
- [ ] No
- [ ] Yes → Describe migration steps:

## 🏷️ Labels
<!-- Add: `enhancement`, `bug`, `documentation`, `needs-review` -->
```

---

## 👁️ Review Guidelines

### For Reviewers
- **Readability**: Is the code clear without comments?
- **Correctness**: Does it handle edge cases & errors?
- **Performance**: Any unnecessary re-renders or heavy imports?
- **Security**: Input validated? Secrets exposed? RLS enforced?
- **Tests**: New logic covered? Mocks appropriate?

### Response SLA
- **Initial review**: Within 48 hours
- **Follow-up**: Within 24 hours of author response
- **Blockers**: Clearly state `🔴 Blocked: [reason]` with actionable fix

---

## 🔄 Merge Strategy

| Branch Type | Merge Method | Why |
|-------------|--------------|-----|
| `main` | Squash & Merge | Keeps history clean, atomic commits |
| `release/*` | Merge Commit | Preserves feature branches for rollback |
| `docs/*` | Squash & Merge | Low risk, fast iteration |

> ✅ **Always delete source branch** after merge to keep repo tidy.

---

## 🚨 Common Rejection Reasons

| Reason | Fix |
|--------|-----|
| Failing CI | Run `pnpm pre-commit` locally, fix lints/types |
| Missing tests | Add Vitest/Playwright coverage for new logic |
| Hardcoded values | Move to `env.ts` or config file |
| Large PR (>500 LOC) | Split into smaller, focused PRs |
| No screenshots (UI) | Attach before/after or Loom recording |
| Docs not updated | Edit relevant wiki page or add inline JSDoc |

> 💡 **Pro tip**: Open a draft PR early for feedback on architecture or API design.

---

*➡️ Next: Report bugs or request features via [[Issue Reporting Template]]*