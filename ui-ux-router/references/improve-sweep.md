# Improve sweep

Use the improve sweep when the user wants an existing feature improved and hasn't said which aspect. Typical requests:

- "Read around the UI skills and improve X"
- "Use the UI skills to improve X"
- "Do a full UI/UX pass on X"
- "Polish X end to end"
- "Make X better", where X exists and no single aspect is named

A sweep looks at the target through several skills ("lenses"), merges their findings into one list, and then fixes the findings under the skill that owns each fix. Its output is a working, improved feature plus a short report, not a pile of separate reviews.

If the user names a single aspect ("improve the animations", "fix it on mobile"), this is not a sweep. Go back to the route table in `SKILL.md`.

## 1. Scope the target

Before reading any skill:

- Name the target: the feature, screen or component, plus its entry files. Use one target per sweep. If the request covers the whole app, list the screens and sweep the most important one first.
- Determine the platform from the files: web, mobile web, React Native, or SwiftUI.
- Check what exists: the project design source (router Step 1: a design or brand doc, `components.json`, tokens, existing components), the styling system, whether motion code is present, whether there's test data, and whether a phone viewport or PWA manifest exists.
- If the target is unknown, ask which screen or feature, and print `UI-UX route: improve sweep on pending. Lenses: pending your answer.` Ask about the platform in the same question only if `package.json` and the files don't already show it. Never assume web without evidence.

## 2. Pick the lenses

Use the lens set for the platform. Lenses marked "Always" always run. Load a conditional lens only when the request or the code shows its condition. If you can't tell, skip it with the reason `not shown`; don't guess. For the motion lens, check the code for existing animation before choosing between the two motion skills. Each lens is read-only at this stage.

**Web and mobile web (in this order):**

| Lens | Skill | Run it when |
|---|---|---|
| Guidelines and accessibility | `vercel-web-design-guidelines` | Always. Its rules are bundled, so it needs no network. |
| Visual craft (one owner) | `ui-ux-design`, using the in-place upgrade checklist in section 4. Only when the target is a marketing, landing or company site that the user agrees may be rebuilt on a new system: `design-taste-frontend` in report mode (its copy-lint and checker, no deal or build). Never an explicit-only taste classic. | Always. Exactly one. |
| Data robustness | `emil-break-ui` in report mode | The target renders user or remote data, such as lists, tables, names, counts or translations |
| Context and responsive | `shreyas-design-responsive` | The request or code shows more than one screen size or input type (responsive classes, media queries, a mobile viewport), or print or email use |
| Chat patterns | `shadcn` (`rules/chat.md` as a checklist only, no CLI) | The target is a chat or messaging surface: message lists, bubbles, message actions, AI activity rows, citations, a prompt input |
| Layout stability | `emil-fix-layout-shift` in `audit only` mode, reasoning from the code with its `CATALOG.md` (no installs, no browser); mark its findings as inferred | The target loads remote data, images, web fonts or banners, or the user mentions content jumping |
| Phone platform | `emil-mobile-native` | The request mentions phones, or the code has a mobile viewport meta tag or a PWA manifest |
| Motion | `emil-improve-animations` (audit) if motion code exists; `emil-find-animation-opportunities` if it doesn't | Always. Either may conclude that nothing should change. |
| Performance | `emil-animation-performance` (or `gsap-performance` for GSAP code) | Only when the user reports jank or the motion lens finds a frame-cost issue |

**SwiftUI:** Use `swiftui-expert-skill`'s "Review existing SwiftUI code" workflow across its topic router: state, view structure, layout, accessibility, animation, and performance. Add `emil-write-swift` if concurrency findings appear. If a `.trace` file exists, run its trace-driven workflow first.

**React Native:** Use `emil-animate-expo` for motion and gestures. For the visual lens, use `ui-ux-design`'s principles together with the `ui-ux-pro-max` `react-native` stack rules, and note that no RN-specific visual skill exists.

**Lens rules:**

- For each lens, load the skill's SKILL.md and pass it the target and the question "find problems, do not change code yet".
- Keep each lens to its own subject. Don't let the visual lens rewrite motion, or the motion lens restyle the layout.
- Never run two visual-craft owners.

## 3. Merge into one findings list

Combine all the lens output into a single table:

| ID | Lens (skill) | Finding | Evidence (file:line or screenshot) | Fix | Impact H/M/L | Risk H/M/L |
|---|---|---|---|---|---|---|

Rules for the merge:

- Merge duplicates. Several lenses often report the same contrast or touch-target issue.
- When two lenses disagree, apply `conflicts.md`. The skill that owns the subject wins. For example, `emil-animation-performance` wins on `will-change`, and the visual owner wins on fonts.
- Drop findings that only restate a skill's taste preference with no user-facing effect.
- Order by category, then impact: correctness and accessibility, then layout and responsive behavior, then data robustness, then visual craft, then motion, then performance tweaks.

## 4. Fix

- If the user asked to improve the feature, implement the high-impact, low-risk findings directly. List medium and high-risk items as proposals and ask before doing them.
- If the user only asked for a review, stop at the findings list.
- **In-place upgrade rules** (for the visual lens, and for router row 33 outside marketing sites):
  - Work in the existing stack; never migrate frameworks or styling systems. Check `package.json` before importing anything, and the Tailwind major version before touching its config.
  - Keep functionality: make small, reviewable changes and test after each one.
  - Fix in this order: fonts; colour and surface cleanup; hover, active and focus states; layout and spacing; generic components replaced with purposeful ones; loading, empty and error states; typography polish.
  - Look for what generic UIs leave out: a custom 404, a skip link, form validation and error messages, a favicon, `<title>`, description and share tags, no `href="#"` dead links, `alt=""` only on purely decorative images.
- Implement each finding under the skill that owns it, loading that skill if it isn't already loaded:
  - New motion (findings from `emil-find-animation-opportunities`): `emil-animate` (web) or `emil-animate-expo` (RN); `emil-choreograph` when several elements move together; `emil-gestures` when a finger drives it.
  - Changes to existing motion (findings from `emil-improve-animations`): `improve-animations execute`, which checks the result against `emil-review-animations`' standards afterwards.
  - Motion to delete or tone down: `emil-remove-animations`.
  - Animations that can't be interrupted: `emil-interrupt-ui`, on a local or test environment only.
  - Layout shift: `emil-fix-layout-shift`. Its browser recording and installs need the user's agreement; otherwise fix from the code.
  - Mobile chrome: `emil-mobile-native`.
  - Layout: `shreyas-design-responsive` or `wshobson-responsive-design`.
  - Visual: the single visual owner.
  - SwiftUI: `swiftui-expert-skill`.
- Keep the project's existing stack, tokens, components and design system. A sweep is not a rewrite or a framework migration.
- After each category of fixes, verify: run the build, tests and linters if they exist, and re-check the evidence for every finding fixed in that category.

## 5. Report

Return, in this order:

1. The route line: `UI-UX route: improve sweep on <target>. Lenses: <run>. Skipped: <lens: reason>.`
2. What changed, grouped by category, with file references.
3. Proposals not yet applied (medium or high risk), each with its finding ID.
4. Anything a lens could not check, such as no device for phone testing, no browser for layout-shift recording, or no `.trace` file.
