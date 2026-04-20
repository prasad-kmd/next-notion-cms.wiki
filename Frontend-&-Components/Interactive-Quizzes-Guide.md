# 🧪 Interactive Quizzes Guide

Quizzes enhance tutorial engagement and knowledge retention. `next-notion-cms` parses Notion callouts into accessible, keyboard-navigable, client-side quiz components with local state persistence.

> ⏱️ **Setup time**: ~15 minutes  
> 🔧 **Architecture**: Notion callout → Custom transformer → React client component

> [!NOTE]
> This mentioned syntax isn't valid. Wait for the next update to see the correct syntax.


---

## 📐 Notion Syntax

Quizzes are authored using GitHub-style alert callouts in Notion:

```markdown
> [!QUIZ question="What does ISR stand for?"]
> - [ ] Incremental Static Regeneration ✅
> - [ ] Integrated Server Rendering
> - [ ] Instant Site Reload
> 
> > [!ANSWER]
> > **Incremental Static Regeneration** allows updating static content after build without full rebuilds.
```

✅ **Rules**:
- Must start with `> [!QUIZ question="..."]`
- Options use `- [ ]` syntax
- Correct answer marked with `✅` or `*correct*`
- Explanation in nested `> [!ANSWER]`

---

## ⚙️ Component Architecture

```tsx
"use client";

import { useState, useEffect } from "react";
import { motion, AnimatePresence } from "framer-motion"; // Optional

interface QuizProps {
  question: string;
  options: string[];
  correctIndex: number;
  explanation: string;
}

export function InteractiveQuiz({ question, options, correctIndex, explanation }: QuizProps) {
  const [selected, setSelected] = useState<number | null>(null);
  const [showAnswer, setShowAnswer] = useState(false);
  const [isCorrect, setIsCorrect] = useState<boolean | null>(null);

  const handleSubmit = (index: number) => {
    setSelected(index);
    setShowAnswer(true);
    setIsCorrect(index === correctIndex);
    
    // Optional: Track analytics
    trackQuizAttempt({ question, correct: index === correctIndex });
  };

  return (
    <div className="my-6 rounded-lg border bg-card p-6 shadow-sm">
      <h3 className="text-lg font-semibold">{question}</h3>
      <div className="mt-4 space-y-2">
        {options.map((opt, i) => (
          <button
            key={i}
            onClick={() => handleSubmit(i)}
            className={`w-full rounded-md p-3 text-left transition ${
              selected === i 
                ? isCorrect ? "bg-green-500/10 border-green-500" : "bg-red-500/10 border-red-500"
                : "hover:bg-muted"
            }`}
            aria-pressed={selected === i}
          >
            {opt.replace(" ✅", "")}
          </button>
        ))}
      </div>

      <AnimatePresence>
        {showAnswer && (
          <motion.div initial={{ opacity: 0, y: 10 }} animate={{ opacity: 1, y: 0 }}>
            <div className={`mt-4 rounded-md p-3 ${isCorrect ? "bg-green-500/10" : "bg-red-500/10"}`}>
              <p className="font-medium">{isCorrect ? "✅ Correct!" : "❌ Try again!"}</p>
              <p className="mt-2 text-sm text-muted-foreground">{explanation}</p>
            </div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
```

---

## ♿ Accessibility & UX

| Feature | Implementation |
|---------|----------------|
| **Keyboard nav** | `Tab` to options, `Enter/Space` to submit |
| **ARIA states** | `aria-pressed`, `aria-live="polite"` for results |
| **Screen readers** | Semantic `<fieldset>`/`<legend>` structure |
| **Focus management** | Auto-focus explanation after submit |
| **Reduced motion** | Disable `framer-motion` if `prefers-reduced-motion` |

---

## 📊 State Persistence & Analytics

### Local Storage Sync
```tsx
const storageKey = `quiz_${question.hashCode()}`;
useEffect(() => {
  const saved = localStorage.getItem(storageKey);
  if (saved) setSelected(JSON.parse(saved));
}, []);
```

### Analytics Hook
```tsx
function trackQuizAttempt({ question, correct }: { question: string; correct: boolean }) {
  if (typeof window !== "undefined") {
    window.gtag?.("event", "quiz_attempt", {
      question, correct, timestamp: Date.now()
    });
  }
}
```

---

## 🚨 Troubleshooting Quizzes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Quiz not rendering | Callout syntax mismatch | Ensure exact `> [!QUIZ]` format |
| Hydration error | Server/client state mismatch | Wrap in `useEffect`, use `mounted` guard |
| Options overlapping | CSS conflict with Tailwind prose | Check `@apply` overrides, use `space-y-2` |
| Answer not showing | `showAnswer` not toggling | Verify `handleSubmit` calls `setShowAnswer(true)` |
| Tracking blocked | Ad blocker or missing GA | Use `window.gtag?.()` optional chaining |

> 💡 **Pro tip**: Add `data-quiz-id` to wrapper for E2E testing with Playwright/Cypress.

---

*➡️ Next: Customize the visual identity in [[Design System & Theming]]*