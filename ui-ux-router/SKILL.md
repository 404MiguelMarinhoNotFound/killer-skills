---
name: ui-ux-router
description: Use FIRST, before loading any other UI, UX, visual design, styling, theming, layout, animation or motion, responsive, mobile-web, PWA, accessibility-audit, design-system, brand, mockup, Stitch, SwiftUI view, GSAP, Sonner, or shadcn skill. Use whenever a request builds, designs, restyles, redesigns, polishes, reviews, or audits an interface or user experience (landing pages, components, screens, dashboards, forms, chat and messaging UI, palettes, fonts, transitions, micro-interactions, jank, breakpoints, mockup images); when the user says the UI looks generic, feels off, feels janky, or asks to make it look or feel better; when asked to read around, survey, or combine the UI skills to improve a feature; or when it is unclear which ui-ux skill applies.
---

# UI-UX Router

## Overview

This is the entry point for every UI or UX task. It does not design anything itself. It picks the skill (or the small set of skills) that owns the job, loads it, and hands over the user's request.

There are 46 UI-UX skills in six groups: taste looks; taste images and spec; general and responsive; Apple native; Emil motion; GSAP. Many of them contradict each other. Their descriptions overlap heavily, so choosing by description match alone sends most requests to the wrong place. **Route with this procedure, not by keyword.**

The full per-skill index (paths, invocation flags, use and don't-use signals, known defects) is in `references/skill-index.md`. Read the entry for every skill you are about to load.

**Optional deep reference.** Only read it in these two cases:
- The index lacks a detail the task depends on, such as an exact value, a full rule list or a skill's verbatim wording.
- You are editing this router.

It lives in `references/deep/`. Open the matching section of `references/deep/skills-inventory.md`, or grep the per-family notes in `references/deep/research/`. Don't load them whole: the inventory is about 1,100 lines and each research file is 600–950 lines. When they disagree with the skill itself, the skill's own `SKILL.md` wins, because the notes are a snapshot.

## Procedure

Work through these five steps in order before writing any UI code.

### Step 1. Classify the request

Fill in these four slots from the request and the workspace. Look at the files and `package.json` rather than guessing.

| Slot | Values |
|---|---|
| **Platform** | web · mobile web or PWA · React Native or Expo · SwiftUI (iOS or macOS) · Swift language only · Google Stitch · images only |
| **Deliverable** | new UI code · change existing UI · review or audit (read-only) · plan · images · spec document · an answer or a name |
| **Subject** | look and layout · chat or messaging UI · motion · responsive or platform behavior · offline or install · library choice · data robustness · design system · whole-feature improvement |
| **Named thing** | a skill, a library (GSAP, Sonner, Motion, Reanimated, shadcn/ui), a look (brutalist, minimalist, Awwwards), a vendor system (Fluent, Carbon, GOV.UK) |

If the user named a skill, use it. If they named a library, a look or a vendor system, that decides the family.

### Step 2. Pick the primary skill (first match wins)

| # | If the request is… | Primary skill |
|---|---|---|
| 1 | It names a skill, slash command or folder | that skill |
| 2 | Asking to "read around the UI skills and improve X", "use the UI skills to improve", "do a full UI/UX pass on X", or a vague "make X better" about an existing feature, **with no single aspect named** | **Improve sweep**: follow `references/improve-sweep.md`. If one aspect is named (motion, mobile, accessibility, "feel alive"), this row doesn't match; continue at row 3. |
| 3 | SwiftUI views, state, layout, navigation, lists, SwiftUI animation, Liquid Glass, accessibility, Swift Charts, an Instruments `.trace` | `swiftui-expert-skill` |
| 4 | Swift language: concurrency, `Sendable`, actors, data races, Swift 6 migration, Swift Testing | `write-swift` |
| 5 | React Native or Expo motion, gestures, sheets, haptics, "stutters on device" | `animate-expo` |
| 6 | Images only: website section comps / app screen mockups / a brand identity board | `imagegen-frontend-web` / `imagegen-frontend-mobile` / `brandkit` |
| 7 | A `DESIGN.md` for Google Stitch | `stitch-design-taste` |
| 8 | The name of a motion effect | `animation-vocabulary` |
| 9 | Sonner (`toast()`, `<Toaster />`, Sonner bugs) | `ask-sonner` |
| 10 | The code already uses GSAP, or the user wants GSAP, timelines, pin or scrub, **and no look is named**. (If a look is named, row 30 picks the look skill and the GSAP API skill becomes its companion.) | The primary is the GSAP API skill for the named feature (`gsap-scrolltrigger`, `gsap-timeline`, `gsap-plugins`, `gsap-utils`, `gsap-performance`, or `gsap-core` for plain tweens). Add `gsap-react` for React or Next, or `gsap-frameworks` for Vue, Nuxt or Svelte. Add `gsap-core` only for tweens, eases, stagger or matchMedia questions. This row never adds a taste skill. |
| 11 | Which library to use for a listed task (toasts, ⌘K, drag and drop, charts, virtualization, state…) | `pick-ui-library` |
| 12 | Several variants of one piece to flip between and pick from | `prototype` |
| 13 | A verdict on a motion diff: block or approve | `review-animations` |
| 14 | Audit or improve all existing animations, or a motion roadmap | `improve-animations` |
| 15 | Where motion is missing: "feels static", "make it feel alive" (survey, not one component) | `find-animation-opportunities`. It is read-only. If the user asked you to make the change, implement the surviving suggestions with `animate` (web) or `animate-expo` (RN). |
| 16 | A website on a phone feels wrong: tap flash, stuck hover, `100vh`, input zoom, notch, URL bar | `mobile-native` |
| 17 | Web frames are dropping (jank, FPS, `will-change`) and the code is not GSAP | `animation-performance` |
| 18 | Apple-like physical feel on the web: springs, momentum, rubber-band, materials | `apple-design` + `animate` |
| 19 | Build one web animation or transition | `animate` |
| 20 | Motion craft question: should it animate, which curve, why it feels off | `emil-design-eng` |
| 21 | Service worker, offline, installable, manifest, Workbox, push | `pwa-development` |
| 22 | Stress test with worst-case data: long strings, RTL, empty, 1,000 rows | `break-ui` |
| 23 | An existing UI must work in a new context: print, email, tablet, landscape, touch | `design-responsive` |
| 24 | A CSS layout technique: container queries, `clamp()`, `dvh`, grid, breakpoint system | `responsive-design` |
| 25 | React + Tailwind mobile shell snippets: hamburger, swipe, `useMediaQuery`, safe area | `mobile-responsiveness` |
| 26 | Review or audit of general UI, UX or accessibility, read-only | `web-design-guidelines` |
| 27 | An **existing** UI looks generic or AI-made, and the fix is to upgrade it in place. ("Must not look AI-generated" for a *new* marketing page is row 32.) | `redesign-existing-projects` |
| 28 | The deliverable *is* a palette, font pairing, chart choice, landing structure or design-system recommendation for a product type or industry. (Building the page itself is a later row.) | `ui-ux-pro-max`. If the user also wants the page built, this is a sequential handoff (see Step 3). |
| 29 | The user names a vendor design system: Fluent, Material, Carbon, Polaris, Atlaskit, Primer, GOV.UK, USWDS. This includes dashboards and data tables. | `design-taste-frontend` (it maps the vendor to the official package). Don't add `ui-ux-pro-max`. |
| 30 | The user names a look, for any page type | Awwwards plus GSAP: `gpt-taste` + `gsap-scrolltrigger` (+ `gsap-react` on React or Next). Any other look that needs GSAP gets the GSAP API skill as its companion. Agency luxury: `high-end-visual-design`. Editorial flat: `minimalist-ui`. Swiss, brutalist or CRT: `industrial-brutalist-ui`. Old v1: `design-taste-frontend-v1` |
| 31 | "Design it as images, then build it" for a website | `image-to-code` |
| 32 | A new landing page, marketing site, portfolio, or a redesign of one, with no named look | `design-taste-frontend` |
| 33 | An admin dashboard or data-heavy screen with no named look or vendor system | `ui-ux-design` + `ui-ux-pro-max`. The companion is required. |
| 34 | Chat or messaging UI in a project **without** shadcn/ui (no `components.json`, like condiito): message rows and bubbles, message actions (copy, read aloud, reactions), thread scrolling and jump-to-latest, typing or thinking indicators, AI activity rows (tools, reasoning, sources, steps), inline citations, prompt input, attachments, system notes | `ui-ux-design` + `shadcn` as the **chat pattern reference** (read `rules/chat.md`; don't run its CLI or apply its styling rules). See the index Patch. |
| 35 | The project uses shadcn/ui (`components.json` exists), or the task is a shadcn job: add, search or update components, registries, presets, `components.json`, the shadcn MCP server, or turning a `DESIGN.md` into a shadcn theme | `shadcn` |
| 36 | Anything else: product screens, forms, components, building from a supplied screenshot or mock | `ui-ux-design` |

### Step 3. Add companions only where two jobs exist

The total is the primary plus at most two companions. In an improve sweep, the lens list in `improve-sweep.md` defines what to load instead, and this cap does not apply. Only these pairings are allowed:

- **`full-output-enforcement`** on top of any skill, when the user demands complete, untruncated output ("write all N", "full file", "don't truncate"). "No placeholders" counts only when it means "don't truncate the code". Design emptiness stays with the look skill.
- **A look skill plus the API skill.** The taste skill decides the look; `gsap-*` writes the GSAP calls. A taste skill is never a GSAP reference.
- **`gsap-react` or `gsap-frameworks` plus the GSAP API skill** being used (`gsap-scrolltrigger`, `gsap-timeline`, `gsap-plugins`).
- **`ui-ux-design` plus `ui-ux-pro-max`**, with pro-max supplying the palette, fonts and stack rules.
- **`swiftui-expert-skill` plus `write-swift`**, when a SwiftUI task hits concurrency or isolation.
- **`ui-ux-design` plus `shadcn`** for chat or messaging UI (row 34). `ui-ux-design` owns the build and the project's look; `shadcn` supplies the chat behaviour and composition rules from `rules/chat.md`.
- **Any primary plus `shadcn`** when the project has a `components.json`. The primary keeps its job (a look skill still decides the look); `shadcn` owns component choice, composition, the CLI and its styling rules.
- **`apple-design` plus `animate`.**
- **`prototype` plus `pick-ui-library`**, when a dependency choice comes up inside a prototype.
- **`improve-animations` plus `review-animations`**, only through `improve-animations execute`.

Required handoffs happen one after the other, not in parallel. The route line names the first skill and adds `then <skill>`:

- **`find-animation-opportunities` then `animate`** (or `animate-expo` on RN), when the user asked you to make the change. Each accepted suggestion is built with the second skill.
- **`ui-ux-pro-max` then the page's skill**, when the user wants a palette or fonts *and* the page. The palette and fonts the user asked for are constraints the page skill must apply, even if its own font rules differ.
- **`improve-animations` then `improve-animations execute`**, for changes to motion that already exists. Don't rebuild existing motion with `animate`.

Never combine:

- Two look owners. The look owners are every `ui-ux-taste-*` skill except `full-output-enforcement`, plus `ui-ux-design` and `hallmark`.
- `ui-ux-pro-max` with a taste skill.
- `imagegen-frontend-web` with `image-to-code`.
- `animation-performance` with `gsap-performance` on the same code.
- Emil motion skills with GSAP skills on the same element.

### Step 4. Check the gates

- **Explicit-only skills.** `pick-ui-library`, `prototype` and `review-animations` set `disable-model-invocation`. Load one only if the user names it, or if the user's main ask *is* that workflow (rows 11–13). A passing mention of "toasts", "prototype" or "review" doesn't count. `hallmark` is also treated as explicit-only: its own description claims every new page, but here a new landing page goes to `design-taste-frontend` (row 32) unless the user names Hallmark (row 1).
- **Screenshots.** A screenshot, Figma frame or mock that the user supplies never goes to `image-to-code`, because that skill ignores supplied images and generates its own. Use `ui-ux-design` with the image as the reference.
- **Platform words.** `mobile-native` is web on phones, not native. `apple-design` is web only. `write-swift` is not a UI skill. `animate-expo` is React Native, not web.
- **GSAP is not the default.** The `gsap-*` descriptions claim every animation request. Use GSAP only per row 10. Otherwise use Emil `animate`.
- **Ask at most one question**, and only when the platform or deliverable is unknown *and* the answer changes the route. Otherwise pick the default route and state your assumption.

### Step 5. Announce the route, then hand off

Print one line before starting work:

`UI-UX route: <primary> [+ <companion>…]. Why: <one clause>. Assuming: <only if you assumed something>.`

When row 2 matched, print the sweep line from `improve-sweep.md` instead.

Then hand off:

1. Find the skill by folder name (listed in the index). All UI-UX skills live in the `ui-ux/` folder next to this router's folder. Some are nested one level deeper in a family folder (`ui-ux-motion-emilkowalski/`, `ui-ux-motion-gsap/`). So look for `../ui-ux/**/<folder>/SKILL.md` relative to this file first, then `~/.cursor/skills/<folder>/SKILL.md`, then `~/.claude/skills/<folder>/SKILL.md`. If it isn't installed, say so and take the next matching row.
2. Read the whole SKILL.md, and only the reference files it points to for this task.
3. **Pass the user's actual request to the skill.** All Emil skills reply with one canned sentence and stop if they receive no question.
4. Apply the index's **Patch** notes for that skill; these correct wrong paths and broken samples. When skills disagree, follow `references/conflicts.md`.
5. Follow the chosen skill's own process. Re-route, by going back to Step 1, when the subject changes: for example, after the layout is built the user asks for motion.

## Common mistakes

| Mistake | Correct route |
|---|---|
| Routing on the folder (`ui-ux-motion-*` must be motion) | `write-swift` is Swift, `break-ui` is data, `full-output-enforcement` is output length. Use the index. |
| Loading two taste skills "to combine the best of both" | They contradict each other. One look owner. |
| Supplied screenshot sent to `image-to-code` | `ui-ux-design`, with the image as reference |
| "Animate this" sent to `gsap-core` because its description matches | `animate`, unless GSAP is named or the code already uses it |
| RN or SwiftUI sent to `mobile-native` or `apple-design` | `animate-expo` / `swiftui-expert-skill` |
| SwiftUI view work sent to `write-swift` | `swiftui-expert-skill` (add `write-swift` only for concurrency) |
| Admin dashboard sent to `design-taste-frontend` with no vendor system named | Its default look excludes dashboards. Use `ui-ux-design` + `ui-ux-pro-max` (row 33). If a vendor system is named, use `design-taste-frontend` (row 29). |
| Auto-loading `review-animations` because a diff contains CSS | It is explicit-only. |
| Refusing `pick-ui-library` or `prototype` when the user's whole request *is* "which library?" or "give me variants to flip through" | That counts as explicit. Load it (rows 11–12). |
| Treating "read around the UI skills and improve X" or "make the UI better" as one `ui-ux-design` task | Run the improve sweep (row 2). Several lenses, one merged findings list, fixes made under the skill that owns each one. |
| Loading an Emil skill without passing the question | It replies with its canned sentence and does nothing. |
| `ui-ux-design` chosen first because "it covers everything" | It is the last-resort row. More specific rows win. |
| Running `npx shadcn@latest init` or `add` in a project without `components.json` "to get the chat components" | That adds dependencies, CSS variables and a new design system. In such a project `shadcn` is a pattern reference only (row 34); install only when the user asks. |
| Applying shadcn's semantic-token rules (`bg-primary`, no raw hex) to a project with its own brand tokens | Those rules hold only in shadcn projects. Keep the project's tokens (see `conflicts.md`). |
