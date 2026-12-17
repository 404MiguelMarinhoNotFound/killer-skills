---
name: ui-ux-router
description: Use FIRST, before loading any other UI, UX, visual design, styling, theming, layout, animation or motion, responsive, mobile-web, PWA, accessibility-audit, design-system, brand, mockup, Stitch, SwiftUI view, GSAP, Sonner, or shadcn skill. Use whenever a request builds, designs, restyles, redesigns, polishes, reviews, or audits an interface or user experience (landing pages, components, screens, dashboards, forms, chat and messaging UI, palettes, fonts, transitions, micro-interactions, staggered or choreographed motion, drag and swipe gestures, layout shift, jank, breakpoints, mockup images); when the user says the UI looks generic, feels off, feels janky, jumps around, has too much animation, or asks to make it look or feel better; when asked to read around, survey, or combine the UI skills to improve a feature; or when it is unclear which ui-ux skill applies.
---

# UI-UX Router

## Overview

This is the entry point for every UI or UX task. It does not design anything itself. It picks the skill (or the small set of skills) that owns the job, loads it, and hands over the user's request.

There are 53 UI-UX skills in six groups: taste looks; taste images and spec; general and responsive; Apple native; Emil motion; GSAP. Many of them contradict each other. Their descriptions overlap heavily, so choosing by description match alone sends most requests to the wrong place. **Route with this procedure, not by keyword.**

The full per-skill index (paths, invocation flags, use and don't-use signals, known defects) is in `references/skill-index.md`. Read the entry for every skill you are about to load.

**The project's own design always wins.** Every skill here ships its own default look, fonts, tokens, libraries and component conventions. Where the project already has its own (Step 1 finds them), the project's choice wins over any skill's default, and a skill's styling rules apply only inside the kind of project they were written for. Never add a second design system next to an existing one unless the user asks.

## Procedure

Work through these five steps in order before writing any UI code.

### Step 1. Classify the request

Fill in these five slots from the request and the workspace. Look at the files and `package.json` rather than guessing.

| Slot | Values |
|---|---|
| **Platform** | web · mobile web or PWA · React Native or Expo · SwiftUI (iOS or macOS) · Swift language only · Google Stitch · images only |
| **Deliverable** | new UI code · change existing UI · review or audit (read-only) · plan · images · spec document · an answer or a name |
| **Subject** | look and layout · chat or messaging UI · motion · responsive or platform behavior · offline or install · library choice · data robustness · design system · whole-feature improvement |
| **Named thing** | a skill, a library (GSAP, Sonner, Motion, Reanimated, shadcn/ui), a look (brutalist, minimalist, Awwwards), a vendor system (Fluent, Carbon, GOV.UK) |
| **Project design source** | Check in this order and note every one that exists: (1) a design or brand document the project's instruction files point to (`AGENTS.md`, `CLAUDE.md`, a contributing guide), or a root `DESIGN.md`; (2) shadcn/ui, shown by `components.json`; (3) existing tokens: CSS variables, a Tailwind theme, a tokens file; (4) existing components the task would touch (a drawer, a toast, a scroll-to-bottom hook); (5) none |

If the user named a skill, use it. If they named a library, a look or a vendor system, that decides the family. The project design source does not change the route; it constrains every skill you load (see the Overview).

### Step 2. Pick the primary skill (first match wins)

| # | If the request is… | Primary skill |
|---|---|---|
| 1 | It names a skill, slash command or folder | that skill |
| 2 | Asking to "read around the UI skills and improve X", "use the UI skills to improve", "do a full UI/UX pass on X", or a vague "make X better" about an existing feature, **with no single aspect named** | **Improve sweep**: follow `references/improve-sweep.md`. If one aspect is named (motion, mobile, accessibility, "feel alive"), this row doesn't match; continue at row 3. |
| 3 | SwiftUI views, state, layout, navigation, lists, SwiftUI animation, Liquid Glass, accessibility, Swift Charts, an Instruments `.trace` | `swiftui-expert-skill` |
| 4 | Swift language: concurrency, `Sendable`, actors, data races, Swift 6 migration, Swift Testing | `emil-write-swift` |
| 5 | React Native or Expo motion, gestures, sheets, haptics, "stutters on device" | `emil-animate-expo` |
| 6 | Images only: website section comps / app screen mockups / a brand identity board | `taste-imagegen-frontend-web` / `taste-imagegen-frontend-mobile` / `taste-brandkit` |
| 7 | A `DESIGN.md` for Google Stitch | `stitch-design-taste` |
| 8 | The name of a motion effect | `emil-animation-vocabulary` |
| 9 | Sonner (`toast()`, `<Toaster />`, Sonner bugs) | `emil-ask-sonner` |
| 10 | The code already uses GSAP, or the user wants GSAP, timelines, pin or scrub, **and no look is named**. (If a look is named, row 36 picks the look skill and the GSAP API skill becomes its companion.) | The primary is the GSAP API skill for the named feature (`gsap-scrolltrigger`, `gsap-timeline`, `gsap-plugins`, `gsap-utils`, `gsap-performance`, or `gsap-core` for plain tweens). Add `gsap-react` for React or Next, or `gsap-frameworks` for Vue, Nuxt or Svelte. Add `gsap-core` only for tweens, eases, stagger or matchMedia questions. This row never adds a taste skill. |
| 11 | Which library to use for a listed task (toasts, ⌘K, drag and drop, charts, virtualization, state…) | `emil-pick-ui-library` |
| 12 | Several variants of one piece to flip between and pick from | `emil-prototype` |
| 13 | Turn this session's design corrections into lasting rules ("remember this", "stop making that mistake") | `emil-learn-taste` |
| 14 | A verdict on a motion diff: block or approve | `emil-review-animations` |
| 15 | An animation jumps or restarts when triggered quickly, can't be stopped or reversed mid-flight, or ignores clicks until it finishes | `emil-interrupt-ui` |
| 16 | Audit or improve the existing animations, or a motion roadmap. ("Too much motion" is row 17.) | `emil-improve-animations` |
| 17 | The motion feels slow, excessive or over-animated: tone it down, or decide what to remove | `emil-remove-animations` |
| 18 | Where motion is missing: "feels static", "make it feel alive" (survey, not one component) | `emil-find-animation-opportunities`. It is read-only. If the user asked you to make the change, implement the surviving suggestions with `emil-animate` (web) or `emil-animate-expo` (RN). |
| 19 | Content jumps while loading or after a click: fonts, images or data arriving, a banner pushing the page, a button that moves before the tap lands, CLS | `emil-fix-layout-shift` |
| 20 | A website on a phone feels wrong: tap flash, stuck hover, `100vh`, input zoom, notch, URL bar | `emil-mobile-native` |
| 21 | Web frames are dropping (jank, FPS, `will-change`) and the code is not GSAP. (A drag or swipe that trails the finger or jumps on release is row 22 first.) | `emil-animation-performance` |
| 22 | The user's finger drives it on the web: drag, swipe, fling, a sheet or drawer with snap points, swipe-to-dismiss, drag-to-reorder, pull-to-refresh, hold-to-confirm; or a gesture lags, trails the finger or jumps on release | `emil-gestures` |
| 23 | Apple-like physical feel on the web: springs, momentum, rubber-band, materials | `emil-apple-design` + `emil-animate` |
| 24 | Several elements move on one event: a staggered list or grid, a hero entrance, a view swap in one container, a multi-step flow, an item leaving while its siblings close the gap; or it "feels mechanical" or "too much at once" | `emil-choreograph` |
| 25 | Build one web animation or transition | `emil-animate` |
| 26 | Motion craft question: should it animate, which curve, why it feels off | `emil-design-eng` |
| 27 | Service worker, offline, installable, manifest, Workbox, push | `claude-bootstrap-pwa-development` |
| 28 | Stress test with worst-case data: long strings, RTL, empty, 1,000 rows | `emil-break-ui` |
| 29 | An existing UI must work in a new context: print, email, tablet, landscape, touch | `shreyas-design-responsive` |
| 30 | A CSS layout technique: container queries, `clamp()`, `dvh`, grid, breakpoint system | `wshobson-responsive-design` |
| 31 | React + Tailwind mobile shell snippets: hamburger, swipe, `useMediaQuery`, safe area | `hoodini-mobile-responsiveness` |
| 32 | Review or audit of general UI, UX or accessibility, read-only | `vercel-web-design-guidelines` |
| 33 | An **existing** UI looks generic or AI-made, and the fix is to upgrade it in place. ("Must not look AI-generated" for a *new* marketing page is row 38.) | A marketing, landing or company site that may be rebuilt on a new system: `design-taste-frontend`, in the project's own stack. Anything else (app screens, dashboards, forms, or a site whose design system must stay): `vercel-web-design-guidelines` as the read-only audit, then `ui-ux-design` to fix it in place under `improve-sweep.md` section 4. If the user names Hallmark: `hallmark redesign <path>` (row 1). |
| 34 | The deliverable *is* a palette, font pairing, chart choice, landing structure or design-system recommendation for a product type or industry. (Building the page itself is a later row.) | `ui-ux-pro-max`. If the user also wants the page built, this is a sequential handoff (see Step 3). |
| 35 | The user names a vendor design system: Fluent, Material, Carbon, Polaris, Atlaskit, Primer, GOV.UK, USWDS. This includes dashboards and data tables. | `ui-ux-design` builds with the vendor's official package. For which package and how to wire it, read `design-taste-frontend-v2-experimental` section 2.A and Appendices A-B as a lookup table only (not as a look owner; its install lines go through the Step 4 gate). Don't add `ui-ux-pro-max`. |
| 36 | The user names a look, for any page type | Awwwards plus GSAP: `gpt-taste` + `gsap-scrolltrigger` (+ `gsap-react` on React or Next). Any other look that needs GSAP gets the GSAP API skill as its companion. Agency luxury: `taste-high-end-visual-design`. Editorial flat: `taste-minimalist-ui`. Swiss, brutalist or CRT: `taste-industrial-brutalist-ui`. The pre-2.5 dial-driven taste skill: `design-taste-frontend-v2-experimental`. Old v1: `design-taste-frontend-v1`. These are explicit-only: this row fires only when the user's own words name the look or the skill (see Step 4). |
| 37 | "Design it as images, then build it" for a website | `taste-image-to-code` |
| 38 | A new landing page, company or marketing site, portfolio, or a rebuild of one, with no named look | `design-taste-frontend` (tasteskill 2.5). In an existing project whose design source (Step 1) must be kept, it would replace that system: ask first, or use `ui-ux-design`. Without Node 22+ and Chrome, use `ui-ux-design` and say why. |
| 39 | An admin dashboard or data-heavy screen with no named look or vendor system | `ui-ux-design` + `ui-ux-pro-max`. The companion is required. |
| 40 | Chat or messaging UI in a project **without** shadcn/ui (no `components.json`): message rows and bubbles, message actions (copy, read aloud, reactions), thread scrolling and jump-to-latest, typing or thinking indicators, AI activity rows (tools, reasoning, sources, steps), inline citations, prompt input, attachments, system notes | `ui-ux-design` + `shadcn` as the **chat pattern reference** (read `rules/chat.md`; don't run its CLI or apply its styling rules). See the index Patch. |
| 41 | The project uses shadcn/ui (`components.json` exists), or the task is a shadcn job: add, search or update components, registries, presets, `components.json`, the shadcn MCP server, or turning a `DESIGN.md` into a shadcn theme | `shadcn` |
| 42 | Anything else: product screens, forms, components, building from a supplied screenshot or mock | `ui-ux-design` |

### Step 3. Add companions only where two jobs exist

The total is the primary plus at most two companions. In an improve sweep, the lens list in `improve-sweep.md` defines what to load instead, and this cap does not apply. Only these pairings are allowed:

- **Complete-output requests** ("write all N", "full file", "don't truncate") need no companion skill. Tell the chosen skill that every deliverable is written in full: no `// ...`, `// rest of code`, `TODO` or "similar to above" stubs; count the deliverables first and check the count at the end. If the reply nears its length limit, stop at a clean boundary (the end of a file or section) and end with `[PAUSED — X of Y complete. Send "continue" to resume from: <next section>]`; on "continue", resume with no recap. "No placeholders" counts only when it means "don't truncate the code"; design emptiness stays with the look skill.
- **A look skill plus the API skill.** The taste skill decides the look; `gsap-*` writes the GSAP calls. A taste skill is never a GSAP reference.
- **`gsap-react` or `gsap-frameworks` plus the GSAP API skill** being used (`gsap-scrolltrigger`, `gsap-timeline`, `gsap-plugins`).
- **`ui-ux-design` plus `ui-ux-pro-max`**, with pro-max supplying the palette, fonts and stack rules.
- **`swiftui-expert-skill` plus `emil-write-swift`**, when a SwiftUI task hits concurrency or isolation.
- **`ui-ux-design` plus `shadcn`** for chat or messaging UI (row 40). `ui-ux-design` owns the build and the project's look; `shadcn` supplies the chat behaviour and composition rules from `rules/chat.md`.
- **Any primary plus `shadcn`** when the project has a `components.json`. The primary keeps its job (a look skill still decides the look); `shadcn` owns component choice, composition, the CLI and its styling rules.
- **`emil-apple-design` plus `emil-animate`.**
- **`emil-choreograph` plus `emil-animate`.** `emil-choreograph` decides who moves, in what order and with what timing; `emil-animate` supplies each element's curve and duration.
- **`emil-gestures` plus `emil-apple-design`**, when the user wants a gesture to feel physical: `emil-apple-design` gives the principles, `emil-gestures` the implementation.
- **`emil-gestures` plus `emil-animation-performance`**, when a gesture still drops frames after `emil-gestures`' tracking rules are met.
- **`emil-prototype` plus `emil-pick-ui-library`**, when a dependency choice comes up inside a prototype.
- **`emil-improve-animations` plus `emil-review-animations`**, only through `improve-animations execute`.

Required handoffs happen one after the other, not in parallel. The route line names the first skill and adds `then <skill>`:

- **`emil-find-animation-opportunities` then `emil-animate`** (or `emil-animate-expo` on RN), when the user asked you to make the change. Each accepted suggestion is built with the second skill.
- **`ui-ux-pro-max` then the page's skill**, when the user wants a palette or fonts *and* the page. The palette and fonts the user asked for are constraints the page skill must apply, even if its own font rules differ.
- **`emil-find-animation-opportunities` then `emil-choreograph`** for a suggestion that moves several elements at once, or **then `emil-gestures`** for one driven by a finger.
- **`emil-improve-animations` then `improve-animations execute`**, for changes to motion that already exists. Don't rebuild existing motion with `emil-animate`.
- **`emil-remove-animations` then `emil-improve-animations`**, when animations that survive the removal pass are badly built.

Never combine:

- Two look owners. The look owners are every taste skill that produces a page or UI (`design-taste-frontend` and the six look classics; not `stitch-design-taste` or the image skills, which write a document or images), plus `ui-ux-design` and `hallmark`.
- `ui-ux-pro-max` with a taste skill.
- `taste-imagegen-frontend-web` with `taste-image-to-code`.
- `emil-animation-performance` with `gsap-performance` on the same code.
- Emil motion skills with GSAP skills on the same element.
- `emil-remove-animations` with `emil-find-animation-opportunities` or `emil-animate` in the same pass: one removes motion, the others add it.
- `emil-fix-layout-shift` with `emil-animation-performance` on the same issue: a shift is a position problem, dropped frames are a cost problem.

### Step 4. Check the gates

- **Explicit-only skills.** `emil-pick-ui-library`, `emil-prototype`, `emil-learn-taste`, `emil-review-animations` and `ask-emil` set `disable-model-invocation`. Load one only if the user names it, or if the user's main ask *is* that workflow (rows 11–14). `ask-emil` is a second router for the Emil skills only: load it only when the user names it, and route with this file otherwise. The seven taste classics (`design-taste-frontend-v1`, `design-taste-frontend-v2-experimental`, `gpt-taste`, `taste-high-end-visual-design`, `taste-minimalist-ui`, `taste-industrial-brutalist-ui`, `stitch-design-taste`) are explicit-only too: load one only when the user's own words name it or its look (row 36), or when their main ask is its one workflow (a Stitch `DESIGN.md`, row 7). A vibe adjective ("clean", "premium", "expensive", "calm", "modern") is not a named look: it goes to row 38 or 42. An improve sweep never loads a classic. A passing mention of "toasts", "prototype" or "review" doesn't count. `hallmark` is also treated as explicit-only: its own description claims every new page, but here a new landing page goes to `design-taste-frontend` (row 38) unless the user names Hallmark (row 1).
- **Screenshots.** A screenshot, Figma frame or mock that the user supplies never goes to `taste-image-to-code`, because that skill ignores supplied images and generates its own. Use `ui-ux-design` with the image as the reference.
- **Platform words.** `emil-mobile-native` is web on phones, not native. `emil-apple-design` is web only. `emil-write-swift` is not a UI skill. `emil-animate-expo` is React Native, not web.
- **GSAP is not the default.** The `gsap-*` descriptions claim every animation request. Use GSAP only per row 10. Otherwise use Emil `emil-animate`.
- **Skills that change things outside the code you were asked to edit.** Ask the user before any of these, and say what will happen:
  - installing packages or browsers (`emil-fix-layout-shift` installs Playwright and ffmpeg and launches Chrome; `shadcn`'s CLI `init`, `add` and `apply`; `hallmark`'s install scripts; the `npm install` lines in the taste classics);
  - arming a hook that can block finishing (`design-taste-frontend` registers a Stop hook that re-runs its browser checks once a build is armed; see its index Patch for how to end it);
  - driving a browser against the app (`emil-fix-layout-shift`, `emil-interrupt-ui`): only on a local or test environment with demo data, never production;
  - calling a paid or external API (`hallmark`'s image steps need `TOGETHER_API_KEY`);
  - writing files outside the task (`ui-ux-pro-max --persist`, `hallmark`'s `.hallmark/`, `emil-fix-layout-shift`'s harness and recordings, `design-taste-frontend`'s 38 MB `assets/` copy and `.taste-skill/` folder);
  - changing the project's instruction or design files (`emil-learn-taste` proposes rules for `DESIGN.md`, `CLAUDE.md` or `AGENTS.md`): it must propose and wait, and the user approves each rule and its location.
  Each of these skills has a read-only or reasoning-only mode; use it when the user hasn't agreed.
- **Ask at most one question**, and only when the platform or deliverable is unknown *and* the answer changes the route. Otherwise pick the default route and state your assumption.

### Step 5. Announce the route, then hand off

Print one line before starting work:

`UI-UX route: <primary> [+ <companion>…]. Why: <one clause>. Assuming: <only if you assumed something>.`

When row 2 matched, print the sweep line from `improve-sweep.md` instead.

Then hand off:

1. Find the skill by folder name (listed in the index). All UI-UX skills live in the `ui-ux/` folder next to this router's folder. Some are nested one level deeper in a family folder (`ui-ux-motion-emilkowalski/`, `ui-ux-motion-gsap/`). So look for `../ui-ux/**/<folder>/SKILL.md` relative to this file first, then `~/.cursor/skills/<folder>/SKILL.md`, then `~/.claude/skills/<folder>/SKILL.md`. If it isn't installed, say so and take the next matching row.
2. Read the whole SKILL.md, and only the reference files it points to for this task.
3. **Pass the user's actual request to the skill.** Most Emil skills reply with a one-line greeting and stop when they are run with no request attached.
4. Apply the index's **Patch** notes for that skill; these correct wrong paths and broken samples. When skills disagree, follow `references/conflicts.md`.
5. Follow the chosen skill's own process. Re-route, by going back to Step 1, when the subject changes: for example, after the layout is built the user asks for motion.

## Common mistakes

| Mistake | Correct route |
|---|---|
| Routing on the folder (`ui-ux-motion-*` must be motion) | `emil-write-swift` is Swift, `emil-break-ui` is data, `stitch-design-taste` writes a Stitch `DESIGN.md`. Use the index. |
| Loading two taste skills "to combine the best of both" | They contradict each other. One look owner. |
| Supplied screenshot sent to `taste-image-to-code` | `ui-ux-design`, with the image as reference |
| "Animate this" sent to `gsap-core` because its description matches | `emil-animate`, unless GSAP is named or the code already uses it |
| RN or SwiftUI sent to `emil-mobile-native` or `emil-apple-design` | `emil-animate-expo` / `swiftui-expert-skill` |
| SwiftUI view work sent to `emil-write-swift` | `swiftui-expert-skill` (add `emil-write-swift` only for concurrency) |
| Admin dashboard or app screen sent to `design-taste-frontend` | It builds marketing websites only. Use `ui-ux-design` + `ui-ux-pro-max` (row 39), or row 35 when a vendor system is named. |
| "Make it look premium" sent to `taste-high-end-visual-design` (or "clean" to `taste-minimalist-ui`) | The classics are explicit-only. A vibe word is not a named look: row 38 for a new marketing site, row 42 otherwise. |
| Auto-loading `emil-review-animations` because a diff contains CSS | It is explicit-only. |
| Refusing `emil-pick-ui-library` or `emil-prototype` when the user's whole request *is* "which library?" or "give me variants to flip through" | That counts as explicit. Load it (rows 11–12). |
| Treating "read around the UI skills and improve X" or "make the UI better" as one `ui-ux-design` task | Run the improve sweep (row 2). Several lenses, one merged findings list, fixes made under the skill that owns each one. |
| Loading an Emil skill without passing the request | Most reply with a one-line greeting and do nothing. |
| Following a skill's default library or component (Base UI Drawer, Sonner, a skill's font or icon set) when the project already has its own | The project's existing component or choice wins. Apply the skill's behaviour rules to it. |
| "Make it feel better" sent to `emil-remove-animations` or `emil-improve-animations` | Without a named aspect it is the improve sweep (row 2). "Too much motion" is row 17; "improve the animations" is row 16. |
| `ui-ux-design` chosen first because "it covers everything" | It is the last-resort row. More specific rows win. |
| Running `npx shadcn@latest init` or `add` in a project without `components.json` "to get the chat components" | That adds dependencies, CSS variables and a new design system. In such a project `shadcn` is a pattern reference only (row 40); install only when the user asks. |
| Applying shadcn's semantic-token rules (`bg-primary`, no raw hex) to a project with its own brand tokens | Those rules hold only in shadcn projects. Keep the project's tokens (see `conflicts.md`). |
