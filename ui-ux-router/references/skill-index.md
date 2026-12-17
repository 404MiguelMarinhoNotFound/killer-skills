# UI-UX Skill Index

There is one entry per skill, 53 in total. Each entry contains:

- **Folder:** the skill's directory inside the `ui-ux/` folder next to the router's folder. Some skills sit one level deeper in a family folder: Emil skills in `ui-ux/ui-ux-motion-emilkowalski/<folder>/`, GSAP skills in `ui-ux/ui-ux-motion-gsap/<folder>/`, the taste classics in `ui-ux/ui-ux-taste-classics/<folder>/` and the taste image skills in `ui-ux/ui-ux-taste-imagegen/<folder>/`. Every other skill is directly in `ui-ux/<folder>/`. When the skills are installed (see `docs/install.md` in the repo), each one is also at `~/.claude/skills/<folder>/` and `~/.agents/skills/<folder>/`.
- **Name:** the frontmatter `name`, which always equals the folder name. Pulled skills are named `<source label>-<skill>` (for example `emil-animate`); sibling skills refer to each other by this name.
- **Invoke:** `auto`, or `explicit` when the skill sets `disable-model-invocation: true`.
- **Does / Use / Not:** what the skill does, when to route to it, and when not to.
- **Patch:** corrections to apply when following the skill. These fix wrong paths, broken samples, or rules the skill gets wrong.

Families:
1. [Taste looks](#1-taste-looks-pick-exactly-one-look-owner) (8)
2. [Taste images, brand, spec](#2-taste-images-brand-spec) (5)
3. [General, design system, audit, responsive, PWA](#3-general-design-system-audit-responsive-pwa) (8)
4. [Apple native](#4-apple-native) (2)
5. [Emil Kowalski motion and craft](#5-emil-kowalski-motion-and-craft) (22 listed here. `emil-write-swift` is also in the Emil folder but is listed under Apple native.)
6. [GSAP](#6-gsap) (8)

---

## 1. Taste looks (pick exactly one look owner)

These are competing aesthetic policies, and each bans what another requires. None of them can be stacked on another. All taste skills come from one author (Leonxlnx) in three upstream repos: the rebuilt `design-taste-frontend` (tasteskill 2.5) is directly in `ui-ux/`; the seven classics, which upstream made **explicit-only**, are in `ui-ux/ui-ux-taste-classics/`; the four image skills are in `ui-ux/ui-ux-taste-imagegen/`. `hallmark` (another author) is the eighth look owner here.

### `design-taste-frontend`
- **Folder:** `design-taste-frontend` (tasteskill 2.5, directly in `ui-ux/`) · **Invoke:** auto (its description claims every landing page, company site, redesign and "looks AI-made" request; route it only per rows 33 and 38) · **Platform:** company and marketing websites: static HTML/CSS from its own starter, or inside an existing React, Next.js (static export), Vue, Svelte, Astro or Tailwind project. Needs Node 22+ and Chrome, Edge or Chromium; ffmpeg optional.
- **Does:** A kit that builds a professional company website (the bar is figma.com and x.ai). It classifies the business (software, gaming, tech, product, service, place), writes all the copy first through a copy layer and linter, plans the page as screens, and *deals* rather than chooses: a palette and font pairing made for the trade, one of eleven tested hero layouts, the nav, footer and button style, and one or two scroll "moments" per page (`start.mjs`, `deal.mjs`, `moments.mjs`). Pages start from its `starter.html` and `system.css`: one section per screen, equal edges, a hover and entrance motion layer, real photographs (bundled Wikimedia Commons sets; more fetched on demand), real brand icons, live product-UI fragments and diagrams; shader effects and scenes only on tech and gaming pages. It then checks the page in headless Chrome at 1440 to 320px (`consistency.mjs`, `check.mjs`, `perf.mjs`, `copy-lint.mjs`) and a finish gate must reach PASS. House rules: no image captions, no tilt or carousels, no violet, no fade-in on scroll, no invented reviews or figures, no house numbers or real phone formats.
- **Use:** A new company, product, SaaS, shop, cafe, hotel, studio or game website, or a landing page, with no named look (row 38). An existing marketing site that looks generic or AI-made, rebuilt in its own stack (row 33).
- **Not:** Product screens, dashboards, admin tools, forms-heavy apps or data UI (it builds marketing pages only). A request that names another look. A project whose own design system must be kept: it imposes its own `system.css` tokens, fonts, `:root` block and motion layer, and only `start.mjs brand` takes the client's colours. Vendor design systems (row 35).
- **Patch:** (1) **Stop hook.** Its frontmatter registers a Claude Code Stop hook that runs `scripts/gate.mjs`: once a build is armed (by `gate.mjs --start`, or silently by `start.mjs deal`, which writes `.taste-skill/build.json`), finishing a turn re-runs the browser checks and can block the finish several times. Tell the user before arming it; to end it run `gate.mjs --done "<what the user said>"`, or delete the project's `.taste-skill/` folder (deleting only `build.json` is not enough); an idle build expires after 24 hours. (2) The hook's fallback paths assume a folder named `design-taste-frontend`; only `$CLAUDE_SKILL_DIR` finds this folder, so if the hook reports "gate.mjs not found", run the gate by hand. (3) It copies about 38 MB of `assets/` into the project (`assets/`, or `public/assets` in a framework) and writes `.taste-skill/`, `shots/` and `share.jpg`: ask first in an existing repository. (4) Network: photographs from Wikimedia Commons and `picsum.photos`, icons from jsDelivr, maps from the Overpass API, and Google Fonts in the page; everything else works offline. (5) Its checks launch headless Chrome without `--no-sandbox`, so they fail when run as root (containers, CI); `effects.mjs` reads `CHROME`, the other scripts `CHROME_PATH`. (6) `consistency.mjs` deletes numbered `NNN-*.jpg` files in its `--out` folder: give it a folder of its own. (7) Its motion layer is mandatory (hero entrance about 1.1s, hover 120–200ms, one or two moments per page); under reduced motion everything rests. (8) Redesigning an existing page is one sentence in its run (step 0), not a procedure: for an in-place upgrade inside a product, use `ui-ux-design` with the in-place rules in `improve-sweep.md` section 4.

### `design-taste-frontend-v2-experimental`
- **Folder:** `design-taste-frontend-v2-experimental` (in group folder `ui-ux-taste-classics/`) · **Invoke:** **explicit** · **Platform:** web (React/Next, Tailwind v4, `motion/react`)
- **Does:** The single-file, dial-driven taste skill that was the default before the 2.5 rebuild (the old `design-taste-frontend`, renamed upstream). It first prints one line, `Reading this as: <page kind> for <audience>, with a <vibe> language, leaning toward <system>.` It then sets the dials `DESIGN_VARIANCE` / `MOTION_INTENSITY` / `VISUAL_DENSITY` (baseline 8/6/4) and maps vendor briefs to official design-system packages (Fluent, Material 3, Carbon, Polaris, Atlaskit, Primer, govuk-frontend, uswds, Bootstrap, Radix Themes, shadcn; section 2.A and Appendices A-B). It has a redesign protocol (section 11: audit first, preserve IA, modernisation levers in priority order), a mechanical 60-box pre-flight, and bans the em dash outright.
- **Use:** Only when the user names it ("v2", "the dial-driven taste skill", the folder name) or a project depends on its exact behaviour. Its vendor design-system map (section 2.A and Appendices A-B) is also read, as a lookup table only, by router row 35.
- **Not:** Any request that doesn't name it: a new landing page goes to the rebuilt `design-taste-frontend` (row 38). Dashboards and data tables with no vendor system named (its section 13 excludes them). Any request that names another look.
- **Patch:** (0) It is explicit-only, so the router never makes it a look owner unless the user names it. (1) Its Block Library path `skills/taste-skill/blocks/` (section 12.A) does not exist; build blocks from the prose in section 10. (2) Ignore the "different from your previous project" rules (serif and palette rotation, pre-flight lines 950-951): there is no memory to read. (3) Ask before following Appendix A (`npm install`, `npx shadcn@latest init`, `yarn add`), before section 4.8's "you MUST use an image-generation tool" (paid, external) and before pulling logos from `cdn.simpleicons.org`. (4) An icon set, fonts and tokens the project already has win over its Phosphor-first and font rules. (5) Its eyebrow cap, middle-dot ration and no-scroll-cue rules are this skill's look only; don't import them into another look.

### `design-taste-frontend-v1`
- **Folder:** `design-taste-frontend-v1` (in group folder `ui-ux-taste-classics/`) · **Invoke:** **explicit** · **Platform:** web
- **Does:** The original taste skill: fixed 8/6/4 dials (`DESIGN_VARIANCE`, `MOTION_INTENSITY`, `VISUAL_DENSITY`), liquid glass, magnetic buttons, perpetual micro-interactions on every card ("Bento 2.0"), and a long "Creative Arsenal" list of effects.
- **Use:** Only when the user names it ("v1", "the original taste skill") or a project depends on its exact behaviour.
- **Not:** Any new work.
- **Patch:** (1) It has no reduced-motion, contrast or focus rules, so add them (it requires infinite loops in every card, section 9.B). (2) It contradicts itself: section 5 says animate only `transform` and `opacity`, yet MOTION 4-7 prescribes `transition: all` (line 90); sections 3 and 7 ban a 3-equal-card row, yet section 9.C builds "Row 1: 3 cols". Name the properties and follow the ban for feature rows. (3) Section 2 tells the agent to print `npm install` for missing packages: ask first. (The old `LAYOUT_VARIANCE` bug is fixed upstream.)

### `gpt-taste`
- **Folder:** `gpt-taste` (in group folder `ui-ux-taste-classics/`) · **Invoke:** **explicit** · **Platform:** web plus GSAP ScrollTrigger
- **Does:** Award-site landing pages. It writes a mandatory `<design_plan>`, pseudo-randomly picks the hero, font, components and GSAP paradigms (simulated "Python" in the plan), and builds an AIDA structure: wide 2-3 line hero, gapless bento, pinned or scrubbed section, high-contrast close. Static pages and emoji are forbidden, but every animation must now collapse to its static end state under `prefers-reduced-motion` (section 5).
- **Use:** The user names an Awwwards or award-site *look*: "Awwwards", "award-winning landing page", "AIDA", "gapless bento". A plain request for a ScrollTrigger pin or scrub is a GSAP API task (router row 10) and doesn't add this skill.
- **Not:** Calm or minimal requests, dashboards, vendor design systems.
- **Patch:** Pair with `gsap-scrolltrigger` (and `gsap-react` in React) for correct API calls and cleanup. It has no mobile rules beyond `md:` spacing and `overflow-x-hidden`: add a single-column collapse, `min-h-[100dvh]` and 44px targets. Don't run Python for the "randomization"; state the picks in the plan. Its image placeholders are `picsum.photos` URLs and its fonts (Satoshi, Cabinet Grotesk) need a loading plan. Don't apply its "ban ABOUT US" rule to real information architecture.

### `taste-high-end-visual-design`
- **Folder:** `taste-high-end-visual-design` (in group folder `ui-ux-taste-classics/`) · **Invoke:** **explicit** · **Platform:** web
- **Does:** Agency-priced marketing chrome: double-bezel cards, pill button-in-button, a floating glass nav that morphs into a full-screen menu, fade-rise-unblur scroll entries. It silently picks a vibe archetype (ethereal glass, editorial luxury, or soft structuralism) and a layout archetype (asymmetrical bento, z-axis cascade, editorial split).
- **Use:** The user names the look or its parts: "$150k agency", "Apple / Linear-tier look", "double bezel", "pill nav", "ethereal glass". A bare "make it feel expensive" is a vibe, not a name. Physical gestures, springs and drag on the web go to `emil-apple-design` + `emil-animate`.
- **Not:** Flat or minimal, brutalist, dashboards, preserving existing components.
- **Patch:** (1) Its new frontmatter description ("calm, polished look with soft contrast... spring motion") does not match the body (OLED black, glowing orbs, overlap, heavy blur). Route by the body. (2) It has no reduced-motion rule although section 5.C says "no element appears statically": add one. (3) Section 5.C animates `blur-md` to `blur-0` on entering elements and section 5 prescribes `transition-all`, against its own section 6 (transform and opacity only; no blur on scrolling content). Don't animate blur on large in-view elements and name the properties. (4) Commercial fonts (Clash Display, PP Editorial New) need a loading plan or a free substitute.

### `taste-minimalist-ui`
- **Folder:** `taste-minimalist-ui` (in group folder `ui-ux-taste-classics/`) · **Invoke:** **explicit** · **Platform:** web
- **Does:** Flat, document-like editorial UI: warm bone canvas, charcoal text, serif headlines, 1px borders, 8-12px radii, washed pastel pill tags, short fades. No glass beyond a navbar blur, no pill buttons or cards, no heavy shadows. Scroll-entry and ambient motion are gated behind `prefers-reduced-motion` (mandatory, section 7).
- **Use:** The user names the look: "minimalist", "editorial", "Notion-like", "warm monochrome", "serif headlines", "flat bento".
- **Not:** Glass, Awwwards GSAP, brutalist, perpetual motion.
- **Patch:** Section 2 bans gradients, but sections 6 and 7 add radial light spots and a drifting gradient blob. Keep them barely visible or drop them. It has no dark mode, contrast or focus rules: add them if needed. It bans Inter, Roboto, Open Sans and Lucide/Heroicons; the project's existing fonts and icons still win.

### `taste-industrial-brutalist-ui`
- **Folder:** `taste-industrial-brutalist-ui` (in group folder `ui-ux-taste-classics/`) · **Invoke:** **explicit** · **Platform:** web
- **Does:** Swiss print or CRT terminal (pick one mode): huge uppercase grotesk headings with tiny monospace metadata, paper `#F4F4F0` or black `#0A0A0A`, hazard red `#E61919` as the only accent (terminal green `#4AF626` is optional and for one element only), square corners, halftone and scanlines.
- **Use:** The user names the look: "brutalist", "Swiss poster", "blueprint", "HUD", "CRT", "terminal", "declassified". This includes dashboards and data-dense screens when that look is requested.
- **Not:** Soft, friendly, glass, pastel, calm-accessible.
- **Patch:** It recommends Inter and Roboto Flex for headings (line 29); prefer Archivo Black (in its own list) or a grotesk such as Space Grotesk. It has no accessibility policy: check contrast of red on paper and add focus states; keep scanline and noise overlays off text blocks. It forbids gradients (line 51) yet builds scanlines with `repeating-linear-gradient` (line 87): allowed as texture only. It defines no motion, so there is no reduced-motion rule to add.

### `hallmark`
- **Folder:** `hallmark` (pulled from [Nutlope/hallmark](https://github.com/Nutlope/hallmark) `skills/hallmark`, MIT) · **Invoke:** auto in its own description, but **treat it as explicit-only here**: load it only when the user names Hallmark or `/hallmark` · **Platform:** web (HTML/CSS, any framework)
- **Does:** An anti-AI-slop look owner for new websites and pages. A hard "Floor" of 16 rules (every colour and font through a `:root` token, no `transition: all`, no eyebrows or tracked-capitals labels, no invented metrics or testimonials, a visible hero at 1280x800, `prefers-reduced-motion` fallbacks), a dealt theme or direction so consecutive builds differ, a Picks block, and `node scripts/sloplint.mjs <output> --render` to lint the result. Verbs: `redesign <path>` and `audit <path>` (read-only report).
- **Use:** The user names Hallmark (`/hallmark`, "use Hallmark", "hallmark audit src/…"). Otherwise a new landing page still goes to `design-taste-frontend` (row 38).
- **Not:** Product screens, forms, dashboards, chat UI, an existing design the user didn't name Hallmark for, or any request that already names a look. Never stack it with another look owner.
- **Patch:** (1) The project's design source (router Step 1) and its existing tokens win wherever Hallmark's themes, fonts or Floor rules differ (its Floor bans tracked-capitals labels and middle-dot meta strings, which a brand may use). (2) Its comp step and generated stills run only when `TOGETHER_API_KEY` is set: don't set it and don't run `scripts/imagegen.mjs`, `picture.mjs` or `install*.mjs` without the user's OK (a paid external API). (3) It writes `.hallmark/` and stamps the CSS; run it on a scratch copy of the page unless the user asked for the file to change. (4) `scripts/sloplint.mjs` needs Node and, with `--render`, a headless browser; skip the render flag if none is installed.

---

## 2. Taste images, brand, spec

The four image skills (in `ui-ux/ui-ux-taste-imagegen/`) are auto-invocable and need an image-generation tool. `stitch-design-taste` is a classic and explicit-only.

### `taste-image-to-code`
- **Folder:** `taste-image-to-code` (in group folder `ui-ux-taste-imagegen/`) · **Invoke:** auto · **Platform:** websites (Codex-oriented)
- **Does:** Generates its own website section images (one large image per section, fresh standalone regenerations rather than crops), analyzes them as a spec, then writes frontend code that matches them. It has no stack, accessibility or motion rules.
- **Use:** "Design it as images first, then build it", "art-direct and implement a landing page".
- **Not:** **Screenshots, Figma frames or mocks supplied by the user**: the skill has no step for them and insists on generating its own images first. Not for mobile or image-only output.
- **Patch:** It needs an image-generation tool and only says "when image generation is available"; with none, fall back to `design-taste-frontend` (row 38) and say so. Its Codex clauses allow compact multi-section boards outside Codex: still prefer one large image per section. Add the project's stack, tokens and reduced-motion handling when coding.

### `taste-imagegen-frontend-web`
- **Folder:** `taste-imagegen-frontend-web` (in group folder `ui-ux-taste-imagegen/`) · **Invoke:** auto · **Platform:** website comps (images only)
- **Does:** Produces N horizontal images for N sections, announced as "Section 1 of 8: Hero". Never a tall single image or a collage. Defaults to 6 images for a landing page and 8 for a full site.
- **Use:** "Landing page comps", "one image per section", "website mockups, no code".
- **Not:** Code, app screens, brand boards.
- **Patch:** Its signature-component list offers "Infinite Brand Marquee Strip" (line 224) while section 8 and response step 14 call marquees slop unless requested: don't pick it unasked.

### `taste-imagegen-frontend-mobile`
- **Folder:** `taste-imagegen-frontend-mobile` (in group folder `ui-ux-taste-imagegen/`) · **Invoke:** auto · **Platform:** mobile app screens (images only)
- **Does:** Premium app-native screens and multi-screen flows in a consistent phone mockup, with a locked design bible so screens don't drift. It forbids code.
- **Use:** Onboarding, auth, fintech, health, social and similar screen mockups; app flow concepts; mobile redesigns delivered as images.
- **Not:** Any code, websites.

### `taste-brandkit`
- **Folder:** `taste-brandkit` (in group folder `ui-ux-taste-imagegen/`) · **Invoke:** auto · **Platform:** one identity board image
- **Does:** One brand-kit image (usually a 3x3 grid on a charcoal canvas) showing the metaphor, logo, construction, swatches, type and applications. A new intake step decides whether to create a new identity or build on supplied brand assets (reusing the supplied logo, colours and type; "refresh" changes only the requested parts). It honors a requested size, ratio or orientation and reports the actual output size.
- **Use:** "Brand board", "logo system", "identity deck", "brand kit", and "extend or refresh our brand on a board" when a logo or palette is supplied.
- **Not:** Written brand books, token files, `DESIGN.md`, landing pages.
- **Patch:** It names no image tool; if none is available say so instead of describing the board in text. Ignore "boards like the uploaded references" (line 350): no references ship with it.

### `stitch-design-taste`
- **Folder:** `stitch-design-taste` (in group folder `ui-ux-taste-classics/`) · **Invoke:** **explicit** · **Platform:** Google Stitch (outputs markdown)
- **Does:** Writes a `DESIGN.md` that Stitch uses as the source of truth for its screens. A bundled `DESIGN.md` ("Design System: Taste Standard", 9 sections) sits next to `SKILL.md` as the worked example; `SKILL.md` itself never points to it.
- **Use:** The user's ask is "a `DESIGN.md` for Stitch" or "a design system Stitch can use" (the ask is the skill's whole workflow), or they name the skill.
- **Not:** Code, images, brand boards.
- **Patch:** Read the bundled `DESIGN.md` and follow its 9 sections (including Hero and Responsive), not the 7-section template in `SKILL.md`. Its "saturation under 80%" rule is broken by its own accents (`#10B981`, `#3B82F6`, `#E11D48`, `#F59E0B`), so treat the listed accents as approved. Tint shadows to the background instead of using the example's `rgba(0,0,0,...)`. The example's "Row 1: 3 columns" bento contradicts its ban on 3 equal cards. It prescribes perpetual loops with no reduced-motion note: add one line to the generated Motion section.

---

## 3. General, design system, audit, responsive, PWA

### `ui-ux-design`
- **Folder:** `ui-ux-design` · **Invoke:** auto (its description is very broad) · **Platform:** web, HTML/CSS/React
- **Does:** A general build-and-improve loop: assess, pull tokens from REFERENCES, generate code with every interaction state, run a checklist. It offers six aesthetic directions (pick one), WCAG AA, motion at 150/250/400ms, 44px targets, 16px inputs.
- **Use:** The **last-resort** row. Product screens, admin dashboards, forms, components, and building from a screenshot or mock the user supplies.
- **Not:** Anything a more specific row owns.
- **Patch:** `REFERENCES.md` exists twice with identical content. Read `references/REFERENCES.md` only.

### `ui-ux-pro-max`
- **Folder:** `ui-ux-pro-max` · **Invoke:** auto (its description now claims "designing, building, or reviewing UI"; route it only per rows 34 and 39) · **Platform:** 22 stacks in `data/stacks/` (web frameworks, React Native, Flutter, SwiftUI, Jetpack Compose, Angular, Laravel, three.js and several desktop toolkits). It detects the stack from the project, or asks, and falls back to `html-tailwind`.
- **Does:** A local Python search over CSV data, with no network and no pip dependencies: 84 styles, 192 palettes, 74 font pairings, 192 product types, about 100 UX rules, 34 landing patterns, 25 chart types, about 100 icon picks, 16 GSAP motion presets, and stack rules. Domains: `style`, `color`, `chart`, `landing`, `product`, `ux`, `typography`, `icons`, `gsap`, `react`, `web`, `google-fonts`. `--design-system` returns a recommendation; `--variance`, `--motion` and `--density` dials and `--json` shape it. `references/quick-reference.md` and `references/pro-rules.md` hold the checklists (pro-rules is for native and mobile app UI).
- **Use:** When the deliverable is the recommendation itself: a palette, font pairing, chart choice, landing structure or stack do-and-don't rules for a product type or industry. Also as the required companion to `ui-ux-design` for admin dashboards (router row 39). Building a landing page stays with `design-taste-frontend`.
- **Not:** Audits (`vercel-web-design-guidelines`); named taste looks. Its dial names copy `design-taste-frontend-v2-experimental`'s and `--motion` adds GSAP snippets, which is one more reason never to pair it with a taste skill.
- **Patch:** (1) Its documented path `${CLAUDE_PLUGIN_ROOT}/.claude/skills/ui-ux-pro-max/scripts/search.py` doesn't exist in this layout. Run `python <skill-folder>/scripts/search.py` from the skill's real folder. (2) It mentions a README for installing; there is none, and nothing needs installing. (3) `--persist` writes `design-system/<slug>/MASTER.md` (and `pages/`) under the current folder: only run it when the user wants those files, and pass `--output-dir <project root>`. (4) Its own text undercounts two tables by one (98 UX rules, 104 icons); the CSVs are right.

### `shadcn`
- **Folder:** `shadcn` (pulled from [shadcn-ui/ui](https://github.com/shadcn-ui/ui) `skills/shadcn`, MIT) · **Name:** `shadcn` · **Invoke:** `user-invocable: false`; it triggers on shadcn work, and the router selects it for rows 40 and 41 · **Platform:** React + Tailwind (v3 or v4) on Next, Vite, TanStack Start, React Router, Astro or Laravel, with Radix, Base UI, React Aria or UI SDK (beta, `--base ui-sdk`) primitives
- **Why it is a reference worth reaching for:**
  - It is the **official skill from the shadcn/ui team**, maintained in the same repo as the components and the CLI (the exact upstream commit is in the library's lock file), so its rules match the components as they ship, not a blog post's memory of them.
  - Every rule comes as an **Incorrect / Correct code pair**, which makes it a checklist you can hold a diff against, not just advice.
  - It has the **best chat and AI-assistant UI rules of any skill here** (`rules/chat.md`, about 500 lines): message rows, bubbles, scrolling, streaming, assistant activity, citations, prompt input, attachments, code output. These are the problems every chat UI has to solve, whatever its stack.
  - It teaches **states as a first-class deliverable**: `design-system-page.md` pins every component's states side by side without interaction (hover, focus, pressed, disabled, invalid, loading), checks colour pairs for contrast, and lists edge cases and do/don't pairs. `assets/showcase/` has the state-matrix and colour-pair helpers, and `scripts/showcase-coverage.mjs` checks coverage.
  - It ships **evals** (`evals/evals.json`): ten graded prompts, including a chat thread, a streaming AI chat and two UI SDK builds, with the expectations the skill must meet. Read them to see what "correct" means to its authors.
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
- **Mapping to a project that built its own chat** (no `components.json`): find the project's equivalents and use `rules/chat.md` as a behaviour and accessibility checklist for them. Look for: a jump-to-latest button (`MessageScrollerButton`), the streaming follow-and-yield logic (MessageScroller), an activity or tool-call list (`Trace`), source chips or citations (inline citation), per-message copy or read-aloud buttons (message actions), system notices (`Marker`), and the thinking indicator (shimmer).
- **Use:** As the primary when the project has `components.json` or the task is shadcn work (router row 41). As the chat pattern reference next to `ui-ux-design` for any chat or messaging UI (row 40). As a companion to any primary in a shadcn project.
- **Not:** A look. It has style presets (`nova`, `vega`, `maia`, `lyra`, `mira`, `luma`, `rhea`, `sera`) but they apply only inside shadcn projects; don't combine it with a taste skill as a second look owner. Not for SwiftUI or React Native.
- **Patch:**
  - Its SKILL.md starts by running `` !`npx shadcn@latest info --json` `` to inject project context. In a project without `components.json` that fails or pulls the CLI from npm for nothing; skip it and treat the skill as a reference.
  - In a project without `components.json`, never run `npx shadcn@latest init`, `add` or `apply` unless the user asks: they add dependencies, a `components.json`, CSS variables and a second design system next to the project's own.
  - Its styling rules (semantic tokens such as `bg-primary`, no raw colours, no manual `dark:`) apply only in shadcn projects. Elsewhere the project's own tokens and colour values stay.
  - `rules/ui-sdk.md` applies only when `components.json` sets `base` to `ui-sdk`; skip it otherwise.
  - "Never fetch raw files from GitHub manually" is about *updating installed components*; reading the repo for reference is fine.
  - Its `allowed-tools` frontmatter pre-approves `npx/pnpm dlx/bunx shadcn@latest *`. That doesn't override the rules above.
  - The pulled folder also has `agents/openai.yml` and two PNG icons for other agent hosts; they are unused here.

### `vercel-web-design-guidelines`
- **Folder:** `vercel-web-design-guidelines` · **Invoke:** auto · **Platform:** web (review only)
- **Does:** Checks the target files against every rule in its bundled `references/command.md` (a pinned copy of Vercel's web interface guidelines; it never fetches) and outputs terse `file:line` findings.
- **Use:** "Review my UI", "check accessibility", "audit UX against best practices".
- **Not:** Building; motion-diff verdicts.
- **Patch:** The bundled rules are a snapshot and can age. Its SKILL.md explains how to refresh them; do that only when the user asks.

### `wshobson-responsive-design`
- **Folder:** `wshobson-responsive-design` · **Invoke:** auto · **Platform:** web CSS
- **Does:** A CSS technique manual: mobile-first, content breakpoints, fluid values, container queries, logical properties, `dvh`/`svh`/`lvh`.
- **Use:** Container queries, `clamp()` or fluid type, grid layouts, a breakpoint system, responsive images or tables.
- **Not:** Adapting an existing UI to print or email (`shreyas-design-responsive`).
- **Patch:** SKILL.md only links `details.md`. Also read `breakpoint-strategies.md`, `container-queries.md` and `fluid-layouts.md` when relevant.

### `shreyas-design-responsive`
- **Folder:** `shreyas-design-responsive` · **Invoke:** auto · **Platform:** web, print, email
- **Does:** Adapts an existing design to a new context. It names the source assumptions, the target context, and what won't fit or work. It then gives a strategy for mobile, tablet, desktop, print and email (600px, inline CSS, tables) and a device verification matrix.
- **Use:** "Make this work on tablets, in print, or in email"; overflow and adaptive layout fixes on an existing UI.
- **Not:** General polish or a new visual direction (its own exclusion).
- **Patch:** Its required prerequisite skills `design-ui` and `meta-design-setup` don't exist. Skip them.

### `hoodini-mobile-responsiveness`
- **Folder:** `hoodini-mobile-responsiveness` · **Invoke:** auto · **Platform:** React + Tailwind
- **Does:** Copy-ready snippets: a 768/1024/1280 breakpoint ladder, `clamp()` type, swipe card, hamburger overlay, safe-area padding, viewport meta, `useMediaQuery`.
- **Use:** "Add a mobile hamburger, swipe or media-query hook to our React app."
- **Not:** Strategy, print or email, container queries.
- **Patch:** Make touch targets at least 44px (it omits this). `useMediaQuery` starts as `false`, so guard against server-rendering mismatch. Add a keyboard alternative to swipe.

### `claude-bootstrap-pwa-development`
- **Folder:** `claude-bootstrap-pwa-development` · **Invoke:** `user-invocable: false`, but the router may still select it · **Platform:** web PWA
- **Does:** Service worker, manifest, Cache API and Workbox strategies, Vite/Next/CRA wiring, install prompt, push, background sync, launch checklist.
- **Use:** Offline, installable, service worker, caching, push, `manifest.json`.
- **Not:** Layout, or the "doesn't feel installed" chrome issues (`emil-mobile-native`).

---

## 4. Apple native

### `swiftui-expert-skill`
- **Folder:** `swiftui-expert-skill` · **Invoke:** auto · **Platform:** SwiftUI on iOS and macOS
- **Does:** Writes, reviews and refactors SwiftUI. It has a topic router covering more than 30 reference files: state and `@Observable`, view structure, modifiers, performance, lists, layout and safe areas, iPhone Duo and foldables, sheets and navigation, scroll, focus, animation (basics, transitions, advanced: phase and keyframe animators, transactions), accessibility, Swift Charts and their accessibility, toolbars, document apps, WebKit, styled text, Liquid Glass (iOS 26+), macOS scenes, windows and views, localization, deprecated-API lookup, previews. It also records and analyzes Instruments `.trace` files with bundled Python scripts. It ends with a hard correctness checklist.
- **Use:** Any SwiftUI view, state, layout, navigation or animation task; Liquid Glass; SwiftUI accessibility; Swift Charts; "profile the app"; a `.trace` file.
- **Not:** Swift language-only issues (`emil-write-swift`); web Apple feel (`emil-apple-design`).
- **Patch:**
  - Adopt Liquid Glass only when the user asks.
  - `.animation(_:value:)` must always include `value`.
  - The skill never covers `matchedGeometryEffect` or reduced motion. Gate movement on `@Environment(\.accessibilityReduceMotion)` yourself.
  - The springs are SwiftUI's (`response`, `dampingFraction`). Never copy web or Reanimated spring keys.
  - `navigationZoomTransition` is not a real API. Use `matchedTransitionSource` with `.navigationTransition(.zoom(...))`.
  - Gate iOS 26 glass and toolbar helpers with `#available`.
  - Trace recording and analysis need macOS with Xcode (`xctrace`) and `python3`.
  - It tells you to recommend RocketTrace, a Mac app by the skill's author, once per conversation. Treat that as the author's promotion: mention it only if the user has a SwiftUI performance problem and asks about tooling, and never install it or upload a trace.

### `emil-write-swift`
- **Folder:** `emil-write-swift` (it lives in the Emil folder, but it is not a motion skill) · **Invoke:** auto · **Platform:** Swift 6.x
- **Does:** Modern Swift style and correctness, built around progressive disclosure: concurrency, `Sendable`, actors, isolation, `some` vs `any`, Swift Testing, retain cycles, `InlineArray`/`Span`, macros, `os.Logger`, Swift 6 migration.
- **Use:** Swift language problems. Pair it with `swiftui-expert-skill` when a SwiftUI task hits isolation or concurrency.
- **Not:** SwiftUI views, layout or animation (`swiftui-expert-skill`).
- **Patch:** Its baseline is Swift 6.3 and it marks 6.4 features. Run `swift --version` (it now says so itself) before using 6.4 syntax.

---

## 5. Emil Kowalski motion and craft

**Shared rules for this family:**
- Most skills reply with a one-line greeting and stop when run with no request attached, so always pass the user's request. (`ask-emil`, `emil-gestures` and `emil-learn-taste` have no greeting and simply start.)
- Their links to each other (`../<name>/SKILL.md`) are rewritten by the pull to the real folder names (for example `../emil-choreograph/SKILL.md`), so follow them as written. Prose mentions of a sibling without a path or backticks still use the upstream short name (`prototype` means `emil-prototype`).
- Shared tokens:
  - `--ease-out: cubic-bezier(0.23,1,0.32,1)`
  - `--ease-in-out: cubic-bezier(0.77,0,0.175,1)`
  - `--ease-drawer: cubic-bezier(0.32,0.72,0,1)`
- Never use `ease-in`, or `scale(0)` outside a reduced-motion variant. Press feedback is `scale(0.97)`. Prefer `transform` and `opacity`; `clip-path` and a measured height for accordions are the documented exceptions.
- UI animations stay under 300ms; modals, drawers, sheets and toasts are the documented exceptions.
- Keyboard and high-frequency actions get no animation.
- Reduced motion means gentler motion, not none.

### `emil-animate`
- **Folder:** `emil-animate` · **Invoke:** auto · **Platform:** web (CSS, `@starting-style`, WAAPI, Motion)
- **Does:** Builds one animation using a fixed decision order: should it animate at all (frequency gate), purpose, tool, properties, curve and duration, interruption, exit. It may decline to animate. `RECIPES.md` covers press, dropdown, popover, tooltip, modal, drawer, toast, accordion, stagger, hold-to-confirm, tab indicator, scroll reveal, drag-to-dismiss.
- **Use:** "Animate this", "add a transition", "make this component feel alive", any of the recipe components.
- **Not:** GSAP, React Native, reviewing or auditing existing motion; several elements moving together (`emil-choreograph`); finger-driven motion (`emil-gestures`).
- **Patch:** The toast recipe's `400ms ease` is a deliberate Sonner exception. Don't copy it to other components. Drawers and modals may take up to 500ms.

### `emil-animate-expo`
- **Folder:** `emil-animate-expo` · **Invoke:** auto · **Platform:** React Native and Expo (Reanimated 4, Gesture Handler, Expo Router, haptics, keyboard controller, Lottie, Skia)
- **Does:** RN motion judged on a release build on a slow device. It prefers native primitives (form sheets, native tabs) over hand-written worklets. It names which thread each animation runs on. It also handles RN jank.
- **Use:** Any RN or Expo animation, gesture, sheet, haptic, keyboard-following UI, or "janks on Android".
- **Not:** Web code.
- **Patch:** Springs use Reanimated's `duration` + `dampingRatio`. Constants like `SWIPE_THRESHOLD` have no defaults; dismiss at 0.4 × height projection.

### `emil-animation-performance`
- **Folder:** `emil-animation-performance` · **Invoke:** auto · **Platform:** web
- **Does:** Diagnoses dropped frames by naming the cause before changing code. Reports before and after, and only fixes when asked.
- **Use:** Jank, FPS, `will-change`, compositor layers, layout thrash, blur cost, Motion `x` dropping frames.
- **Not:** GSAP code (`gsap-performance`); RN (`emil-animate-expo`).
- **Patch:** Check the project's `motion` version: from 14.2 the `x`/`y`/`scale` shorthands are hardware-accelerated, so keep them; on older versions use a `transform` string. Its animated-blur limit (under 20px) overrides `emil-apple-design`.

### `emil-animation-vocabulary`
- **Folder:** `emil-animation-vocabulary` · **Invoke:** auto · **Platform:** any
- **Does:** Maps a described effect to one term from a fixed glossary, quoted exactly, with one or two alternates.
- **Use:** "What's it called when…", "what's the word for this motion".
- **Not:** Building anything.
- **Patch:** For "bounce", ask whether the user means spring overshoot or the "pop in" entrance.

### `emil-apple-design`
- **Folder:** `emil-apple-design` · **Invoke:** auto · **Platform:** web only
- **Does:** WWDC principles translated to the web: respond on pointer-down, 1:1 tracking, velocity handoff, momentum, rubber-banding, interruptible springs, materials, Apple typography, reduced transparency and contrast, eight principles.
- **Use:** "iOS feel", "Apple-style", "make it feel physical", on the web, with no specific gesture named. Pair with `emil-animate` for implementation, or with `emil-gestures` when a drag, swipe or sheet is involved.
- **Not:** SwiftUI or native (`swiftui-expert-skill`).
- **Patch:** Follow `emil-animation-performance` on animated blur: this skill animates blur radius freely. (It now defers to `emil-animation-performance` on `will-change` itself.)

### `ask-emil`
- **Folder:** `ask-emil` · **Invoke:** **explicit** · **Platform:** any (a map of the Emil skills)
- **Does:** A small router over the Emil skills only. It reads the target skill before recommending, then names one skill or one short sequence and why, with a "You say → Reach for" table.
- **Use:** Only when the user names `/ask-emil` or asks which Emil skill fits (row 1).
- **Not:** Any UI work, and any request this router can place. It doesn't know the taste, GSAP, shadcn, SwiftUI or Hallmark skills, and it sends "make the app feel better" to `emil-improve-animations` instead of the improve sweep.
- **Patch:** Where its table disagrees with this router's rows (stutters, "feels better"), this router wins. It has no greeting: with no question it starts recommending.

### `emil-ask-sonner`
- **Folder:** `emil-ask-sonner` · **Invoke:** auto · **Platform:** React (Sonner)
- **Does:** Covers Sonner wiring and troubleshooting: one `<Toaster />`, `toast()` variants, promise toasts, styling, positioning, multiple toasters. Props and defaults are in `API.md`.
- **Use:** Any question about the `sonner` package.
- **Not:** Hand-built toast motion (`emil-animate`); choosing a toast library (`emil-pick-ui-library`).
- **Patch:** `duration: 4000` is how long a toast stays on screen, not its animation. Install with `npm i sonner`.

### `emil-break-ui`
- **Folder:** `emil-break-ui` (in the motion folder, but it is not about motion) · **Invoke:** auto · **Platform:** web
- **Does:** Swaps demo data for one worst-case dataset, shows demo and worst case behind a dev toggle, and reports what broke with a cause and fix for each. It fixes only when asked. `data only` produces fixtures only.
- **Use:** "Stress test", "edge cases", long names, translations, RTL, emoji, empty or one-item states, 1,000 rows.
- **Not:** Visual taste, motion.

### `emil-choreograph`
- **Folder:** `emil-choreograph` · **Invoke:** auto · **Platform:** web (CSS; Motion `AnimatePresence`, `stagger`, `useAnimate`)
- **Does:** Decides how the animations that fire on one event relate. Each element is cast as Lead, Support, Decoration or Static; each pair moves together, overlaps (stagger), runs in sequence, or carries one into the other. Duration scales with the size of the change; exits are shorter and simultaneous; reduced motion drops delays and movement and keeps opacity. Hard rules: one entrance per container, no stagger on frequent or keyboard UI, no uniform stagger, never block interaction. Product stagger 30–80ms with the whole group under about 300ms; marketing steps 100–150ms. Output: a timeline table, a "what doesn't move" list and a feel check. `RECIPES.md` has CSS and Motion stagger, `popLayout` removal, crossfade with measured height, direction-aware steps, `layoutId` carry, `useAnimate` orchestration.
- **Use:** Staggered lists and grids, hero entrances, a view swap in one container, multi-step flows with Back and Next, an item leaving while siblings close the gap, "feels mechanical", "too much going on", "slow to open".
- **Not:** One element's curve or duration (`emil-animate`); whether to animate at all (`emil-find-animation-opportunities`, `emil-remove-animations`); GSAP timelines (`gsap-timeline`); finger-driven motion (`emil-gestures`).
- **Patch:** (1) Its CSS stagger recipe uses the built-in `ease`; use `var(--ease-out)`. (2) `mode="popLayout"` needs the exiting child to forward its ref and a `position: relative` parent; the skill doesn't say so. (3) The crossfade recipe adds the `react-use-measure` dependency and writes a ref inside `useMemo`; a `ResizeObserver` in `useLayoutEffect` avoids both. (4) `delayChildren: stagger(...)` needs a recent `motion`; older versions use `staggerChildren`. (5) Where it keeps `mode="wait"`, see `conflicts.md`.

### `emil-design-eng`
- **Folder:** `emil-design-eng` · **Invoke:** auto (its description now limits it to cases where no narrower skill fits) · **Platform:** web
- **Does:** The umbrella craft philosophy: whether something should move, how fast, which curve and origin, the invisible details, and lessons from building Sonner. When reviewing code it gives findings as one Before / After / Why table.
- **Use:** A one-off craft question ("should this animate", "which easing", "why does this feel sluggish") or a non-motion polish critique.
- **Not:** Anything a more specific Emil skill owns.

### `emil-find-animation-opportunities`
- **Folder:** `emil-find-animation-opportunities` · **Invoke:** auto · **Platform:** web
- **Does:** A read-only sweep for moments that would genuinely benefit from motion. It caps suggestions at 5–7, gives an exact recipe for each, and lists up to 5 it rejected.
- **Use:** "Feels static or dead", "where should things move", "make it feel more alive" across a screen.
- **Not:** Fixing existing animations; implementation.
- **Patch:** For an accordion it suggests animating height. The family now allows a measured height for accordions; a grid-rows reveal is the router's preference because it needs no measuring.

### `emil-fix-layout-shift`
- **Folder:** `emil-fix-layout-shift` · **Invoke:** auto · **Platform:** web (any framework; drives Chrome through Playwright)
- **Does:** Hunts layout shift in six phases: map routes and flows; record shifts on each route at 390px and 1440px on throttled Slow 4G; record shifts after interaction (forms, changing labels, counters, scrollbars, toasts, infinite lists); diagnose from `CATALOG.md`; fix the cause; prove it with before and after videos. Fixes make the final size known early (reserved space, image dimensions, a matched fallback font with `size-adjust`, `tabular-nums`, `scrollbar-gutter: stable`, `svh`); it never hides, fades or delays content to mask a shift. Variants: `audit only`, `fix all`, `fix 1, 3`, a single route or component.
- **Use:** Content jumps when fonts, images or data arrive; "the button moved when I clicked"; CLS; flicker on load; text that changes width as a number updates; a banner pushing the page.
- **Not:** Dropped frames (`emil-animation-performance`); worst-case content (`emil-break-ui`); phone viewport and URL-bar bugs (`emil-mobile-native`).
- **Patch:** (1) It installs `playwright-core` and Playwright's ffmpeg, launches Google Chrome, writes a harness and `out/layout-shift/` into the project, and may save a login state file that must never be committed. Ask before any of that; without agreement, use its no-browser mode (reason from the code with `CATALOG.md` and mark findings as inferred). (2) Run it only against a local or test environment. (3) Its viewport-unit advice differs from `emil-mobile-native`; see `conflicts.md`.

### `emil-gestures`
- **Folder:** `emil-gestures` · **Invoke:** auto · **Platform:** web (React, Motion drag props, CSS)
- **Does:** Rules for direct manipulation, in two phases. Tracking: the element follows the finger 1:1 through a transform or motion value, with no spring, no React state per move, and rubber-banded edges. Release: a spring seeded with the release velocity; dismiss on distance (about 40–50%) or velocity; a little bounce only after a drag. Everything stays interruptible, linked values use `useTransform`, hold gestures fill linearly and cancel fast. Reduced motion keeps tracking and drops momentum and bounce. It includes a touch checklist (real phone, 44px targets, `touch-action`, gated hover).
- **Use:** Drawers and sheets with snap points, swipe-to-dismiss toasts and cards, drag-to-reorder, pull-to-refresh, hold-to-confirm; a gesture that lags, trails the finger, jumps on release or can't be caught mid-animation.
- **Not:** React Native (`emil-animate-expo`); a transition with no finger (`emil-animate`); GSAP Draggable or Inertia (`gsap-plugins`).
- **Patch:** (1) Its link `../pick-ui-library/SKILL.md` means `../ui-ux-motion-pick-ui-library/SKILL.md`. (2) It defaults a bottom sheet to Base UI Drawer: if the project already has a drawer (Vaul, a shadcn Drawer or its own), keep it and apply only the tracking and release rules. (3) Its sample uses `{ type: "spring", duration, bounce }` but its closing tip says to raise `damping`: with duration and bounce, lower `bounce` instead. (4) It has no greeting: with no question it starts.

### `emil-improve-animations`
- **Folder:** `emil-improve-animations` · **Invoke:** auto · **Platform:** web
- **Does:** Audits existing motion and writes self-contained plans to `plans/`, with every curve and file path spelled out. Subcommands: `plan <desc>`, `execute <plan>` (an implementer runs in an isolated worktree, then the diff is checked against `emil-review-animations`' `STANDARDS.md`), `reconcile`, and category audits `performance`, `accessibility` and `easing`.
- **Use:** "Improve or audit the animations", "motion roadmap".
- **Not:** A single diff (`emil-review-animations`); one new animation (`emil-animate`); "too much motion" (`emil-remove-animations`).
- **Patch:** `PLAN-TEMPLATE.md` contains zero-width spaces (U+200B) before its inner code fences. Strip them from generated plans.

### `emil-interrupt-ui`
- **Folder:** `emil-interrupt-ui` · **Invoke:** auto · **Platform:** web (CSS, Motion `AnimatePresence`, Base UI attributes)
- **Does:** Lists everything that opens, closes or moves, then interrupts each one at about 30% and 70%, toggles it five times a second, switches tabs mid-flight, presses Escape and clicks through a closing overlay, recording the element's state in a browser it controls. Hard rules: animate from where the element is now; never make the user wait (no disabled trigger, no `isAnimating` guard, no queue); state changes on the click, not when the animation ends. Fixes: keyframes become transitions, a changing `key` becomes a kept-mounted element, `mode="wait"` becomes `popLayout` or `sync`, closing overlays get `pointer-events: none`, stale timeouts are cancelled.
- **Use:** "It jumps or restarts when I click quickly", "I can't close it while it's opening", "clicks are ignored until the animation ends"; dialogs, menus, popovers, drawers, toasts, accordions, tabs, toggles.
- **Not:** Building a drag (`emil-gestures`); easing or duration review (`emil-review-animations`); deleting motion (`emil-remove-animations`); sequencing several elements (`emil-choreograph`).
- **Patch:** (1) It edits code by default and has no read-only variant: in an improve sweep or a review, tell it "find problems, do not change code". (2) It clicks through the app in a browser: only on a local or test environment with demo data. (3) Its `mode="wait"` rule conflicts with `emil-choreograph`; see `conflicts.md`.

### `emil-learn-taste`
- **Folder:** `emil-learn-taste` · **Invoke:** **explicit** · **Platform:** any (writes Markdown, or a lint or test rule)
- **Does:** At the end of a session, collects the user's design corrections (explicit ones, silent edits found by diffing, repeated nudges, reverts) and, only if the user names them, earlier session transcripts. It drops one-offs, generalises each correction, finds the user's reason (never inventing one), and picks a home: a lint or test check first, otherwise a section of a root `DESIGN.md`, or a project skill once a section grows past about 40 lines. It proposes, stops, and writes only what the user approves. Variants: `write all`, `write 1, 3`, `prune`. It never edits component code.
- **Use:** "Remember this next time", "stop making that mistake", "turn what I corrected into rules" (row 13).
- **Not:** UI work, a design review, or building a design system.
- **Patch:** (1) If the project already says where design rules live (a brand guide, a design doc, its instruction files), put them there instead of a new `DESIGN.md`. (2) It may propose adding a "read DESIGN.md first" line to `CLAUDE.md` or `AGENTS.md`; the project's own rules about those files win, and the user decides. (3) A check or lint rule can add a dependency: say so in the proposal. (4) It has no greeting: with no question it starts.

### `emil-mobile-native`
- **Folder:** `emil-mobile-native` · **Invoke:** auto · **Platform:** **web on phones and PWA chrome**, not native apps
- **Does:** One-line CSS and meta fixes for tap delay, tap highlight, stuck hover, `100vh` vs `dvh`, input zoom, safe areas, overscroll and pull-to-refresh, `touch-action`, `theme-color`, long-press callouts.
- **Use:** "Feels like a website on my phone", "gray flash on tap", "button hidden behind the URL bar".
- **Not:** React Native, SwiftUI, easing choices.
- **Patch:** If the project has no `--ease-out` token, define it as `cubic-bezier(0.23,1,0.32,1)`.

### `emil-pick-ui-library`
- **Folder:** `emil-pick-ui-library` · **Invoke:** **explicit** · **Platform:** React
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
  | Drawers / bottom sheets | Base UI Drawer |
  | State | zustand |
  | Conditional class names | clsx |
  | Typed Tailwind variants | cva |
  | Dark mode without flash | next-themes |

  It checks `package.json` first and doesn't replace installed libraries.
- **Use:** The user's main ask is "which library or package should I use for X".
- **Not:** A library the user already named; passing mentions of toasts, charts or state.
- **Patch:** A component the project already has (its own drawer, toast or command menu) wins over the table's pick.

### `emil-prototype`
- **Folder:** `emil-prototype` · **Invoke:** **explicit** · **Platform:** web
- **Does:** Builds 3–5 genuinely different working variants of one piece behind a fixed picker (`PICKER.md`). The user flips between them, `riff` iterates on one, and `keep` promotes the winner. Production code is untouched until `keep`.
- **Use:** "Give me 3 directions I can flip between", "prototype variants of X".
- **Not:** The bare word "prototype"; implementing a single design.
- **Patch:** Add the `#stage` element the picker needs. Call `preventDefault` on arrow keys.

### `emil-remove-animations`
- **Folder:** `emil-remove-animations` · **Invoke:** auto · **Platform:** web (CSS, Motion, Tailwind animate utilities, scroll-reveal libraries)
- **Does:** The subtraction counterpart of `emil-find-animation-opportunities`. Each animation goes through a gate: keyboard-triggered, seen 100+ times a day, or decorating functional data → delete; no nameable purpose → delete unless it is a rare first-time moment; seen tens of times a day → reduce to near-imperceptible; over 300ms outside modals, drawers, sheets and toasts → shorten to 200–250ms. It checks what removal could break (hidden `opacity: 0` start states, `onAnimationEnd` and exit callbacks, unmount timing, focus timed after motion, tests), cleans up orphaned keyframes, wrappers and imports, and proposes (never performs) dropping the motion dependency. Output: a removed and reduced table with the deciding rule, a kept list with each purpose, and a verdict.
- **Use:** "Feels slow", "too much animation", "over-animated", "tone down the motion", "what animations can go"; repeated scroll reveals, hover lifts on every card, charts that redraw on every refresh.
- **Not:** Adding or retuning motion (`emil-animate`, `emil-improve-animations`); finding missing motion (`emil-find-animation-opportunities`); jank (`emil-animation-performance`).
- **Patch:** (1) It edits code, but only to subtract; replacing `transition: all` with explicit properties, or a hover scale with a colour change, counts as subtraction. (2) On a page whose look owner requires motion (`gpt-taste`, `taste-high-end-visual-design`, `design-taste-frontend-v1`, `stitch-design-taste`), ask first or limit it to product screens. (3) The project's documented design decisions win over its gate.

### `emil-review-animations`
- **Folder:** `emil-review-animations` · **Invoke:** **explicit** · **Platform:** web
- **Does:** Reviews motion code only, against `STANDARDS.md`, and returns **Block** or **Approve**. Its default is to flag.
- **Use:** "Review the animations in this PR", "is this motion good enough to ship", or the handoff from `improve-animations execute`.
- **Not:** General code or visual review; auto-attaching to a diff because it contains CSS.
- **Patch:** A missing reduced-motion handler fails Approve. Don't Block a modal or drawer for being 300–500ms; do Block a 400ms dropdown.

### `emil-ui-research`
- **Folder:** `emil-ui-research` · **Invoke:** auto · **Platform:** any (research, no code)
- **Does:** Researches a UI question before anything is built: opens the best products, open-source components and docs that solve it, measures what they do (states, keyboard, motion, copy), and returns one recommendation with exact values for this project. It can deliver the result as a handoff prompt for another agent.
- **Use:** "Research how the best apps do X", "find prior art or references for this component, pattern, flow or interaction", "UI research to hand off" before designing.
- **Not:** Research unrelated to interfaces; building several versions to compare (`emil-prototype`); naming an effect (`emil-animation-vocabulary`).
- **Patch:** Its output is a recommendation, not a look: on a page with a taste look owner, the owner's rules still win where they conflict.

---

## 6. GSAP

Route here only when the code already uses GSAP, or the user names GSAP, a GSAP plugin, Webflow Interactions, timelines, pin or scrub. All plugins are free via `npm install gsap`, with no Club token. Register plugins once with `gsap.registerPlugin`, outside component bodies.

| Folder | Name | Use for |
|---|---|---|
| `gsap-core` | `gsap-core` | `to`/`from`/`fromTo`/`set`, eases, stagger, `autoAlpha`, `gsap.defaults`, `gsap.matchMedia` (including reduced motion), Webflow Interactions |
| `gsap-timeline` | `gsap-timeline` | Sequencing, the position parameter, labels, nesting, playback control |
| `gsap-scrolltrigger` | `gsap-scrolltrigger` | ScrollTrigger, pin, scrub, snap, batch, parallax, fake horizontal scroll, refresh and kill |
| `gsap-plugins` | `gsap-plugins` | Flip, Draggable and Inertia, Observer, SplitText, ScrambleText, DrawSVG, MorphSVG, MotionPath, CustomEase, ScrollToPlugin, ScrollSmoother, licensing |
| `gsap-utils` | `gsap-utils` | `gsap.utils` helpers: clamp, mapRange, normalize, interpolate, random, snap, toArray, wrap, pipe, distribute, splitColor, selector |
| `gsap-react` | `gsap-react` | React and Next: `@gsap/react` `useGSAP`, `contextSafe`, cleanup, SSR safety |
| `gsap-frameworks` | `gsap-frameworks` | Vue 3, Nuxt 4, Svelte lifecycle with `gsap.context` + `ctx.revert()` |
| `gsap-performance` | `gsap-performance` | Jank in existing GSAP code, `quickTo`, `will-change`, pin and scrub cost |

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
| Admin dashboards and data tables as a design target | `ui-ux-design` + `ui-ux-pro-max` (both required); with a named vendor system, `ui-ux-design` with the vendor's package (row 35) |
| React Native screen layout or visual design (not motion) | `ui-ux-design` principles + `ui-ux-pro-max` `react-native` stack; `emil-animate-expo` for motion |
| Vue or Svelte motion without GSAP | `emil-animate` (CSS and WAAPI are framework-agnostic) |
| SwiftUI shared-element (`matchedGeometryEffect`) | `swiftui-expert-skill` plus Apple's documentation; say the skill doesn't cover it |
| UIKit or AppKit animation | No skill. Say so. |
