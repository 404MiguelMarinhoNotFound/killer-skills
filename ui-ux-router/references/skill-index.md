# UI-UX Skill Index

There is one entry per skill, 46 in total. Each entry contains:

- **Folder:** the skill's directory inside `skills/ui-ux/`, the sibling of the router's folder. Emil skills are in `skills/ui-ux/ui-ux-motion-emilkowalski/<folder>/` and GSAP skills in `skills/ui-ux/ui-ux-motion-gsap/<folder>/`. Every other skill is directly in `skills/ui-ux/<folder>/`. The fallback is `~/.cursor/skills/<folder>/`.
- **Name:** the frontmatter `name`. Sibling skills refer to each other by this short name.
- **Invoke:** `auto`, or `explicit` when the skill sets `disable-model-invocation: true`.
- **Does / Use / Not:** what the skill does, when to route to it, and when not to.
- **Patch:** corrections to apply when following the skill. These fix wrong paths, broken samples, or rules the skill gets wrong.

Families:
1. [Taste looks](#1-taste-looks-pick-exactly-one-look-owner) (8)
2. [Taste images, brand, spec, in-place redesign](#2-taste-images-brand-spec-in-place-redesign) (6)
3. [General, design system, audit, responsive, PWA](#3-general-design-system-audit-responsive-pwa) (8)
4. [Apple native](#4-apple-native) (2)
5. [Emil Kowalski motion and craft](#5-emil-kowalski-motion-and-craft) (14 listed here. `write-swift` is also in the Emil folder but is listed under Apple native.)
6. [GSAP](#6-gsap) (8)

---

## 1. Taste looks (pick exactly one look owner)

These are competing aesthetic policies, and each bans what another requires. `full-output-enforcement` is the only one that can be stacked on another skill.

### `design-taste-frontend`
- **Folder:** `ui-ux-taste-design-taste-frontend` · **Invoke:** auto · **Platform:** web (React/Next, Tailwind v4, `motion/react`)
- **Does:** The default anti-slop generator for marketing surfaces. It first prints one line, `Reading this as: <page kind> for <audience>, with a <vibe> language, leaning toward <system>.` It then sets the dials `DESIGN_VARIANCE` / `MOTION_INTENSITY` / `VISUAL_DENSITY` (baseline 8/6/4) and maps vendor briefs to official design-system packages (Fluent, Material 3, Carbon, Polaris, Atlaskit, Primer, govuk-frontend, uswds, Bootstrap, Radix Themes, shadcn). It has a redesign mode and a strict pre-flight checklist. It bans em dashes in visible copy.
- **Use:** New landing pages, marketing sites, portfolios, editorial or blog pages, and redesigns of those. An existing page the user calls generic or AI-made goes to `redesign-existing-projects` instead. "Must not look AI-generated" on a new page. Also any UI, including dashboards, where the user names a vendor design system (Fluent, Material, Carbon, Polaris, Atlaskit, Primer, GOV.UK, USWDS), because its design-system map installs the official package.
- **Not:** Dashboards, data tables, wizards or native apps with no vendor system named (its default look excludes these). Any request that names another look.
- **Patch:** Its Block Library path `skills/taste-skill/blocks/` does not exist. Build the blocks from the prose. Ignore "remember your previous project", since there is no memory to read.

### `design-taste-frontend-v1`
- **Folder:** `ui-ux-taste-design-taste-frontend-v1` · **Invoke:** auto (backward compatibility only) · **Platform:** web
- **Does:** The original taste skill: fixed 8/6/4 dials, liquid glass, magnetic buttons, perpetual motion, "Bento 2.0".
- **Use:** Only when the user asks for "v1" or "the old taste skill", or a project depends on its exact behavior.
- **Not:** Any new work.
- **Patch:** It has no reduced-motion, contrast or focus rules, so add them. Its dial name `LAYOUT_VARIANCE` is a kept bug.

### `full-output-enforcement`
- **Folder:** `ui-ux-taste-full-output-enforcement` · **Invoke:** auto · **Platform:** any
- **Does:** Prevents truncated output. It counts the deliverables and writes each one in full. When it nears the token limit it stops at a clean boundary and prints `[PAUSED — X of Y complete. Send "continue" to resume from: next section name]`.
- **Use:** As a companion when the user says "full file", "no placeholders", "no TODOs", "don't truncate", "write all N", or "continue".
- **Not:** As the only skill for a visual request. It has no design content.

### `gpt-taste`
- **Folder:** `ui-ux-taste-gpt-taste` · **Invoke:** auto · **Platform:** web plus GSAP ScrollTrigger
- **Does:** Award-site landing pages. It writes a mandatory `<design_plan>`, pseudo-randomly picks the hero, font, components and GSAP paradigms, and builds an AIDA structure: wide 2–3 line hero, gapless bento, pinned or scrubbed section, high-contrast close. Static pages and emoji are forbidden.
- **Use:** The user asks for an Awwwards or award-site *look*: "Awwwards", "award-winning landing page", "AIDA", "gapless bento". A plain request for a ScrollTrigger pin or scrub is a GSAP API task (router row 10) and doesn't add this skill.
- **Not:** Calm or minimal requests, reduced motion first, dashboards, vendor design systems.
- **Patch:** Pair with `gsap-scrolltrigger` (and `gsap-react` in React) for correct API calls and cleanup. Add `prefers-reduced-motion` and mobile rules, which it omits. Don't apply its "ban ABOUT US" rule to real information architecture.

### `high-end-visual-design`
- **Folder:** `ui-ux-taste-high-end-visual-design` · **Invoke:** auto · **Platform:** web
- **Does:** Agency-priced marketing chrome: double-bezel cards, pill button-in-button, a floating glass nav that morphs into a full-screen menu, fade-rise-unblur scroll entries. It silently picks a vibe archetype (ethereal glass, editorial luxury, or soft structuralism).
- **Use:** The visual chrome of a marketing page: "make it feel expensive", "$150k agency", "Apple / Linear-tier look", "double bezel", "pill nav". Physical gestures, springs and drag on the web go to `apple-design` + `animate` instead.
- **Not:** Flat or minimal, brutalist, dashboards, preserving existing components.
- **Patch:** Don't animate `blur` on large in-view elements, because it hurts mobile frame rate. Commercial fonts (Clash Display, PP Editorial New) need a loading plan or a free substitute.

### `minimalist-ui`
- **Folder:** `ui-ux-taste-minimalist-ui` · **Invoke:** auto · **Platform:** web
- **Does:** Flat, document-like editorial UI: warm bone canvas, charcoal text, serif headlines, 1px borders, 8–12px radii, washed pastel tags, short fades. No glass, pills or heavy shadows.
- **Use:** "Minimalist", "editorial", "Notion-like", "warm monochrome", "serif headlines", "flat bento".
- **Not:** Glass, Awwwards GSAP, brutalist, perpetual motion.
- **Patch:** Its description says "no gradients", but its body adds subtle radial spots. Keep them barely visible or drop them. Add dark mode and contrast checks if needed.

### `industrial-brutalist-ui`
- **Folder:** `ui-ux-taste-industrial-brutalist-ui` · **Invoke:** auto · **Platform:** web
- **Does:** Swiss print or CRT terminal (pick one mode): huge uppercase grotesk headings with tiny monospace metadata, paper `#F4F4F0` or black `#0A0A0A`, hazard red `#E61919` or terminal green `#4AF626`, square corners, halftone and scanlines.
- **Use:** "Brutalist", "Swiss poster", "blueprint", "HUD", "CRT", "terminal", "declassified". This includes dashboards when that look is requested.
- **Not:** Soft, friendly, glass, pastel, calm-accessible.
- **Patch:** It recommends Inter and Roboto (line 28); prefer a grotesk such as Archivo Black or Space Grotesk for headings. It has no accessibility or motion policy, so check contrast of red on paper and add focus states.

### `hallmark`
- **Folder:** `ui-ux-hallmark` (pulled from [Nutlope/hallmark](https://github.com/Nutlope/hallmark) `skills/hallmark`, MIT; `sources.json` key `ui-ux/ui-ux-hallmark`) · **Invoke:** auto in its own description, but **treat it as explicit-only here**: load it only when the user names Hallmark or `/hallmark` · **Platform:** web (HTML/CSS, any framework)
- **Does:** An anti-AI-slop look owner for new websites and pages. A hard "Floor" of 16 rules (every colour and font through a `:root` token, no `transition: all`, no eyebrows or tracked-capitals labels, no invented metrics or testimonials, a visible hero at 1280x800, `prefers-reduced-motion` fallbacks), a dealt theme or direction so consecutive builds differ, a Picks block, and `node scripts/sloplint.mjs <output> --render` to lint the result. Verbs: `redesign <path>` and `audit <path>` (read-only report).
- **Use:** The user names Hallmark (`/hallmark`, "use Hallmark", "hallmark audit src/…"). Otherwise a new landing page still goes to `design-taste-frontend` (row 32).
- **Not:** Product screens, forms, dashboards, chat UI, an existing design the user didn't name Hallmark for, or any request that already names a look. Never stack it with another look owner.
- **Patch:** (1) condiito's brand guide (`docs/PROJECT.md` section 9) and its existing tokens win wherever Hallmark's themes, fonts or Floor rules differ (its Floor bans tracked-capitals labels and middle-dot meta strings, which the brand may use). (2) Its comp step and generated stills run only when `TOGETHER_API_KEY` is set: don't set it and don't run `scripts/imagegen.mjs`, `picture.mjs` or `install*.mjs` without Miguel's OK (paid external API; `docs/reference/api-status.md`). (3) It writes `.hallmark/` and stamps the CSS; run it on a scratch copy of the page, not in `webapp-react/`, unless the user asked for the file to change. (4) `scripts/sloplint.mjs` needs Node and, with `--render`, a headless browser; skip the render flag if none is installed.

---

## 2. Taste images, brand, spec, in-place redesign

Load only one skill from this group. They never reference each other.

### `image-to-code`
- **Folder:** `ui-ux-taste-image-to-code` · **Invoke:** auto · **Platform:** websites (Codex-oriented)
- **Does:** Generates its own website section images (one large image per section), analyzes them as a spec, then writes frontend code that matches them.
- **Use:** "Design it as images first, then build it", "art-direct and implement a landing page".
- **Not:** **Screenshots, Figma frames or mocks supplied by the user**, because it ignores them. Not for existing repos, mobile, or image-only output.
- **Patch:** If image generation is unavailable, fall back to `design-taste-frontend`.

### `imagegen-frontend-web`
- **Folder:** `ui-ux-taste-imagegen-frontend-web` · **Invoke:** auto · **Platform:** website comps (images only)
- **Does:** Produces N horizontal images for N sections, announced as "Section 1 of 8: Hero". Never a tall single image or a collage. Defaults to 6 images for a landing page and 8 for a full site.
- **Use:** "Landing page comps", "one image per section", "website mockups, no code".
- **Not:** Code, app screens, brand boards.

### `imagegen-frontend-mobile`
- **Folder:** `ui-ux-taste-imagegen-frontend-mobile` · **Invoke:** auto · **Platform:** mobile app screens (images only)
- **Does:** Premium app-native screens and multi-screen flows in a consistent phone mockup, with a locked design bible so screens don't drift. It forbids code.
- **Use:** Onboarding, auth, fintech, health, social and similar screen mockups; app flow concepts; mobile redesigns delivered as images.
- **Not:** Any code, websites.

### `brandkit`
- **Folder:** `ui-ux-taste-brandkit` · **Invoke:** auto · **Platform:** one identity board image
- **Does:** One brand-kit image (usually a 3×3 grid on charcoal) showing the metaphor, logo, construction, swatches, type and applications.
- **Use:** "Brand board", "logo system", "identity deck", "brand kit".
- **Not:** Written brand books, token files, `DESIGN.md`, landing pages.

### `redesign-existing-projects`
- **Folder:** `ui-ux-taste-redesign-existing-projects` · **Invoke:** auto · **Platform:** web, any CSS stack
- **Does:** Scans an existing repo, audits it for generic AI patterns (type, color, layout, states, content, clichés, icons, code, forgotten items such as 404 pages, skip links and validation), then fixes them **in the current stack**. It does no rewrites or framework migrations, and applies fixes in a 7-step priority order.
- **Use:** "Our app looks generic or AI-made, upgrade it", "audit and fix the design without breaking anything".
- **Not:** Greenfield pages, image output, migrations.
- **Patch:** Use `alt=""` on images that are truly decorative. Its ban applies only to meaningful images.

### `stitch-design-taste`
- **Folder:** `ui-ux-taste-stitch-design-taste` · **Invoke:** auto · **Platform:** Google Stitch (outputs markdown)
- **Does:** Writes a `DESIGN.md` that Stitch uses as the source of truth for its screens. A bundled `DESIGN.md` is the default "Taste Standard".
- **Use:** "DESIGN.md for Stitch", "a design system Stitch can use".
- **Not:** Code, images, brand boards.
- **Patch:** Follow the bundled example's 9 sections (including Hero and Responsive), not the 7-section template. Its "saturation under 80%" rule is broken by its own accents, so treat the listed accents as approved. Tint shadows to the background instead of using the example's `rgba(0,0,0,…)`.

---

## 3. General, design system, audit, responsive, PWA

### `ui-ux-design`
- **Folder:** `ui-ux-design` · **Invoke:** auto (its description is very broad) · **Platform:** web, HTML/CSS/React
- **Does:** A general build-and-improve loop: assess, pull tokens from REFERENCES, generate code with every interaction state, run a checklist. It offers six aesthetic directions (pick one), WCAG AA, motion at 150/250/400ms, 44px targets, 16px inputs.
- **Use:** The **last-resort** row. Product screens, admin dashboards, forms, components, and building from a screenshot or mock the user supplies.
- **Not:** Anything a more specific row owns.
- **Patch:** `REFERENCES.md` exists twice with identical content. Read `references/REFERENCES.md` only.

### `ui-ux-pro-max`
- **Folder:** `ui-ux-pro-max` · **Invoke:** auto · **Platform:** 13 stacks (html-tailwind default, react, nextjs, vue, nuxtjs, nuxt-ui, svelte, astro, shadcn, react-native, flutter, swiftui, jetpack-compose)
- **Does:** A local Python search over CSV data: 67 styles, 96 palettes, 57 font pairings, 99 UX rules, 27 landing patterns, 25 chart types, and stack rules. `--design-system` returns a recommendation; `--persist` writes `MASTER.md`.
- **Use:** When the deliverable is the recommendation itself: a palette, font pairing, chart choice, landing structure or stack do-and-don't rules for a product type or industry. Also as the required companion to `ui-ux-design` for admin dashboards (router row 33). Building a landing page stays with `design-taste-frontend`.
- **Not:** Audits; named taste looks.
- **Patch:** The documented path `.cursor/skills/ui-ux-pro-max/scripts/search.py` is wrong. Use the skill's actual folder: `python <skill-folder>/scripts/search.py`. Use `python` where `python3` is missing. The `prompt` domain is not implemented.

### `shadcn`
- **Folder:** `ui-ux-shadcn` (pulled from [shadcn-ui/ui](https://github.com/shadcn-ui/ui) `skills/shadcn`, MIT; `sources.json` key `ui-ux/ui-ux-shadcn`) · **Name:** `shadcn` · **Invoke:** `user-invocable: false`; it triggers on shadcn work, and the router selects it for rows 34 and 35 · **Platform:** React + Tailwind (v3 or v4) on Next, Vite, TanStack Start, React Router, Astro or Laravel, with Radix, Base UI or React Aria primitives
- **Why it is a reference worth reaching for:**
  - It is the **official skill from the shadcn/ui team**, maintained in the same repo as the components and the CLI (pulled at upstream commit `8ab2771`, 2026-11-08), so its rules match the components as they ship, not a blog post's memory of them.
  - Every rule comes as an **Incorrect / Correct code pair**, which makes it a checklist you can hold a diff against, not just advice.
  - It has the **best chat and AI-assistant UI rules of any skill here** (`rules/chat.md`, about 500 lines): message rows, bubbles, scrolling, streaming, assistant activity, citations, prompt input, attachments, code output. These are the same problems condiito's two chats solve.
  - It teaches **states as a first-class deliverable**: `design-system-page.md` pins every component's states side by side without interaction (hover, focus, pressed, disabled, invalid, loading), checks colour pairs for contrast, and lists edge cases and do/don't pairs. `assets/showcase/` has the state-matrix and colour-pair helpers, and `scripts/showcase-coverage.mjs` checks coverage.
  - It ships **evals** (`evals/evals.json`): eight graded prompts, including a chat thread and a streaming AI chat, with the expectations the skill must meet. Read them to see what "correct" means to its authors.
  - It covers the **whole toolchain**: the CLI (`cli.md`: `info`, `search`, `docs`, `view`, `add --dry-run --diff`, presets), source **registries** for publishing your own components (`registry.md`), an **MCP server** that searches and installs registry items (`mcp.md`), theming with CSS variables (`customization.md`), turning a `DESIGN.md` into a themed app (`design-system.md`), and Radix vs Base UI APIs (`rules/base-vs-radix.md`).
- **Does:** Picks, composes, styles and installs shadcn/ui components. Its critical rules: use existing components before custom markup; compose, don't reinvent; built-in variants before custom styles; semantic colour tokens only; `gap-*` not `space-*`; `size-*` when width equals height; items inside their groups; Dialog, Sheet and Drawer always have a title; Button has no `isLoading` (compose `Spinner` + `disabled`); icons in buttons use `data-icon`; forms use `FieldGroup` + `Field` with `data-invalid` + `aria-invalid`.
- **Chat rules worth knowing even without shadcn** (`rules/chat.md`):
  - A thread follows the live edge while a reply streams and **yields the moment the reader scrolls up**; the person's message that started a turn is the **scroll anchor**; a jump-to-latest button appears only when the reader is away from the end.
  - A row is avatar, header, content, footer; consecutive rows from one sender are grouped; the current user is `align="end"`.
  - Assistant activity (thinking, tool calls, steps, sources, file reads) is one **line per thing** in a trace: icon, title, optional description (a count or duration). A tool row stays a plain line until its output exists, then becomes expandable. Status words agree (Running, Ran, Failed to run); **never dim a line with opacity**. A link row gets a trailing arrow and screen-reader text "(opens in a new tab)".
  - System notes and date dividers are markers, not activity rows. A pending approval is a prompt with Approve and Deny, outside the trace.
  - An inline citation is a hover card on a short button inside the sentence; a list of sources after the answer is separate.
  - "Thinking…" text uses a shimmer, not a custom keyframe.
  - Code, logs and tool output are a code block with a copy button that takes the text as `value`; long output wraps and scrolls inside the row.
- **Also in the repo, outside the skill** (read on GitHub when useful): `apps/v4/components/copy-button.tsx` is the copy-to-check pattern (Clipboard API, then a hidden textarea + `execCommand` fallback for insecure contexts, check icon for 2 s). The chat components it documents are published at `ui.shadcn.com/docs/ai-elements/base/<component>` (message, chat, tool, reasoning, sources, inline-citation, prompt-input, suggestion, checkpoint, confirmation, context). Vercel's [AI Elements](https://github.com/vercel/ai-elements) (Apache-2.0) is the original AI-chat registry built on shadcn; it has its own skill but assumes Next.js + the AI SDK, so it isn't vendored. `chat.md` now maps each AI Elements component to its shadcn composition.
- **condiito mapping** (condiito has no `components.json`; its chats are hand-built in `webapp-react/artifacts/condiito/src`. Since 2026-11-08 `src/components/ui/` holds `Button`, `Badge`, `Table`, `Input` and `Drawer`, copied by hand from shadcn and restyled in brand hex, with `cn()` in `src/lib/utils.ts`; the CLI patch below still holds): `MessageScrollerButton` ≈ `components/ScrollToBottom.tsx`; streaming follow ≈ `components/stickToBottom.ts`; `Trace` ≈ `components/chro/RunActivity.tsx`; inline citation ≈ the source chips in `components/chro/AnswerText.tsx` + `SourceSheet.tsx`; message actions ≈ `components/chro/MessageActions.tsx` (copy, read aloud); `Marker` ≈ system notices in `screens/ChatDetail.tsx`; shimmer ≈ `.chro-thinking-dots`. Use the chat rules as a behaviour and accessibility checklist for these files.
- **Use:** As the primary when the project has `components.json` or the task is shadcn work (router row 35). As the chat pattern reference next to `ui-ux-design` for any chat or messaging UI (row 34). As a companion to any primary in a shadcn project.
- **Not:** A look. It has style presets (`nova`, `vega`, `maia`, `lyra`, `mira`, `luma`) but they apply only inside shadcn projects; don't combine it with a taste skill as a second look owner. Not for SwiftUI or React Native.
- **Patch:**
  - Its SKILL.md starts by running `` !`npx shadcn@latest info --json` `` to inject project context. In a project without `components.json` (condiito) that fails or pulls the CLI from npm for nothing; skip it and treat the skill as a reference.
  - Never run `npx shadcn@latest init`, `add` or `apply` in condiito unless Miguel asks: they add dependencies, a `components.json`, CSS variables and a second design system next to the brand guide (`docs/PROJECT.md` section 9).
  - Its styling rules (semantic tokens such as `bg-primary`, no raw colours, no manual `dark:`) apply only in shadcn projects. condiito keeps its brand hex values.
  - "Never fetch raw files from GitHub manually" is about *updating installed components*; reading the repo for reference is fine.
  - Its `allowed-tools` frontmatter pre-approves `npx/pnpm dlx/bunx shadcn@latest *`. That doesn't override the rules above.
  - The pulled folder also has `agents/openai.yml` and two PNG icons for other agent hosts; they are unused here.

### `web-design-guidelines`
- **Folder:** `ui-ux-web-design-guidelines` · **Invoke:** auto · **Platform:** web (review only)
- **Does:** Fetches `https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md`, checks the target files against every rule, and outputs terse `file:line` findings.
- **Use:** "Review my UI", "check accessibility", "audit UX against best practices".
- **Not:** Building; motion-diff verdicts.
- **Patch:** It needs network access. If the fetch fails, say so and use `ui-ux-design`'s checklist as a fallback, labeled as a fallback.

### `responsive-design`
- **Folder:** `ui-ux-responsive-design` · **Invoke:** auto · **Platform:** web CSS
- **Does:** A CSS technique manual: mobile-first, content breakpoints, fluid values, container queries, logical properties, `dvh`/`svh`/`lvh`.
- **Use:** Container queries, `clamp()` or fluid type, grid layouts, a breakpoint system, responsive images or tables.
- **Not:** Adapting an existing UI to print or email (`design-responsive`).
- **Patch:** SKILL.md only links `details.md`. Also read `breakpoint-strategies.md`, `container-queries.md` and `fluid-layouts.md` when relevant.

### `design-responsive`
- **Folder:** `ui-ux-design-responsive` · **Invoke:** auto · **Platform:** web, print, email
- **Does:** Adapts an existing design to a new context. It names the source assumptions, the target context, and what won't fit or work. It then gives a strategy for mobile, tablet, desktop, print and email (600px, inline CSS, tables) and a device verification matrix.
- **Use:** "Make this work on tablets, in print, or in email"; overflow and adaptive layout fixes on an existing UI.
- **Not:** General polish or a new visual direction (its own exclusion).
- **Patch:** Its required prerequisite skills `design-ui` and `meta-design-setup` don't exist. Skip them.

### `mobile-responsiveness`
- **Folder:** `ui-ux-mobile-responsiveness` · **Invoke:** auto · **Platform:** React + Tailwind
- **Does:** Copy-ready snippets: a 768/1024/1280 breakpoint ladder, `clamp()` type, swipe card, hamburger overlay, safe-area padding, viewport meta, `useMediaQuery`.
- **Use:** "Add a mobile hamburger, swipe or media-query hook to our React app."
- **Not:** Strategy, print or email, container queries.
- **Patch:** Make touch targets at least 44px (it omits this). `useMediaQuery` starts as `false`, so guard against server-rendering mismatch. Add a keyboard alternative to swipe.

### `pwa-development`
- **Folder:** `ui-ux-pwa-development` · **Invoke:** `user-invocable: false`, but the router may still select it · **Platform:** web PWA
- **Does:** Service worker, manifest, Cache API and Workbox strategies, Vite/Next/CRA wiring, install prompt, push, background sync, launch checklist.
- **Use:** Offline, installable, service worker, caching, push, `manifest.json`.
- **Not:** Layout, or the "doesn't feel installed" chrome issues (`mobile-native`).

---

## 4. Apple native

### `swiftui-expert-skill`
- **Folder:** `ui-ux-swiftui-expert-skill` · **Invoke:** auto · **Platform:** SwiftUI on iOS and macOS
- **Does:** Writes, reviews and refactors SwiftUI. It has a topic router covering more than 30 reference files: state and `@Observable`, view structure, modifiers, performance, lists, layout and safe areas, iPhone Duo and foldables, sheets and navigation, scroll, focus, animation (basics, transitions, advanced: phase and keyframe animators, transactions), accessibility, Swift Charts and their accessibility, toolbars, document apps, WebKit, styled text, Liquid Glass (iOS 26+), macOS scenes, windows and views, localization, deprecated-API lookup, previews. It also records and analyzes Instruments `.trace` files with bundled Python scripts. It ends with a hard correctness checklist.
- **Use:** Any SwiftUI view, state, layout, navigation or animation task; Liquid Glass; SwiftUI accessibility; Swift Charts; "profile the app"; a `.trace` file.
- **Not:** Swift language-only issues (`write-swift`); web Apple feel (`apple-design`).
- **Patch:**
  - Adopt Liquid Glass only when the user asks.
  - `.animation(_:value:)` must always include `value`.
  - The skill never covers `matchedGeometryEffect` or reduced motion. Gate movement on `@Environment(\.accessibilityReduceMotion)` yourself.
  - The springs are SwiftUI's (`response`, `dampingFraction`). Never copy web or Reanimated spring keys.
  - `navigationZoomTransition` is not a real API. Use `matchedTransitionSource` with `.navigationTransition(.zoom(...))`.
  - Gate iOS 26 glass and toolbar helpers with `#available`.
  - Trace recording and analysis need macOS with Xcode (`xctrace`) and `python3`.

### `write-swift`
- **Folder:** `ui-ux-motion-write-swift` (it lives in the Emil folder, but it is not a motion skill) · **Invoke:** auto · **Platform:** Swift 6.x
- **Does:** Modern Swift style and correctness, built around progressive disclosure: concurrency, `Sendable`, actors, isolation, `some` vs `any`, Swift Testing, retain cycles, `InlineArray`/`Span`, macros, `os.Logger`, Swift 6 migration.
- **Use:** Swift language problems. Pair it with `swiftui-expert-skill` when a SwiftUI task hits isolation or concurrency.
- **Not:** SwiftUI views, layout or animation (`swiftui-expert-skill`).
- **Patch:** Its Swift 6.3 baseline may be out of date. Check the project's toolchain before using 6.4 syntax.

---

## 5. Emil Kowalski motion and craft

**Shared rules for this family:**
- Every skill replies with one canned sentence if it receives no question, so always pass the user's request.
- Shared tokens:
  - `--ease-out: cubic-bezier(0.23,1,0.32,1)`
  - `--ease-in-out: cubic-bezier(0.77,0,0.175,1)`
  - `--ease-drawer: cubic-bezier(0.32,0.72,0,1)`
- Never use `ease-in` or `scale(0)`. Press feedback is `scale(0.97)`. Animate only `transform` and `opacity`.
- Keyboard and high-frequency actions get no animation.
- Reduced motion means gentler motion, not none.

### `animate`
- **Folder:** `ui-ux-motion-animate` · **Invoke:** auto · **Platform:** web (CSS, `@starting-style`, WAAPI, Motion)
- **Does:** Builds one animation using a fixed decision order: should it animate at all (frequency gate), purpose, tool, properties, curve and duration, interruption, exit. It may decline to animate. `RECIPES.md` covers press, dropdown, popover, tooltip, modal, drawer, toast, accordion, stagger, hold-to-confirm, tab indicator, scroll reveal, drag-to-dismiss.
- **Use:** "Animate this", "add a transition", "make this component feel alive", any of the recipe components.
- **Not:** GSAP, React Native, reviewing or auditing existing motion.
- **Patch:** The toast recipe's `400ms ease` is a deliberate Sonner exception. Don't copy it to other components. Drawers and modals may take up to 500ms.

### `animate-expo`
- **Folder:** `ui-ux-motion-animate-expo` · **Invoke:** auto · **Platform:** React Native and Expo (Reanimated 4, Gesture Handler, Expo Router, haptics, keyboard controller, Lottie, Skia)
- **Does:** RN motion judged on a release build on a slow device. It prefers native primitives (form sheets, native tabs) over hand-written worklets. It names which thread each animation runs on. It also handles RN jank.
- **Use:** Any RN or Expo animation, gesture, sheet, haptic, keyboard-following UI, or "janks on Android".
- **Not:** Web code.
- **Patch:** Springs use Reanimated's `duration` + `dampingRatio`. Constants like `SWIPE_THRESHOLD` have no defaults; dismiss at 0.4 × height projection.

### `animation-performance`
- **Folder:** `ui-ux-motion-animation-performance` · **Invoke:** auto · **Platform:** web
- **Does:** Diagnoses dropped frames by naming the cause before changing code. Reports before and after, and only fixes when asked.
- **Use:** Jank, FPS, `will-change`, compositor layers, layout thrash, blur cost, Motion `x` dropping frames.
- **Not:** GSAP code (`gsap-performance`); RN (`animate-expo`).
- **Patch:** On Motion components, use a `transform` string for hardware acceleration. This skill's `will-change` and blur rules override `apple-design`.

### `animation-vocabulary`
- **Folder:** `ui-ux-motion-animation-vocabulary` · **Invoke:** auto · **Platform:** any
- **Does:** Maps a described effect to one term from a fixed glossary, quoted exactly, with one or two alternates.
- **Use:** "What's it called when…", "what's the word for this motion".
- **Not:** Building anything.
- **Patch:** For "bounce", ask whether the user means spring overshoot or the "pop in" entrance.

### `apple-design`
- **Folder:** `ui-ux-motion-apple-design` · **Invoke:** auto · **Platform:** web only
- **Does:** WWDC principles translated to the web: respond on pointer-down, 1:1 tracking, velocity handoff, momentum, rubber-banding, interruptible springs, materials, Apple typography, reduced transparency and contrast, eight principles.
- **Use:** "iOS feel", "Apple-style", "fluid gestures", "make it feel physical", on the web. Pair with `animate` for implementation.
- **Not:** SwiftUI or native (`swiftui-expert-skill`).
- **Patch:** Its "damping 1.0" is a concept, not a Motion option key. In Motion use `{ type: "spring", duration, bounce }`. Follow `animation-performance` on `will-change` and animated blur.

### `ask-sonner`
- **Folder:** `ui-ux-motion-ask-sonner` · **Invoke:** auto · **Platform:** React (Sonner)
- **Does:** Covers Sonner wiring and troubleshooting: one `<Toaster />`, `toast()` variants, promise toasts, styling, positioning, multiple toasters. Props and defaults are in `API.md`.
- **Use:** Any question about the `sonner` package.
- **Not:** Hand-built toast motion (`animate`); choosing a toast library (`pick-ui-library`).
- **Patch:** `duration: 4000` is how long a toast stays on screen, not its animation. Install with `npm i sonner`.

### `break-ui`
- **Folder:** `ui-ux-motion-break-ui` (in the motion folder, but it is not about motion) · **Invoke:** auto · **Platform:** web
- **Does:** Swaps demo data for one worst-case dataset, shows demo and worst case behind a dev toggle, and reports what broke with a cause and fix for each. It fixes only when asked. `data only` produces fixtures only.
- **Use:** "Stress test", "edge cases", long names, translations, RTL, emoji, empty or one-item states, 1,000 rows.
- **Not:** Visual taste, motion.

### `emil-design-eng`
- **Folder:** `ui-ux-motion-emil-design-eng` · **Invoke:** auto (its description is very broad) · **Platform:** web
- **Does:** The umbrella craft philosophy: whether something should move, how fast, which curve and origin, the invisible details, and lessons from building Sonner. When reviewing code it requires a Before / After / Why table.
- **Use:** A one-off craft question ("should this animate", "which easing", "why does this feel sluggish") or a non-motion polish critique.
- **Not:** Anything a more specific Emil skill owns.

### `find-animation-opportunities`
- **Folder:** `ui-ux-motion-find-animation-opportunities` · **Invoke:** auto · **Platform:** web
- **Does:** A read-only sweep for moments that would genuinely benefit from motion. It caps suggestions at 5–7, gives an exact recipe for each, and must list what it rejected.
- **Use:** "Feels static or dead", "where should things move", "make it feel more alive" across a screen.
- **Not:** Fixing existing animations; implementation.
- **Patch:** Don't use its accordion-height suggestion. Use a transform- or grid-rows-based reveal.

### `improve-animations`
- **Folder:** `ui-ux-motion-improve-animations` · **Invoke:** auto · **Platform:** web
- **Does:** Audits existing motion and writes self-contained plans to `plans/`, with every curve and file path spelled out. Subcommands: `plan <desc>`, `execute <plan>` (an implementer runs, then `review-animations`), `reconcile`, and category audits `performance`, `accessibility` and `easing`.
- **Use:** "Improve or audit the animations", "motion roadmap".
- **Not:** A single diff (`review-animations`); one new animation (`animate`).
- **Patch:** `PLAN-TEMPLATE.md` contains zero-width spaces (U+200B) before its inner code fences. Strip them from generated plans.

### `mobile-native`
- **Folder:** `ui-ux-motion-mobile-native` · **Invoke:** auto · **Platform:** **web on phones and PWA chrome**, not native apps
- **Does:** One-line CSS and meta fixes for tap delay, tap highlight, stuck hover, `100vh` vs `dvh`, input zoom, safe areas, overscroll and pull-to-refresh, `touch-action`, `theme-color`, long-press callouts.
- **Use:** "Feels like a website on my phone", "gray flash on tap", "button hidden behind the URL bar".
- **Not:** React Native, SwiftUI, easing choices.
- **Patch:** If the project has no `--ease-out` token, define it as `cubic-bezier(0.23,1,0.32,1)`.

### `pick-ui-library`
- **Folder:** `ui-ux-motion-pick-ui-library` · **Invoke:** **explicit** · **Platform:** React
- **Does:** Gives exactly one library per task from a curated list:

  | Task | Library |
  |---|---|
  | Primitives | base-ui |
  | ⌘K command menu | cmdk |
  | Toasts | Sonner |
  | OTP input | input-otp |
  | Control panels | Leva |
  | Animation | motion |
  | Animated numbers | NumberFlow |
  | Animated text | torph |
  | 3D globe | Cobe |
  | OG images | Satori |
  | Syntax highlighting | shiki |
  | Streaming charts | Liveline |
  | Charts | recharts |
  | Drag and drop | dnd kit |
  | Virtualization | Virtuoso |
  | State | zustand |
  | Conditional class names | clsx |
  | Typed Tailwind variants | cva |
  | Dark mode without flash | next-themes |

  It checks `package.json` first and doesn't replace installed libraries.
- **Use:** The user's main ask is "which library or package should I use for X".
- **Not:** A library the user already named; passing mentions of toasts, charts or state.

### `prototype`
- **Folder:** `ui-ux-motion-prototype` · **Invoke:** **explicit** · **Platform:** web
- **Does:** Builds 3–5 genuinely different working variants of one piece behind a fixed picker (`PICKER.md`). The user flips between them, `riff` iterates on one, and `keep` promotes the winner. Production code is untouched until `keep`.
- **Use:** "Give me 3 directions I can flip between", "prototype variants of X".
- **Not:** The bare word "prototype"; implementing a single design.
- **Patch:** Add the `#stage` element the picker needs. Call `preventDefault` on arrow keys.

### `review-animations`
- **Folder:** `ui-ux-motion-review-animations` · **Invoke:** **explicit** · **Platform:** web
- **Does:** Reviews motion code only, against `STANDARDS.md`, and returns **Block** or **Approve**. Its default is to flag.
- **Use:** "Review the animations in this PR", "is this motion good enough to ship", or the handoff from `improve-animations execute`.
- **Not:** General code or visual review; auto-attaching to a diff because it contains CSS.
- **Patch:** A missing reduced-motion handler fails Approve. Don't Block a modal or drawer for being 300–500ms; do Block a 400ms dropdown.

---

## 6. GSAP

Route here only when the code already uses GSAP, or the user names GSAP, a GSAP plugin, Webflow Interactions, timelines, pin or scrub. All plugins are free via `npm install gsap`, with no Club token. Register plugins once with `gsap.registerPlugin`, outside component bodies.

| Folder | Name | Use for |
|---|---|---|
| `ui-ux-motion-gsap-core` | `gsap-core` | `to`/`from`/`fromTo`/`set`, eases, stagger, `autoAlpha`, `gsap.defaults`, `gsap.matchMedia` (including reduced motion), Webflow Interactions |
| `ui-ux-motion-gsap-timeline` | `gsap-timeline` | Sequencing, the position parameter, labels, nesting, playback control |
| `ui-ux-motion-gsap-scrolltrigger` | `gsap-scrolltrigger` | ScrollTrigger, pin, scrub, snap, batch, parallax, fake horizontal scroll, refresh and kill |
| `ui-ux-motion-gsap-plugins` | `gsap-plugins` | Flip, Draggable and Inertia, Observer, SplitText, ScrambleText, DrawSVG, MorphSVG, MotionPath, CustomEase, ScrollToPlugin, ScrollSmoother, licensing |
| `ui-ux-motion-gsap-utils` | `gsap-utils` | `gsap.utils` helpers: clamp, mapRange, normalize, interpolate, random, snap, toArray, wrap, pipe, distribute, splitColor, selector |
| `ui-ux-motion-gsap-react` | `gsap-react` | React and Next: `@gsap/react` `useGSAP`, `contextSafe`, cleanup, SSR safety |
| `ui-ux-motion-gsap-frameworks` | `gsap-frameworks` | Vue 3, Nuxt 4, Svelte lifecycle with `gsap.context` + `ctx.revert()` |
| `ui-ux-motion-gsap-performance` | `gsap-performance` | Jank in existing GSAP code, `quickTo`, `will-change`, pin and scrub cost |

**Patches:**
- `gsap-scrolltrigger` horizontal sample (line 235): `Max.max` should be `Math.max`. The `x`/`xPercent` value must be negative. Add `scrub: true`. Don't animate the trigger element. Follow the prose.
- `gsap-frameworks`: the cited `examples/vue/` and `examples/nuxt/` don't exist. The Nuxt composable must be a **named** export to auto-import. Remove the duplicate `type Plugins`.
- `gsap-core`: CustomEase needs `gsap.registerPlugin(CustomEase)`.
- `gsap-timeline`: it does not document the `keyframes` array, despite its description.
- `gsap-react`: use the `contextSafe` the sample uses (the callback argument).
- React's `useGSAP` (from `@gsap/react`) and the Nuxt composable `useGSAP` are different functions.
- Put ScrollTrigger on the timeline, never on a child tween. If `scrub` and `toggleActions` are both set, `scrub` wins, so pick one.
- Don't nest `gsap.context()` inside `gsap.matchMedia()`.

---

## Coverage gaps (no skill owns these)

| Need | Best available route |
|---|---|
| Building from a screenshot, Figma frame or mock the user supplies | `ui-ux-design`, with the image as the visual reference |
| Admin dashboards and data tables as a design target | `ui-ux-design` + `ui-ux-pro-max` (both required), or `design-taste-frontend` when a vendor system is named |
| React Native screen layout or visual design (not motion) | `ui-ux-design` principles + `ui-ux-pro-max` `react-native` stack; `animate-expo` for motion |
| Vue or Svelte motion without GSAP | `animate` (CSS and WAAPI are framework-agnostic) |
| SwiftUI shared-element (`matchedGeometryEffect`) | `swiftui-expert-skill` plus Apple's documentation; say the skill doesn't cover it |
| UIKit or AppKit animation | No skill. Say so. |
