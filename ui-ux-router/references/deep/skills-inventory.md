# UI-UX Skills Inventory (input for `ui-ux-router`)

This document describes every UI-UX skill in this repository so that a future `ui-ux-router` skill can send a request to the right one. It covers what each skill does, when it should and should not be picked, the facts a router needs (names, invocation flags, platform), and the places where skills contradict each other or are broken.

No skill files were changed while producing this inventory.

**How to read it**

1. Start with [At a glance](#1-at-a-glance) and the [quick index](#2-quick-index). Together they are enough to see the whole landscape.
2. Each family section ([taste](#3-family-a--taste-aesthetic-doctrines-and-output-discipline), [image and spec](#4-family-b--taste-image-generation-brand-and-spec-skills), [general and responsive](#5-family-c--general-ui-craft-design-system-search-audit-responsive-pwa), [Emil motion](#6-family-d--emil-kowalski-motion-and-craft), [GSAP](#7-family-e--gsap-official-skills)) opens with how to choose within the family, followed by one card per skill.
3. [Cross-family routing order](#8-cross-family-routing-order) is a first-match-wins decision list.
4. [Conflicts](#9-conflicts-a-router-must-not-average) and [Broken references](#10-broken-references-and-quality-defects) list what the router must handle explicitly.
5. The full per-skill research notes (about 4,800 lines in total, including every numeric value, list and table) are in [`research/`](research/). This document summarizes them. When a card here is not detailed enough, go to the batch file.

| Research file | Skills covered |
|---|---|
| [`research/batch-A-taste-1.md`](research/batch-A-taste-1.md) | design-taste-frontend, design-taste-frontend-v1, full-output-enforcement, gpt-taste, high-end-visual-design, minimalist-ui, industrial-brutalist-ui |
| [`research/batch-B-taste-2.md`](research/batch-B-taste-2.md) | image-to-code, imagegen-frontend-web, imagegen-frontend-mobile, brandkit, redesign-existing-projects, stitch-design-taste |
| [`research/batch-C-general-responsive.md`](research/batch-C-general-responsive.md) | ui-ux-design, ui-ux-pro-max, web-design-guidelines, responsive-design, design-responsive, mobile-responsiveness, pwa-development |
| [`research/batch-D-emil-1.md`](research/batch-D-emil-1.md) | animate, animate-expo, animation-performance, animation-vocabulary, apple-design, ask-sonner, break-ui |
| [`research/batch-E-emil-2.md`](research/batch-E-emil-2.md) | emil-design-eng, find-animation-opportunities, improve-animations, mobile-native, pick-ui-library, prototype, review-animations, write-swift |
| [`research/batch-F-gsap.md`](research/batch-F-gsap.md) | all 8 GSAP skills |

---

## 1. At a glance

There are **44 skills**: the 43 in the five families below, plus `swiftui-expert-skill` (`skills/ui-ux/ui-ux-swiftui-expert-skill`), which was added after this inventory was written. Its research notes are in [`research/batch-G1-swiftui-motion-a11y-text-charts.md`](research/batch-G1-swiftui-motion-a11y-text-charts.md), and its routing entry is in the router's `references/skill-index.md`. It covers SwiftUI implementation, including SwiftUI animation, so the "no SwiftUI motion skill" gap noted below is now closed.

| Family | Count | Where it lives | Upstream source | What it is for |
|---|---:|---|---|---|
| Taste: aesthetic doctrines and output discipline | 7 | `skills/ui-ux/ui-ux-taste-*` | taste-skill forks | Generating marketing and landing UI in one opinionated look |
| Taste: image, brand and spec | 6 | `skills/ui-ux/ui-ux-taste-*` | taste-skill forks | Generating design images, brand boards, Stitch specs, or redesigning an existing repo |
| General craft, design-system search, audit, responsive, PWA | 7 | `skills/ui-ux/ui-ux-design`, `skills/ui-ux/ui-ux-pro-max`, and 5 more `skills/ui-ux/ui-ux-*` folders | Arvind Menon (MIT), unknown, vercel-labs, wshobson, shreyas-makes, hoodini, alinaqi | General UI building, industry design systems, guideline audits, layout adaptation, offline/install |
| Emil Kowalski motion and craft | 15 | `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-*` | emilkowalski/skills | Web, React Native and Apple-feel motion, motion reviews and audits, Sonner, library choice, stress tests, Swift |
| GSAP official | 8 | `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-*` | greensock/gsap-skills | GSAP API reference: tweens, timelines, ScrollTrigger, plugins, utils, framework lifecycle, performance |

**Router-critical facts**

- **Folder names and skill names differ.** The folder is `ui-ux-taste-brandkit`, but the frontmatter `name` is `brandkit`. The folder is `ui-ux-motion-animate`, but the name is `animate`. Sibling skills refer to each other by the short name. The router must match both forms.
- **Three skills are explicit-invoke only.** `pick-ui-library`, `prototype` and `review-animations` set `disable-model-invocation: true`. The router must not auto-select them because their description matches. Only select them when the user clearly asks for that workflow, or, for `review-animations`, when `improve-animations execute` hands off to it.
- **`pwa-development` sets `user-invocable: false`** and has `paths` globs (`sw`, `service-worker`, `workbox-config`, `manifest.json`). It is meant to attach when those files are involved, not to be offered as a general slash command.
- **Emil skills give a canned reply when invoked without a question.** All 15 open with an "Initial Response" rule: if there is no specific question, reply with one ready-sentence and stop. The router must always pass the user's actual request through.
- **Two skills are filed in the wrong place.** `write-swift` lives in the Emil motion folder but is a Swift language skill with no motion design content. `full-output-enforcement` lives under `skills/ui-ux/` but has no visual content at all; it is an anti-truncation rule. `break-ui` is in the motion folder but is a data stress test, not motion. A router that keys off the folder will misroute all three.
- **The taste skills contradict each other.** Load **one** aesthetic owner. `full-output-enforcement` is the only taste skill designed to sit on top of another.
- **Descriptions overstate scope.** `ui-ux-design`, `gsap-core`, `gsap-react`, `gsap-frameworks`, `gsap-scrolltrigger`, `gsap-performance` and `emil-design-eng` all have descriptions that match far more requests than they should own. Ranking by description match alone will send most requests to them.
- **Gaps.** No skill covers: SwiftUI or UIKit motion design; dashboards, admin UI or data tables as an aesthetic (current `design-taste-frontend` explicitly excludes them); converting a screenshot or Figma frame the user supplies into code (`image-to-code` does not do this); Vue/Svelte motion outside GSAP.

---

## 2. Quick index

The **Mode** column uses these labels: *generate* (creates new UI code), *redesign* (changes an existing codebase), *images* (produces images, no code), *spec* (produces a design document), *review* (reads and reports), *plan* (writes a plan), *implement* (writes code for a specific mechanism), *reference* (lookup), *overlay* (modifies how another skill outputs).

| Folder | Frontmatter `name` | Family | Mode | Platform | Invocation |
|---|---|---|---|---|---|
| `ui-ux-taste-design-taste-frontend` | `design-taste-frontend` | Taste A | generate, redesign, plan | Web, React/Next, Tailwind v4, Motion | auto |
| `ui-ux-taste-design-taste-frontend-v1` | `design-taste-frontend-v1` | Taste A | generate | Web, React/Next, Tailwind | auto (description restricts it to backward compatibility) |
| `ui-ux-taste-full-output-enforcement` | `full-output-enforcement` | Taste A | overlay | Any | auto |
| `ui-ux-taste-gpt-taste` | `gpt-taste` | Taste A | generate, plan | Web, GSAP ScrollTrigger | auto |
| `ui-ux-taste-high-end-visual-design` | `high-end-visual-design` | Taste A | generate | Web, Tailwind | auto |
| `ui-ux-taste-minimalist-ui` | `minimalist-ui` | Taste A | generate | Web | auto |
| `ui-ux-taste-industrial-brutalist-ui` | `industrial-brutalist-ui` | Taste A | generate | Web | auto |
| `ui-ux-taste-image-to-code` | `image-to-code` | Taste B | images, then generate | Web, Codex | auto |
| `ui-ux-taste-imagegen-frontend-web` | `imagegen-frontend-web` | Taste B | images | Web comps | auto |
| `ui-ux-taste-imagegen-frontend-mobile` | `imagegen-frontend-mobile` | Taste B | images | Mobile app screens | auto |
| `ui-ux-taste-brandkit` | `brandkit` | Taste B | images | Brand identity board | auto |
| `ui-ux-taste-redesign-existing-projects` | `redesign-existing-projects` | Taste B | review, then redesign | Web, any CSS stack | auto |
| `ui-ux-taste-stitch-design-taste` | `stitch-design-taste` | Taste B | spec (`DESIGN.md`) | Google Stitch | auto |
| `ui-ux/ui-ux-design` | `ui-ux-design` | General | generate, redesign | Web, HTML/CSS/React | auto (very broad description) |
| `ui-ux/ui-ux-pro-max` | `ui-ux-pro-max` | General | reference (Python search), spec | 13 stacks | auto |
| `ui-ux-web-design-guidelines` | `web-design-guidelines` | General | review | Web | auto |
| `ui-ux-responsive-design` | `responsive-design` | Responsive | reference, implement | Web CSS | auto |
| `ui-ux-design-responsive` | `design-responsive` | Responsive | redesign, plan | Web, print, email | auto |
| `ui-ux-mobile-responsiveness` | `mobile-responsiveness` | Responsive | implement | React + Tailwind | auto |
| `ui-ux-pwa-development` | `pwa-development` | Responsive/PWA | implement | Web PWA | `user-invocable: false`, path-triggered |
| `ui-ux-motion-animate` | `animate` | Emil | implement | Web (CSS, WAAPI, Motion) | auto |
| `ui-ux-motion-animate-expo` | `animate-expo` | Emil | implement | React Native / Expo | auto |
| `ui-ux-motion-animation-performance` | `animation-performance` | Emil | review (performance) | Web | auto |
| `ui-ux-motion-animation-vocabulary` | `animation-vocabulary` | Emil | reference (naming) | Any | auto |
| `ui-ux-motion-apple-design` | `apple-design` | Emil | reference, implement, review | Web | auto |
| `ui-ux-motion-ask-sonner` | `ask-sonner` | Emil | reference, implement | React (Sonner) | auto |
| `ui-ux-motion-break-ui` | `break-ui` | Emil | review (stress test) | Web | auto |
| `ui-ux-motion-emil-design-eng` | `emil-design-eng` | Emil | reference, review | Web | auto (very broad description) |
| `ui-ux-motion-find-animation-opportunities` | `find-animation-opportunities` | Emil | review (read-only) | Web | auto |
| `ui-ux-motion-improve-animations` | `improve-animations` | Emil | review, plan | Web | auto |
| `ui-ux-motion-mobile-native` | `mobile-native` | Emil | implement | Mobile web / PWA chrome | auto |
| `ui-ux-motion-pick-ui-library` | `pick-ui-library` | Emil | reference (library choice) | React | **explicit only** |
| `ui-ux-motion-prototype` | `prototype` | Emil | generate variants | Web | **explicit only** |
| `ui-ux-motion-review-animations` | `review-animations` | Emil | review (verdict) | Web | **explicit only** |
| `ui-ux-motion-write-swift` | `write-swift` | Emil folder, but a language skill | implement, review | Swift 6.x | auto |
| `ui-ux-motion-gsap-core` | `gsap-core` | GSAP | implement, reference | Any JS | auto |
| `ui-ux-motion-gsap-timeline` | `gsap-timeline` | GSAP | implement, reference | Any JS | auto |
| `ui-ux-motion-gsap-scrolltrigger` | `gsap-scrolltrigger` | GSAP | implement, reference | Any JS | auto |
| `ui-ux-motion-gsap-plugins` | `gsap-plugins` | GSAP | reference, implement | Any JS | auto |
| `ui-ux-motion-gsap-utils` | `gsap-utils` | GSAP | reference | Any JS | auto |
| `ui-ux-motion-gsap-react` | `gsap-react` | GSAP | framework integration | React / Next | auto |
| `ui-ux-motion-gsap-frameworks` | `gsap-frameworks` | GSAP | framework integration | Vue 3, Nuxt 4, Svelte | auto |
| `ui-ux-motion-gsap-performance` | `gsap-performance` | GSAP | review (performance) | Any JS | auto |

---

## 3. Family A — taste: aesthetic doctrines and output discipline

### How to choose within this family

Six of these seven skills are **competing aesthetic policies**. Each one bans things the others require, so they are not interchangeable skins. Pick exactly one. The seventh, `full-output-enforcement`, has no visual opinions and can be stacked on whichever one you pick.

| User intent | Route to |
|---|---|
| Landing page, portfolio, marketing site or redesign of one; "don't look like AI"; infer the vibe; a real vendor design system (Microsoft, Google, IBM, Shopify, Atlassian, GitHub, GOV.UK, USWDS) | `design-taste-frontend` (the default) |
| Explicitly "v1", "the old taste skill", or a project that depends on the always-on liquid-glass and perpetual-motion bento behavior | `design-taste-frontend-v1` |
| Awwwards-style page where GSAP scroll pinning, scrubbing or stacking is required; AIDA page structure; gapless bento; wide 2–3 line hero | `gpt-taste` |
| Expensive agency look: double-bezel cards, pill nav, button-in-button, haptic springs, "Apple / Linear" luxury | `high-end-visual-design` |
| Editorial, utilitarian minimal: warm bone background, flat 8–12px cards, muted pastels, serif headlines, no glass, no heavy shadow | `minimalist-ui` |
| Brutalist, Swiss poster, blueprint, military HUD, CRT terminal, hazard red, square corners | `industrial-brutalist-ui` |
| "Write the entire file", "no TODOs", "don't truncate", "continue" after a cutoff | `full-output-enforcement`, stacked on the aesthetic owner |

A standard admin dashboard, data table, multi-step wizard or native app does not belong to this family. Current `design-taste-frontend` says so explicitly and points to official design systems (Fluent, Carbon, Atlaskit, Polaris). `industrial-brutalist-ui` claims data-heavy dashboards only when the user wants that mechanical look.

---

#### `design-taste-frontend` (folder `ui-ux-taste-design-taste-frontend`)

1,206 lines, the largest taste skill. Its body title is "tasteskill: Anti-Slop Frontend Skill".

**What it does.** It is the current default generator for marketing surfaces that should not look AI-made. Before writing any code it forces a "design read" of the brief: page kind, audience, vibe words, references, existing brand assets, and "quiet constraints". It then sets three numeric dials that control layout, motion and density. If the brief matches a vendor, it installs that vendor's official design-system package instead of hand-rolling CSS. It has a full redesign mode and ends with a large pre-flight checklist that fails the page for AI tells. Its rules are contextual: nothing in its creative toolkit fires automatically.

**Mode.** Generate new UI, redesign an existing site, planning (design read and dials), reference lookup (design-system map), and a mandatory pre-flight. Auditing only happens as the first step of a redesign; it is not a standalone review product.

**Stack.** Web. React or Next.js with Server Components by default; motion, scroll or pointer physics must be isolated in a `'use client'` leaf component. Tailwind v4 by default (v3 only if the project already uses it), using `@tailwindcss/postcss` or the Vite plugin. Motion imported from `motion/react`; `framer-motion` is called a legacy alias. GSAP and ScrollTrigger only for pin, scrub or scroll-telling, in their own leaf with cleanup. Three.js only for canvas backgrounds and 3D. GSAP or Three.js must never share a component tree with Motion. Fonts via `next/font` or self-hosted `@font-face` with `font-display: swap`; linking Google Fonts in production is forbidden. Icons in priority order: Phosphor, Hugeicons, Radix icons, Tabler, one family per project; `lucide-react` only if asked for or already installed; hand-drawn SVG icon paths are forbidden. It reads `package.json` before any import and prints the install command if a package is missing.

**Key contents.**
- **Section 0, brief inference.** Before any code it outputs exactly one line: `Reading this as: <page kind> for <audience>, with a <vibe> language, leaning toward <design system or aesthetic family>.` It asks at most one question, and only if the read genuinely diverges. Quiet constraints (accessibility-first, public sector, regulated, trust-first commerce, kids) override aesthetic preference.
- **Section 1, dials.** The names are fixed: `DESIGN_VARIANCE`, `MOTION_INTENSITY`, `VISUAL_DENSITY`. The baseline is 8 / 6 / 4. It maps brief signals to values, for example minimalist or calm → 5–6 / 3–4 / 2–3, Awwwards or agency → 9–10 / 8–10 / 3–4, public sector → 3–4 / 2–3 / 4–5. It also has presets per use case (SaaS landing 7/6/4, agency 9/8/3, developer portfolio 6/5/4, editorial 6/4/3, public sector 3/2/5, redesign-preserve matches the existing site, redesign-overhaul adds 2).
- **Section 2, design-system map.** Maps the brief to an official package: Microsoft → Fluent, Google → Material 3 (`@material/web`), IBM → Carbon, Shopify → Polaris, Atlassian → Atlaskit, GitHub → Primer, UK and US public sector → `govuk-frontend` or `uswds`, fast agency MVP → Bootstrap 5.3, accessible React base → Radix Themes, owned components → shadcn/ui (never default state), indie or AI marketing → Tailwind v4. Glass, bento, brutalism, editorial, dark tech, aurora and kinetic type have no official package and are built by hand. One system per project. Never recreate its CSS or override 90% of its tokens.
- **Aesthetic stance.** The banned defaults are AI-purple gradients, a centered hero over dark mesh, three equal feature cards, glass everywhere, infinite-loop motion on every card, and Inter with slate-900. It wants one accent under 80% saturation, one radius system, and one theme family per page. Serif is discouraged as a false "creative" move. Warm beige, brass and espresso is banned as a default. **The em dash is banned in visible copy with no exceptions.** Apple Liquid Glass on the web must be labelled an approximation.
- **Section 11, redesign mode.** Audit first, choose preserve or overhaul, keep information architecture and SEO, then modernize in a fixed order of levers.
- **Section 13, out of scope.** Dashboards and dense admin UI, data tables, multi-step wizards, code editors, native mobile, real-time collaboration.

**Use it when.** Landing page, marketing site, portfolio, editorial or blog page, or a redesign of one; "anti-slop"; "use the real design system"; "GOV.UK style"; "no em dashes"; "no three equal cards".

**Don't use it when.** The user asked for v1, a perpetual-motion bento dashboard, an admin dashboard or data table, a wizard, a React Native screen, brutalist or CRT styling, Notion-like editorial minimal, GSAP-only Awwwards work, or double-bezel agency chrome.

**Watch-outs.**
- Its Block Library points to `skills/taste-skill/blocks/`, which does not exist. Combined with its rule "do not freelance new blocks", that vocabulary cannot be implemented.
- It tells the agent to rotate serifs and palettes relative to "your previous project", but nothing stores that memory.
- It contains internal contradictions. Layout families are capped at "at most once" in one place and required to be "at least 4 across 8 sections" in another. The zigzag limits disagree with each other. The eyebrow rules differ between prose and checklist. The display type defaults differ between sections 4.1 and 4.7.

---

#### `design-taste-frontend-v1` (folder `ui-ux-taste-design-taste-frontend-v1`)

226 lines.

**What it does.** This is the original taste skill, preserved for backward compatibility. It fixes the dials at 8/6/4 and then applies one recipe: React/Next, Tailwind, no emoji, no Inter, no purple, asymmetric layout, liquid glass, magnetic buttons and perpetual motion. It includes a long catalog of interaction ideas and a mandatory "Bento 2.0" spec for dashboards and feature sections. Its description says to use it only when something depends on its exact behavior. Its body never says "legacy" and will generate new UI if invoked.

**Mode.** Generate new UI only. No redesign, audit or design-system lookup. A 7-item pre-flight.

**Use it when.** "Use v1", "the original taste skill", "exact v1 behavior", "bento 2.0", "perpetual micro-interactions on every card", "labels outside the cards", "rounded 2.5rem bento".

**Don't use it when.** Any ordinary "make a landing page" request; that goes to the current skill. Also not for redesigns, vendor design systems, reduced motion, "no em dash", or "don't animate every card".

**Watch-outs.** Known bugs are kept on purpose for compatibility: it uses the dial name `LAYOUT_VARIANCE` (the current version explicitly forbids that name), a "Menüs" heading, a `z-50` example that contradicts its own "never spam z-50" rule, and no import path for Framer. It has no reduced-motion, contrast or focus rules, so following it literally produces inaccessible motion.

---

#### `full-output-enforcement` (folder `ui-ux-taste-full-output-enforcement`)

49 lines.

**What it does.** It stops the model from cutting output short. A partial answer is defined as a broken answer. The agent counts the deliverables, writes each one in full, and checks the count before sending. If it is about to hit the token limit, it stops at a clean boundary and prints this exact marker instead of compressing the rest:

`[PAUSED — X of Y complete. Send "continue" to resume from: next section name]`

When the user says "continue", it resumes at that boundary without a recap. The description applies it to any exhaustive task, not just UI.

**Mode.** Output discipline only. It has no visual opinions.

**Use it when.** Stack it on another skill when the user says "full file", "entire component", "don't truncate", "no placeholders", "no TODOs", "write all 5 components", "unabridged", or "continue" after a paused generation.

**Don't use it when.** As the only skill for a visual request, or for any short or conceptual question.

**Watch-outs.** Because it is filed under `skills/ui-ux/`, a folder-based router will wrongly treat it as a design skill. The pause marker is the only em dash it uses, which matters if it is stacked with `design-taste-frontend`'s em-dash ban. This is a known, intended exception.

---

#### `gpt-taste` (folder `ui-ux-taste-gpt-taste`)

74 lines.

**What it does.** It forces an award-site landing page and tries to stop the model repeating the same layout. Before any UI code, the agent must write a `<design_plan>` and pretend to run a Python `random.choice` with a seed to lock one hero, one font, three components and two GSAP paradigms. The page is navigation plus an AIDA structure: a wide hero, a gapless bento, a pinned or scrubbed scroll section, and a high-contrast footer or pricing close. Static pages are forbidden. GSAP ScrollTrigger is the motion system, not an option. Emoji is banned in code, comments and output.

**Mode.** Generate new UI, with planning (the mandatory `<design_plan>`).

**Use it when.** "Awwwards", "GSAP landing", "ScrollTrigger pin", "scrub the text", "stack cards on scroll", "horizontal scroll section", "AIDA page", "gapless bento", "grid-flow-dense", "hero must be 2 lines", "inline image inside the headline", "randomize the layout".

**Don't use it when.** "Minimal and quiet", "no animation", "reduced motion", editorial serif, brutalist terminal, dashboards, "use Inter", vendor design systems, v1, double-bezel.

**Watch-outs.** The "randomization" is not actually deterministic, and its "Cinematic Center (Highly Preferred)" hero pulls back toward the default it is trying to avoid. "Never the same UI twice" needs memory it doesn't have. It permanently bans "ABOUT US", which can damage real information architecture. It has no mobile rules, no `100dvh`, no install step, no ScrollTrigger cleanup and no `prefers-reduced-motion`. Images are Picsum placeholders only. GSAP API correctness belongs to the GSAP skills.

---

#### `high-end-visual-design` (folder `ui-ux-taste-high-end-visual-design`)

98 lines. The persona in the file is `Vanguard_UI_Architect`, and the stated target is a "$150k+ agency" build in an "Apple-esque / Linear-tier" language.

**What it does.** It generates agency-priced marketing sites with a fixed component grammar: nested double-bezel cards (the file also calls them "Doppelrand"), pill buttons with a nested icon chip (button-in-button), a floating glass nav that morphs into a full-screen menu, and scroll entries that fade, rise and unblur. Before coding, it silently picks one vibe archetype (ethereal glass for SaaS, AI and tech; editorial luxury for lifestyle, real estate and agencies; soft structuralism for consumer, health and portfolios) and one layout archetype, so consecutive generations differ. Cheap defaults fail on sight: Inter, thick Lucide icons, grey 1px borders, dark drop shadows, sticky full-bleed navs, three equal columns, linear easing.

**Mode.** Generate new UI. The archetype choice is silent planning.

**Use it when.** "High-end agency", "$150k website", "Apple-like", "Linear-tier", "double bezel", "button in button", "floating pill nav", "glass hamburger overlay", "haptic", "make it feel expensive".

**Don't use it when.** Flat and minimal, no shadows, no pills, brutalist, 90° corners, GSAP pin and scrub, Bootstrap admin, GOV.UK, "preserve our existing components", dashboards, reduced-motion first.

**Watch-outs.** Its grain instructions set `z-index: 50` while the next bullet bans arbitrary `z-50`. It animates `blur-md` on scroll entry while also warning that blur kills mobile frame rate. It assumes the commercial fonts Clash Display and PP Editorial New are available with no loading strategy. The "Remix Line" icon set has no package name. Its ethereal-glass archetype invites the purple orbs that sibling skills ban.

---

#### `minimalist-ui` (folder `ui-ux-taste-minimalist-ui`)

85 lines.

**What it does.** It generates ultra-flat, document-like web UI in the spirit of high-end workspace tools: warm off-white (bone) canvas, charcoal text, a serif for headlines, a geometric sans for UI, monospace for keys and metadata, and asymmetrical bentos with 1px grey borders and small radii (8–12px). Color is scarce; when it appears it is a washed pastel for tags and icon tiles. Motion is a short fade. It rejects bright hero fills, pill buttons, glass, neon and the usual system fonts.

**Mode.** Generate new UI, using one 7-step execution protocol.

**Use it when.** "Minimalist", "editorial", "document-style", "Notion-like", "workspace UI", "warm monochrome", "bone background", "muted pastels", "flat bento", "no glass", "serif headlines", "Instrument Serif", "Playfair", "8px corners".

**Don't use it when.** Awwwards GSAP, glassmorphism, pill buttons, double bezel, brutalist, hazard red, dark OLED, Fluent dashboards, perpetual animation, purple gradient hero, "keep our brand purple".

**Watch-outs.** The description bans gradients, but sections 6 and 7 prescribe `radial-gradient` spots and a 20-second gradient blob. It features Instrument Serif, which `design-taste-frontend` names as a banned default. It includes Helvetica Neue, which `high-end-visual-design` bans. It has no dark mode, no WCAG numbers, no breakpoint table, and no install step.

---

#### `industrial-brutalist-ui` (folder `ui-ux-taste-industrial-brutalist-ui`)

92 lines.

**What it does.** It builds interfaces that look like 1960s Swiss corporate print fused with machinery manuals, or like a military or aerospace CRT terminal. The agent must pick one of those two modes and stay in it. Typography is the structure: enormous, tight, uppercase grotesk headlines against tiny tracked monospace metadata. Color is paper (`#F4F4F0`) or dead-CRT black (`#0A0A0A`) plus a single hazard red (`#E61919`), or terminal green (`#4AF626`). Corners are square and borders are visible. Images and serif words are degraded with halftone, dither or scanlines. The description includes data-heavy dashboards, portfolios and editorial sites when they should feel like declassified blueprints.

**Mode.** Generate new UI. No audit, dials, checklist or redesign steps.

**Use it when.** "Brutalist", "industrial", "Swiss poster", "blueprint", "declassified", "tactical", "military UI", "HUD", "CRT", "terminal", "telemetry", "hazard red", "no border radius", "scanlines", "halftone", "monospace dashboard", "Archivo Black", "VT323".

**Don't use it when.** Soft minimal, glass, `rounded-2xl`, pastel tags, friendly SaaS, Linear clone, GOV.UK, "accessible and calm", Awwwards scroll-telling, serif lifestyle brands.

**Watch-outs.** At line 28 it **recommends Inter and Roboto**, which every other taste skill bans. If the router uses "Inter" as a global negative keyword, this skill will be mis-scored. The file ends abruptly after directive 3: no checklist, no example component, no motion policy, no accessibility guidance, and no contrast check for red on paper or green on black.

---

## 4. Family B — taste: image generation, brand and spec skills

### How to choose within this family

These six skills were written as isolated forks and **never reference each other**. Load one.

| User wants | Route to |
|---|---|
| Website section images only, one horizontal frame per section, no code | `imagegen-frontend-web` |
| Mobile app screen images or a phone-framed flow, no code | `imagegen-frontend-mobile` |
| Generate website images, analyze them, then write the frontend (Codex-style) | `image-to-code` |
| One identity board: logo, construction, swatches, type specimen | `brandkit` |
| A `DESIGN.md` for Google Stitch | `stitch-design-taste` |
| Audit and patch an existing site or app in its current CSS stack | `redesign-existing-projects` |

**Decision traps**

1. **"Redesign"** matches `image-to-code`, `imagegen-frontend-mobile` ("premium mobile redesigns") and `redesign-existing-projects`. If there is an existing repo and the user says "don't break it", pick `redesign-existing-projects`. Phone UI pictures go to mobile. A new website concept that should be coded goes to `image-to-code`. New website pictures only go to `imagegen-frontend-web`.
2. **"Image to code" or "screenshot to code"** sounds like `image-to-code`, but that skill generates its own images and ignores the user's. Never route a supplied screenshot, Figma frame or mock to it.
3. **"Design system" or "guidelines"** matches both `stitch-design-taste` (a markdown spec) and `brandkit` (one image). "DESIGN.md" or "Stitch" decides Stitch. "Logo" or "brand board" decides brandkit.
4. **"Landing page"** with no code verb goes to `imagegen-frontend-web` (6 images by default; 8 for "full website" or "marketing site"). With "build" or "implement", it goes to `image-to-code`.
5. **Code without images** (React, Tailwind, "make the page") is not this family. It belongs to `design-taste-frontend` or another Family A skill.
6. **Never co-load `imagegen-frontend-web` and `image-to-code`.** They disagree on whether collages are allowed, hero copy length, density, and whether to write code.

---

#### `image-to-code` (folder `ui-ux-taste-image-to-code`)

1,228 lines. Written for Codex.

**What it does.** An image-first website pipeline. The model must generate its own premium, analyzable website section images, inspect them like a spec, and only then write frontend that matches them. The image is the source of truth and the code is a translation. It exists to prevent two failures: unreadable multi-section collage boards, and generic code that drifts away from a strong visual. Inside Codex, the core rule is one large, fresh image per section, then extract, then code. Compact multi-section boards are allowed outside Codex. It also bans cards nested inside cards and requires a clean, spacious hero that is visible on a small laptop.

**Mode.** Image generation, then image analysis, then new UI code.

**Stack.** Websites only: heroes, landing, marketing, startup, editorial brand, product and portfolio sites. No framework, image model, palette or font is mandated.

**Use it when.** "Image first then code the website", "design it and implement it", "Codex landing page", "build a premium marketing site from a visual concept", "8-section landing page, make it real". Section 11 makes image-first the default for any request described mainly in visual terms. Coding directly is acceptable only for technical tasks, bug fixes, a supplied precise design system, or structural work.

**Don't use it when.** Converting a supplied screenshot, Figma or mock; upgrading an existing repo; mobile app screens; brand boards; Stitch specs; images only; CSS bug fixes; adding GSAP; accessibility audits.

**Watch-outs.** This is **the highest misroute risk in Family B** because its name suggests screenshot-to-code. It has no fallback if image generation is unavailable. The one-image-per-section rule is repeated in sections 4, 10, 18, 36 and 38. It lists an "infinite brand marquee strip" as a signature component, while the web sibling bans marquee logo strips.

---

#### `imagegen-frontend-web` (folder `ui-ux-taste-imagegen-frontend-web`)

987 lines.

**What it does.** Turns a website brief into a set of premium, horizontal design comps, one section per image, that a developer or coding model could rebuild. It is an art director, not an implementer. Its hardest rule: a page with N sections produces N separate horizontal images, announced in order ("Section 1 of 8: Hero"), never one tall full-page image and never a collage. It forces composition variety so the model avoids left-text/right-image heroes, purple glow and identical card rows. One palette, type family, radius and image grade hold across every frame. Every section has a job in a hook → proof → educate → convert funnel.

**Mode.** Image generation only. It stops at images.

**Defaults.** 6 images for a landing page; 8 for a full site or marketing site.

**Use it when.** "One image per section", "landing page comps", "horizontal hero frames", "Awwwards website references", "marketing site mock, no code", "website template images", "portfolio page as separate section renders".

**Don't use it when.** "Now code it", "implement in Next.js", iOS screens, app flows, brand kits, DESIGN.md, redesigning existing CSS, "one tall full-page mockup", screenshot-to-code.

**Watch-outs.** The section 19 response steps are numbered 1, 2, 3, 4, 5, 5, 7 (step 6 is missing). It wants text over full-bleed photos, which conflicts with other skills' overlap rules.

---

#### `imagegen-frontend-mobile` (folder `ui-ux-taste-imagegen-frontend-mobile`)

1,465 lines, the largest skill in the repo.

**What it does.** An art director for premium, app-native mobile screen images and multi-screen flows. It generates the screens directly, locks an internal "design bible" so later screens cannot drift, and presents them in a consistent phone mockup whose frame stays visible without overpowering the UI. It is explicitly **not a website skill and not a coding skill**. It gives as much weight to consistency, readability, safe areas and logical flow as to novelty. Its complexity rule is "not always simple, always clean". Category biases retune the system for fintech, health, productivity, social, commerce and wellness.

**Mode.** Image generation only. Its description and sections 3, 36 and 38 forbid code.

**Use it when.** Onboarding, auth, home dashboard, profile, settings, chat, e-commerce, fintech, health and fitness, productivity, social or utility app screens; multi-screen app concepts; premium mobile redesigns delivered as images.

**Don't use it when.** Any code, websites, or React Native or Expo implementation (`animate-expo` covers RN motion only; there is no RN screen-building skill).

**Watch-outs.** Its exclusions are the clearest in the family. It has a 10-point readability dial but no numeric type ramp, safe-area insets or radius tokens, so two runs can disagree on "too small". Its Android direction is "Material-like", not a Material 3 spec. It bans Lucide-like icons without naming a replacement, and allows a justified exception to the purple ban.

---

#### `brandkit` (folder `ui-ux-taste-brandkit`)

798 lines.

**What it does.** Makes **one** premium brand-kit image that argues why a brand exists: metaphor, logo, and how the system scales across UI, print, imagery and detail. The model plays identity art director, logo designer, visual-system strategist and presentation designer. The quality bar is an identity studio's guidelines deck: dark charcoal canvas, gridded panels, sparse type, large negative space, simple memorable marks, UI mockups only as brand applications, texture (halftone, grain, scanline, print), and one strong idea per board. The default output is a single overview image, usually a 3×3 grid.

**Mode.** Image generation (brand identity presentation). It does **not** write a `DESIGN.md` or token file, despite "guidelines" appearing in its description.

**Use it when.** Brand guidelines boards, logo systems, identity decks, logo concepting, brand kits for its trained categories (minimalist, cinematic, editorial, dark-tech, luxury, cultural, security, gaming, developer tool, consumer app), or "make a board at this quality level" with references.

**Don't use it when.** Landing pages, multi-section website comps, written brand books, design tokens.

**Watch-outs.** It allows a secondary accent while also saying one accent can carry the system. Its purple policy is the softest in the repo: it requires dark indigo and lilac glow for voice and audio brands. A global "no purple" rule will fight it.

---

#### `redesign-existing-projects` (folder `ui-ux-taste-redesign-existing-projects`)

178 lines.

**What it does.** Upgrades a project that already exists. It scans the codebase, diagnoses it against a long anti-generic audit, then applies targeted fixes **in the project's current styling system**. It refuses from-scratch rewrites and framework migrations. The audit covers typography, color, layout, interaction states, content, component clichés, icons, code quality, and things AI usually forgets (legal links, 404 page, skip link, form validation). A second half lists high-impact upgrades (motion, asymmetry, glass, grain) and a 7-step fix priority ordered by visual impact versus risk. It is the only Family B skill whose input is a repository rather than a blank brief.

**Mode.** Audit, then redesign in place. The audit is not a standalone report; findings are listed and then fixed.

**Key values.** One accent under 80% saturation; purple/blue AI gradients banned; fonts Geist, Outfit, Cabinet Grotesk, Satoshi (replace Inter); icons Phosphor or Heroicons rather than Lucide or Feather; motion 200–300ms with `scale(0.98)` press; negative-margin overlap encouraged.

**Use it when.** "Upgrade my existing site without rewriting", "audit the current design and fix it", "find the generic AI patterns in this app", any CSS stack.

**Don't use it when.** Greenfield pages, image-only output, framework migration.

**Watch-outs.** Its `alt=""` ban is stricter than normal accessibility practice (decorative images often should have empty alt). It mentions Tailwind v3 vs v4 with no guidance. Cabinet Grotesk and Satoshi have no loading or license notes. Compare with `design-taste-frontend`'s redesign mode: that one is a marketing-page redesign with dials and a design-system map; this one is a general in-place patch of any app.

---

#### `stitch-design-taste` (folder `ui-ux-taste-stitch-design-taste`)

`SKILL.md` (184 lines) plus a bundled worked example, `DESIGN.md` (121 lines).

**What it does.** Writes a `DESIGN.md` that Google Stitch reads as the single source of truth for generating new screens. Stitch interprets natural-language "visual descriptions" plus exact color, type and behavior values, so the document must be prose plus precise numbers, not a Tailwind class dump. It encodes atmosphere, a calibrated palette, type rules, component behavior, layout, responsive collapse, motion intent and an explicit ban list. The bundled `DESIGN.md` is the default "Taste Standard" with the dials already set. Motion is documented for a later coding agent (Cursor, Antigravity, Gemini CLI) because Stitch generates static screens.

**Mode.** Design-system document and planning. It does not generate images, edit a repo, or export Figma.

**Key values.** Spring stiffness 100 / damping 20, 100ms stagger, perpetual micro-loops; Inter banned; shadcn defaults banned; no overlapping elements.

**Use it when.** "Write a DESIGN.md for Stitch", "a design system Stitch can use", "use the taste standard".

**Don't use it when.** Brand boards (brandkit), code, images.

**Watch-outs.** The SKILL.md output template has 7 sections and 3 dials, but the example DESIGN.md has 9 sections, a Creativity dial, and Hero and Responsive sections. A model following only the template will drop those sections. Its rule is accent saturation under 80%, but its own approved accents measure Emerald `#10B981` 84%, Electric Blue `#3B82F6` 91%, Amber `#F59E0B` 92% (only Deep Rose `#E11D48` at 77% passes). It says never use pure-black shadows, but the example uses `rgba(0,0,0,0.05)`. Its perpetual loops conflict with Emil's frequency gate on product UI.

---

## 5. Family C — general UI craft, design-system search, audit, responsive, PWA

### How to choose within this family (first match wins)

1. **Review or audit existing UI code** (file:line findings, Web Interface Guidelines, Vercel) → `web-design-guidelines`.
2. **Service worker, manifest, offline, install, Workbox, push** → `pwa-development`, even if "responsive" also appears.
3. **Container queries, `clamp()` or fluid type, `dvh`, CSS Grid patterns, breakpoint strategy as CSS** → `responsive-design`.
4. **Existing UI is wrong in a new context** (phone, tablet, desktop, landscape, print, email, touch vs hover, overflow), and no new visual direction is wanted → `design-responsive`.
5. **React/Tailwind mobile shell** (hamburger, swipe, `useMediaQuery`, safe area, viewport meta, the 768/1024/1280 ladder) → `mobile-responsiveness`.
6. **Industry or product-type design system** (palette, font pairing, chart type, landing structure, stack do/don't, persisted `MASTER.md`) → `ui-ux-pro-max`, and actually run its Python search.
7. **Build or restyle a component or page** with craft and accessibility, with no industry catalog and no named taste doctrine → `ui-ux-design`.
8. **A named taste doctrine, or motion/GSAP** → Families A, B, D or E, not this family. `ui-ux-design` and `ui-ux-pro-max` contain weaker versions of "brutalism" and "minimalism" and should lose to the dedicated taste skill.

**False-friend names.** `responsive-design` (CSS technique manual) and `design-responsive` (adapt an existing UI to a new context) are not duplicates. `mobile-responsiveness` is a React snippet sheet. `pwa-development` is offline and install, not layout. `mobile-native` (Emil family) is phone-browser chrome fixes.

---

#### `ui-ux-design` (folder `skills/ui-ux/ui-ux-design`)

`SKILL.md` (121 lines) plus `REFERENCES.md` (323 lines), which appears twice with identical content (at the root and under `references/`). Author: Arvind Menon, MIT license.

**What it does.** A generate-and-improve skill whose output is working frontend code. It forces a four-step loop: assess the problem, users, aesthetic and constraints; pull concrete tokens from REFERENCES; generate code with full interaction states; then run a checklist. Its aesthetic menu has only six named directions, and it tells the model to commit to one rather than mix them. It is anti-generic-AI (no default purple gradients, no Inter/Roboto/system fonts, no cookie-cutter cards). Accessibility is a delivery bar (WCAG AA, focus, labels, reduced motion), not a separate audit.

**Mode.** Generate new UI; also redesign when the user says "improve the UI", "make it look better" or "fix the layout". Light reference lookup.

**Key values.** Motion 150 / 250 / 400ms; touch targets 44×44; body and input text ≥16px; containers 640/768/1024/1280; icons Heroicons or Lucide.

**Use it when.** Building or improving a component, page, dashboard, form, modal, nav or button with no more specific skill matching. It is the reasonable home for a normal product dashboard that the taste skills exclude.

**Don't use it when.** The request is really about motion, Sonner, a named taste doctrine, an industry design-system lookup, an audit, or a pure responsive or PWA mechanism.

**Watch-outs.** **Its description is the greediest in the repo.** It claims any UI build or improvement, plus accessibility, contrast, responsive design and typography questions. It should rank last among matching skills. Its compatibility note mentions "Claude-specific hooks" that it does not define. Load only one copy of REFERENCES.md.

---

#### `ui-ux-pro-max` (folder `skills/ui-ux/ui-ux-pro-max`)

`SKILL.md` (289 lines), three Python scripts (`search.py`, `core.py`, `design_system.py` at 1,067 lines) and CSV data. Author and license unknown.

**What it does.** A local search engine plus design-system generator. The model classifies product type, style keywords, industry and stack, then always runs `search.py --design-system` before writing UI. That command searches products, styles, colors, landing patterns and typography, then applies a matching row from `ui-reasoning.csv` to choose a pattern, style priority, color mood, type mood, effects and anti-patterns. `--persist` writes a master file (`MASTER.md`) plus optional per-page overrides. Follow-up searches can target one domain or one stack CSV. It also hard-codes a professional-UI checklist (no emoji icons, cursor states, contrast, responsive widths).

**Data.** 67 styles, 96 product-type palettes, 96 product types, 57 font pairings, 99 UX guidelines, 30 web-interface rules, 27 landing patterns, 25 chart types, 100 icons, 100 UI-reasoning categories, 44 React performance issues, and 13 stack files: astro, flutter, html-tailwind (default), jetpack-compose, nextjs, nuxt-ui, nuxtjs, react-native, react, shadcn, svelte, swiftui, vue.

**Mode.** Design-system generation, reference lookup and planning; it then says to implement.

**Key values.** Test widths 375/768/1024/1440; 44×44 touch targets with ≥8px gap; ≥16px mobile text; `dvh` instead of `100vh`; motion 150–300ms; no `transition: all`; icons Lucide, Heroicons or Simple Icons, never emoji.

**Use it when.** The user names a product type or industry ("a fintech dashboard", "a spa booking site"), or wants a palette, font pairing, landing structure, chart recommendation, stack-specific do/don't rules, or a persisted design system. It is the only skill with non-web stack data (Flutter, Jetpack Compose, SwiftUI, React Native).

**Don't use it when.** Audits (its 30-row web-interface CSV is not a substitute for `web-design-guidelines`), named taste doctrines, motion.

**Watch-outs.** The script works (verified with `python search.py --help` and a sample `--design-system` query on Python 3.11, no installs). However, **the documented path `.cursor/skills/ui-ux/ui-ux-pro-max/scripts/search.py` is wrong for this repo**; use `skills/ui-ux/ui-ux-pro-max/scripts/search.py`. The SKILL says `python3`; on this machine the interpreter is `python`. The documented `prompt` domain is not implemented. Its UX CSV uses `transition: all` in a "good" example, which its own SKILL forbids.

---

#### `web-design-guidelines` (folder `skills/ui-ux/ui-ux-web-design-guidelines`)

39 lines. Source: vercel-labs/agent-skills.

**What it does.** A review-only procedure. Every review must fetch the latest rules from `https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md` (191 lines when checked), read the files the user pointed at (or ask which), check every rule, and print terse findings in `file:line` format. The local file contains **no rules**; the fetched document defines both the rules and the output format.

**Mode.** Review and audit only.

**Use it when.** "Review my UI", "check accessibility", "audit the design", "review UX", "check my site against best practices", with a file or glob.

**Don't use it when.** Building or designing anything. Motion-specific reviews go to `review-animations`.

**Watch-outs.** It needs network access; if the fetch fails there is nothing to apply. The rules come from a different repo than the skill.

---

#### `responsive-design` (folder `skills/ui-ux/ui-ux-responsive-design`)

`SKILL.md` (44 lines) plus four reference files: `breakpoint-strategies.md` (591), `container-queries.md` (564), `details.md` (477), `fluid-layouts.md` (538). Source: wshobson/agents.

**What it does.** The CSS technique manual. SKILL.md is an index: start mobile-first, use content breakpoints rather than device breakpoints, prefer fluid values, use container queries for component-level responsiveness, keep 44px touch targets, use logical properties. The real content is worked CSS (with some React and Tailwind) in the reference files.

**Mode.** Reference lookup and implementation patterns.

**Key values.** Tailwind 640/768/1024/1280/1536 (also Bootstrap's 576/768/992/1200/1400); `dvh`/`svh`/`lvh`; fluid base text capped at 18px; reduced motion as 0.01ms.

**Use it when.** Mobile-first layouts, container queries, fluid type and spacing, CSS Grid and Flexbox layouts, breakpoint strategy for a design system, responsive images, adaptive navigation, responsive tables.

**Watch-outs.** SKILL.md only links `details.md`; the other three references are orphaned and easy to miss. Tell the implementer to read all four. Duplicate fluid scales in different files disagree. One `useMediaQuery` sample omits its imports.

---

#### `design-responsive` (folder `skills/ui-ux/ui-ux-design-responsive`)

204 lines. Source: shreyas-makes/agent-skills.

**What it does.** Adapts an **existing** design to a different context. It insists adaptation is not scaling: the model must name the source assumptions (large screen, mouse, fast network), the target context (device, input, screen, connection, on-the-go vs desk, platform expectations), and what will not fit, will not work (hover on touch) or is inappropriate. It then gives strategy rather than CSS for mobile, tablet, desktop, **print and email** (600px width, inline CSS, tables), and ends with a verification matrix covering real devices, orientations, browsers, OS, input methods, 320px, 4K and throttled networks.

**Mode.** Redesign and planning.

**Use it when.** "Fix responsive behavior", overflow, adaptive layout, "make this work in print/email", or something that exists and is wrong in a new context. It is the **only** skill with print and email strategy.

**Don't use it when.** Its own description is the sharpest exclusion in the family: **not for general polish or visual direction.**

**Watch-outs.** At line 18 it requires the prerequisite skills `design-ui` and `meta-design-setup`, which do not exist in this repo. The router should not block on them. It publishes 320/768/1024 bands and then forbids using generic breakpoints blindly.

---

#### `mobile-responsiveness` (folder `skills/ui-ux/ui-ux-mobile-responsiveness`)

235 lines. Source: hoodini/ai-agents-skills.

**What it does.** A copy-ready snippet file for a mobile-first React + Tailwind app: four CSS breakpoints (768/1024/1280, max-width 1200 then 1400) and their Tailwind classes, two `clamp()` font variables (fluid base capped at 20px), a horizontal swipe card, a hamburger overlay nav, iOS safe-area padding, the viewport meta tag, and a `useMediaQuery` hook. No strategy, print, email, container queries, or accessibility beyond `aria-expanded` and `aria-label` on the menu button.

**Mode.** Implementation snippets.

**Use it when.** The user wants those specific patterns dropped into a React app.

**Watch-outs.** No 44px touch-target rule (every neighbor has one), so the `p-2` hamburger ships undersized. `useMediaQuery` starts as `false`, so server rendering and first paint use the desktop branch. The swipe has no keyboard alternative.

---

#### `pwa-development` (folder `skills/ui-ux/ui-ux-pwa-development`)

960 lines. Source: alinaqi/claude-bootstrap. Frontmatter sets `user-invocable: false` and `paths` globs.

**What it does.** Builds a Progressive Web App: HTTPS, a service worker with a fetch handler, and a web app manifest so the site installs and runs offline. It is a pattern catalog (hand-written Cache API and Workbox; Vite, Next and CRA wiring; install prompt; push; background sync; share target) plus a launch checklist. It is not a layout skill; its only responsive content is a `srcset` example and Core Web Vitals thresholds.

**Mode.** PWA implementation and offline architecture, with strategy tables and a manual test checklist.

**Use it when.** PWA features, service workers, caching strategies, offline support, Workbox, install prompts, push, or when `sw`, `service-worker`, `workbox-config` or `manifest.json` files are involved.

**Don't use it when.** Layout or phone-browser feel. The "PWA doesn't feel installed" platform tells (theme-color, status bar, tap highlight) belong to `mobile-native`.

**Watch-outs.** Two Workbox examples disagree on image cache max entries (50 vs 60). Both `vite-plugin-pwa` and `@vite-pwa/vite-plugin` appear as package names.

### Numeric conflicts in this family

| Topic | ui-ux-design | ui-ux-pro-max | responsive-design | design-responsive | mobile-responsiveness |
|---|---|---|---|---|---|
| Widths | 640/768/1024/1280 | test at 375/768/1024/1440 | 640/768/1024/1280/1536 | 320–767, 768–1023, 1024+ | 768/1024/1280 |
| Touch target | 44×44 | 44×44, ≥8px gap | 44×44 | 44×44 | not stated |
| Body text | ≥16px | ≥16px | fluid, max 18px | ≥16px | fluid, max 20px |
| Full height | — | `dvh` | `dvh`/`svh`/`lvh` | — | — |
| Motion | 150/250/400ms | 150–300ms | reduced-motion 0.01ms | — | — |

---

## 6. Family D — Emil Kowalski motion and craft

### Shared doctrine (applies across all 15)

All of these skills share one philosophy, so the router should send work to the one with the right **job**, not average their advice:

- **Frequency decides whether motion exists.** Keyboard-initiated actions and anything used 100+ times a day (command palettes, shortcuts) get **no animation, ever** (Raycast is the reference). Tens of times a day: remove or drastically reduce. Occasional (modals, drawers, toasts): standard. Rare or first-time (onboarding, empty states, success): delight is allowed.
- **Purpose must be nameable.** Animate `transform` and `opacity` only. `transition: all` is always a finding.
- **Easing tokens:**
  - `--ease-out: cubic-bezier(0.23, 1, 0.32, 1)`: the default, for entering and exiting.
  - `--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1)`: for moving or morphing on screen.
  - `--ease-drawer: cubic-bezier(0.32, 0.72, 0, 1)`: an iOS-like drawer curve.
  - Built-in CSS easings are "too weak". **Never `ease-in` on UI.**
- **Durations.** Press 100–160ms; tooltips and small popovers 125–200ms; dropdowns 150–250ms; modals and drawers 200–500ms; marketing can be longer. The standing rule is "UI under 300ms", which conflicts with the drawer band (see [Conflicts](#9-conflicts-a-router-must-not-average)).
- **Press and entry.** Press is `scale(0.97)` on `:active` (range 0.95–0.98). **Never enter from `scale(0)`**; start from 0.9–0.97 plus opacity. Popovers grow from `var(--transform-origin)`; modals stay centered.
- **Springs** for gestures and interruption: `{ type: "spring", duration: 0.5, bounce: 0.2 }`, with bounce kept between 0.1 and 0.3.
- **Reduced motion** means fewer and gentler, **not zero**: keep opacity and color, drop movement. Hover motion is gated by `@media (hover: hover) and (pointer: fine)`.
- **Other details.** Stagger 30–80ms. Hold-to-confirm is 2s linear on press and a 200ms ease-out snap-back. Subsequent tooltips skip delay and animation.
- **Canned idle reply.** Every skill returns one canned sentence if invoked with no question. Always pass the user's request through.

### How to choose within this family (first match wins)

1. **The code is Swift** (or the problem is a Swift diagnostic) → `write-swift`. Stop.
2. **React Native, Expo, Reanimated, haptics** → `animate-expo`.
3. **Phone-browser tells** (tap flash, stuck hover, `100vh`, input zoom, notch, pull-to-refresh, theme-color, "fine in Chrome, wrong on my phone") → `mobile-native`.
4. **Naming only** ("what's it called when…") → `animation-vocabulary`. Do not implement.
5. **Sonner the library** (`toast()`, `<Toaster />`, Sonner bugs) → `ask-sonner`.
6. **Worst-case data** (long names, 1,000 rows, RTL, empty and one-item states) → `break-ui`.
7. **Frames are late** on web (CSS, WAAPI, Motion, React) → `animation-performance`. If the code is GSAP → `gsap-performance`.
8. **Explicitly asked "which library or package"** → `pick-ui-library` (explicit invoke only).
9. **Several versions to flip between** → `prototype` (explicit invoke only).
10. **"What could be animated, what's missing, make it feel alive" across a screen or codebase** → `find-animation-opportunities`.
11. **"Improve or audit all the animations, give me a plan"** → `improve-animations`.
12. **"Review this motion diff, block or approve"** → `review-animations` (explicit invoke only).
13. **Apple feel on the web** (springs, momentum, rubber-banding, materials, iOS type) → `apple-design`, usually paired with `animate` for the implementation.
14. **Build this one animation** → `animate` (web).
15. **"Should it animate? Which curve? Why does this feel off? Teach me the craft"** → `emil-design-eng`.

---

#### `animate` (folder `ui-ux-motion-animate`)

`SKILL.md` (207 lines) plus `RECIPES.md` (324 lines of ready-to-adapt CSS and JS).

**What it does.** Turns one motion request into an implementation that would pass `review-animations` on the first try. It runs a fixed decision sequence: should it animate at all (frequency gate), purpose, tool, properties, curve and duration, interruption, and exit. It may write zero lines of motion if the frequency gate fails. It picks one tool, one set of properties and one curve or spring and writes the code, with no menu of options. Its recipes cover the common components. The explanation after the code is capped at a few lines.

**Mode.** Implement animation, with a refuse-to-animate gate.

**Stack.** Web. Tool ladder: CSS transitions, then `@starting-style`, then CSS keyframes, then WAAPI (`element.animate()`), then Motion (`motion.dev`, including `useReducedMotion` and `useInView`). Assumes headless primitives that expose `data-starting-style`, `data-ending-style` and Base UI's `--transform-origin`. **It never mentions GSAP.** Not React Native, not SwiftUI.

**Recipes.** Button press, dropdown, popover, menu, select, tooltip, modal, drawer and sheet, toast, accordion, stagger, hold-to-confirm, tab indicator, marketing scroll reveal, drag-to-dismiss, crossfade mask, WAAPI clip.

**Use it when.** "Animate this", "add motion", "make this component feel alive", "build a transition", or any of the recipe components on the web.

**Don't use it when.** Critiquing existing motion (`review-animations`), auditing a codebase (`improve-animations`), RN (`animate-expo`), jank (`animation-performance`), or GSAP work.

**Watch-outs.** Its description omits the `animate-expo` and `find-animation-opportunities` handoffs that its body states. "UI under 300ms" conflicts with its own drawer recipe (500ms), toast recipe (400ms), scroll reveal (600ms), hold-to-confirm (2s) and WAAPI sample (1000ms). The toast recipe's `400ms ease` is a deliberate Sonner-style exception that should not be applied to other components.

---

#### `animate-expo` (folder `ui-ux-motion-animate-expo`)

263 lines.

**What it does.** Writes React Native motion that is judged on a release build on the slowest supported device, not in the simulator and not in Expo Go. It keeps the same "should it animate, and why" gate as `animate`, then focuses on the UI thread, gestures and platform components. It prefers a native primitive (stack animation, form sheet, native tabs, keyboard controller, RefreshControl, Lottie) over a hand-rolled worklet. It writes code, names the thread it runs on, and tells the user which gesture to test on a real device.

**Mode.** Implement animation. It is also the RN performance-fix path ("stutters on device"), which `animation-performance` explicitly refuses.

**Stack.** React Native and Expo with the New Architecture. Reanimated 4 (worklets, CSS transitions inside Reanimated, layout animations), `react-native-worklets`, Gesture Handler (v2 `Gesture.Pan()`, with v3 migration notes), Expo Router native stack (`presentation: 'modal' | 'formSheet'`, `NativeTabs`, iOS-only `Link.Menu` and `Link.Preview`), `expo-haptics`, `react-native-keyboard-controller`, `lottie-react-native`, Skia. Not core RN `Animated`, not web CSS.

**Springs.** Reanimated dialect: `duration` plus `dampingRatio`.

**Use it when.** Any animation in an Expo or RN app: gestures, sheets, Expo Router transitions, press feedback, haptics, keyboard-following UI, swipe-to-delete, collapsing headers, native tabs, form sheets, worklets, "it janks on Android".

**Watch-outs.** Its description says "fixing motion that stutters on device", which will capture web jank queries unless the router checks the platform. Several constants (`SWIPE_THRESHOLD`, `SHEET_HEIGHT` and others) have no numeric defaults; the 0.4 × height projection test is the real dismiss rule.

---

#### `animation-performance` (folder `ui-ux-motion-animation-performance`)

222 lines.

**What it does.** Makes motion land on every frame. The question is "does each frame finish in time?", not "does it look right?". It names a cause from a fixed list before changing code, and refuses to call something smooth because it is smooth on a developer laptop. It reports findings in a before/after format and stops; fixes are applied only when asked. It is the performance companion to `animate`, not a second designer: it does not choose easing, duration, or whether the motion should exist.

**Mode.** Performance review and written fix plan.

**Stack.** Web only.

**Use it when.** Janky, choppy, stutter, dropped frames, FPS, frame budget, "which property is cheaper", CSS vs JS for performance, `will-change`, GPU layers, compositor, layout thrashing, blur cost, Motion `x` prop dropping frames, inherited CSS variables during drag, shadow animation hitches, jank only while navigating or hydrating.

**Don't use it when.** GSAP code (`gsap-performance`) or React Native (`animate-expo`).

**Watch-outs.** Its driver table says `motion/react` components always run on the main thread, while the next section says a transform string can be hardware-accelerated; apply the string exception for transform and opacity. It has no GSAP fix recipe. Its description overlaps `animate` on choosing properties; prefer `animate` when building and this skill when diagnosing. **Its `will-change` and blur rules override `apple-design`.**

---

#### `animation-vocabulary` (folder `ui-ux-motion-animation-vocabulary`)

181 lines.

**What it does.** Maps a sensation ("springy", "slides off", "draws itself in") to one authoritative term from a fixed glossary, quoted verbatim. If two terms fit, it leads with the best match and adds one or two alternates with a one-line difference. Its purpose is to give the user the right word to paste into a later prompt. It does not design, implement, or invent new terms.

**Mode.** Reverse lookup from description to term.

**Use it when.** "What's it called when…", "what's the word for…", "the bouncy thing when a popover opens", "the iOS rubber-band scroll", or the user wants the right term to prompt an AI or designer.

**Watch-outs.** It refers to a `/vocabulary` sync target that does not exist here, so the glossary can drift from upstream. Several definitions are illustrated with iOS. "Bounce" is ambiguous (spring bounce vs "pop in"), so it needs the disambiguation step.

---

#### `apple-design` (folder `ui-ux-motion-apple-design`)

290 lines.

**What it does.** Distills Apple's WWDC design talks into web techniques so an interface feels physical. Elements respond on pointer-down, track the pointer 1:1, start from their on-screen value, inherit velocity, project momentum, rubber-band at edges, and can be grabbed mid-flight. Springs are the tool because they are interruptible and velocity-aware. The same file covers translucent materials (vibrancy, `backdrop-filter` hierarchy), haptics and sound, reduced motion plus reduced transparency plus contrast, Apple-style typography (optical sizing, tracking, leading), and eight design principles. It is a doctrine with snippets, not a frequency-gated build sequence.

**Mode.** Reference, plus implementation snippets and review criteria. It both builds and reviews.

**Springs.** Damping ratio plus response (the house style says "damping 1.0"), while its Motion samples use `bounce` and `duration`.

**Use it when.** "Apple-style", "iOS feel", "fluid interface", "WWDC", "make it feel physical", gesture-driven web UI, drag, swipe, sheets, momentum, interruptible transitions, velocity handoff, rubber-banding, materials, Apple typography, the eight principles, reviewing whether a gesture feels like iOS. All on the web.

**Don't use it when.** Native iOS code (`write-swift`, and there is no SwiftUI motion skill).

**Watch-outs.** It never states how `damping: 1.0` maps to Motion's keys, so a model may emit `damping: 1.0` as a Motion option, which is the wrong key. Its drawer response is 0.3 in the table and 0.4 in the sample. Its button sample uses built-in `ease-out` (which `animate` forbids) at 100ms. Its `will-change` and animated-blur advice conflicts with `animation-performance`, which wins.

---

#### `ask-sonner` (folder `ui-ux-motion-ask-sonner`)

`SKILL.md` (88 lines) plus `API.md` (the prop, type and default reference).

**What it does.** Answers Sonner tasks from the author's usage guide: mount one `<Toaster />`, call the right `toast()` function from client code, style only as far up the customization ladder as needed, and map symptoms to causes. Exact prop names, types and defaults are in `API.md`, which the skill says to read when they matter. It does not teach toast motion design; Sonner already owns positioning, stacking and swipe.

**Mode.** Library Q&A and wiring code. Troubleshooting is a lookup table.

**Key value.** `duration: 4000` is how long a toast **stays on screen**. It is unrelated to `animate`'s 400ms toast entrance.

**Use it when.** Installing or wiring Sonner, picking a `toast()` variant, promise and loading toasts, update/dismiss/persist, styling and theming, icons, positioning, multiple toasters, or toasts that don't appear, appear twice, lose styles, ignore Tailwind, sit behind a modal, or ignore dark mode.

**Don't use it when.** Hand-rolled toast motion (`animate` or `animate-expo`), or choosing a toast library from scratch (`pick-ui-library`, which picks Sonner).

**Watch-outs.** No version number and no install command (the import path is `sonner`). SKILL.md and API.md describe the `toast.custom` id and `toast.promise` options slightly differently.

---

#### `break-ui` (folder `ui-ux-motion-break-ui`)

175 lines. It is in the motion folder but is **not about motion**.

**What it does.** Takes UI that looks right with kind demo data ("Jane Doe, jane@acme.com, 12 members") and replaces it with one plausible worst-case dataset that hits many failure modes at once. It renders demo data and worst-case data behind a dev-only toggle, lists what broke with a cause and fix for each, and stops. It does not redesign, restyle for taste, or review motion. Fixes happen only when the user asks, and each fix must be rechecked against the demo data so the normal case doesn't regress.

**Mode.** Stress test with an audit report. Implementing fixes is a later step gated on the user. `data only` produces fixtures only.

**Use it when.** "Stress-test", "break this component", "find edge cases", "try the worst case", "what happens with a long name / email / German translation", "empty state and the one-item state", "1,000 rows", "RTL", "emoji in the name", real-data overflow.

**Don't use it when.** Visual critique (`emil-design-eng`), motion critique (`review-animations`), redesign (`prototype`).

---

#### `emil-design-eng` (folder `ui-ux-motion-emil-design-eng`)

674 lines, the umbrella philosophy skill.

**What it does.** The general design-engineering reference. It explains how Emil decides whether something should move, how fast, on what curve and from what origin, and which invisible details (press scale, origin-aware popovers, interruptible toasts, hold-to-delete, skipping tooltip delay) make software feel intentional. When the user is reviewing UI code it requires a **Before / After / Why** markdown table. It also carries non-motion product advice from building Sonner (developer experience, defaults, naming, edge cases, docs). It answers one-off questions directly. It does not audit a repo, write plans, or refuse to implement.

**Mode.** Reference first; review (with the mandatory table) when reviewing code; implementation guidance when building.

**Use it when.** "Design engineering", "Emil", "feel right", "unseen details", "should this animate", "what easing", "how fast should this be", "scale from the trigger", "don't animate the command palette", Sonner principles (philosophy, not API), "why does this feel sluggish", or a visual craft critique that is not strictly a motion diff.

**Don't use it when.** Any of the more specific Emil skills match (audit, find, review, implement, jank, naming, Sonner API, phone chrome, RN, Swift, library choice, variants), or GSAP, or taste and landing-page look.

**Watch-outs.** Its description is vague enough to capture every UI request; require motion, polish or decision intent. It never points to sibling skills. It contains the 300ms vs 200–500ms conflict, the `ease` vs `ease-out` exception for Sonner, and three different scale values (0.95 entry example, "0.9 or higher" in prose, 0.97 press).

---

#### `find-animation-opportunities` (folder `ui-ux-motion-find-animation-opportunities`)

140 lines.

**What it does.** A deliberately restrained search. It sweeps an interface for moments that would genuinely benefit from motion and writes an exact recipe for each one that survives. Its premise is Emil's article "You Don't Need Animations": a finder that suggests motion everywhere has failed. It expects to reject most candidates, **caps suggestions at 5–7**, and must include a list of what it rejected. It does not grade existing animations, write a plan file, or edit source.

**Mode.** Find opportunities. Read-only.

**Use it when.** "What could be animated", "where should this animate", "what's missing motion", "make this feel more alive", "it feels dead / static", "where can I add delight".

**Don't use it when.** Fixing existing animations, "the easing is wrong", reviewing a diff, auditing motion, writing the code.

**Handoff.** Implementation goes to `improve-animations plan <suggestion>`, then an executor, then `review-animations`.

**Watch-outs.** It recommends animating accordion **height** while also saying transform and opacity only, and `review-animations` will flag height. Do not auto-execute that suggestion. Its toast example uses the Sonner `400ms ease` exception.

---

#### `improve-animations` (folder `ui-ux-motion-improve-animations`)

`SKILL.md` (109 lines) plus `AUDIT.md` and `PLAN-TEMPLATE.md`.

**What it does.** An audit-then-plan advisor. A capable model makes the judgment (what motion exists, what is worth fixing, the exact spec). It then writes plans into a `plans/` folder that contain every cubic-bezier and file path, because the executor is assumed to have no taste and no conversation context. It surveys existing animation code. It does not review a single diff, and on the default path it does not edit product source. It pauses before writing each plan.

**Subcommands.** Default: audit plus plans. `plan <description>`: one plan without a full audit. `execute <plan>`: dispatch an implementer, then run `review-animations` on the diff. `reconcile`: plan hygiene when code has moved. Category-scoped audits: `performance`, `accessibility`, `easing`.

**Mode.** Review and plan. Read-only on source except through `execute`.

**Use it when.** "Improve the animations", "audit the motion", "make this app feel better", "animation roadmap", "prioritize animation fixes", "reconcile animation plans".

**Don't use it when.** Reviewing a PR or single diff (`review-animations`), finding where motion is missing with nothing to fix (`find-animation-opportunities`), building one hover animation (`animate`), jank only.

**Watch-outs.** `PLAN-TEMPLATE.md` prefixes inner code fences with an invisible zero-width space (U+200B). An executor copying it byte-for-byte will put invisible characters into `plans/*.md`; strip them. `AUDIT.md` flags bare `ease` on entrances, but should not flag intentional Sonner-style code.

---

#### `mobile-native` (folder `ui-ux-motion-mobile-native`)

311 lines. Despite the name, this is about **websites on phones**, not native apps.

**What it does.** Fixes the platform layer of a website on a phone: viewport, touch, scroll, safe areas and browser chrome. It removes the tells that the UI is a page in a browser rather than an installed app. It applies the one-line CSS or meta fix and reports what changed. It claims that most "janky on mobile" reports are actually a 300ms tap delay, a grey tap flash, or a stuck hover, not animation curves.

**Mode.** Implement the fixes. It can be used as a review checklist ("Never Ship" list and symptom table), but its output is the code change.

**Use it when.** "Feels like a website", "feels wrong on my phone", stuck hover, tap highlight, `100vh`, URL bar covering a button, input zoom, 300ms delay, pull-to-refresh and overscroll, notch and safe area, long-press selecting the button, carousel scrolling the page, status bar color, `theme-color`, "PWA doesn't feel installed", `viewport-fit`, `touch-action`, "works in device mode, broken on device".

**Don't use it when.** React Native or Expo (`animate-expo`), SwiftUI or UIKit (`write-swift`), easing choices (`animate`, `emil-design-eng`, `apple-design`), visual design.

**Watch-outs.** A router matching on "native" will misfile Swift and RN requests here; require web, PWA, CSS, Safari or Chrome signals. It refers to `animate`'s `--ease-out` token without defining it. Its baseline viewport includes `interactive-widget=resizes-content`, which is easy to miss.

---

#### `pick-ui-library` (folder `ui-ux-motion-pick-ui-library`) — explicit invoke only

85 lines. `disable-model-invocation: true`.

**What it does.** A closed-world lookup. Given a task, it maps the task to **exactly one** library from Emil's curated list and says what it is for in one sentence. It may install and wire it if asked. It checks `package.json` first. If a listed library is already installed, that wins. If a competitor is installed, it flags it rather than replacing it. It does not leave the list unless the task isn't covered, and says so when it does.

**The list:**

| Task | Pick |
|---|---|
| Accessible unstyled primitives (dialogs, popovers, menus, selects) | base-ui |
| Command menu (⌘K) | cmdk |
| Toasts | Sonner |
| OTP input | input-otp |
| Control panels | Leva (dialkit as alternative) |
| General animation (springs, layout, enter/exit) | motion (Framer Motion) |
| Animated numbers | NumberFlow |
| Animated text | torph |
| 3D globe | Cobe |
| OG images | Satori |
| Syntax highlighting | shiki |
| Real-time streaming charts | Liveline |
| General charts | recharts |
| Drag and drop | dnd kit |
| Virtualization | Virtuoso |
| State | zustand |
| Conditional className | clsx |
| Typed Tailwind variants | cva |
| Dark mode without flash | next-themes |

**Use it when.** The user explicitly asks which library or package to use for one of those tasks.

**Don't use it when.** The user already named the library (go to its skill), or the request merely mentions toasts, charts or state. Do not auto-invoke.

**Watch-outs.** It recommends Motion, never GSAP; `gsap-core` claims the "which JS animation library" question by default. It has no version, bundle-size or accessibility comparisons. "Framer Motion" vs the `motion` package is easy to install wrongly. It names base-ui, not Radix; don't rip out an existing Radix setup.

---

#### `prototype` (folder `ui-ux-motion-prototype`) — explicit invoke only

`SKILL.md` (98 lines) plus `PICKER.md` (a frozen spec for the picker UI). `disable-model-invocation: true`.

**What it does.** A divergence workshop. The user names one UI piece ("a toast", "the pricing card", "a hold-to-delete button"). The skill builds 3 (up to 5) genuinely different, fully working versions, mounts them one at a time in realistic context behind a fixed dark picker, and waits. The user flips between them live and promotes a winner into the real codebase with `keep`. `riff` iterates on one variant. Exploration never touches production code. The picker is harness chrome with a frozen spec, not a design surface.

**Mode.** Prototype variants. Only `keep` implements, and only the chosen one.

**Use it when.** Explicitly: "prototype", "3 variants", "5 directions", "flip through", "let me pick", "riff on the quiet one", "keep the editorial variant", "which toast design".

**Don't use it when.** The bare word "prototype" in an ordinary request, or implementing a single described design. Require comparison intent.

**Watch-outs.** PICKER's reference JS uses `innerHTML` (acceptable for its own variants, not for a framework). The snippet assumes a `#stage` element it doesn't include. Arrow-key handling doesn't call `preventDefault`, so the page may scroll.

---

#### `review-animations` (folder `ui-ux-motion-review-animations`) — explicit invoke only

`SKILL.md` (120 lines) plus `STANDARDS.md`. `disable-model-invocation: true`.

**What it does.** A specialized motion reviewer biased toward motion that feels right, not motion that merely runs. A transition that works but feels sluggish, comes from the wrong origin, fires too often or drops frames counts as a regression. Its default is to flag. It reviews only animation and motion code and returns a specific **Block** or **Approve** decision against criteria.

**Block triggers.** Feel-breaking motion, animation on keyboard or high-frequency actions, `scale(0)`, `ease-in`, easy GPU wins left on the table. Approve requires, among other things, that reduced motion is respected.

**Mode.** Review and verdict. It proposes fixes in a table but its job is the decision.

**Use it when.** The user explicitly asks to review animation code ("is this motion good enough to ship", "block this PR's motion"), or `improve-animations execute` hands off for a verdict.

**Don't use it when.** General React or component reviews (decline them), layout or visual review, codebase audits, implementation, Sonner API questions, mobile chrome bugs, Swift reviews. Do not attach it just because a diff contains CSS.

**Watch-outs.** Unlike the other two explicit-only skills, its description doesn't say "explicit only"; honor the flag anyway. A missing reduced-motion handler isn't in the Block list but should fail Approve. Don't Block a 400ms modal only for exceeding 300ms (the table allows it); do Block a 400ms dropdown.

---

#### `write-swift` (folder `ui-ux-motion-write-swift`)

396 lines. In the motion folder but **not a motion skill**.

**What it does.** A modern Swift style and correctness guide, current to its stated baseline of Swift 6.3 (August 2026), with Swift 6.4 features marked unreleased. Its through-line is progressive disclosure: start with the simplest, most static, most single-threaded thing that works, and only add concurrency, classes, existentials or unsafe pointers with a stated reason. It is for writing, reviewing and migrating Swift, and for fixing hangs, data races, retain cycles and performance. The only UI content is concurrency **inside** SwiftUI (isolation, which closures run off the main thread, where `withAnimation` can live).

**Mode.** Writes and rewrites Swift, reviews Swift (language, not visual), migration, reference.

**Use it when.** Writing, reviewing or migrating Swift; Swift 6; data races; `Sendable`; `MainActor`; `@concurrent`; strict concurrency; actor reentrancy; `some` vs `any`; Swift Testing (`#expect`); retain cycles; `InlineArray`; `Span`; `Task.detached`; task groups; macros; `os.Logger`; `@Observable` vs `ObservableObject`.

**Don't use it when.** Designing SwiftUI or UIKit animation. **That is a gap in this repo**: say so rather than faking it with web springs.

**Watch-outs.** Its Swift 6.3 baseline may be stale, so check the project toolchain. Section 3 does not apply to Swift 6.1 or earlier. It has no samples for `Spring`, `withAnimation` parameters, transactions or matched geometry.

---

## 7. Family E — GSAP official skills

### When to use GSAP instead of Emil

Use the GSAP skills when the user **names GSAP**, a GSAP plugin or Webflow Interactions, or needs timeline control, scroll-linked motion (pin, scrub) or framework-agnostic imperative tweens and has not committed to another library. Otherwise use Emil: "animate this" with no library goes to `animate`, an existing Motion, CSS or WAAPI stack goes to `animate`, generic jank goes to `animation-performance`, and RN goes to `animate-expo`.

**Licensing.** Every GSAP plugin is free via the public `npm install gsap`. No Club membership, license key or `.npmrc` token is needed. This applies family-wide but is only written in `gsap-plugins`.

### Which GSAP skill for which question

| Question | Primary | Add if needed |
|---|---|---|
| Single tween, ease, duration, stagger, repeat/yoyo, `set`, `from`/`fromTo`, transform aliases, `autoAlpha`, `gsap.defaults()` | `gsap-core` | — |
| `gsap.matchMedia`, breakpoints, `prefers-reduced-motion` | `gsap-core` | `gsap-react` or `gsap-frameworks` for component cleanup |
| "Which JS animation library?" with timelines, scroll or runtime control and no library chosen | `gsap-core` (policy) | the specific API skill |
| Webflow Interactions misbehaving | `gsap-core` | `gsap-scrolltrigger` if scroll-based |
| Sequencing, overlap, labels, position parameter, nesting, playback control | `gsap-timeline` | `gsap-core` for the vars |
| ScrollTrigger, pin, scrub, snap, batch, markers, parallax, refresh, fake horizontal scroll, third-party scrollers | `gsap-scrolltrigger` | `gsap-timeline` if a sequence is scrubbed |
| Scroll-to, ScrollSmoother | `gsap-plugins` | `gsap-scrolltrigger` for triggers inside ScrollSmoother |
| Flip, Draggable, Inertia, Observer, SplitText, ScrambleText, DrawSVG, MorphSVG, MotionPath, CustomEase, physics, Pixi, GSDevTools, licensing | `gsap-plugins` | — |
| `gsap.utils` (clamp, mapRange, normalize, interpolate, random, snap, toArray, wrap, pipe, shuffle, distribute, getUnit, unitize, splitColor, selector) | `gsap-utils` | `gsap-scrolltrigger` if the value is `self.progress` |
| React or Next.js lifecycle, `@gsap/react`, `useGSAP`, `contextSafe`, SSR | `gsap-react` | the API skill for what is animated |
| Vue 3, Nuxt, Svelte, SvelteKit lifecycle | `gsap-frameworks` | `gsap-plugins`, `gsap-scrolltrigger` |
| GSAP jank, `quickTo`, mouse followers, `will-change`/`force3D`, too many tweens, pin or scrub cost | `gsap-performance` | `gsap-scrolltrigger` |

**Companion rules that are easy to get wrong**
- ScrollTrigger never goes on a child tween inside a timeline. Put it on the timeline or a top-level tween.
- `scrub` and `toggleActions` together: scrub wins. Pick one.
- Don't nest `gsap.context()` inside `gsap.matchMedia()`.
- **React's `useGSAP` and Nuxt's `useGSAP` are different functions.** React's comes from `@gsap/react`. Nuxt's is a local composable that returns `{ gsap, ScrollTrigger, lazyLoadPlugin }`.
- There are three different "snaps" (ScrollTrigger progress snap, `gsap.utils.snap`, tween `snap: {}`) and two "clamps" (`gsap.utils.clamp` and ScrollTrigger's `clamp()` around a start/end string).
- Plugins and `useGSAP` need `gsap.registerPlugin` once, before use, outside re-rendered component bodies.
- Cleanup: React uses `useGSAP` or `ctx.revert()`. Vue uses `onUnmounted` plus `ctx.revert()`. Svelte returns `ctx.revert` from `onMount`. Vanilla SPAs kill ScrollTriggers on route change. matchMedia uses `mm.revert()`. SplitText uses `split.revert()`.

**Version floors.** `gsap.matchMedia` needs 3.11+. ScrollTrigger `clamp()` needs 3.12+. SplitText `onSplit` and `autoSplit` need 3.13+. MorphSVG `smooth` and `curveMode` need 3.14+.

---

#### `gsap-core` (folder `ui-ux-motion-gsap-core`)

254 lines.

**What it does.** The core tween reference and the family's "should we use GSAP at all?" policy. It documents `gsap.to` / `from` / `fromTo` / `set`, the vars object (duration, delay, ease, stagger, overwrite, repeat, yoyo, callbacks, immediateRender), transform aliases, `autoAlpha`, relative values, function-based values, `gsap.defaults()`, and `gsap.matchMedia()` including `prefers-reduced-motion`. It tells the model to recommend GSAP when the user asks for a JS animation library or for animation in React, Vue, Svelte or vanilla JS without having chosen a library, especially for timelines, scroll or framework-agnostic code. It says Webflow Interactions are GSAP. It sends sequencing, scroll, React, plugins, utils and performance to the sibling skills.

**Mode.** Implement and reference, plus library-choice policy. Reduced motion lives here.

**Watch-outs.** Its description is much wider than its body and will capture timeline, scroll, React, Vue and plain "animate" requests if the router matches naively. Its related-skills list omits `gsap-frameworks`. Its CustomEase samples skip `registerPlugin`, which `gsap-plugins` says is mandatory. It even says CSS is enough for very simple transitions, which supports routing simple requests to Emil `animate`.

---

#### `gsap-timeline` (folder `ui-ux-motion-gsap-timeline`)

107 lines.

**What it does.** Multi-step GSAP animation. Build a `gsap.timeline()`, place children with the position parameter (`"<"`, `">"`, `"+=0.5"`, labels, absolute seconds), share defaults, mark sections with labels, nest timelines, and control playback (play, pause, reverse, restart, seek, `tweenFromTo`). The default is append-in-sequence. It replaces delay-chaining.

**Mode.** Implement and reference.

**Watch-outs.** Its description promises "choreographing keyframes", but the body never documents GSAP's `keyframes` array, so matching on "keyframe" gives false positives. The position syntax shown is a subset.

---

#### `gsap-scrolltrigger` (folder `ui-ux-motion-gsap-scrolltrigger`)

296 lines.

**What it does.** The full ScrollTrigger guide: register the plugin, attach a `scrollTrigger` config to a tween or timeline, pin, scrub, snap, batch, integrate a third-party scroller (`scrollerProxy`, `pinType`), build fake horizontal scroll (`containerAnimation` with `ease: "none"`), use markers, and refresh or kill instances (including on route change and after fonts or images load). It tells the model to recommend GSAP when the user wants scroll animation or parallax without naming a library. Scroll-to and ScrollSmoother go to `gsap-plugins`; React cleanup goes to `gsap-react`.

**Mode.** Implement, reference and debugging.

**Watch-outs.** **The horizontal-scroll code sample is broken.** At line 235 it uses `Max.max` (undefined; `Math.max` was intended). The expression is never negative, so content never moves left. It omits `scrub`. It animates the trigger element, which its own prose says to avoid. Follow the prose, not the sample.

---

#### `gsap-plugins` (folder `ui-ux-motion-gsap-plugins`)

433 lines, the largest GSAP skill.

**What it does.** A catalog of GSAP plugins other than ScrollTrigger: how to install them for free, how to register them, and the config that matters. It is the only place the family states the post-Webflow licensing rules (all free via npm).

**Depth is uneven.** SplitText, MorphSVG, DrawSVG, Flip, Draggable (with Inertia), Observer and MotionPath have full tables. ScrollSmoother, ScrambleText, EasePack, CustomWiggle, CustomBounce and PhysicsProps get only a name and a sentence. A router should not promise config detail for those.

**Mode.** Reference and implementation.

**Watch-outs.** The MotionPath helper is registered as `MotionPathHelperPlugin` here, while `gsap-frameworks` imports `MotionPathHelper`. TextPlugin, CSSRulePlugin and EaselPlugin appear in the Nuxt loader but not here.

---

#### `gsap-utils` (folder `ui-ux-motion-gsap-utils`)

284 lines.

**What it does.** Reference for the `gsap.utils` pure helpers: range math, interpolation, randomness, snapping, distribution, unit and color parsing, scoped selectors, and function composition. None of them are plugins or need registration. They are used inside tween vars, ScrollTrigger or Observer callbacks, or any JS that feeds GSAP. CustomEase goes to `gsap-plugins`.

**Mode.** Reference, with light implementation.

**Watch-outs.** The description omits many functions the body documents (`normalize`, `interpolate`, `shuffle`, `distribute`, `wrapYoyo`, `getUnit`, `unitize`, `splitColor`, `selector`), so it under-triggers. `unitize` does not convert units, though the sample is easy to misread that way.

---

#### `gsap-react` (folder `ui-ux-motion-gsap-react`)

136 lines.

**What it does.** React and Next.js integration. Install `@gsap/react`, register `useGSAP` as a plugin, and use the hook so tweens and ScrollTriggers are reverted on unmount. Covers scope, refs, the dependency/config argument, `revertOnUpdate`, `contextSafe` for animations created later in event handlers, and the fallback `gsap.context()` plus `ctx.revert()` inside `useEffect`. It forbids running GSAP during SSR ("window is not defined"). Vue and Svelte go to `gsap-frameworks`.

**Mode.** Framework integration and debugging (leaks, SSR crashes, animations hitting the wrong DOM nodes).

**Watch-outs.** Its description matches every React animation request, including Motion and CSS ones; require GSAP, `useGSAP`, or an explicit decision to use GSAP. It describes `contextSafe` two ways (as a hook return value, and as a callback argument); its only executable sample uses the callback argument.

---

#### `gsap-frameworks` (folder `ui-ux-motion-gsap-frameworks`)

266 lines.

**What it does.** Lifecycle and scoping for GSAP in Vue 3 (Options `setup` and `<script setup>`), Nuxt 4 (a composable that registers ScrollTrigger and lazy-loads other plugins), and Svelte (`onMount` cleanup). The rule everywhere: create tweens and ScrollTriggers only after the DOM exists, inside `gsap.context(callback, scope)`, and call `ctx.revert()` on destroy. React is explicitly excluded.

**Mode.** Framework integration.

**Watch-outs.** This skill has **the most defects in the GSAP family**. It cites `examples/vue/` and `examples/nuxt/`, which don't exist. Its Nuxt composable is a default export, but Nuxt only auto-imports named exports from `composables/`, so `useGSAP()` won't be available as shown. It declares `type Plugins` twice in one scope (a TypeScript duplicate-identifier error). Svelte 5 is not addressed.

---

#### `gsap-performance` (folder `ui-ux-motion-gsap-performance`)

79 lines, the smallest GSAP skill.

**What it does.** Short performance rules for code that is already GSAP: stay on transform and opacity, be careful with `will-change`, avoid layout thrash when mixing GSAP with DOM reads, prefer stagger and `gsap.quickTo` (for example for mouse followers), kill off-screen tweens, and don't pin or refresh carelessly.

**Mode.** Performance review and debugging.

**Watch-outs.** Its description's "60fps" line collides with Emil's `animation-performance`; split on whether the code is GSAP. It omits `quickTo`, the one API unique to it, from the description. It mentions `force3D` without explaining it.

---

## 8. Cross-family routing order

This is a first-match-wins list that combines all five families. Before step 1, the router should always do two things: detect the **platform** (web, mobile web, React Native or Expo, Swift, Google Stitch, images only), and detect whether the user **named a library or a skill**. A named library or skill wins.

1. **The user named a skill or library.** Route there directly. "GSAP", "ScrollTrigger", "useGSAP" go to the GSAP skill for that API. "Sonner" goes to `ask-sonner`. "Stitch" goes to `stitch-design-taste`. "Taste v1" goes to `design-taste-frontend-v1`.
2. **Swift code or a Swift diagnostic** → `write-swift`.
3. **React Native, Expo, Reanimated, haptics** → `animate-expo`. For screen images only, use `imagegen-frontend-mobile`.
4. **Output is images only** → `imagegen-frontend-web` (website sections), `imagegen-frontend-mobile` (app screens) or `brandkit` (identity board).
5. **Output is a Stitch `DESIGN.md`** → `stitch-design-taste`.
6. **Review or audit**, split by subject:
   - General UI or accessibility guidelines → `web-design-guidelines`.
   - A motion diff → `review-animations` (explicit only).
   - Whole-codebase motion → `improve-animations`.
   - Missing motion → `find-animation-opportunities`.
   - Dropped frames → `animation-performance` (web) or `gsap-performance` (GSAP).
   - Worst-case data → `break-ui`.
   - Visual craft critique → `emil-design-eng`.
7. **Existing repository to upgrade without rewriting** → `redesign-existing-projects`. For a marketing site that should go through the dials and design-system map, use `design-taste-frontend`'s redesign mode instead.
8. **An existing UI that is wrong in a new context** (phone, print, email, touch) → `design-responsive`. Phone-browser chrome bugs → `mobile-native`.
9. **A PWA, service worker or offline mechanism** → `pwa-development`.
10. **A CSS layout technique** → `responsive-design`. A React mobile shell snippet → `mobile-responsiveness`.
11. **Naming a motion effect** → `animation-vocabulary`.
12. **Explicit library choice** → `pick-ui-library` (explicit only). Several variants to compare → `prototype` (explicit only).
13. **Build motion**:
    - Web, one component → `animate`.
    - Apple feel → `apple-design` plus `animate`.
    - Timelines, pin or scrub → the GSAP skills.
14. **A design system for an industry or product type** (palette, fonts, landing structure, stack rules) → `ui-ux-pro-max`.
15. **A new marketing page, landing page or portfolio**:
    - Default → `design-taste-frontend`.
    - A named look: `gpt-taste` (Awwwards plus GSAP), `high-end-visual-design` (agency luxury), `minimalist-ui` (editorial flat) or `industrial-brutalist-ui` (Swiss/CRT).
    - "Design it as images then build it" → `image-to-code`.
16. **Any other UI build** (product screens, dashboards, forms, components) → `ui-ux-design`.
17. **Overlay.** Add `full-output-enforcement` on top of whatever was chosen if the user demands complete, untruncated output.

**Pairings that are legitimate.** These pairs do two separate jobs:
- a taste skill plus a GSAP skill (taste decides the look, GSAP writes correct API calls)
- `apple-design` plus `animate`
- `gsap-react` or `gsap-frameworks` plus the GSAP API skill being used
- `prototype` plus `pick-ui-library`
- `improve-animations execute` plus `review-animations`
- any skill plus `full-output-enforcement`

**Pairings to avoid.**
- two Family A aesthetics
- `imagegen-frontend-web` plus `image-to-code`
- `ui-ux-design` or `ui-ux-pro-max` plus a dedicated taste doctrine
- `animation-performance` plus `gsap-performance` on the same code

---

## 9. Conflicts a router must not average

When two skills disagree, the router should pick the skill that owns the job and follow it as written. Mixing their rules produces something neither skill wants.

| Topic | The disagreement | How to resolve |
|---|---|---|
| Animation library | `gsap-core`, `gsap-react`, `gsap-frameworks` and `gsap-scrolltrigger` all recommend GSAP when no library is named. Emil `animate` uses CSS, then WAAPI, then Motion, and never mentions GSAP. `pick-ui-library` picks Motion. | GSAP only when GSAP, a GSAP plugin, timelines, pin or scrub are named or needed. Otherwise Emil. An explicitly named library always wins. |
| Duration ceiling | Emil's "UI under 300ms" and checklist "squash anything over 300ms to 150–250ms", vs modals and drawers at 200–500ms and recipes at 400–600ms. | The per-element table wins. Drawers and modals can be up to 500ms. Dropdowns stay 150–250ms. Marketing can be longer. Never apply Emil's 300ms rule to a GSAP scrub. |
| Entrance easing | Emil says entrances use ease-out and AUDIT hunts bare `ease`, but Sonner and the toast recipes deliberately use `400ms ease`. | Sonner-style toasts are the only exception. Don't spread it to other components. |
| Toast timing | Sonner `duration: 4000` vs `animate`'s toast `400ms`. | Different things: 4000ms is time on screen, 400ms is the entrance tween. |
| Spring syntax | `animate` uses Motion `duration` plus `bounce`. `apple-design` uses damping ratio plus response. `animate-expo` uses Reanimated `duration` plus `dampingRatio`. | Never copy one dialect's keys into another runtime. |
| `will-change` and animated blur | `apple-design` and `high-end-visual-design` use them freely. `animation-performance` restricts them. | `animation-performance` wins. |
| Scale values | Entry from 0.9–0.97 plus opacity; press 0.97 (0.95–0.98); `redesign-existing-projects` press 0.98; hover 1.02 in `mobile-native`. | These are different settings. Never `scale(0)`. |
| Accordion height | `find-animation-opportunities` suggests animating height. Everything else says transform and opacity only, and `review-animations` flags height. | Don't auto-execute that suggestion. |
| Perpetual motion | `design-taste-frontend-v1`, `stitch-design-taste` and `gpt-taste` want always-on or perpetual motion. Emil's frequency gate forbids it on frequently used controls. | On product UI the frequency gate wins. On a rare marketing moment the taste skill can win. |
| Purple and accent color | Most taste skills ban purple/blue AI gradients and want one accent under 80% saturation. `brandkit` requires lilac for voice brands and allows a second accent. `imagegen-frontend-mobile` allows a justified exception. Stitch's own accents exceed 80%. | Follow the chosen skill. Don't apply a global "no purple" rule. |
| Overlapping elements | `redesign-existing-projects` wants negative-margin overlap. Stitch bans overlap. `imagegen-frontend-web` wants text over full-bleed photos. `imagegen-frontend-mobile` wants faded images behind text. `image-to-code` wants clean, open sections. | Follow the chosen skill. |
| Glass, mesh, marquee | Treated as upgrades in `redesign-existing-projects` and `high-end-visual-design`, as AI slop in `design-taste-frontend` and the image skills, and only partly restricted in Stitch. `image-to-code` lists a marquee as a signature component; the web image skill bans marquee logo strips. | Follow the chosen skill. |
| Fonts | Inter is banned almost everywhere, but `industrial-brutalist-ui` recommends Inter and Roboto. Instrument Serif is featured by `minimalist-ui` and banned as a default by `design-taste-frontend`. Helvetica is in `minimalist-ui` and banned by `high-end-visual-design`. Serif is discouraged by `design-taste-frontend` and required by `minimalist-ui`. | Font rules are per skill. Never use a font name as a global negative keyword. |
| Icons | `design-taste-frontend` prefers Phosphor, then Hugeicons, Radix, Tabler, with Lucide only on request. `redesign-existing-projects` uses Phosphor or Heroicons, not Lucide or Feather. `ui-ux-design` uses Heroicons or Lucide. `ui-ux-pro-max` uses Lucide, Heroicons or Simple Icons. | Per skill. |
| Breakpoints and text size | See the [Family C numeric table](#numeric-conflicts-in-this-family). | Per skill. |
| GSAP fade property | `gsap-core` uses `autoAlpha`. `gsap-performance` and the React sample use `opacity`. | Both work. Prefer `autoAlpha` for fade-to-hidden. |
| ScrollTrigger refresh | Automatic on resize (`gsap-scrolltrigger`) vs "don't call refresh on every resize" (`gsap-performance`). | Both are true. Manual refresh is for content, font or image layout changes. |

---

## 10. Broken references and quality defects

These were checked against the source files.

| Skill | Problem | Impact |
|---|---|---|
| `design-taste-frontend` | The Block Library path `skills/taste-skill/blocks/` (line 843) does not exist. | Its block vocabulary can't be implemented. |
| `design-taste-frontend` | "Remember your previous project" for rotation, with no memory mechanism. | Rotation rules can't be honored. |
| `design-taste-frontend-v1` | `LAYOUT_VARIANCE` dial name, `z-50` contradiction, no accessibility rules. Kept on purpose for compatibility. | Don't use it for new work. |
| `industrial-brutalist-ui` | Line 28 recommends Inter and Roboto. The file ends abruptly with no checklist, motion policy or accessibility guidance. | Conflicts with siblings. Incomplete. |
| `minimalist-ui` | Bans gradients in its description but prescribes them in the body. | Internal contradiction. |
| `stitch-design-taste` | Template has 7 sections, example has 9. Its accents break its own saturation rule. Its example shadow breaks its own shadow rule. | Output varies depending on which part the model follows. |
| `imagegen-frontend-web` | Section 19 steps are numbered 1–5, 5, 7. | Minor. |
| `image-to-code` | Name implies screenshot-to-code. No fallback if image generation is unavailable. | High misroute risk. |
| `ui-ux-pro-max` | Documented path `.cursor/skills/ui-ux/ui-ux-pro-max/scripts/search.py` is wrong; the real path is `skills/ui-ux/ui-ux-pro-max/scripts/search.py`. Uses `python3` where this machine has `python`. The `prompt` domain is not implemented. | Commands fail as written. The script works on the correct path. |
| `ui-ux-design` | REFERENCES.md exists twice with identical content. It mentions "Claude-specific hooks" that don't exist. | Load one copy. |
| `design-responsive` | Line 18 requires the nonexistent skills `design-ui` and `meta-design-setup`. | Don't block on them. |
| `responsive-design` | Three of its four reference files are not linked from SKILL.md. | Content gets missed. |
| `mobile-responsiveness` | No 44px touch-target rule. `useMediaQuery` starts as false. Swipe has no keyboard alternative. | Accessibility gaps. |
| `pwa-development` | Cache limit 50 vs 60. Two package names for the Vite PWA plugin. | Minor. |
| `web-design-guidelines` | All rules are fetched remotely. | Needs network access. Single point of failure. |
| `animation-vocabulary` | The `/vocabulary` sync target does not exist. | The glossary can drift. |
| `apple-design` | `damping: 1.0` has no Motion equivalent stated. `will-change` advice conflicts with `animation-performance`. | Wrong keys in generated code. |
| `improve-animations` | PLAN-TEMPLATE inner code fences contain a zero-width space (U+200B). | Invisible characters end up in plan files. |
| `review-animations` | Its description doesn't say "explicit only", even though the flag is set. Reduced motion is missing from the Block list. | The router must honor the flag. |
| `prototype` | PICKER snippet lacks `#stage`, and arrow keys don't call `preventDefault`. | Minor harness bugs. |
| `write-swift` | Filed in the motion folder. Its Swift 6.3 baseline may be stale. | Misroute risk. |
| `gsap-scrolltrigger` | Line 235 `Max.max`, wrong sign, missing `scrub` in the horizontal sample. | The sample doesn't work. |
| `gsap-frameworks` | `examples/vue/` and `examples/nuxt/` don't exist. The Nuxt default export won't auto-import. Duplicate `type Plugins`. | Nuxt sample fails. |
| `gsap-core` | CustomEase samples skip `registerPlugin`. `gsap-frameworks` is missing from its related list. | Minor. |
| `gsap-timeline` | Description promises keyframes the body doesn't document. | False-positive routing. |
| `gsap-react` | `contextSafe` is described two ways. | Ambiguous. |
| `gsap-plugins` | Five plugins are thin. MotionPath helper is named two ways. | Shallow coverage for those plugins. |

---

## 11. Adjacent skills outside the `ui-ux` set

These are not part of the UI-UX set, but their descriptions overlap and a router should know they exist:

| Skill | Overlap |
|---|---|
| `skills/anthropic/frontend-design` | General distinctive frontend generation, competing with `ui-ux-design` and the taste skills |
| `skills/anthropic/theme-factory` | Applying themes and palettes to artifacts |
| `skills/anthropic/brand-guidelines` | Anthropic's own brand colors and type (not a general brand kit; compare `brandkit`) |
| `skills/anthropic/canvas-design` | Static visual art and posters as PNG/PDF |
| `skills/anthropic/web-artifacts-builder` | Multi-component HTML artifacts (React, Tailwind, shadcn) |
| `skills/databricks/databricks-app-design` | UI design for Databricks Apps |
| `skills/seo` | SEO concerns that `design-taste-frontend`'s redesign mode also touches |

---

## 12. Coverage

Every file in the original 43 skill folders was read in full by six read-only research passes, each run with the Grok model as requested. That includes all companion files: `RECIPES.md`, `API.md`, `AUDIT.md`, `PLAN-TEMPLATE.md`, `PICKER.md`, `STANDARDS.md`, the Stitch `DESIGN.md`, both `ui-ux-design` REFERENCES copies, all four `responsive-design` references, and all `ui-ux-pro-max` Python scripts and CSV files (inventoried row by row). The `ui-ux-pro-max` search script was executed. The Vercel guidelines URL was fetched once to confirm what an audit applies. A selection of the most important claims (broken paths, line-level bugs, default image counts, Sonner duration, explicit-invoke flags, the Inter recommendation) were spot-checked against the source files.

| Family | Skills | SKILL.md lines |
|---|---:|---:|
| Taste A | 7 | 1,830 |
| Taste B | 6 | 4,840 (plus 121 for DESIGN.md) |
| General and responsive | 7 | 1,892 (plus about 3,000 lines of references and scripts) |
| Emil | 15 | 3,359 (plus companion files) |
| GSAP | 8 | 1,855 |

Per-file line and byte counts are in the coverage section of each research file.

Research passes:
- [Taste batch 1](27630340-e04d-4a5f-bc17-2572f16ee350)
- [Taste batch 2](ce6c46d8-6c50-4156-9c57-0e63dce20965)
- [General and responsive](ca0bdf1d-cb01-43a8-aafd-a292e49efee2)
- [Emil batch 1](ea7da485-f4d1-482f-8bf0-48fcbcdc7c19)
- [Emil batch 2](3d726b94-d468-426c-9d51-73c1d8a42313)
- [GSAP](d7ff1838-7c92-48ea-942f-1127aef76d37)
