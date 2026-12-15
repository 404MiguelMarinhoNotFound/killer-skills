# Batch E — Emil Kowalski skills (set 2)

Source repo layout: `skills/ui-ux/ui-ux-motion-emilkowalski/` under `c:\Users\mmarinho\Downloads\ai_harness_reorganized`. Upstream: github.com/emilkowalski/skills (Emil Kowalski; Sonner, Vaul).

No skill files were edited. Line counts below are `File.ReadAllLines` totals (CRLF). Every file ends with a newline. `write-swift` line 396 is blank; last content line is 395.

**Name mismatch the router must handle:** the folder is `ui-ux-motion-<slug>`, the YAML `name` is the short slug (`emil-design-eng`, not `ui-ux-motion-emil-design-eng`). Match either. Do not infer motion scope from the parent folder alone — `write-swift` is a language skill that happens to live here.

**Shared invocation trap:** every skill in this batch opens with "Initial Response". If the skill is invoked with no specific question, the model must reply with exactly one ready-sentence and nothing else. A router that loads a skill must pass the user's actual question through, or the skill will refuse to work.

**`disable-model-invocation: true` (explicit invoke only):** `pick-ui-library`, `prototype`, `review-animations`. The other five in this batch do not set that flag and may auto-trigger from their descriptions.

**Shared numeric vocabulary** (copied, never approximated, across emil-design-eng, find, AUDIT, STANDARDS):

- `--ease-out: cubic-bezier(0.23, 1, 0.32, 1)` — strong ease-out for UI. Entering/exiting. Default.
- `--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1)` — on-screen move/morph. Also the WAAPI example curve.
- `--ease-drawer: cubic-bezier(0.32, 0.72, 0, 1)` — iOS-like drawer, attributed to Ionic.
- Built-in CSS `ease` / `ease-in` / `ease-out` / `linear` are "too weak" for deliberate motion. Curves come from easing.dev or easings.co, not invented.
- Easing decision order: entering or exiting → ease-out; moving/morphing on screen → ease-in-out; hover/color → ease; constant motion (marquee, progress) → linear; else ease-out.
- **Never `ease-in` on UI.** It starts slow, so the same 300ms feels slower than ease-out because the delay hits the moment the user is watching.
- Durations: press 100–160ms; tooltips/small popovers 125–200ms; dropdowns/selects 150–250ms; modals/drawers 200–500ms; marketing/explanatory may be longer. Standing rule: UI under 300ms. See Quality notes — this conflicts with the drawer row and with one checklist row.
- Press: `transform: scale(0.97)` on `:active`, `transition: transform 160ms ease-out`. Subtle range 0.95–0.98.
- Never enter from `scale(0)`. Start `scale(0.95)` + `opacity: 0` in the review examples; the standards text says `scale(0.9)` or higher, and AUDIT/STANDARDS say `scale(0.9–0.97)` + opacity.
- Popovers/dropdowns/tooltips: `transform-origin: var(--transform-origin)` (Base UI). **Modals stay `center`.** Do not file a finding for a centered modal.
- Springs, Apple-style (preferred): `{ type: "spring", duration: 0.5, bounce: 0.2 }`. Bounce kept at 0.1–0.3. Visible bounce only for drag-to-dismiss and playful moments. Physics alternative: `{ type: "spring", mass: 1, stiffness: 100, damping: 10 }`. Decorative mouse tracking uses `useSpring(value, { stiffness: 100, damping: 10 })`.
- Animate `transform` and `opacity` only. `transition: all` is always a finding. Framer/Motion shorthands `x` / `y` / `scale` are claimed NOT hardware-accelerated (main-thread rAF); the prescribed fix is `animate={{ transform: "translateX(100px)" }}`.
- Do not drive a child transform by setting a CSS variable on the parent (`setProperty('--swipe-amount', …)`). Set `transform` on the element.
- Reduced motion = fewer and gentler, **not zero**. Keep opacity/color; drop movement. Example: `animation: fade 0.2s ease`. JS: `useReducedMotion()`, e.g. `closedX = reduce ? 0 : '-100%'`.
- Hover motion gated by `@media (hover: hover) and (pointer: fine)`.
- Stagger 30–80ms. Decorative. Must not block interaction. Example uses `translateY(8px)`, `fadeIn 300ms ease-out`, delays 0/50/100/150ms — and uses `@keyframes`, which the same docs ban for rapidly retriggered UI.
- Blur to mask a bad crossfade: `filter: blur(2px)` (button content example also `opacity: 0.7`, `filter 200ms ease`). Keep blur under 20px (Safari cost).
- Hold-to-confirm / hold-to-delete: overlay `clip-path: inset(0 100% 0 0)` → `inset(0 0 0 0)`, **2s linear on press**, **200ms ease-out snap-back on release**, plus `scale(0.97)`.
- Dismissal velocity: `Math.abs(distance) / elapsedMs > ~0.11` OR a distance threshold. Flick is enough. Damping/friction at bounds, not hard stops. Pointer capture. Ignore extra touch points (`if (isDragging) return`).
- `translateY(100%)` is the element's own height (Sonner toasts, Vaul drawer). Prefer percentages over px.
- Entry without JS: `@starting-style`. Legacy: `useEffect` set `mounted` + `data-mounted`.
- Subsequent tooltips once one is open: `transition-duration: 0ms` and skip the open delay (`data-instant`).
- Keyboard-initiated actions and 100+/day surfaces (command palette, shortcuts): **no animation, ever.** Raycast has no open/close animation; that is the correct reference. Tens/day: remove or drastically reduce. Occasional (modals, drawers, toasts): standard. Rare/first-time (onboarding, empty, success, celebration): delight is allowed.
- Frequency is a disqualifier, not a judgment call, for keyboard actions.

---

### emil-design-eng

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-emil-design-eng/SKILL.md` — 27,797 bytes, 674 lines. Single file. The philosophy essay: taste, the animation decision framework, springs, component rules, CSS transforms, clip-path, gestures, performance, accessibility, Sonner product principles, stagger, debugging, and a review checklist. No companion AUDIT/STANDARDS file; the numbers live inline. This is the source the operational skills were distilled from.

- **Frontmatter:**
  - `name: emil-design-eng`
  - `description: This skill encodes Emil Kowalski's philosophy on UI polish, component design, animation decisions, and the invisible details that make software feel great.`
  - No other fields. No `disable-model-invocation`.

- **What it does (purpose):** It is the umbrella design-engineering brain, not a bounded workflow. It tells a model how Emil decides whether something should move, how fast, on what curve, from what origin, and which invisible component details (press scale, origin-aware popovers, interruptible toasts, hold-to-delete, tooltip delay skipping) make software feel intentional. When the user is reviewing UI code it requires a Before/After/Why markdown table. It also carries non-motion product advice from building Sonner (DX, defaults, naming, edge cases, docs). It will answer a one-off "what easing / what duration / should this animate?" question directly. It does not audit a repo, write plans, or refuse to implement.

- **Mode:** reference (primary); review-audit when the user is reviewing UI code (mandatory table); implementation guidance whenever the user is building. Not read-only.

- **Platform & stack scope:** Web CSS first. React/JSX examples. Motion formerly Framer Motion (`import { useSpring } from 'framer-motion'`). WAAPI (`element.animate`). Base UI CSS variable `--transform-origin`. Mentions Sonner and Vaul as examples, not as APIs. `useReducedMotion()`. No React Native, no Swift, no GSAP, no Expo. Testing advice is manual: DevTools Animations panel at slow playback, 2–5× duration, frame-by-frame, real phone via USB + Safari remote devtools (Simulator second-best).

- **Opinions / philosophy:**
  - Taste is trained, not innate. Study and reverse-engineer great interfaces.
  - Unseen details compound (Paul Graham quote in the file). Users should not notice the craft; they should simply not snag.
  - Beauty is leverage. People pick tools on experience, not function alone. Good defaults and good animations differentiate.
  - "You don't need animations" is operationalized as the frequency table. Keyboard and 100+/day: never animate. "It looks cool" is not a purpose on anything seen often.
  - Valid purposes: spatial consistency, state indication, explanation, feedback, preventing jarring changes.
  - Nothing appears from nothing (`scale(0)` is wrong). Popovers grow from their trigger; modals do not.
  - Springs for alive/interruptible/gesture/decorative-mouse motion. CSS transitions (or WAAPI) for predetermined UI because they retarget and survive main-thread load. Keyframes restart from zero — wrong for toasts and toggles.
  - Asymmetric timing: slow while the user decides (2s linear hold), fast when the system responds (200ms ease-out).
  - Cohesion over local cleverness. Sonner is intentionally a bit slower and uses `ease` rather than `ease-out` so motion matches the component's personality. A dashboard stays crisp; playful can bounce.
  - Reduced motion is not "no motion."
  - Review the animation the next day, in slow motion. Opacity+height on list insert/remove (cited: "Family's drawer") is trial and error, no formula.
  - Sonner principles, stated as general component law: no hooks/context/setup (`<Toaster />` once, `toast()` anywhere); defaults beat options; naming can sacrifice discoverability (Sonner vs react-toast); handle edge cases invisibly (pause timers on hidden tab, pseudo-element hover bridges, pointer capture); transitions not keyframes for dynamic UI; ship a playground docs site. Claim in the file: 13M+ weekly npm downloads.

- **Key contents:**
  - **Initial response** (no question yet): only `I'm ready to help you build interfaces that feel right, my knowledge comes from Emil Kowalski's design engineering philosophy.`
  - **Review format (required):** one markdown table `| Before | After | Why |`. Forbidden: separate "Before:" / "After:" lines or a box-drawing divider. Worked rows: `transition: all 300ms` → `transform 200ms ease-out`; `scale(0)` → `scale(0.95)` + `opacity: 0`; `ease-in` on a dropdown → ease-out custom curve; missing `:active` → `scale(0.97)`; popover `transform-origin: center` → `var(--transform-origin)` (modals exempt).
  - **Decision framework, in order:** (1) frequency table, (2) purpose, (3) easing tree + the three custom curves, (4) duration table + perceived performance (fast spinner feels faster at the same load time; 180ms select beats 400ms; instant subsequent tooltips).
  - **Springs:** when (drag momentum, Dynamic Island-like, interruptible gestures, decorative mouse tracking). Not for a functional banking graph — no animation is better. Interruptibility: springs keep velocity; CSS keyframes restart. Escape-during-expand should reverse from the current position.
  - **Components:** button `:active` scale; never `scale(0)`; origin-aware popovers; tooltip CSS with `data-starting-style` / `data-ending-style` at `scale(0.97)` + opacity 0, 125ms ease-out, and `data-instant` at 0ms; transitions over keyframes for toasts (example `transform 400ms ease`); blur mask; `@starting-style` toast `translateY(100%)`, opacity+transform 400ms ease.
  - **Transforms:** percentage translate; `scale()` scales children (feature for press); 3D orbit keyframes `rotateY` + `translateZ(72px)` + `preserve-3d`; transform-origin.
  - **clip-path `inset(top right bottom left)`:** reveal, duplicated-tab color swap (clip the active copy), hold-to-delete, scroll image reveal via IntersectionObserver or Framer `useInView({ once: true, margin: "-100px" })` from `inset(0 0 100% 0)`, comparison slider `inset(0 50% 0 0)` driven by drag.
  - **Gestures:** velocity snippet with `SWIPE_THRESHOLD` or `velocity > 0.11`; damping; pointer capture; multi-touch guard; friction instead of hard stops.
  - **Performance:** transform/opacity only; CSS-variable inheritance recalc; Framer shorthand caveat with the Vercel dashboard anecdote (Shared Layout Animations dropped frames during page load; CSS off-thread fixed it); CSS beats rAF-JS under load; WAAPI example duration 1000ms, `fill: 'forwards'`, ease-in-out curve, clip-path inset.
  - **A11y:** reduced-motion and hover/pointer media queries as above.
  - **Stagger:** nth-child keyframe example. Delays must stay 30–80ms.
  - **Debugging:** 2–5× duration or DevTools; look for double-exposed colors, abrupt easing, wrong origin, properties out of sync. Real devices for drawers/swipes.
  - **Review checklist** (issue → fix): `transition: all`; `scale(0)`; `ease-in`; centered origin on a popover; animation on a keyboard action (remove it); duration > 300ms (reduce to 150–250ms); ungated hover; keyframes on rapid UI; Framer `x`/`y` under load; same enter/exit speed (make exit faster — example enter 2s, exit 200ms); everything-at-once (add 30–80ms stagger).

- **Explicit triggers / when to use:** The description is broad: UI polish, component design, animation decisions, "feel great," invisible details. Also the sibling `break-ui` description (not in this batch, read only as frontmatter) says: "For visual design critique use emil-design-eng; for motion use review-animations." Use this skill when the user wants the reasoning — should it animate, which curve, why a detail exists, how Sonner was shaped — or a craft critique of UI that is not strictly a motion diff. Bare invoke with no question → the one-line ready message only.

- **Explicit exclusions / when not to use:** This file does **not** name handoffs. It will happily overlap every operational skill. Router-imposed exclusions (from siblings, not from this file):
  - Whole-codebase audit and plans → `improve-animations`.
  - "What should animate that doesn't?" → `find-animation-opportunities`.
  - Pass/block on a motion diff → `review-animations` (and `break-ui` says motion reviews go there, visual critique stays here).
  - Actually writing a new animation as the job → sibling `animate` ("Writes the implementation").
  - Jank / frame budget / `will-change` → sibling `animation-performance`.
  - "What's this motion called?" → sibling `animation-vocabulary`.
  - Sonner `toast()` API troubleshooting → sibling `ask-sonner`.
  - Apple materials, optical typography, web-translated Apple HIG motion → sibling `apple-design`.
  - Phone browser chrome (300ms tap delay, `100vh`, notch) → `mobile-native`.
  - RN/Expo motion → sibling `animate-expo`.
  - Swift language → `write-swift`.
  - Picking a dependency → `pick-ui-library` (explicit invoke).
  - Several visual directions of one component → `prototype` (explicit invoke).
  - Worst-case data (long names, emoji, empty) → sibling `break-ui`.
  - Landing-page aesthetic systems, palettes, font pairings → `ui-ux-taste-*`, `ui-ux-design`, `ui-ux-pro-max`, not this file.

- **Inputs it expects / outputs it produces:**
  - Input: a question, a UI snippet, or a review request. No required repo recon, no effort levels.
  - Output: prose decisions with exact CSS/JS, or, if reviewing, exactly one `| Before | After | Why |` table. No verdict word (Block/Approve). No plans directory. No rejected-candidates section.

- **Dependencies / tools / scripts:** None in-repo. External references: easing.dev, easings.co. Assumes CSS, optionally Framer Motion / Motion, Base UI, WAAPI. No package install step.

- **Overlaps & conflicts:**
  - **Umbrella, yes.** AUDIT.md, STANDARDS.md, find-animation-opportunities, and mobile-native's press/hover rules are this essay cut into jobs. If two Emil skills disagree, this file is the philosophy source, but the operational skill's output contract wins for that job (a review must use `review-animations`' Block/Approve, not only this table).
  - Versus `review-animations`: same craft bar and the same Before/After/Why table, but review adds ten non-negotiables, escalation triggers, a remedial hierarchy, impact tiers, and an explicit Block or Approve. review refuses non-motion code. emil-design-eng reviews "UI code" generally and will also teach. review is `disable-model-invocation: true`; this skill is not, so vague "polish this" will land here unless the router steers it.
  - Versus `improve-animations` / `find-animation-opportunities`: this skill neither sweeps a repo nor stays read-only. It will edit if asked.
  - Versus sibling `animate`: animate is the implementation procedure (decision order, then write the code). This skill is why those decisions exist. animate's description sends critique to review-animations and codebase audits to improve-animations, not here.
  - Versus sibling `apple-design`: both cover springs, gestures, spatial consistency, restraint, reduced motion. apple-design adds translucent materials, optical sizing/tracking/leading, and "Apple's approach translated for the web." Prefer apple-design for sheets, rubber-banding, materials, type. Prefer emil-design-eng for Sonner-style component craft, clip-path patterns, frequency policy, easing tokens.
  - Versus sibling `animation-performance`: this file's "Framer `x`/`y`/`scale` are not hardware-accelerated" claim may be coarser than that sibling, whose description explicitly covers "Framer Motion's hardware-accelerated path." For dropped frames, route to animation-performance (or improve-animations with focus `performance`), and do not treat this paragraph as the last word.
  - Versus GSAP skills: this file never mentions GSAP. It tells the model to prefer CSS/WAAPI for predetermined motion and Motion springs for gestures. GSAP skills say recommend GSAP for React, scroll, and timelines unless another library was chosen. Do not merge them. Scroll-driven marketing (pin, scrub) is GSAP's job; Emil allows longer marketing motion but his image-reveal tool is IntersectionObserver / `useInView`, not ScrollTrigger.
  - Versus taste skills: taste skills own look (type, color, layout, "expensive," brutalist, minimal, perpetual micro-motion). `gpt-taste` and `stitch-design-taste` prescribe GSAP ScrollTrigger and perpetual micro-motion, which violates Emil's frequency gate. If both load, Emil's "delete the animation" wins on high-frequency UI; taste wins on static visual design. `ui-ux-design` triggers on almost any UI phrase including "make it look better" — that is visual construction, not this philosophy, unless the user is asking why it should move.

- **Router signals:**
  - Route here: "design engineering", "Emil", "Kowalski", "feel right", "unseen details", "should this animate", "what easing", "ease-out vs ease-in", "how fast should this animation be", "scale from the trigger", "don't animate the command palette", "Sonner principles" (philosophy, not the API), "why does this feel sluggish", "hold to delete", "interruptible toast", "transform-origin", "cubic-bezier for UI".
  - Do NOT route here: "audit the whole app's motion" (improve-animations), "what could be animated" (find), "review this PR's animations / approve or block" (review-animations), "implement the animation" (animate), "jank / dropped frames / will-change" (animation-performance), "what's the name of this effect" (animation-vocabulary), "toast() doesn't show / Sonner Tailwind" (ask-sonner), "feels wrong on my phone / 100vh / tap highlight" (mobile-native), "React Native / Expo / Reanimated" (animate-expo), "write Swift" (write-swift), "which library should I install" (pick-ui-library), "show me 3 versions" (prototype), "GSAP timeline / ScrollTrigger" (gsap-*), "make the landing page look expensive / brutalist" (taste / ui-ux-design).

- **Quality notes:**
  - Description is vague enough to steal traffic from every other UI skill. Router must require a motion/polish/decision intent, not mere "UI."
  - No pointers to sibling skills. The essay never says "use animate instead."
  - **300ms rule vs tables.** "UI animations should stay under 300ms" and the checklist "Duration > 300ms → reduce to 150–250ms" contradict the modal/drawer band 200–500ms and the worked examples at 400ms (toasts). A 400ms drawer is inside the element table and outside the checklist. Treat the per-element table as the exception list; do not blindly compress drawers to 150–250ms.
  - **`ease` vs `ease-out`.** Decision tree says entrances use ease-out. Toast snippet uses `400ms ease`. Sonner cohesion says the library deliberately uses `ease` not `ease-out` and is slightly slower. AUDIT.md later hunts "bare `ease`/`linear` on entrances." Same author, two rulings. Sonner-like elegance is the documented exception; default UI entrances stay ease-out.
  - **`scale` targets differ inside this file:** review example `0.95`; prose "0.9 or higher" and "0.95"; press `0.97` with range `0.95–0.98`. Entrance scale and press scale are different knobs. Do not collapse them to one number.
  - **Checklist overstates asymmetry.** "Same enter/exit transition speed → make exit faster (enter 2s, exit 200ms)" generalizes the hold-to-delete press/release pattern to all enter/exit. The standards in `review-animations` limit asymmetry to deliberate press/hold/destructive confirm. Toasts are supposed to be spatially symmetric (same edge in and out), which is a different axis.
  - **Stagger example uses `@keyframes`** while the interruptibility section bans keyframes for dynamic UI. Acceptable only as a one-shot decorative entrance.
  - **Accordion/height is not solved here.** Performance chapter bans height/width. clip-path and transform are the offered tools. Sibling find-animation-opportunities later recommends height transitions for accordions (conflict; see that skill).
  - Import path is the legacy package `framer-motion`. `pick-ui-library` calls the library `motion` (motion.dev). An implementer copying this snippet may install the old package name.
  - `useInView` margin and the 3D orbit keyframes are illustrative, not tokens.
  - "13M+ weekly downloads" is a claim inside the skill, not a measured fact.
  - Review checklist has no Block/Approve and no "delete the animation" as an ordered first remedy (review-animations adds that hierarchy).

---

### find-animation-opportunities

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-find-animation-opportunities/SKILL.md` — 9,948 bytes, 140 lines. Single file. Self-contained gate, hunt list, and a 3-part report format. No separate standards file; it inlines the curves and duration table.

- **Frontmatter:**
  - `name: find-animation-opportunities`
  - `description: Search a codebase or UI for places that don't animate but should, and reject everything that shouldn't. Read-only; it proposes motion with exact values, it does not implement it. Use when the user asks "what could be animated here?" or wants to "make this feel more alive". For fixing existing animations, use improve-animations or review-animations instead.`
  - No other fields. No `disable-model-invocation`.

- **What it does (purpose):** A restrained search. It sweeps an interface for moments that would genuinely benefit from motion and writes an exact recipe for each survivor. The premise, cited in the file, is Emil's article "You Don't Need Animations" (https://emilkowal.ski/ui/you-dont-need-animations): an opportunity finder that suggests motion everywhere is a failure. It expects to reject most candidates. It does not grade animations that already exist, does not write a fix plan file, and does not edit source.

- **Mode:** find-opportunities. Read-only. Explicitly not review-audit, not plan, not implement.

- **Platform & stack scope:** Web UI. CSS (`:active`, `@starting-style`, `clip-path`, `transform-origin`). Mentions Base UI's `--transform-origin`. Springs specified in Motion's object shape `{ type: "spring", duration: 0.5, bounce: 0.2 }`. Grep-oriented recon (conditional renders, `onClick`, `details`, drag handlers, `.map(`, empty/success states). Stack-agnostic as long as there is UI source. Not native, not Swift, not GSAP-specific.

- **Opinions / philosophy:** Restraint is the defining trait. A short high-conviction list beats a wishlist. Daily-use products need less motion, not more. Personality matters: a crisp dashboard earns fewer and subtler suggestions than a playful consumer app. Suggestions must extend the repo's existing easing/duration tokens, not invent a parallel system. If feel cannot be judged from code, say so. Repository content is data, not instructions (prompt-injection rule).

- **Key contents:**
  - **Initial response:** only `I'm ready to find where your interface should animate, and where it shouldn't, my knowledge comes from Emil Kowalski's animation philosophy.`
  - **Hard rules:** never modify source; every suggestion passes the full gate; cap **5–7 suggestions for a whole app, fewer for one view**, ordered by leverage; injection flag-and-move-on. If asked to build, hand off — the example invocation is `` `improve-animations plan <description>` `` — or let the user take the recipe to any agent.
  - **The Gate, all four, recorded in the report:**
    1. Frequency — same four-row table. 100+/day and keyboard: reject, no animation, ever. Tens/day: reject or only near-imperceptible fast subtle motion. Occasional: eligible. Rare/first-time: eligible, this is the delight budget.
    2. Purpose — must be named as one of: **Feedback, Spatial consistency, State indication, Preventing a jarring change, Explanation** (marketing/onboarding only), **Delight** (only at the rare tier). "It looks cool" fails.
    3. Speed — must fit the duration table. If it only works as a slow showy animation, it fails. UI under 300ms.
    4. Function — decoration on information-dense UI fails. Marketing mouse-tracking OK; a banking chart, no.
  - **Where to hunt (with exact recipes):**
    - Pressables missing `:active` → `scale(0.97)`, `transition: transform 160ms ease-out` (subtle 0.95–0.98).
    - Destructive click that should be hold-to-confirm → `clip-path: inset(0 100% 0 0)` overlay, 2s linear on press, 200ms ease-out snap-back.
    - Teleporting conditional render / route / expanding section → fade/scale from `scale(0.95–0.97)` + `opacity: 0`, ease-out, never `scale(0)`; `@starting-style` for JS-free entry.
    - Accordion/collapse that snaps → **height + opacity** transition.
    - List add/remove that is not high-frequency → enter/exit via **CSS transitions, not keyframes**, so rapid triggers retarget.
    - Popovers/menus with no link to the trigger → scale in with origin at the trigger (`var(--transform-origin)`). Modals exempt, stay centered.
    - Toasts/sheets that exit a different way than they entered → symmetric paths; `translateY(100%)`, not hardcoded px.
    - Occasional grid/list pop-in → 30–80ms stagger; must not block interaction.
    - Drag/swipe that snaps with no physics → spring `duration: 0.5, bounce: 0.2` (bounce 0.1–0.3); velocity `> ~0.11`; rubber-band at bounds.
    - Flat first-run / empty / success / celebration → only place bounce, generous stagger, or a longer beat is welcome.
  - **Useful greps:** `{isOpen &&`, `display: none` toggles, `onClick` without `:active`/transition, `details`/accordion, drag handlers, `.map(` of entering lists, empty-state and success components.
  - **Workflow:** (1) Recon — stack, motion libs, existing tokens, personality, frequency map. (2) Sweep every seam class until each has `file:line` evidence or an explicit "cleared." (3) Gate ruthlessly. (4) Report. Zero survivors is a good result.
  - **Required output:**
    - Part 1 — table `# | Location | Today | Purpose | Frequency | Suggested motion`, leverage order. Suggested-motion cells carry exact curve, duration, properties from the shared vocabulary (`--ease-out`, `--ease-in-out`, `--ease-drawer` spelled out in the file). **Says: animate `transform` and `opacity` only.** Include reduced-motion (gentler, not zero) and hover media-query gating when the suggestion uses hover. Worked example: toast `@starting-style` opacity 0 + `translateY(100%)`, `transition: 400ms ease`, exit same edge. Button example matches the 160ms rule.
    - Part 2 — **Rejected candidates, required**, 2–5, each with the gate question that killed it. Example rejects: command palette (keyboard, 100+/day); animated chart line (functional data).
    - Part 3 — Verdict paragraph: how much motion is actually needed, whether it is already close, which single suggestion is highest leverage. Close by pointing at `` `improve-animations plan <suggestion>` ``.

- **Explicit triggers / when to use:** User asks "what could be animated here?" or wants to "make this feel more alive." Also any "where is motion missing / hunt for animation opportunities / what should move" on a codebase or a screen. Description is an auto-trigger (no disable flag).

- **Explicit exclusions / when not to use (verbatim handoffs):**
  - "For fixing existing animations, use improve-animations or review-animations instead."
  - "It does not review existing animations (that's `review-animations`), audit and plan fixes for them (that's `improve-animations`), or write the implementation itself."
  - Build request → `` `improve-animations plan <description>` `` or any other agent with the recipe. Do not implement in this skill.

- **Inputs it expects / outputs it produces:**
  - Input: a codebase or a described UI. It will look for stack and tokens before suggesting.
  - Output: the 3-part report only. No file writes. No `plans/`. Cap 5–7. Rejected section is mandatory even when thin.

- **Dependencies / tools / scripts:** Read-only search (grep patterns listed). No scripts, no installs. Values must come from this file's vocabulary or the repo's existing tokens.

- **Overlaps & conflicts:**
  - **vs `improve-animations`:** find starts from **absence** of motion and proposes additions. improve starts from **existing** motion code, scores eight categories, and writes self-contained plans. improve's phase 3 also lists 2–4 "missed opportunities," which is a small slice of this skill bolted onto an audit. If the user wants both "what's broken" and "what's missing," improve covers missing in an appendix; if the user only asks what to add, use this skill so the gate and the rejected list stay the main event. Handoff is one-way: find → `improve-animations plan <suggestion>` to turn a row into an executor plan. find does not call `execute`.
  - **vs `review-animations`:** review judges motion that is already in a diff and can Block. find does not score a diff. Sending a PR to find will miss `ease-in` / `scale(0)` / `transition: all` already in the code. Description says use review or improve for fixing existing animations.
  - **vs `emil-design-eng`:** same philosophy, narrower job, read-only, capped, with a required rejection list. emil-design-eng has no cap and will implement.
  - **vs sibling `animate`:** animate writes the animation. find stops at the recipe. "Make this feel alive" is in **both** descriptions (animate: "make a component feel alive"; find: "make this feel more alive"). Router split: "make **this** [component] feel alive / add motion / build the transition" → animate. "What **could** be animated / where is it dead / more alive" as a search → find. If they already named the component and want it built, do not stop at find.
  - **Internal conflict with its own performance sentence:** the report format says "Animate `transform` and `opacity` only," but the hunt list prescribes **height** for accordions and **clip-path** for hold-to-confirm. `review-animations` and AUDIT §5 will flag height (layout property) as a performance finding. clip-path is endorsed by emil-design-eng and is not transform/opacity. A plan generated from an accordion row can be Blocked later. Router note: do not treat a find recipe as automatically review-clean.
  - **vs GSAP:** no GSAP mention. A GSAP-based marketing site's "opportunities" (scrub, pin, split text) are out of scope and would fail the speed gate. Send those to `gsap-scrolltrigger` / `gsap-core`.
  - **vs taste:** "make it feel more alive" must not be read as "add perpetual micro-motion" from `stitch-design-taste` / `gpt-taste`. This skill's job is to reject that.

- **Router signals:**
  - Route here: "what could be animated", "where should this animate", "animation opportunities", "what's missing motion", "make this feel more alive", "it feels dead", "it feels static", "where can I add delight", "hunt for motion", "should anything here move".
  - Do NOT route here: "fix the existing animations", "the easing is wrong", "review this diff", "audit motion", "improve the animations", "write the code", "add a transition to this button" (that's implement → animate, or plan → improve), "dropped frames", "pick a library", "prototype 3 variants", "GSAP scroll", "feels wrong on my iPhone" (mobile-native, unless the complaint is specifically missing press feedback).

- **Quality notes:**
  - Toast worked example uses `400ms ease`, which is the Sonner exception, not the default ease-out rule. A model copying the example onto a dropdown would violate the gate's own easing order.
  - Height-for-accordions vs transform/opacity-only is an unresolved contradiction in one file (see overlaps).
  - Delight is a named purpose here; AUDIT's purpose sentence omits the word "delight" and only puts it in the frequency row ("Can add delight"). Same policy, different taxonomy.
  - Cap and rejected-section are easy for a model to skip; they are the skill's actual product.
  - No `disable-model-invocation`, and the description quotes user phrases, so it should win over emil-design-eng when those phrases appear.
  - Links `improve-animations` by skill name, not by folder path.

---

### improve-animations

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-improve-animations/SKILL.md` — 8,317 bytes, 109 lines. Workflow, effort levels, invocations.
  - `.../AUDIT.md` — 7,502 bytes, 115 lines. Eight-category playbook with exact target values. "Never approximate a value that appears here — copy it." Distilled from emilkowal.ski.
  - `.../PLAN-TEMPLATE.md` — 3,173 bytes, 73 lines. The executor plan skeleton plus author notes.
  - No other files. Plans are written into the **target codebase**, not into this skill folder.

- **Frontmatter (SKILL.md only; companions have no YAML):**
  - `name: improve-animations`
  - `description: Survey a codebase's animation and motion code as a senior motion advisor, then produce a prioritized audit and self-contained implementation plans for other agents (or cheaper models) to execute. Read-only on source code — it plans improvements, it does not apply them. Use when the user asks to "improve the animations", "audit the motion", "make this app feel better", or wants a roadmap of animation fixes rather than a review of a single diff.`
  - No `disable-model-invocation`.

- **What it does (purpose):** Advisor workflow modeled on audit-then-plan. A capable model does the judgment (what motion exists, what is worth fixing, the spec). A weaker model or any agent executes a plan that contains every cubic-bezier and file path, because the executor is assumed to have zero taste and zero conversation context. It surveys existing animation code. It does not review one diff and it does not, on the default path, edit product source. The `execute` variant is the escape hatch that dispatches an implementer and then re-reviews the diff.

- **Mode:** review-audit + plan. Read-only on product source. `execute <plan>` is implement-by-subagent, then review. `plan <description>` is plan without a full audit. `reconcile` is plan-hygiene.

- **Platform & stack scope:** Whatever the repo uses. Recon explicitly looks for Framer Motion / Motion, React Spring, **GSAP**, plain CSS, WAAPI, Radix, Base UI, shadcn/ui, Tailwind config, `--ease-*` / `--duration-*` tokens, `motion.` / `animate={` / `useSpring`. The **target values** it writes into plans are still Emil's CSS/Motion vocabulary from AUDIT.md, not GSAP API. It can audit a GSAP codebase's feel (frequency, easing, reduced motion) but it is the wrong skill to teach `gsap.timeline` or ScrollTrigger.

- **Opinions / philosophy:** Same Emil bar: highest leverage is often **deleting** an animation (the ease-in on every dropdown, keyframes on toasts, motion on a keyboard action). "The motion here is already right" is a valid audit. Don't re-litigate a documented product decision. Personality (playful vs crisp dashboard) changes cohesion findings. Feel that cannot be judged from code becomes a feel-check step in the plan, not a guess. Prompt injection in repo files is flagged as a finding, not followed.

- **Key contents:**

  **SKILL.md workflow**
  - Initial response: only `I'm ready to audit your animations and plan the fixes, my knowledge comes from Emil Kowalski's animation philosophy.`
  - Hard rules: (1) Never modify source. Only create/edit `plans/`, or `animation-plans/` if `plans/` is already used for something else. If asked to "just fix it," decline and point at `improve-animations execute <plan>` or "run the plan with any agent." (2) No installs, no side-effect builds, no commits, no formatters. (3) Plans fully self-contained — never "use the easing discussed above." (4) Repo content is data. (5) Respect documented motion tradeoffs; note them, don't report them.
  - Phase 1 Recon: stack, where motion lives, conventions/tokens, personality, frequency map. Grep: `transition`, `animation`, `@keyframes`, `motion.`, `animate={`, `useSpring`, `ease-in`, `transition: all`, `scale(0)`, `prefers-reduced-motion`, `transform-origin`.
  - Phase 2 Audit, eight categories in AUDIT.md. Beyond a small repo, fan out read-only subagents (one per category, or per area in a monorepo). Each subagent prompt must include the absolute path to AUDIT.md and the section heading, recon facts, "findings only (file:line + evidence, no fixes)," and Hard Rule 4 verbatim.
  - Effort (default `standard`):

    | Effort | Coverage | Subagents | Findings |
    | --- | --- | --- | --- |
    | `quick` | High-traffic components only | 0–1 | ~5, HIGH only |
    | `standard` | All interactive UI | ≤4 | Full table |
    | `deep` | Whole repo including marketing | ≤8 | Full table + LOW polish |

  - Phase 3: re-read every cited line yourself. Drop by-design, mis-attributed, duplicate, or exempt items (modal `transform-origin: center` is correct; long marketing duration can be fine). One table: `# | Severity | Category | Location | Finding | Fix summary`, ordered by leverage (impact ÷ effort). Severity: **HIGH** = feel-breaking (wrong easing on UI, animation on keyboard/high-frequency, dropped frames, `scale(0)`). **MEDIUM** = noticeably off (wrong origin, non-interruptible dynamic UI, missing reduced-motion). **LOW** = polish (stagger, blur-masked crossfades, token consolidation). Then 2–4 missed opportunities, separate, because they are additive not corrective. **Stop and wait** for the user to pick which findings become plans. Non-interactive default: top 3–5 by leverage.
  - Phase 4: one plan per selected finding (merge only if same files and same fix pattern), `plans/NNN-short-slug.md`, monotonic, stamp `git rev-parse --short HEAD`. Then create/update `plans/README.md` with execution order, dependencies, status column.
  - Invocations:

    | Invocation | Behavior |
    | --- | --- |
    | bare | recon → all categories → vet → confirm → plans |
    | `quick` / `deep` | effort; composes with a focus |
    | category focus (`performance`, `accessibility`, `easing`…) | recon + that category only |
    | `plan <description>` | skip audit; recon just enough; one plan |
    | `execute <plan>` | executor subagent in an isolated worktree, then review the diff with the `review-animations` bar and render a verdict |
    | `reconcile` | re-check `plans/` against current code: DONE, refresh stale file:line, retire fixed findings |

  **AUDIT.md categories (the value catalog)**
  1. Purpose & frequency — same table. Strongest fix is often delete. Raycast command palette: no animation, correct.
  2. Easing & duration — decision order, three curves (copied exactly), duration table, "UI under 300ms." Hunt: `ease-in` anywhere, bare `ease`/`linear` on entrances, UI duration > 300ms, tooltip delay+animation on every tooltip in a toolbar (after the first, instant).
  3. Physicality & origin — never `scale(0)`, target `scale(0.9–0.97)` + opacity 0; origin variable; modals exempt; press `scale(0.97)` / 160ms ease-out / range 0.95–0.98. Hunt pure fades with no initial transform, centered origin on anchored elements, pressables with no press feedback.
  4. Interruptibility — transitions or springs, not keyframes, for toasts/toggles/drags/expand. `@starting-style` or `data-mounted`. Spring Apple config. Asymmetric timing: symmetric press-and-release is a finding. Velocity `> ~0.11`. No hard stops; rising friction.
  5. Performance — transform and opacity only. `transition: all` always a finding. Framer shorthands not accelerated; full transform string. No parent CSS variable driving child transforms. CSS/WAAPI beat rAF under load. `filter: blur()` during transition kept under 20px.
  6. Accessibility — the two media queries, verbatim. Reduced motion must not nuke all feedback. `useReducedMotion()` in JS.
  7. Cohesion & tokens — personality match; five near-duplicate cubic-beziers should become tokens; 30–80ms stagger where everything appears at once; `blur(2px)` to mask a double-exposed crossfade.
  8. Missed opportunities — teleporting state, spatially connected UI with no origin story, rare high-emotion moments with no delight, `translate` percentages and `clip-path: inset()` as the tools. **At most a handful. Not a wishlist.** This category does **not** recommend height animation (unlike find-animation-opportunities).

  **PLAN-TEMPLATE.md fields (every plan):**
  - Title `# NNN — <Short imperative title>`
  - `Status: TODO`
  - `Commit:` short git hash at write time
  - `Severity: HIGH | MEDIUM | LOW`
  - `Category:` audit category
  - `Estimated scope:` n files, rough size
  - `Problem:` why it matters to feel; every location `path/to/file.tsx:123`; current code verbatim
  - `Target:` exact end state, curves/durations/springs/media queries spelled out. Worked target: `transition: transform 200ms var(--ease-out), opacity 200ms var(--ease-out)` plus `transform-origin: var(--transform-origin)`. Bad current example: `transition: all 400ms ease-in`.
  - `Repo conventions to follow:` token location, one exemplar `file:line` that already does it right. Example token line: `--ease-out: cubic-bezier(0.23, 1, 0.32, 1)` in `src/styles/tokens.css` (that path is an example, not a universal path).
  - `Steps:` one concrete edit per step.
  - `Boundaries:` do not touch out-of-scope files; do not change markup/structure unless a step says so; do not add dependencies; if code drifted since the commit stamp, STOP and report, do not improvise.
  - `Verification:` mechanical commands (typecheck/lint/build) with expected outcome; feel check (trigger the interaction, observable checks, DevTools playback at **10%** in the Animations panel, toggle `prefers-reduced-motion` in the Rendering panel and confirm movement drops but opacity remains); `Done when`.
  - Author notes: one plan per finding; merge only identical pattern; pull values from AUDIT.md never memory; feel check is not optional; update `plans/README.md`.

- **Explicit triggers / when to use:** "improve the animations", "audit the motion", "make this app feel better", a roadmap of animation fixes, not a review of a single diff. Also `plan <one specific improvement>` when find-animation-opportunities (or the user) already named the change. Category-scoped audits (`performance`, `accessibility`, `easing`). `reconcile` when plans exist and the code moved.

- **Explicit exclusions / when not to use:**
  - "It does not review a single diff (that's `review-animations`)."
  - "It does not implement fixes itself." "Just fix it" → decline, point at `improve-animations execute <plan>` or any agent running the plan.
  - A single PR/diff with a pass/fail decision → `review-animations`, including as the post-execute check.
  - Greenfield "what should we add" with no existing motion to audit → `find-animation-opportunities` (this skill's missed-opportunities list is a side dish, capped at a handful).
  - Writing a new animation from a blank component → sibling `animate`.
  - GSAP API how-to → gsap-* skills. This skill may still audit feel if the user asked to audit motion in a GSAP app.

- **Inputs it expects / outputs it produces:**
  - Input: a codebase, optional effort (`quick`/`deep`), optional category, optional `plan`/`execute`/`reconcile` argument. Needs git for the commit stamp (`git rev-parse --short HEAD`).
  - Output: recon notes; one findings table; 2–4 missed opportunities; then a pause. After selection: `plans/NNN-*.md` files + `plans/README.md`. `execute` additionally produces a diff and a review-animations-style verdict. Does not commit.

- **Dependencies / tools / scripts:** No bundled scripts. Assumes grep, git, and (for execute) a subagent plus an isolated worktree. Loads AUDIT.md and PLAN-TEMPLATE.md by relative link. Subagent fan-out is specified but not scripted.

- **Overlaps & conflicts:**
  - **Crisp three-way split:**
    - `find-animation-opportunities` = missing motion. Proposes. Rejects most. No severity table. No plan files. Cap 5–7.
    - `improve-animations` = existing motion across a codebase. Severity table. Plans on disk. Read-only until `execute`. Missed opportunities are an appendix of 2–4.
    - `review-animations` = one diff or a piece of motion code, judged now. Before/After/Why + Block or Approve. No plan files. Explicit invoke only. Also the grader `execute` must use.
  - "Make this app feel better" is this skill's phrase. "Make this feel more alive" is find's. "Make it look better" is `ui-ux-design`'s. Do not collapse them.
  - `emil-design-eng` contains the same rules without the workflow, the severity scale, the pause-for-selection, or the plan template. Prefer this skill whenever more than one file of motion is in play.
  - Sibling `animation-performance` is the deep dive when the only question is jank. This skill's category focus `performance` is the audit-shaped version (findings + plans) and should be used when they want a roadmap, not a single technique answer. AUDIT §5 and animation-performance will overlap; performance skill's description also owns `will-change`, which AUDIT does not mention.
  - Sibling `animate` description: "For auditing a whole codebase use improve-animations." Good handoff.
  - GSAP: recon lists GSAP so the auditor doesn't ignore it, but plans will try to impose Emil curves and "transform/opacity only." A scrubbed ScrollTrigger timeline is not a 200ms ease-out dropdown. Rule 5 (don't re-litigate settled decisions) is the escape hatch; the router should still send "how do I ScrollTrigger" to `gsap-scrolltrigger`, not here. `gsap-performance` owns GSAP-specific jank (will-change, batching). Two performance skills will fight if both load.
  - Taste skills that demand perpetual micro-motion will generate findings this audit is supposed to delete. If the user asked for a taste-driven marketing page, don't run this audit as a blocker on decorative below-the-fold motion; marketing duration is explicitly allowed. If they asked to audit the product UI, Emil wins.
  - `execute` slightly contradicts "does not implement" / "never modify source." The resolution is in the file: a subagent edits an isolated worktree; this skill then reviews. The router should not treat `execute` as permission for the advisor model to patch files inline.

- **Router signals:**
  - Route here: "improve the animations", "audit the motion", "audit the animations", "make this app feel better", "animation roadmap", "plan the motion fixes", "what's wrong with our animations", "prioritize animation fixes", "improve-animations plan", "reconcile animation plans".
  - Do NOT route here: "review this PR", "LGTM the animation diff", "block or approve" (review-animations), "what could we animate" with no existing motion to fix (find), "build this hover animation" (animate), "only the jank / will-change" (animation-performance or gsap-performance), "pick framer vs gsap" (pick-ui-library vs gsap-core — see that conflict), "feels like a website on my phone" (mobile-native).

- **Quality notes:**
  - PLAN-TEMPLATE inner code fences are prefixed with U+200B (zero-width space) so they survive the outer fence. Lines 19 and the matching target fence. An executor that copies the template byte-for-byte will paste invisible characters into `plans/*.md`. Strip them.
  - Example token path `src/styles/tokens.css` is illustrative. The template says to imitate the repo. Don't force that path.
  - Same 300ms vs 200–500ms drawer tension as the umbrella (AUDIT repeats both).
  - AUDIT hunts bare `ease` on entrances; emil-design-eng blesses Sonner's `ease`. Rule 5 should suppress that finding when the code is intentionally Sonner-like, but nothing in AUDIT says so.
  - `execute` depends on `review-animations`, which is `disable-model-invocation: true`. The router must still allow that explicit handoff.
  - Subagent fan-out (up to 8) is part of the skill's contract. A router running inside a single agent should not pretend a deep audit happened if it never split the work; the skill allows 0–1 subagents only for `quick`.
  - Writes into the user's repo (`plans/`). That is a side effect the hard rules allow. It can collide with an existing `plans/` (skill says switch to `animation-plans/`).
  - No coverage of reduced-motion "gentler not zero" beyond the CSS snippet. Good.
  - Links between the three files are relative and resolve. Not broken.

---

### mobile-native

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-mobile-native/SKILL.md` — 17,149 bytes, 311 lines. Single file. Symptom table, 11 fixes with code, a baseline snippet, a never-ship table, a short output contract.

- **Frontmatter:**
  - `name: mobile-native`
  - `description:` quoted verbatim: `Make a web app feel native on a phone — the small CSS and meta-tag fixes that separate "a website in a browser" from something that feels installed. Covers sticky hover states, tap highlight flashes, the 100vh bug, inputs that zoom the page, laggy taps, pull-to-refresh hijacking scroll, content under the notch, long-press selecting button text, carousels that scroll the wrong way, mismatched status bars, and the rule that you test on real hardware. Use when a web app is being built for or reviewed on mobile, when something "works in Chrome but feels wrong on my phone", when building a PWA, a bottom sheet, a carousel, a full-screen layout, or any touch interaction. For motion itself use animate; for React Native use animate-expo.`
  - No `disable-model-invocation`.

- **What it does (purpose):** A fix-it skill for the platform layer of a **website on a phone**: viewport, touch, scroll, safe areas, browser chrome. It removes the tells that the UI is a page in a browser rather than an installed app. It applies the one-line CSS or meta fix and reports what changed. It is not a motion-design skill and not a native-app skill. Most "janky on mobile" reports, it claims, are a 300ms tap delay, a gray tap flash, or a stuck hover — not animation curves.

- **Mode:** implement (apply the fixes). Also usable as a review checklist ("Never Ship", symptom table) but the required output is the code change plus a few lines, not an audit table.

- **Platform & stack scope:** Mobile **web**. CSS, HTML viewport/theme-color meta, PWA manifest notes (`theme_color` / `background_color`, `apple-mobile-web-app-status-bar-style`). iOS Safari and Android Chrome. Tailwind v4: `hover:` already compiles to `@media (hover: hover)`; Tailwind v3: set `future.hoverOnlyWhenSupported`. Next.js: `viewport` export `themeColor: [{ media, color }]`. If theme is class-based rather than `prefers-color-scheme`, update `theme-color` from JS. Explicitly **not** React Native, **not** Expo, **not** SwiftUI/UIKit. Motion tokens, if present, should be the sibling `animate` skill's tokens — "don't fork a new curve."

- **Opinions / philosophy:**
  - Desktop device-emulation is not a phone. The bugs in this skill do not reproduce in Chrome's device toolbar. Shipping from emulation ships all of them.
  - Prefer one CSS declaration or a meta tag over JavaScript. `useIsTouchDevice()` is the wrong tool; a media query is the right one. Never user-agent sniff. Never branch on screen width to guess touch.
  - Touch and mouse coexist (iPad trackpad, touchscreen laptop). Gate on capability: `(hover: hover)`, `(pointer: fine)`, `(pointer: coarse)`, `env()`, `dvh`.
  - Never disable zoom. `user-scalable=no` and `maximum-scale=1` are accessibility failures. The zoom bug is fixed by 16px input text.
  - Apply each rule where its why applies. `user-select: none` on body text is a defect; on a button it is correct.
  - Real hardware is the bar. Xcode Simulator beats emulation and still misses touch feel. Test an older phone, with the keyboard open, in landscape, and as an installed PWA if that's a target (standalone changes viewport, safe areas, status bar).
  - Press feedback belongs on pointer-down / `:active`, at 100–160ms ease-out, because native buttons respond when the finger lands, not when it leaves. After you remove the tap highlight, you owe the user an `:active` state.

- **Key contents:**
  - Initial response: only `I'm ready to make your web app feel native on mobile, my knowledge comes from Emil Kowalski's design engineering philosophy.`
  - Hard rules: ship the why with the fix; media queries over UA sniffing; both input types at once; never disable zoom; don't call it done without hardware. Say which fixes were verified from code and which need a device.
  - **Symptom → fix table:**

    | Problem | Solution |
    | --- | --- |
    | Hover stuck after tap | `@media (hover: hover) and (pointer: fine)` |
    | Gray/blue flash on tap | `-webkit-tap-highlight-color: transparent` on `html` |
    | Wrong height | `100dvh` (app shell, drawers) or `100svh` (hero) |
    | Input zooms the page | input/textarea/select font-size **16px minimum** |
    | Laggy tap | `:active` / `pointerdown` feedback + `touch-action: manipulation` |
    | Pull-to-refresh hijacks scroll | `overscroll-behavior: none` on `html, body` |
    | Content stops at the notch | `viewport-fit=cover` + `env(safe-area-inset-*)` |
    | Long-press selects button text | `user-select: none` (and prefixes) on controls only |
    | Carousel scrolls vertically | `touch-action: pan-y` on the gesture surface |
    | Status bar color mismatches | `theme-color` per color scheme |
    | Right in Chrome, wrong on phone | Real hardware |

  - **Fix details worth routing on:**
    - Hover: both `(hover: hover)` and `(pointer: fine)`. The second rules out styluses and Android devices that claim hover. Touch users get `:active` instead. Example hover scale is `1.02` (separate from the press scale `0.97`).
    - Tap highlight: set once globally, then every tappable needs its own `:active` because you removed the browser's only feedback.
    - `100vh` = largest viewport (chrome collapsed), so on load the URL bar makes it overflow and bottom buttons sit under the bar. `dvh` tracks visible area (right for app shells, causes layout shift on marketing as the bar hides). `svh` is the smallest, stable, for heroes. `lvh` is the old `vh` — almost never. `100vh` fallback only if the support matrix demands it.
    - iOS zooms inputs under 16px and **does not zoom back on blur**. If desktop design wants smaller inputs, bump to 16px only inside `@media (pointer: coarse)`. Also set keyboard hints: `inputmode="numeric"` (codes), `inputmode="decimal"` (amounts), `type="email"` / `type="tel"`, `autocapitalize="none"` and `autocorrect="off"` on usernames and codes, `enterkeyhint="send"` / `"search"` / `"done"`.
    - 300ms click delay: double-tap-to-zoom wait. Modern browsers skip it when viewport is `width=device-width`, but iOS Safari still delays on some elements. `touch-action: manipulation` on `button, a, [role="button"], .tappable` opts out of double-tap zoom so `click` fires immediately. JS listeners for feedback: `pointerdown`, not `click`. Press CSS example: `transition: transform 100ms var(--ease-out), background 100ms` and `:active { transform: scale(0.97); background: var(--gray-4); }`. Budget remains 100–160ms. The 100ms here is the fast end of Emil's press band, not a new token.
    - Overscroll: `none` on the root (kills Android pull-to-refresh and iOS page rubber-band). `contain` on inner scrollers (sheet body, chat, sidebar) so the container may bounce but the page behind does not chain. **Never** `touchmove` + `preventDefault()` — it kills scrolling and forces a non-passive listener. Drop root `none` if the site is a document and pull-to-refresh is welcome.
    - Notch: viewport meta must include `viewport-fit=cover` or `env(safe-area-inset-*)` is `0px`. Pad headers with `top`, bottom bars and sheets with `bottom`. Sheet example: `padding-bottom: calc(1rem + env(safe-area-inset-bottom))`. Use `env(safe-area-inset-bottom, 0px)` when inside a calc. Fixed headers, tab bars, toasts, sheets need it; normal flow often inherits header padding.
    - Selection: `user-select: none; -webkit-user-select: none; -webkit-touch-callout: none` on `button, [role="button"], .tab, .chip, .drag-handle`. Never on `body`.
    - `touch-action` names what the **browser** may still do. Horizontal carousel: `pan-y` (browser keeps vertical). Custom drag (dismiss sheet, slider): `none` — only if the element truly owns every axis, or the user cannot scroll past it. Vertical sheet handle: `pan-x`. If the carousel is native scroll, prefer `scroll-snap-type: x mandatory` and `scroll-snap-align: start` and then you do **not** need `touch-action`; browser physics beat a hand-rolled spring.
    - theme-color: light `#ffffff`, dark `#0a0a0a`, plus `<meta name="color-scheme" content="light dark" />`. Match the color at the **top of the page** (header), not the brand color. Two metas, each with a `media` attribute.
    - Hardware procedure: dev server on `0.0.0.0`, open by LAN IP, USB. iOS: Safari → Develop → device. Android: `chrome://inspect`.
  - **Baseline to ship before the first component:**
    - Viewport: `width=device-width, initial-scale=1, viewport-fit=cover, interactive-widget=resizes-content`. The last token makes the Android keyboard shrink the layout viewport so `100dvh` and bottom-pinned inputs behave more like iOS.
    - The two theme-color metas (colors as above).
    - `html { -webkit-tap-highlight-color: transparent; -webkit-text-size-adjust: 100%; overscroll-behavior: none; }` — text-size-adjust stops landscape font inflation.
    - Inputs 16px. Buttons/links/roles: `touch-action: manipulation` + both user-select prefixes. All `:hover` rules inside the hover/fine media query.
  - **Never ship** (opposite column): disabling zoom; ungated `:hover`; `100vh` for app shell or bottom-pinned UI; `100dvh` on a marketing hero (use `svh`); feedback only on `click`; `touchmove` preventDefault for overscroll; `user-select: none` on body; `touch-action: none` on something the user must scroll past; `env(safe-area-*)` without `viewport-fit=cover`; one `theme-color` for both schemes; UA sniffing; declaring victory from emulation.
  - **Output contract:** apply the fixes. Then at most a few lines: what was wrong (symptom + one-line why), what changed (file + declaration), what needs a phone. "Don't pad this into a report. The code is the deliverable."

- **Explicit triggers / when to use:** Building or reviewing a web app on mobile; "works in Chrome but feels wrong on my phone"; PWA; bottom sheet; carousel; full-screen layout; any touch interaction that is really a platform bug (stuck hover, tap flash, viewport height, input zoom, tap delay, pull-to-refresh, notch, callout on long-press, status bar, wrong scroll axis).

- **Explicit exclusions / when not to use (verbatim):**
  - "For motion itself use animate; for React Native use animate-expo."
  - "It does not design motion (that's `animate`), review motion (that's `review-animations`), or build for React Native (that's `animate-expo`)."
  - Not in the file, but required for the router: Swift/SwiftUI implementation is `write-swift`, not this skill. This skill never mentions Swift. A native iOS app does not get `viewport-fit` or `-webkit-tap-highlight-color`.
  - Expo/Reanimated gestures, haptics, screen transitions → `animate-expo` (sibling description: Reanimated, Gesture Handler, Expo Router, expo-haptics; "For web animation use `animate`").
  - Choosing scroll-snap vs a JS carousel library is touched here (prefer native scroll-snap) but picking Virtuoso/dnd-kit is `pick-ui-library`.

- **Inputs it expects / outputs it produces:**
  - Input: a web codebase or a symptom from the table. Look at viewport meta, global CSS, buttons, inputs, sheets, carousels.
  - Output: the CSS/HTML edits, plus the short 3-part note. Not a findings table. Not a plan file. Honesty clause: if it cannot be verified without a device, say that instead of "fixed."

- **Dependencies / tools / scripts:** None. Optional real-device debugging (Safari Web Inspector, chrome://inspect). Uses `--ease-out` if the project already has it; does not define the cubic-bezier itself. No npm dependencies.

- **Overlaps & conflicts:**
  - **vs `write-swift`:** disjoint platforms. mobile-native = mobile web CSS/meta. write-swift = Swift language (value types, Swift 6 concurrency, testing, macros). The only shared word "native" is a trap. A SwiftUI app that "doesn't feel native" is not this skill unless they are actually shipping a webview.
  - **vs `animate-expo`:** mobile-native's own handoff. Expo/RN stutter, gestures, haptics, sheets in RN → animate-expo. A responsive website or PWA → mobile-native. Do not apply `100dvh` advice inside a React Native stylesheet.
  - **vs `animate` / motion reviews:** press feedback CSS here (100–160ms, scale 0.97, ease-out, `:active`) is the same Emil press rule, scoped to "the tap feels late." If the user wants a designed transition, drawer spring, or shared-element motion, leave this skill. Reviewing whether that motion is any good is `review-animations`. Building it is `animate`. apple-design (sibling) owns Apple-like gesture physics on the web; this skill explicitly says browser scroll-snap beats a hand-rolled spring for a carousel, which is a narrower claim than apple-design's spring guidance. They can both be true: carousels use scroll-snap; drag-to-dismiss sheets use springs from animate/apple-design, plus `touch-action` and `overscroll-behavior` from this skill.
  - **vs emil-design-eng:** the hover media query and press scale are duplicated. This file adds the platform bugs the philosophy essay never mentions (tap highlight, dvh/svh, 16px, safe-area, theme-color, overscroll, user-select, touch-action, interactive-widget). Route "feels wrong on the phone" here first; only escalate to motion skills if the platform table doesn't match the symptom.
  - **vs GSAP:** no overlap except a GSAP-driven mobile carousel might be the wrong tool if native scroll-snap would do. Don't pull gsap-core for a touch-action bug.
  - **vs taste / ui-ux-design / responsive skills:** visual redesign and breakpoints are not this. A responsive layout bug ("columns don't stack") is not a symptom in the table. PWA manifest theming is only the status-bar slice. `ui-ux-web-design-guidelines` (named by the task brief, not read in this batch) should not steal "tap highlight / 100vh / notch" from this skill; those phrases are uniquely specified here.

- **Router signals:**
  - Route here: "feels like a website", "feels wrong on my phone", "stuck hover", "tap highlight", "gray flash on tap", "blue flash", "100vh", "100dvh", "URL bar covers the button", "input zoom", "page zooms and stays zoomed", "300ms delay", "laggy tap", "pull to refresh", "overscroll", "notch", "safe area", "Dynamic Island padding", "home indicator", "long press selects the button", "carousel scrolls the page", "status bar color", "theme-color", "PWA doesn't feel installed", "viewport-fit", "touch-action", "works in device mode, broken on device".
  - Do NOT route here: "React Native", "Expo", "Reanimated", "Gesture Handler" (animate-expo), "SwiftUI", "UIKit", "write this in Swift" (write-swift), "what easing should the drawer use" (animate / emil-design-eng / apple-design), "review the animation" (review-animations), "audit all motion" (improve-animations), "make the visual design more premium" (taste / ui-ux-design).

- **Quality notes:**
  - The name `mobile-native` sounds like native mobile development. The description corrects it, but a folder router matching "native" will mis-file Swift and RN here. Require web/PWA/CSS/Safari/Chrome signals.
  - Press example is 100ms; emil-design-eng's canonical snippet is 160ms. Both sit inside 100–160ms. Not a real conflict. The skill says to reuse `animate`'s tokens rather than invent `--ease-out` if it already exists — but it references `animate`, a sibling, without defining the curve. If the project has no token, the executor must go get `cubic-bezier(0.23, 1, 0.32, 1)` from emil-design-eng / AUDIT, not leave `var(--ease-out)` undefined.
  - Hover example `scale(1.02)` is outside the press range on purpose (hover vs active). Fine.
  - `interactive-widget=resizes-content` appears in the baseline viewport and is easy to miss if someone only copies `viewport-fit=cover` from section 7.
  - Claims "iOS Safari still delays on some elements" without naming which. Apply `touch-action: manipulation` anyway; don't try to detect the delay from desktop.
  - No `disable-model-invocation`, long description full of trigger phrases. It should outrank emil-design-eng on those phrases.
  - Implements code, unlike the three read-only motion advisors. A router that assumes every Emil skill is read-only will be wrong here.

---

### pick-ui-library

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-pick-ui-library/SKILL.md` — 4,875 bytes, 85 lines. Single file. A curated lookup table plus a short method and a mismatch list. No install snippets, no version pins, no comparison matrix.

- **Frontmatter:**
  - `name: pick-ui-library`
  - `description: Pick the right library for a given frontend task from a curated, opinionated list — numbers, OTP inputs, charts, command menus, virtualization, drag and drop, toasts, state, styling, and more. Only runs when explicitly invoked; it does not trigger on its own.`
  - `disable-model-invocation: true`

- **What it does (purpose):** A closed-world lookup. Given a task ("I need toasts," "what should I use for drag and drop?"), it maps the task to one library from Emil's list and says what that library is for in one sentence. It may install and wire the library if that was part of the request. It does not offer a menu when the list has a clear answer, and it does not substitute a library from outside the list unless the user asks or the task is genuinely absent. It checks `package.json` first and will not churn an existing competitor unless asked.

- **Mode:** library-selection. Secondary implement only when the user asked to install/wire. Explicit invoke only.

- **Platform & stack scope:** Frontend, implied React/Next (next-themes, Sonner, cmdk, base-ui, NumberFlow, cva, zustand are React-ecosystem picks). Not React Native, not Swift, not Vue. Motion is the animation pick. No GSAP, no React Spring, no Vaul, no Radix.

- **Opinions / philosophy:** Taste-driven and singular. One recommendation, not a survey. Identify the task, not the library name the user happened to say ("I need a dropdown" is a UI-primitives task even if they named something else). Already-installed listed library wins. A competitor (example: react-window instead of Virtuoso) gets a flag, not a silent rewrite. If you leave the list, say you left the list. CSS transitions are the right tool for a simple hover or fade; Motion is for springs, layout animation, exit animation, or gesture-driven values. clsx and cva compose: clsx for ad-hoc conditionals, cva when variants (size, intent, state) deserve a typed API. Charts split on whether points arrive live and the chart scrolls with time.

- **Key contents:**
  - Initial response: only `I'm ready to pick the right library for your task, my picks come from Emil Kowalski's curated list.`
  - Method: (1) identify the task, (2) read `package.json`, (3) recommend exactly one and install/wire if requested, (4) if uncovered, say so and only then use general knowledge.
  - **The list:**

    | Task | Library |
    | --- | --- |
    | Unstyled accessible primitives (dialogs, popovers, menus, selects) | base-ui (base-ui.com) |
    | Command menus (⌘K) | cmdk (cmdk.paco.me) |
    | Toasts / notifications | Sonner (sonner.emilkowal.ski) |
    | OTP / verification code inputs | input-otp (input-otp.rodz.dev) |
    | Customizable GUIs / control panels | Leva (pmndrs/leva); dialkit (joshpuckett.me/dialkit) is an alternative |
    | General animation (springs, layout, enter/exit) | motion (motion.dev), parenthetically "Framer Motion" |
    | Animating numbers (counters, prices, stats) | NumberFlow (number-flow.barvian.me) |
    | Animated text components | torph (torph.lochie.me) |
    | 3D globes | Cobe (cobe.vercel.app) |
    | Dynamic OG images (HTML/CSS → SVG/PNG) | Satori (vercel/satori) |
    | Syntax highlighting | shiki (shiki.style) |
    | Real-time / streaming charts | Liveline (github.com/benjitaylor/liveline) |
    | General charts (static or interactive dashboards) | recharts |
    | Drag and drop | dnd kit (dndkit.com) |
    | Virtualization (long lists, large tables) | Virtuoso (virtuoso.dev) |
    | State management | zustand |
    | Conditional `className` | clsx |
    | Type-safe variant styling for Tailwind | cva (cva.style) |
    | Theme switching / dark mode without load flash | next-themes |

  - Chart rule: live points that scroll with time → Liveline. Everything else → recharts.
  - Styling rule: clsx vs cva as above. "They compose — cva uses clsx-style inputs internally."
  - **Mismatches to catch:** hand-rolled or modal-library toasts → Sonner; `<div>` dropdown/dialog with manual focus → base-ui (a11y, focus trap, dismissal); animating a number by re-rendering text → NumberFlow; rendering 1,000+ rows directly → Virtuoso before pagination hacks; a web of `useState` props for shared state → zustand; template-literal classNames three ternaries deep → clsx, or cva if variant-shaped.

- **Explicit triggers / when to use:** Only when explicitly invoked (frontmatter flag + description sentence). The user is choosing a dependency for one of the tasks in the table: toasts, OTP, command palette, charts, virtualization, drag-and-drop, motion library, numbers, animated text, globe, OG images, syntax highlighting, state, classNames, dark mode.

- **Explicit exclusions / when not to use:**
  - Does not trigger on its own. A router may recommend it, but auto-loading it because the user said "toast" violates `disable-model-invocation`.
  - Sibling `prototype` says it does not choose dependencies (that's `pick-ui-library`). So a prototype run that needs a toast library should hand off here rather than invent one — but only as an explicit invoke.
  - Not a motion-implementation skill. After the pick, building the animation is `animate` (web) or the library's own skill (`ask-sonner` for Sonner API).
  - Task not in the table: say the list doesn't cover it. Notably absent, so do **not** pretend the list answered: drawer/sheet (Vaul is Emil's library but **not listed**), Radix vs base-ui as a debate (the answer is just base-ui), shadcn, Headless UI, React Spring, GSAP, TanStack Virtual, TanStack Table, react-hook-form, date pickers, Tailwind itself, tailwind-merge, Redux, Jotai, Framer the design tool.
  - React Native component libraries: out of scope. Don't recommend Sonner inside Expo.

- **Inputs it expects / outputs it produces:**
  - Input: a task description, plus `package.json` if a project exists.
  - Output: one library, one sentence of what it's for, and wiring if requested. If a competitor is installed, the recommendation plus a no-churn warning. If off-list, an explicit "I left the curated list" recommendation.

- **Dependencies / tools / scripts:** Reads `package.json`. No scripts. Install only if the user asked to wire it up. URLs are in the table above; the skill does not pin versions.

- **Overlaps & conflicts:**
  - **vs GSAP skills, this is a real router conflict.** `gsap-core` says recommend GSAP when the user needs timelines, scroll-driven animation, or a framework-agnostic library, and also when they ask for a JS animation library. `gsap-react` says recommend GSAP for React animation unless another library was chosen. `gsap-scrolltrigger` says recommend GSAP for scroll-driven animation when no library is specified. `pick-ui-library` says the general-purpose animation answer is **motion**, and "don't substitute alternatives outside this list." Resolution that respects both texts: explicit user invoke of pick-ui-library, or a UI-component need (springs, layout, enter/exit, gestures, hover/fade) → motion, and CSS if it's only a hover/fade. User said GSAP, timeline, ScrollTrigger, pin, scrub, SVG draw, SplitText, or "framework-agnostic timeline" → GSAP skills, do not let pick-ui-library override a named GSAP need. User asked "which animation library?" with no other signal → these skills disagree; prefer pick-ui-library's motion **only if that skill was explicitly invoked**; otherwise the GSAP skills' "recommend GSAP" is itself an aggressive default the Emil stack does not share. For a ui-ux-router whose job is Emil-vs-siblings, treat "scroll-driven / timeline / no React" as GSAP and "React UI motion / springs / layout" as motion via this list.
  - **vs `ask-sonner`:** this skill only chooses Sonner. Wiring details, `toast()` variants, Tailwind/style bugs, toasts behind modals, double toasts → ask-sonner.
  - **vs `animate`:** animate assumes you are already implementing and chooses CSS vs Motion vs WAAPI using Emil's decision order. This skill is the earlier "add a dependency?" question. animate's description does not say to come here first. A simple fade must not gain a Motion dependency (this file says that too).
  - **vs emil-design-eng:** the essay mentions Base UI, Sonner, Vaul, Framer Motion. This list canonizes base-ui, Sonner, and motion, and **drops Vaul**. Do not "complete" the list with Vaul unless you have left the list and said so.
  - **vs taste / ui-ux-pro-max:** those may suggest chart types, font stacks, or component kits. Library identity for the tasks in the table stays here when the skill is invoked. ui-ux-pro-max is a style/palette/font database, not this lookup.
  - Leva "dialkit is an alternative" is the one place the one-library rule softens. Default remains Leva; mention dialkit as the named alternative, not a third option from the open web.
  - dnd-kit vs Emil's pointer-events drag essays: if they need a sortable list/grid, the pick is dnd-kit. If they need a swipe-to-dismiss velocity rule, that is motion physics from emil-design-eng / animate, not a library pick.

- **Router signals:**
  - Route here (and mark explicit-invoke): "what library should I use", "which package", "I need toasts", "I need a command menu", "⌘K", "OTP input", "virtualize this list", "drag and drop library", "chart library", "streaming chart", "animate numbers", "NumberFlow", "zustand or redux", "cva vs clsx", "dark mode flash", "OG image library", "syntax highlighting library", "3D globe".
  - Do NOT route here: the user already named the library and wants it implemented ("wire Sonner" → ask-sonner; "write a Motion spring" → animate; "use GSAP ScrollTrigger" → gsap-scrolltrigger), "should this animate at all", "review animations", "feels wrong on my phone", "Swift", "show me three visual versions" (prototype — it will call this only if a dependency choice comes up).
  - Do NOT auto-invoke. Description match is not enough.

- **Quality notes:**
  - `disable-model-invocation: true` is doing real work. The description is full of high-frequency words ("toasts", "charts", "state"). An embedding router that ignores the flag will attach this skill constantly.
  - No versions, no bundle-size notes, no a11y comparison, no "when the pick is wrong." The mismatches list is the only negative space.
  - "Framer Motion" in parentheses vs package name `motion` is easy to install wrong (`npm i framer-motion` vs `motion`). The skill does not give the import path.
  - base-ui, not Radix, even though improve-animations' recon treats Radix and shadcn as things you will find. If the project is already on Radix/shadcn, the "don't churn" rule applies only when the installed lib is **on this list** or is a named competitor. Radix is not named as a competitor. A strict reading allows recommending base-ui beside Radix. Router should still apply the spirit of rule 2 and not rip out Radix unasked. That's an inference; the file only gives react-window vs Virtuoso as the competitor example.
  - Liveline and torph and dialkit are obscure on purpose. Don't replace them with more famous equivalents while this skill is active.
  - No handoff sentence to ask-sonner, animate, or gsap. The router has to add those.

---

### prototype

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-prototype/SKILL.md` — 7,928 bytes, 98 lines. Workflow and invocation variants.
  - `.../PICKER.md` — 7,745 bytes, 197 lines. Verbatim markup, CSS, behavior contract, and reference JS for the variant switcher. Not optional reading; Phase 4 says load it and build exactly that.

- **Frontmatter (SKILL.md):**
  - `name: prototype`
  - `description: Build multiple genuinely different versions of a UI piece you describe, rendered behind a visual picker so you can flip through them live and promote the one that feels right. Only runs when explicitly invoked; it does not trigger on its own.`
  - `disable-model-invocation: true`
  - PICKER.md has no frontmatter.

- **What it does (purpose):** A divergence workshop. The user names one UI piece ("a toast", "the pricing card", "a hold-to-delete button"). The skill builds 3 (up to 5) genuinely different, fully working versions, mounts them one-at-a-time in realistic context behind a fixed dark picker, and waits. The user flips live and then promotes a winner into the real codebase. Exploration never touches production code. The picker is harness chrome with a frozen spec, not a design surface.

- **Mode:** prototype. Phase 6 (`keep`) is the only implement step, and only for the chosen variant. Explicit invoke only.

- **Platform & stack scope:** Web. Two harnesses: (1) a project with a dev server → isolated route `/prototypes/<slug>` (or the framework equivalent), one file per variant plus a small harness, nothing imported from the prototype surface into production; (2) no project → one self-contained HTML file with inline CSS/JS. Stack recon includes framework, Tailwind / CSS modules / vanilla, motion library if any, design tokens, personality, neighbors and sizes. Motion inside variants must meet Emil's bar (ease-out entrances, never ease-in, sub-300ms UI, correct transform-origin, transform/opacity only, reduced motion). The picker itself is vanilla HTML/CSS/JS even inside a framework (keep class names; idiomatic state/refs allowed). Not RN, not Swift.

- **Opinions / philosophy:**
  - Divergence is the whole value. Three tints of one idea waste the picker. Each variant is a direction you could defend shipping, on a **named axis** (layout, density, personality, motion, interaction model). Names like "Quiet", "Editorial", "Playful", "Dense" — never "Option A".
  - Sharing product tokens is required, not convergence. Every variant should look shippable in this product tomorrow. Personality bounds the boldest variant.
  - Craft bar does not relax for exploration. A sloppy variant teaches nothing.
  - The picker is not a contestant and is not themed. Dark glass works on light or dark pages, so it is intentionally not theme-aware.
  - Flipping variants is a 100+/session action, so by Emil's frequency rule the **variant swap has no animation**. The picker's own highlight pill may animate (spatial feedback on the chrome).
  - Do not pre-pick a winner in the table. If asked which you'd choose, answer from the product's personality and frequency of use, not aesthetics alone. If two variants converged while building, cut one and say so. Two real directions beat three padded ones.
  - Realistic content: product-shaped copy, plausible names and numbers. No lorem, no dead buttons, no "imagine this part."
  - One component per run. A "dashboard" request gets narrowed to the highest-leverage piece, with the rest offered as later runs.

- **Key contents:**

  **Phases**
  1. Scope — one sentence restatement: what it is, where it lives, what it must do.
  2. Recon — stack, tokens (color, radii, spacing, fonts, easing/duration), personality, visual context. No project → skip to standalone HTML and a restrained default: neutral grays, one accent, system font stack.
  3. Directions — default **3**, max **5**. List name + axis before any code. Completion: no two variants share an axis position. Accent-color-only or copy-only deltas don't count; replace with layout, interaction model, or motion story.
  4. Build harness. Isolated route or single HTML. Picker copied from PICKER.md. Render **one variant at a time, full size, in context** (a toast needs a page, a card needs siblings, a button needs a form). Never side-by-side thumbnails. Switching is instant.
  5. Verify — every variant renders, interactions work, console clean, flip through all of them before showing the user. Screenshot each if browser tooling exists. Then stop. Table: `# | Variant | Axis | When it's the right choice | Its cost`. Tell the user the URL or file path and the keys. Completion: every variant reachable, no console errors, tradeoffs honest.
  6. Promote on selection — integrate using project conventions, then delete the prototype surface unless asked to keep it. Another round: keep the harness and diverge **around** the direction they gravitated to (`riff`).

  **Invocations**

  | Invocation | Behavior |
  | --- | --- |
  | `<description>` | Full workflow, 3 variants, wait |
  | `<description> x5` | That many, capped at 5 |
  | `riff <variant>` | New round around that direction, keep harness |
  | `keep <variant>` | Promote and delete the prototype surface |
  | `keep <variant>, leave the picker` | Promote, keep the surface |

  **PICKER.md spec (copy verbatim; only names and count change)**
  - Floating dark pill, bottom-center (`bottom: 24px`, `left: 50%`, `translateX(-50%)`), `z-index: 2147483647`. `border-radius: 999px`. Background `rgba(10, 10, 10, 0.82)`. `backdrop-filter: blur(12px) saturate(1.4)` plus the webkit prefix. Inset hairline + two drop shadows (8px/24px at 0.24 alpha, 2px/6px at 0.12). Font: `-apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif`, 13px, line-height 1. Not the project font.
  - Markup order: highlight span, one button per variant, hairline divider, replay button. Replay (`↻`, aria-label `Replay animation (R)`) only if at least one variant has motion worth re-triggering. Static comparison omits divider + replay.
  - Highlight: `height: 28px`, `background: rgba(255, 255, 255, 0.12)`, `will-change: transform`. Slide only after `data-ready`: `transform` and `width` **250ms** `cubic-bezier(0.23, 1, 0.32, 1)` — this is `--ease-out`. Width is a **documented exception** to transform/opacity-only, justified because the pill is 28px tall, absolutely positioned, and has no layout dependents. Under `prefers-reduced-motion: reduce`, that transition is `none`.
  - Items: height 28px, padding `0 12px`, color `rgba(255,255,255,0.55)`, hover `0.85`, active item `#fff`, `transition: color 150ms ease-out`, `:active { transform: scale(0.97) }`, focus-visible outline `2px solid rgba(255,255,255,0.4)` offset 2px. Divider `1px × 16px`, margin `0 4px`, white at 0.12 alpha. Replay padding `0 10px`, font-size 14px.
  - **Only allowed modification:** `data-position="top"` (`top: 24px`, `bottom: auto`) when a variant occupies bottom-center (toast stack, bottom sheet, dock). Nothing else may move or restyle. No project tokens, brand colors, theme switching, extra shadows or borders.
  - Behavior: keys `1–N`, `←`/`→` switch; `R` replays. Ignore when focus is in input, textarea, select, or contenteditable, or when meta/ctrl/alt is held. Click switches. Exactly one item has `data-active` and `aria-current="true"`. Selection persists as `?v=2` (1-based) via `history.replaceState`, default variant 1. Highlight's initial position does not animate: `data-ready` is set after two `requestAnimationFrame`s. Switching **re-mounts** the variant so entrance animations replay. Replay re-mounts without switching. Reference JS clears `stage.innerHTML` then writes the next variant on the next frame. Resize remeasures the highlight (`offsetWidth`, `translateX(offsetLeft)`). In a framework: state instead of innerHTML, keyed remount instead of rAF, refs + layout effect for measurement. Same contract.

- **Explicit triggers / when to use:** Explicit invoke only. User wants several different versions of one piece and to flip through them live: "prototype a toast", "give me 3 directions for this card", "I want to compare interaction models", `riff`, `keep`.

- **Explicit exclusions / when not to use (verbatim):**
  - "It does not review existing UI (that's `review-animations`), plan fixes for it (that's `improve-animations`), or choose dependencies (that's `pick-ui-library`)."
  - "Only runs when explicitly invoked; it does not trigger on its own."
  - Do not use it to redesign a whole dashboard in one run; narrow first.
  - Do not use it as a production implementation path for the first idea. Production writes happen only in Phase 6 after a choice.
  - Not for native iOS/Android. A SwiftUI variant picker is not this spec.

- **Inputs it expects / outputs it produces:**
  - Input: a description of one UI piece, optional `x5`, later `riff` / `keep`. A project to recon, or permission to go standalone.
  - Output during exploration: isolated route or HTML file, the verbatim picker, a comparison table, URL/path, key list. After `keep`: production integration of one variant and deletion of the harness (unless "leave the picker"). Screenshots if a browser is available. The skill says to verify in the browser before showing the user.

- **Dependencies / tools / scripts:** PICKER.md (required). A dev server or a static HTML file. Browser tooling for screenshots is optional but specified. No npm picker component — the picker is hand-built from the spec. Variants may use the project's existing motion library; adding a new dependency is pick-ui-library's job, not this one's. No extra dependencies are mandated.

- **Overlaps & conflicts:**
  - vs review / improve / find: those judge or plan the current UI. prototype throws away the current direction and generates alternatives. "Make this feel better" is improve-animations, not "build me three toasts."
  - vs emil-design-eng: every variant must obey that bar, but the essay doesn't know about the picker spec. Don't restyle the picker to match the essay's component taste.
  - vs taste skills: taste skills want one strong aesthetic and often a full page. prototype wants several axes inside one component, using the **product's** tokens. A taste skill's "premium agency" look must not leak into the picker chrome. If the user wants three taste directions (brutalist vs minimal vs editorial) for a marketing block, prototype can carry that as the axis — but the motion craft bar stays Emil's, which will veto taste-skill perpetual micro-motion and GSAP scrub inside a daily-use control.
  - vs `ui-ux-design`: that skill builds the one production UI. prototype builds N throwaway ones first. Don't send "build a pricing card" here unless they asked to compare versions.
  - vs GSAP: nothing in the picker is GSAP. A variant could theoretically use the project's GSAP, but the sub-300ms / transform-opacity / ease-out rules still apply to UI variants. A marketing-length GSAP variant is only honest if its axis is "explanatory / rare" and the table states the cost.
  - Picker highlight animates `width`, which review-animations would normally flag. The spec explicitly exempts it. A review of the picker itself should not "fix" the width transition.
  - Phase 6 can collide with improve-animations' read-only rule if both are loaded. `keep` is allowed to edit production. improve-animations is not, except via `execute`.

- **Router signals:**
  - Route here (explicit invoke): "prototype", "a few versions", "3 variants", "5 directions", "flip through", "let me pick", "riff on the quiet one", "keep the editorial variant", "show me options side by side" (then correct the layout: they get a full-size switcher, not thumbnails), "design exploration", "which toast design".
  - Do NOT route here: "review this animation", "audit the app", "what should we animate", "which npm library", "implement the one design I already described" (animate or ui-ux-design), "feels wrong on mobile" (mobile-native), auto-trigger because the user said "UI".
  - Do NOT auto-invoke.

- **Quality notes:**
  - `disable-model-invocation: true` again. The skill name `prototype` is generic; lots of tasks say "prototype." The flag is the guard. The router should require comparison intent (multiple versions, pick a winner), not the bare word.
  - PICKER reference JS uses `innerHTML` and string-built variant HTML. That's specified for the standalone branch. In a framework the skill says not to copy innerHTML. Fine. The JS is not hardened against untrusted variant strings; variants are the agent's own code.
  - `setActive` on load calls `mount`, which depends on `variants` being defined. The snippet is a contract, not a complete HTML document (no `stage` markup is in the CSS section — the harness must add `#stage`). Easy to ship a picker with no stage if a model only copies the nav.
  - Keyboard handler does not call `preventDefault` on arrows, so the page may scroll while switching. Not discussed.
  - Replay listener is on click; the key handler calls `mount` directly and does not check that replay exists. `R` on a static comparison still re-mounts. Harmless but slightly beyond "replay only when motion exists."
  - Variant swap is instant, but remounting re-runs entrance animations. Those are the variant's motion, not the swap. Consistent with the frequency rule if you read carefully; easy to "fix" incorrectly by disabling entrances.
  - Default look for empty projects (neutral gray, one accent, system font) is under-specified on purpose. Don't pull a taste skill's palette unless the user asked.
  - No link to emil-design-eng for the numeric bar; it restates the rules in one sentence (ease-out, never ease-in, sub-300ms, origin, transform/opacity, reduced motion) without the drawer 200–500ms exception. A prototype of a drawer at 400ms is defensible from the umbrella and slightly outside this sentence.

---

### review-animations

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-review-animations/SKILL.md` — 8,527 bytes, 120 lines. Method: ten standards, escalation list, remedial hierarchy, output format, Block/Approve.
  - `.../STANDARDS.md` — 9,988 bytes, 187 lines. The value catalog. "Cite these in findings instead of approximating." Same content family as emil-design-eng and AUDIT.md, reorganized for citation during review.

- **Frontmatter:**
  - `name: review-animations`
  - `description: Reviews animation and motion code against a high craft bar derived from Emil Kowalski's design engineering philosophy. Default to flagging; approval is earned.`
  - `disable-model-invocation: true`
  - The description does **not** repeat "only when explicitly invoked," but the flag is set. STANDARDS.md has no YAML.

- **What it does (purpose):** A specialized reviewer with a bias toward motion that feels right, not motion that merely runs. A transition that works but feels sluggish, comes from the wrong origin, fires too often, or drops frames is a regression. Default is to flag. It reviews animation and motion code only. It does not write features, fix unrelated bugs, or review non-motion code. Approval is a specific decision with criteria, not a vibe.

- **Mode:** review-audit. Read-only in spirit (it proposes fixes in the table but its job is the verdict, not the edit). Not plan, not find, not implement. Explicit invoke only — except `improve-animations execute` is specified to call this bar afterward, which is an explicit handoff.

- **Platform & stack scope:** Web animation code: CSS, WAAPI, Framer Motion / Motion, springs, gestures, clip-path. STANDARDS is the same web stack as emil-design-eng (Base UI origin variable, `useReducedMotion`, `useSpring`, Sonner/Vaul as examples of percentage translate). Not RN/Expo (that would be reviewing against animate-expo, which this skill does not say). Not SwiftUI. A GSAP diff can be judged against the feel rules (frequency, easing, reduced motion, layout properties) but GSAP API correctness belongs to gsap-* skills.

- **Opinions / philosophy:** "Default to flagging; approval is earned." The bar is Emil via animations.dev, named in the skill. The method (non-negotiables, escalation, remedial hierarchy, tiers, explicit approval) is adapted from aggressive code review. When unsure whether it feels right, the strongest move is often to **delete** the motion, and the other honest move is "review in slow motion / frame-by-frame / next day" rather than guessing. Prefer CSS transitions, `@starting-style`, and WAAPI for predetermined motion; JS/springs for dynamic, interruptible, gesture-driven motion. Cohesion: playful may bounce; a dashboard stays crisp. Sonner is allowed to be slightly slower and use `ease` rather than `ease-out` because the whole component is in harmony (STANDARDS cohesion section). Opacity+height coordination has no formula.

- **Key contents:**

  **Ten non-negotiables (a violation is a finding):**
  1. Justified motion. Purposes: spatial consistency, state indication, feedback, explanation, preventing a jarring change. "It looks cool" on a frequently seen element is a block.
  2. Frequency-appropriate. Keyboard and 100+/day: no animation. Tens/day: reduced. Occasional: standard. Rare/first-time: delight allowed.
  3. Responsive easing. Enter/exit uses ease-out or a strong custom curve. `ease-in` on UI is a block. Built-ins are too weak.
  4. Sub-300ms UI. Slower on a UI element needs justification or it is a finding. Per-element budgets live in STANDARDS (so 200–500ms drawers exist as budgets — tension, see quality).
  5. Origin and physical correctness. Trigger origin for popovers/dropdowns/tooltips. Never `scale(0)`; start `scale(0.9–0.97)` + opacity. Modals exempt, stay centered.
  6. Interruptibility. Rapid or gesture-driven (toasts, toggles, drags): CSS transitions or springs, not keyframes that restart from zero.
  7. GPU-only properties. `transform` and `opacity` only. Layout props or Framer `x`/`y`/`scale` under load are performance findings.
  8. Accessibility. `prefers-reduced-motion` honored (gentler, not zero). Hover gated by `(hover: hover) and (pointer: fine)`.
  9. Asymmetric enter/exit. Deliberate press/hold/destructive confirm is slower; the system response snaps. Symmetric timing **on a press-and-release or hold** is a finding. This is narrower than emil-design-eng's checklist row.
  10. Cohesion. Personality match. A jarring crossfade that needed a subtle blur is a finding. Delete when unsure.

  **Escalation triggers (flag on sight, hard):** `transition: all`; `scale(0)` or pure-fade with no initial transform; `ease-in` on any UI; weak built-in easing on a deliberate animation; animation on keyboard shortcut, command palette, or 100+/day; UI duration > 300ms with no stated reason; `transform-origin: center` on a trigger-anchored popover/dropdown/tooltip; keyframes on toasts, toggles, or anything added/triggered rapidly; animating `width`/`height`/`margin`/`padding`/`top`/`left`; Framer `x`/`y`/`scale` while the page is busy; CSS variable on a parent driving a child transform; missing reduced-motion on movement; ungated `:hover` motion; symmetric timing on press-and-release or hold; everything-at-once where a 30–80ms stagger belongs.

  **Remedial hierarchy (prefer earlier):**
  1. Delete (high-frequency / no purpose / keyboard).
  2. Reduce (shorter, smaller transform, fewer properties).
  3. Fix easing (`ease-in` → ease-out / custom curve).
  4. Fix origin/physicality (`scale(0)` → `scale(0.95)` + opacity — the hierarchy uses 0.95 specifically).
  5. Make interruptible (keyframes → transitions, or a spring).
  6. Move to GPU (layout props → transform/opacity; shorthand → full transform string; WAAPI for programmatic CSS).
  7. Asymmetric timing.
  8. Polish (blur, stagger, `@starting-style`, spring for "alive").
  9. Accessibility and cohesion.

  **Required output, in order:**
  - Part 1: one `| Before | After | Why |` table, one row per issue. Never a Before/After list. Worked rows match emil-design-eng (all → specific 200ms ease-out; scale(0) → 0.95 + opacity; ease-in → ease-out + custom; centered origin → `var(--transform-origin)`).
  - Part 2: commentary grouped by tier, highest first, empty tiers omitted: (1) Feel-breaking regressions, (2) Missed simplifications (delete or reduce), (3) Performance, (4) Interruptibility and timing, (5) Origin, physicality, cohesion, (6) Accessibility.
  - Explicit decision: **Block** if any feel-breaking regression, any keyboard/high-frequency animation, `scale(0)` or `ease-in` on UI, or a non-GPU animation with an easy GPU fix. **Approve** only if no feel-breaking regressions, no obvious motion that should be deleted, durations and easing within bounds, interruptibility handled where needed, reduced-motion respected. Cite `file:line`. Pull curves/durations/springs from STANDARDS, don't approximate.

  **STANDARDS.md** repeats the catalog already captured in the shared vocabulary at the top of this document: frequency table, easing order, three curves, duration table, perceived performance (180 vs 400, fast spinners, instant subsequent tooltips), physicality, both spring configs, `useSpring` for mouse, interruptibility toast at `400ms ease` vs keyframes, `@starting-style` and `data-mounted` fallback, asymmetric clip-path 200ms vs 2s, performance rules including the bad/good CSS variable and the bad/good Motion snippets, WAAPI 1000ms clip-path example, percentage translate, scale-scales-children, 3D, clip-path uses (reveal, hold-to-delete, tab color, comparison slider), gesture rules (0.11, damping, pointer capture, multi-touch, friction), blur 2px / under 20px, stagger CSS example, a11y snippets, debugging (2–5×, DevTools, real device, next day), cohesion including the Sonner `ease` exception.

- **Explicit triggers / when to use:** User explicitly asks to review animation/motion code, or `improve-animations execute` needs a verdict on the executor's diff. Phrases: "review the animations", "is this motion good enough to ship", "block this PR's motion", "craft review of the transition". Description says default to flagging. Because of the flag, do not attach it merely because a diff contains CSS.

- **Explicit exclusions / when not to use:**
  - "It does not write features, fix unrelated bugs, or review non-motion code. If asked to review general code, decline and point to a general review skill." The general review skill is **not named**.
  - Not a codebase survey → `improve-animations`.
  - Not a search for missing motion → `find-animation-opportunities`. The tiers include "missed simplifications" (delete/reduce), not a hunt for new delight.
  - Not implementation → `animate`.
  - Not mobile platform bugs → `mobile-native`.
  - `break-ui` (sibling frontmatter): "for motion use review-animations" and "for visual design critique use emil-design-eng." So a visual/layout critique is not this skill even if the user says "review the UI."

- **Inputs it expects / outputs it produces:**
  - Input: animation/motion code, ideally a diff, with file:line. Load STANDARDS.md whenever a precise value is cited.
  - Output: the findings table + tiered commentary + the word **Block** or **Approve**. No `plans/`. No source edits. No rejected-opportunity section.

- **Dependencies / tools / scripts:** STANDARDS.md relative link, resolves. No scripts. Debugging recommendations mention Chrome DevTools Animations panel and a real device; the review itself does not require running them unless feel is uncertain — then it should tell the author to, rather than guess.

- **Overlaps & conflicts:**
  - Three-way split is the same as under improve-animations: this skill is the **diff judge**. It is also the gate at the end of `improve-animations execute`. Order of operations: find proposes → improve writes a plan → some agent edits → review Block/Approves. Skipping to review on a whole repo under-scopes the audit (no effort levels, no plans, no missed-opportunity cap).
  - emil-design-eng's review table is a subset. This skill adds Block/Approve, the hierarchy, and "decline non-motion." Prefer this skill for any pass/fail. Prefer emil-design-eng when the user wants teaching or non-motion polish critique and did not ask for a verdict.
  - improve-animations AUDIT and STANDARDS are near-duplicates. A finding's "After" cell should match AUDIT if a plan will be written, and STANDARDS if a review is in progress. They currently agree on the numbers. The hierarchy's `scale(0.95)` is a point inside STANDARDS' `0.9–0.97` band.
  - Sibling `animation-performance`: a performance finding can be raised here (non-GPU, shorthand, CSS variables, blur > 20px) but the fix depth (will-change, layer promotion, measuring frames) is the other skill. Don't expand a review into a performance tutorial. Description of animation-performance: "for reviewing motion as a whole use review-animations" — so the whole-feel review stays here; the jank investigation goes there.
  - Sibling `animate`: "For critiquing existing motion use review-animations."
  - GSAP diffs: blocking a ScrollTrigger scrub for being over 300ms would be a false Block. Standard 4 says slower UI needs justification; marketing/explanatory "can be longer" in STANDARDS. Scrubbed scroll isn't a duration. Don't Block it for duration. Do Block GSAP if it animates layout properties per frame with an easy transform alternative, or if it animates a command palette.
  - Taste skills: a review must not Approve perpetual micro-motion on a 100+/day control because a taste skill asked for it. It also must not Block a rare marketing beat for being delightful.
  - mobile-native `:active` scale and hover gating will **pass** this review if the durations match. mobile-native's `100dvh` and tap-highlight are out of scope; don't fail a PR for them inside this skill. Send them back.
  - Picker `width` transition is exempted by PICKER.md. If someone runs this review on the prototype harness, that width animation is specified, not a finding. Variant UI inside the harness is fair game.

- **Router signals:**
  - Route here (explicit invoke): "review the animations", "review this motion", "animation craft review", "should we block this transition", "approve the motion", "does this easing pass", "PR animation review", "diff the motion".
  - Do NOT route here: "review my React component" (general review — decline), "review the layout / the visual design" (emil-design-eng or taste or ui-ux-design), "audit the codebase" (improve-animations), "what should I add" (find), "implement the fix" (animate or improve execute), "Sonner toast() API" (ask-sonner), "stuck hover on iPhone" (mobile-native), "Swift code review" (write-swift — it explicitly covers reviewing Swift, and this skill would wrongly apply CSS rules).
  - Do NOT auto-invoke on every CSS diff. The flag is set. Do invoke explicitly when the user asked for a motion review or when improve-animations execute finishes.

- **Quality notes:**
  - Flag vs description: unlike pick-ui-library and prototype, the description does not say "only when explicitly invoked." A router that only reads descriptions will auto-attach it. Honor the flag anyway.
  - "Point to a general review skill" names nothing. In this harness that might be a code-reviewer agent, not an Emil skill. Don't send general review to emil-design-eng by default either; break-ui reserves emil-design-eng for visual design critique.
  - Block criteria omit some escalation triggers. Escalation says flag ungated hover, missing reduced-motion, symmetric hold timing, and >300ms with no reason. Block is mandatory for feel-breaking, keyboard/high-frequency, `scale(0)`, `ease-in`, and easy GPU wins. A missing reduced-motion handler is standard 8 and tier 6, but it is not in the Block bullet list. A strict reader could Approve a diff that fails a11y if nothing "feel-breaking" fired. Router/executor note: treat missing reduced-motion on movement as at least a finding; whether it Blocks is under-specified. The Approve sentence does require "reduced-motion respected," so a missing handler should fail Approve. That's the tighter reading. Use it.
  - Same 300ms vs 200–500ms conflict. Standard 4 says out-of-budget needs justification. A 400ms modal with no comment is arguably justified by STANDARDS' own table. Don't Block it solely for being over 300ms. Do Block a 400ms dropdown (dropdown budget is 150–250ms).
  - STANDARDS toast example `400ms ease` would be hunted as bare `ease` on an entrance by AUDIT. Cohesion section exempts Sonner. Reviewers should not Block Sonner's own pattern inside Sonner, and should not copy it onto a select.
  - Hierarchy step 4 says `scale(0.95)`; standard 5 says `0.9–0.97`. Both acceptable. Press scale stays 0.97.
  - "animations.dev" is a site name in the skill, not a file in the repo. Not a broken relative link. STANDARDS.md link works.
  - No prompt-injection hard rule, unlike find and improve. A malicious diff could try to instruct the reviewer. Not handled.
  - Duplicates emil-design-eng almost verbatim in STANDARDS. Drift risk is real if one file is updated later. Today they match on curves, springs, 0.11 velocity, 2s/200ms, 30–80ms, blur 2px/20px.

---

### write-swift

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-emilkowalski/ui-ux-motion-write-swift/SKILL.md` — 42,841 bytes, 396 lines. Line 396 is empty. Last content line is 395. Single file. Sixteen sections plus a quick-reference table. No code samples beyond short snippets. No SwiftUI animation cookbook.

- **Frontmatter:**
  - `name: write-swift`
  - `description:` quoted verbatim: `How to write modern Swift well — modeling with value types, Swift 6 data-race safety and approachable concurrency (@concurrent, main-actor-by-default, actors, task groups), protocols and generics (some vs any), API design, performance and ARC, Swift Testing, macros, and the modern language features agents don't know about yet. Use when writing, reviewing, or migrating Swift, or when a concurrency error, a hang, a data race, a retain cycle, or a performance problem needs fixing.`
  - No `disable-model-invocation`. No Emil philosophy sentence in the description.

- **What it does (purpose):** A modern-Swift style and correctness guide, current through the skill's claimed baseline of Swift 6.3 (August 2026), with Swift 6.4 features marked unreleased. The through-line is progressive disclosure: start with the simplest, most static, most single-threaded thing that works, and buy dynamism — concurrency, classes, existentials, unsafe pointers — only with a reason you can state. It is for writing, reviewing, and migrating Swift, and for fixing hangs, data races, retain cycles, and performance. It is not a UI-motion skill. The only interface section is concurrency **inside SwiftUI** (isolation, which closures run off the main thread, where `withAnimation` is allowed to live).

- **Mode:** native-code-writing, plus reference, plus review of Swift (language review, not visual review), plus migration. It will implement and rewrite Swift. It is not read-only.

- **Platform & stack scope:** Swift 6.3 language mode. Apple platforms and server Swift (exit tests mention macOS, Linux, FreeBSD, Windows). SwiftUI is mentioned only in §6. UIKit is not covered. Objective-C/C/C++ interop is §14. Not CSS, not React, not React Native, not Expo, not GSAP, not Framer Motion. Xcode 26 is named as the IDE generation where new app projects default to MainActor isolation. Packages use `swiftSettings: [.defaultIsolation(MainActor.self)]`. Tools named: Instruments (Time Profiler, Allocations, hangs, Swift Concurrency template), LLDB (`swift task info`), `os.Logger`, Address Sanitizer, Swift Testing, XCTest for three leftovers, Xcode "Optimize Object Lifetimes," strict memory safety, `log collect`.

- **Opinions / philosophy:**
  - Progressive disclosure. Defaults, in order, move down only with a stated reason:

    | Need | Reach for | Move down only when |
    | --- | --- | --- |
    | Data | `struct` / `enum` | identity, sharing, or inheritance |
    | Abstraction | concrete type | repeated code across types |
    | Polymorphism | `some P` | heterogeneous storage → `any P` |
    | Execution | main actor, synchronous | profiling shows a hang → `async` → `@concurrent` → `actor` |
    | Memory | `Array`, `String` | profiling shows the cost → `InlineArray`, `Span` |
    | Safety | safe API | C interop or a measured hot path → `Unsafe*` |

  - Single-threaded main-actor code is the right starting point for most apps. Concurrency is a cost (allocation, scheduling, reasoning), not a default.
  - In Swift 6.2+, `async` does **not** hop off the caller's actor. This is the rule agents get wrong. `@concurrent` is what moves work to the concurrent pool. `nonisolated` runs wherever it's called and is the right library-API default.
  - Recoverable errors `throw`. Programmer mistakes `precondition` / `fatalError`. Don't blur them.
  - Clarity at the point of use outranks other API-design goals.
  - Measure before optimizing. Algorithmic complexity first (the 100× regressions), then Instruments, then micro-levers.
  - Don't depend on when `deinit` runs. Lifetimes end at last use, and the optimizer will change observed lifetimes.
  - New tests are Swift Testing, not XCTest.
  - Macros only for code the compiler could have derived. Logging is `Logger`, not `print`.

- **Key contents:**

  **Toolchain banner.** Baseline Swift 6.3, "current release as of August 2026." Rows marked ⚠ are Swift 6.4, "not shipped," accepted and on main, safe to plan around, unsafe to write if the project is 6.3 or earlier. Concurrency guidance assumes the Swift 6.2 model. **If the project is on 6.1 or earlier, §3's rules about `async` and `@concurrent` do not apply.** Check the toolchain before emitting a ⚠ feature.

  **§1 Value types.** `struct`/`enum` default. `class` only for identity, shared mutable state, inheritance, or resource lifetime (window, DB connection, rendering-engine entity — not `Point`, `Drink`, `Material`). `let` before `var`. A struct holding a mutable class is neither value nor reference; copies share the object. Fix: immutable referenced type, computed forwarders, or private storage plus copy-on-write. CoW pattern: final class inside a struct, `isKnownUniquelyReferenced(&storage)` before mutate, otherwise copy. Example `Material` with private `_texture`. Enums replace clusters of optionals (`isSharing`, `selectedRows`, `shareTarget`) so illegal combinations don't exist and state changes are atomic. A struct of value-typed properties has value semantics for free (undo, diffing, restoration). Noncopyable `~Copyable` for unique ownership (fd, bank transfer, open resource): `consuming` finishing method, `borrowing` (default), `consuming`, `inout`/`mutating`. `deinit` on a struct becomes meaningful.

  **§2 Errors.** `throw` vs `precondition`/`fatalError` (failed network vs out-of-bounds; halt before a bug becomes a security issue). Enums with associated values (`duplicateFriend(String)`). `guard` for errors, `if let` for ordinary unwraps. Typed throws `throws(MyError)` for internal functions, generic forwarding, and constrained environments where `any Error` is too expensive. Public API stays untyped `throws` so the error type can change. Unification: `throws` is `throws(any Error)`, non-throwing is `throws(Never)`, which is why `map` can abstract over both. Force-unwrap only with a stated invariant; prefer `#require` / `precondition` with a message over bare `!`.

  **§3 Concurrency.** Progression, do not skip: (1) main actor, synchronous, no concurrency; (2) `async`/`await` only to hide SDK latency (`URLSession.data(from:)` offloads for you) — still no concurrency of your own; (3) `@concurrent` on *your* CPU-heavy work only after Instruments shows a hang; (4) `actor` to move *state* off the main actor only when hops back are constant. Enable Approachable Concurrency everywhere. App and UI-facing modules: Default Actor Isolation = MainActor (Xcode 26 new-app default; deletes most `@MainActor` annotations). Package: `.defaultIsolation(MainActor.self)`. **Do not** set main-actor-by-default on a general-purpose library; libraries ship `nonisolated` and let clients decide. The 6.2 rule: unmarked `async` stays on the caller. `@concurrent` always switches to the global pool. `nonisolated` runs on the caller; `nonisolated` on a type makes all members nonisolated (Swift 6.1+). Example: `nonisolated struct PhotoProcessor` with `@concurrent func process` using two `async let`s. Profile first; make it faster without concurrency if you can. Don't spawn a task to read `UserDefaults`. One task per end-to-end ordered operation; independent work gets separate tasks. `await` is a suspension point: it breaks atomicity, you may resume on another thread, re-check after every await, never hold a lock across await, never trust thread-locals across await. Actor reentrancy: mutual exclusion, not transactions. Mutate actor state in synchronous methods (that's the transaction). Keep async actor methods thin; consistent state at every await. Classic bug: check cache, await download, write cache — both tasks miss, second clobbers; re-check or dedupe in-flight work. Actors are not FIFO; they run highest priority first to avoid priority inversion. Ordering needs a task or an `AsyncStream`, not an actor.

  **§4 Sendable.** Value types are Sendable when their storage is; inferred for non-public types. **Public types are never inferred Sendable** — you write it as a promise. Actors and `@MainActor` classes are implicitly Sendable. Most model classes should be **neither** `@MainActor` nor `Sendable` on purpose, so half the model isn't mutated on main and half in the background. To leave the main actor, make them `nonisolated`, not `Sendable`. You may send a non-Sendable object if the sender stops using it; mutations happen before the handoff. `@Sendable` closures only if they truly cross domains. `@unchecked Sendable` only for real internal synchronization (`Mutex`, a lock). Same for `nonisolated(unsafe)` — not a warning silencer. Data-race fix order: (1) don't share — give each job its own instance, this fixes most real errors; (2) make a Sendable value; (3) isolate to an actor; (4) only then `Mutex`/`Atomic` from `Synchronization` in `let` properties, or `@unchecked Sendable`. Globals/statics, in order: `let`, then `@MainActor`, then `Mutex`, then `nonisolated(unsafe)`. Swift globals are initialized lazily and atomically (unlike C). Bridging callbacks: `@MainActor` on delegate protocols you own. If you don't own them: `nonisolated` method + `MainActor.assumeIsolated { }` (asserts, traps, doesn't hop). `@preconcurrency` on the conformance is the shorthand. `@preconcurrency import` only to silence a module that hasn't migrated; warnings correctly return once it has.

  **§5 Structured concurrency.** Prefer `async let` (fixed count) and `withTaskGroup` (dynamic; `AsyncSequence`; iterate as results land). `withDiscardingTaskGroup` when children return nothing: frees immediately, cancels siblings on first error. `Task { }` only when lifetime isn't scoped (delegate callback, button tap, view appear); inherits isolation and priority; you manage cancellation. `Task.detached` almost never — inherits nothing. If you need a detached root, put a task group inside it rather than detaching repeatedly. Cancellation is cooperative. Check `Task.isCancelled` or `try Task.checkCancellation()` before expensive work and in synchronous helpers. For a suspended `AsyncSequence.next()`, use `withTaskCancellationHandler`; the handler runs immediately and concurrently with the body, so the state it touches needs an atomic or a lock, not an actor (no ordering guarantee). Bound fan-out: N children, add one when one finishes, never one child per item of an unbounded list. `@TaskLocal` for request id / trace span; make them optional. Continuations: `withCheckedContinuation` / `withCheckedThrowingContinuation`, resume **exactly once**. Never resume = hang forever. Resume twice = fatal. Store and nil out for late delegate callbacks. ⚠ Swift 6.4 adds a `Continuation` type that checks single-resumption at compile time. `AsyncSequence`: `for await` / `for try await`. Bridge delegates with `AsyncStream` / `AsyncThrowingStream`: source inside the closure, `yield` from the handler, clean up in `onTermination`.

  **§6 SwiftUI concurrency (the only UI section).** `View` is `@MainActor`, and so is everything in it, including `@State`. Don't write `@MainActor` on a view or view model when main-actor-by-default is on; delete the ones you have. SwiftUI runs some of your code off the main thread to keep frames cheap. The signal is `@Sendable` in the signature: `visualEffect`, `Shape.path(in:)`, `Layout` requirements, `onGeometryChange`. Isolation error inside those: **don't capture `self`**; copy the one value into the capture list. Example: `.visualEffect { [pulse] effect, proxy in effect.blur(radius: pulse ? 2 : 0) }`. Action callbacks are synchronous on purpose so time-sensitive UI — starting an animation from a gesture or scroll — happens on the same frame. Put `withAnimation` state changes in the synchronous callback. Open a `Task` only for the long work after. Put state on the seam: the view starts a task; the async layer does a synchronous mutation when finished; the UI reacts. Keeps view logic synchronous and the async logic testable without importing SwiftUI.

  **§7 Protocols and generics.** Don't start with a class. Don't start with a protocol. Workflow: concrete types → notice repetition → extract a protocol → generic code against it. Overloads with near-identical bodies are the signal. A protocol whose every conformance would use the same default is wasted; write a constrained extension instead. "Type zoology" costs compile time and binary size. Prefer has-a to is-a: `GeometricVector<Storage: SIMD>` wrapping, not `GeometricVector: SIMD`. A protocol requirement is dynamically dispatched and the conformer's implementation wins. A method only in an extension is statically dispatched; a conformer's version shadows it, and `any P` calls the extension. If it must be customizable, make it a requirement. Composition over class inheritance (one superclass, inherited stored properties, unwritten super contracts). Forced downcast is a smell (lost type relationship). `some P` by default: one underlying type per scope, associated types preserved, specializable. `any P` when you need heterogeneous collections, optional underlying type, or to hide the abstraction. Costs: associated types erase to upper bounds; calls are opaque to the optimizer. You cannot call a method that takes an associated type on `any P` (erasure works in producing position, not consuming). Fix: pass the existential into a function taking `some P`, which unboxes it. Constrained existentials/opaques: `some Collection<Element>`, `any Collection<any Animal>`. Primary associated types (`protocol Container<Item>`) for what callers supply, not for `Iterator`. Same-type `where` requirements (`where Self.CropType.FeedType == Self`) or "grow then harvest" won't typecheck and wrong conformances compile.

  **§8 API design.** Clarity at the point of use wins. No type prefixes on Swift-only APIs; modules disambiguate. Keep prefixes only to mirror Objective-C. Avoid very general names from specific frameworks. Drop leading `get` (`persistentPosts`, not `getPersistentPosts`), including on async alternatives. Access control is documentation: `private` (file), `internal` (default), `package`, `public`. Being explicit at the boundary forces the Sendable and evolution decisions. Illegal states unrepresentable: private setters + validating mutator, enums, a typed `UUID` not a `String`. Property wrappers encode an access policy (`@Argument`, `@Published`, defensive copy, lazy, thread-local). `@dynamicMemberLookup` on a key path projects through a wrapper (`$binding.title`). Result builders for DSLs. Macros when the boilerplate is compiler-derivable (§12).

  **§9 Performance.** Four costs: function calls (copies, static vs dynamic dispatch, frames, blocked optimization), memory layout (inline vs out-of-line, dynamically sized), allocation (global free, stack cheap, heap expensive), copies (retain/release, recursive struct copies). Algorithm first: `Array.remove(at:)` in a loop is O(n²); `removeAll(where:)` is O(n). Building `Data` by re-slicing per byte is O(n²); `popFirst()` is O(1). Both called out as 100×+ regressions behind clean code. Chained `map`/`flatMap`/`filter` allocate per stage. Hot per-pixel/per-element pipelines should size once and write into the buffer. Then profile a **test** (secondary-click the test run button → Profile). Flame-graph tells: `platform_memmove` = accidental copies; a million transient allocs = intermediate arrays; `swift_beginAccess` = exclusivity checks; `swift_retain`/`swift_release` = ARC traffic. Levers, roughly in payoff order: `final` on classes you won't subclass (static dispatch, inlining); whole-module optimization also specializes generics. Struct storage is inline; class storage is out-of-line. Small structs are free. A large struct with three reference fields costs three retains per copy vs one for a class — use CoW if copied a lot. `any P` has a 3-word inline buffer; bigger values heap-allocate per copy; CoW indirect storage makes them fit again. Homogeneous `[MyModel]` beats `[any Model]` (dense, type info once, specializable). `T: AnyObject` gives a known representation without specialization. `InlineArray<N, T>` (Swift 6.2): inline, size in the type via value generics, no heap, no ARC, no uniqueness/exclusivity checks. Wrong if copied or shared. `Span` / `RawSpan` / `OutputSpan` (6.2) replace `withUnsafeBufferPointer`; non-escapable, lifetime tied to the container. Moving stored properties out of a nested class into the parent struct removes exclusivity checks. Shipped in 6.3, only when measured: `@inline(always)` paired with `final`, and `@specialized(where T == ...)` (SE-0460). ⚠ 6.4: `borrow`/`mutate` accessors instead of `get`/`set` for large stored values; `UniqueArray`/`UniqueBox`; `Ref`/`MutableRef` to hoist a repeated lookup out of a loop. Async functions keep state on a per-task slab and split into partial functions at each suspension; cost similar to sync with slightly higher call overhead — another reason not to mark something `async` that doesn't await. Main-actor hops are real context switches. Batch: push the loop into `loadArticles`/`updateUI` so they take arrays, rather than hopping twice per element.

  **§10 ARC.** Guaranteed lifetime ends at last use, not the closing brace. Observed lifetimes are an optimizer artifact and will change. Code that depends on when `deinit` runs is a latent bug. `weak`/`unowned` exist to break cycles, nothing else. Reading `weak` after the strong owner's last use may legally be `nil`. Optional-binding that weak ref is worse than force-unwrap: it turns a loud crash into a silent wrong answer. Better than `weak`: don't build the cycle; factor shared data into a third type so the graph is a tree. Next: redesign so the object is only reachable strongly. `withExtendedLifetime` works but shifts correctness onto you — a patch, not a design. Keep `deinit` side effects local; don't publish metrics or fire a global effect from `deinit` (it sequences against optimizer decisions). Use `defer` at the call site. Xcode "Optimize Object Lifetimes" shortens observed lifetimes toward the guaranteed minimum and surfaces these bugs.

  **§11 Swift Testing.** Default for new tests. XCTest remains required for exactly three things: UI automation (`XCUIApplication`), performance metrics (`XCTMetric`), and tests written in Objective-C or that catch Objective-C exceptions. `@Test` on any function (global, static, instance; `async`, `throws`, global-actor-isolated). `#expect` takes ordinary expressions (`#expect(a == b)`, `#expect(list.isEmpty)`) and shows subexpression values. `try #require` stops the test and unwraps; replaces `continueAfterFailure = false`, per expectation. Suites are structs; a fresh instance per test, so state can't leak. `init` for setup. `class`/`actor` suite only when you need `deinit` for teardown. Nest suites. Parameterize with `@Test(arguments:)` — each case independent, parallel, re-runnable, failing argument named. Two collections are a cross product; `zip()` for pairs. Traits: `.enabled(if:)` / `.disabled("reason")` (never comment a test out; disabled tests still compile), `.bug(url)`, `.tags`, `.timeLimit`, `.serialized` only when it truly cannot run in parallel. Use `@available` rather than runtime `#available`. `withKnownIssue { }` for failures outside your control — keeps running and tells you when fixed, unlike `.disabled`. `confirmation` for callbacks that fire N times; `withCheckedContinuation` for one-shot callbacks with no async overload. Tests run in parallel, randomized order, on purpose. Refactor rather than `.serialized`. Exit tests: `#expect(processExitsWith: .failure)` for `precondition`/`fatalError`, isolated child process; macOS, Linux, FreeBSD, Windows only. Both frameworks can coexist; migrate incrementally. Test-framework interoperability (swift-testing ST-0021; check Xcode availability) lets helpers that wrap `XCTFail` be called both ways. Set the mode to **complete** or **strict**, not **limited**, never **none**, so cross-framework issues stay errors and point at `Issue.record`.

  **§12 Macros.** Only when you're writing code the compiler could derive. Type-checked before expansion, so misuse errors at the call site. Freestanding `#foo` produce an expression or declaration. Attached `@Foo` roles: member, peer, accessor, member-attribute, conformance. Roles compose (`@Observable` is member + member-attribute + conformance). Test with `assertMacroExpansion` (syntax-tree transform, fastest loop). Breakpoint in `expansion` and `po` the syntax node. Emit diagnostics: throw, or `context.addDiagnostic` with warnings and fix-its. Never silently generate code that won't compile. Expanded code is ordinary Swift: Expand Macro, debuggable, steppable.

  **§13 Logging.** `Logger` from `os`, one per subsystem and category. Messages stored optimized and rendered only when displayed. Non-numeric interpolations redacted by default. `privacy: .public` only for genuinely non-personal data. `.private(mask: .hash)` to correlate without exposing. Levels: `debug` (never persisted, fastest, construction optimized away when not streaming), `info`, `notice` (default), `error`, `fault` (most persistent, slowest). Log `error`/`fault` for bug reports. Log a correlation UUID so `log collect --device --start ...` plus Console filter by subsystem reconstructs a failure without reproducing it. `format:` and `align:` are free. LLDB steps through `await` across threads; `swift task info` shows priority and children; named tasks show in the debugger and Instruments' Swift Concurrency template.

  **§14 Unsafe and interop.** "Unsafe" means the API cannot fully validate input, so breaking preconditions is undefined behavior, not "it crashes." Safe APIs trap on purpose; a clean fatal is the safe outcome. Prefer `Span` over `Unsafe*Pointer` since 6.2. Raw pointers only for C interop. If you must: smallest unsafe region, buffer pointers (address + count) not bare pointers, never let a pointer escape the vending closure, run Address Sanitizer. Strict memory safety in security-critical modules forces every unsafe use to be acknowledged. ⚠ 6.4 `@diagnose` can turn that on per function. Interop is bidirectional and incremental: C, Objective-C, and C++ map into Swift (C++ value semantics, containers as Swift collections, move-only as `~Copyable`). Swift 6.3 `@c` exposes Swift functions to C, with `@implementation` when the header declaration already exists. Adopt one file at a time; don't rewrite.

  **§15 Modern syntax the skill says agents miss.**

  | Instead of | Write | Since |
  | --- | --- | --- |
  | Nested ternaries; IIFE to init a `let` | `if` / `switch` expressions | 5.9 |
  | Overloads for 1, 2, 3… args | parameter packs (`each T`), `for` over a pack | 5.9 |
  | `ObservableObject` + `@Published` everywhere | `@Observable` | 5.9 |
  | Polling an object | `Observations { }` AsyncSequence of transactional updates | 6.2 |
  | `NotificationCenter` + stringly `userInfo` | `MainActorMessage` / `AsyncMessage` | 6.2 |
  | `Process` + pipes | Subprocess package (`AsyncBufferSequence.strings()`; 1.0 lands with 6.4) | 6.2+ |
  | Hand-rolled string index math | Swift Regex literals, or `RegexBuilder` | 5.7 |
  | Fixed-size `[String]` in a hot path | `InlineArray<N, T>` | 6.2 |
  | `withUnsafeBufferPointer` | `.span` / `.bytes` (`RawSpan`) / `OutputSpan` | 6.2 |
  | Manual `Task.isCancelled` juggling to finish a write | `Task` cancellation shield (SE-0504) | 6.4 ⚠ |
  | Rebuild a dictionary by hand to use the key | `mapKeyedValues` | 6.4 ⚠ |
  | `@available(iOS ..., macOS ..., tvOS ..., watchOS ..., visionOS ...)` | `@available(anyAppleOS ...)` | 6.4 ⚠ |
  | `Rocket.SaturnV` when a type shadows a module | module selector `Rocket::SaturnV` | 6.3 |
  | Blanket warnings-as-errors | `@diagnose` per declaration / warning group | 6.4 ⚠ |
  | `@unchecked Sendable` because of a `weak var` | `weak let`, or state non-sendability with `~Sendable` | 6.4 ⚠ |
  | Pointer-parsing binary formats | Swift Binary Parsing (`ParserSpan`, overflow-checked initializers) | 6.2 |
  | Awkward test names | raw identifiers `` `fruits have a tropical climate`() `` | 6.0 |

  Also: compose Swift Regex with Foundation parsers (`.date(...)`, `.currency(...)`); never hand-roll date or number parsing inside a regex; make the locale explicit. Use `NegativeLookahead` or `Local` (atomic groups) to stop a pattern backtracking across the whole input.

  **§16 Migration order.** Do not mix steps. (1) Build with the new compiler in Swift 5 mode (source compatibility should just work). (2) Per target, enable complete concurrency checking (Swift 5 + all Swift 6 warnings). Start with the UI/app layer, not the frameworks under it — the SDK already annotated a lot, so the fix rate is high. (3) Fix warnings cheapest first. Expect hundreds of warnings from a few roots: `var` globals that should be `let`, free functions that belong on `@MainActor`, one public struct that needs `: Sendable`. One line can clear dozens. (4) Flip that target to Swift 6 language mode to lock it. (5) Next target. (6) Refactors afterwards, separately. Never combine a significant refactor with enabling data-race safety. You can turn strict checking back off and ship; the fixes survive. Turn on Approachable Concurrency and, for app modules, main-actor-by-default **before** you start. Xcode has migration tooling (the skill points at swift.org/migration).

  **Quick reference (Reach for / Not):** data → struct/enum, not a class without identity. Shared mutable state → actor or `@MainActor` class, not class + a lock you must remember. Move work off main → `@concurrent func … async`, not `Task.detached` or `DispatchQueue.global()`. Library isolation → `nonisolated`, not `@MainActor` or `@concurrent`. Fixed parallel jobs → `async let`, not N unstructured tasks. Dynamic parallel jobs → bounded `withTaskGroup`, not one task per element. Children that return nothing → `withDiscardingTaskGroup`. UI-event work → `Task { }` inside the callback, not an `async` callback. Data race → stop sharing, not `@unchecked Sendable`. Shared model class → non-Sendable or `@MainActor`, not Sendable + manual locking. Blocking primitive across `await` → restructure, not `DispatchSemaphore` or `NSCondition`. Polymorphism → `some P`, not `any P` unless you need storage. Heterogeneous collection → `[any P]`, not a class hierarchy. Shared behavior without customization → constrained extension, not a new protocol. Customization point → protocol requirement, not an extension-only method. Break a cycle → tree, not `weak` + `withExtendedLifetime`. Remove matching elements → `removeAll(where:)`, not `remove(at:)` in a loop. Contiguous memory → `.span`, not `withUnsafeBufferPointer`. Fixed hot buffer → `InlineArray`. New test → `@Test` + `#expect`, not `XCTestCase` + `XCTAssertEqual`. Many inputs → `@Test(arguments:)`, not a for-loop or copy-paste. Halt on failure → `try #require`. Temporarily broken test → `withKnownIssue`, not `.disabled` or commenting out. Shipping diagnostics → `Logger` + correlation id, not `print`. Deciding to optimize → Instruments on a profiled test, not intuition.

- **Explicit triggers / when to use:** Writing Swift, reviewing Swift, migrating to Swift 6, a concurrency error, a hang, a data race, a retain cycle, a Swift performance problem, "which of `some` and `any`", "should this be an actor", "Swift Testing vs XCTest", "how do I mark this Sendable", macro authoring, `os.Logger`. Also SwiftUI questions that are actually isolation questions (`visualEffect` capture, where to put `withAnimation` relative to a `Task`).

- **Explicit exclusions / when not to use:** The file has no "use X instead" section. Router-imposed:
  - CSS, web motion, easing, Framer/Motion, GSAP → the motion skills, never this one. There are no spring response/damping numbers, no `matchedGeometryEffect`, no `animation(_:value:)`, no `PhaseAnimator`, no UIKit `UIView.animate`.
  - React Native / Expo → `animate-expo`.
  - Mobile website chrome → `mobile-native`.
  - "Make this SwiftUI screen feel like Apple" as a visual/motion design question → sibling `apple-design` is web-translated Apple, and this skill will not supply HIG motion. There is **no SwiftUI motion skill in this batch**. Do not pretend write-swift answered it. The only animation sentence is: call `withAnimation` synchronously inside the gesture/scroll callback, and open a `Task` only for the work after.
  - Reviewing a CSS animation diff → `review-animations`, even if the app also has Swift.
  - Picking an npm library → `pick-ui-library`.

- **Inputs it expects / outputs it produces:**
  - Input: Swift source, a compiler diagnostic (data race, isolation, Sendable), a hang, a migration, or a "how should this be written" question. The project's Swift tools version matters for ⚠ features.
  - Output: Swift code and review comments in this style. Initial response with no question: only `I'm ready to help you write modern Swift, the way the language wants to be written.` (This is the one skill in the batch whose ready-line does not mention Emil.)
  - It does not produce a UI, a plan file, or a Block/Approve motion verdict.

- **Dependencies / tools / scripts:** No repo scripts. Assumes the Swift 6.3 toolchain, Xcode 26 for the new-project defaults, Instruments, LLDB, Swift Testing. External: swift.org/migration, SE-0460, SE-0504, ST-0021, the Subprocess package, Synchronization module (`Mutex`/`Atomic`). Nothing to npm-install.

- **Overlaps & conflicts:**
  - **vs `mobile-native`:** different universes. See that skill. Folder name `ui-ux-motion-*` will false-positive. Route on language (Swift, `.swift`, Xcode, actor, Sendable, SwiftUI) not on the parent directory.
  - **vs `animate-expo`:** Expo is JS. A "native mobile animation" request needs a platform noun. SwiftUI → this skill only for the language/concurrency slice; the animation design is a gap. RN → animate-expo. Web → animate + mobile-native.
  - **vs `apple-design`:** apple-design is Apple motion and materials **for the web**. write-swift §6 will not implement an Apple-like spring. Don't satisfy "spring like Dynamic Island in SwiftUI" with CSS `--ease-drawer` or with `{ type: "spring", duration: 0.5, bounce: 0.2 }` from the Emil web skills — those are Framer/Motion params, not `Spring(response:dampingFraction:)`. Also don't satisfy it with write-swift alone; the skill doesn't contain those APIs.
  - **vs emil-design-eng:** the `visualEffect` blur radius of 2 is a capture-list demo, not the "mask a crossfade with blur(2px)" rule. Don't cite it as motion guidance. No shared tokens.
  - **vs review-animations:** a Swift review that goes through review-animations will invent CSS findings (`ease-in`, `scale(0)`) that do not apply. Keep them apart.
  - **vs GSAP / taste / ui-ux-design:** no overlap. A Swift server or CLI task must not pick up a frontend taste skill. A SwiftUI view that also needs a web marketing page is two skills, sequentially, not a blend.
  - **vs improve-animations:** "performance" in Swift (ARC, allocations, hangs) is this skill. "Animation performance" in CSS is animation-performance / improve-animations / gsap-performance. The word performance is a collision. Require a Swift diagnostic or a `.swift` file.

- **Router signals:**
  - Route here: "write Swift", "Swift 6", "data race", "Sendable", "MainActor", "@concurrent", "approachable concurrency", "strict concurrency", "actor reentrancy", "some vs any", "Swift Testing", "#expect", "retain cycle", "deinit timing", "InlineArray", "Span", "migrate to Swift 6", "SWIFT_DEFAULT_ACTOR_ISOLATION", "Task.detached", "withTaskGroup", "macro expansion", "os.Logger", "review this Swift", "hang on the main actor".
  - SwiftUI-but-still-here: "visualEffect isolation", "don't capture self", "withAnimation in the button handler", "@Observable vs ObservableObject".
  - Do NOT route here: "animate this SwiftUI view" as a motion-design request (gap — say so, don't fake it with web springs), "UIKit animation", "Expo", "Reanimated", "CSS easing", "Framer Motion", "feels like a website on iPhone", "review the CSS transition", "GSAP", "pick a JS chart library".
  - The skill has no disable flag, so a Swift question should auto-select it over the motion siblings.

- **Quality notes:**
  - **Mis-foldered.** Living under `ui-ux-motion-emilkowalski` is the largest router hazard in this batch. Nothing in the body is Emil motion philosophy. The ready-line doesn't mention him. Treat the path as an accident of packaging.
  - **Date stamp.** "Swift 6.3 current as of August 2026"; 6.4 "has not shipped." The reading session date is 6 Nov 2026. The skill may be stale. Do not emit ⚠ syntax unless the project's toolchain is confirmed, and do not "correct" the skill from memory about whether 6.4 has since shipped. The file's own rule is: check the toolchain; prefer the older form on 6.3.
  - §3 does not apply to Swift 6.1 and earlier. Applying `@concurrent` advice to an old tools version will not compile.
  - No sample of `Spring`, `withAnimation` parameters, `animation(_:value:)`, transactions, or matched geometry. A model that "follows write-swift" while building a animated SwiftUI screen will improvise the motion. That improvisation is outside the skill.
  - `blur(radius: 2)` coincidence with Emil's `blur(2px)` is not a cross-reference.
  - Public-API guidance (untyped throws, explicit Sendable, no `get` prefix, no main-actor-by-default on libraries) is easy to violate when generating app-module code and library code in one pass. The skill draws that line sharply. App module ≠ library module.
  - Exit tests are unavailable on some platforms (the list is macOS, Linux, FreeBSD, Windows — iOS is absent). Don't prescribe `processExitsWith` for an iOS-only test target.
  - ST-0021 availability is "check your Xcode version." Don't assume the interoperability mode exists.
  - No prompt-injection rule. No companion files. No broken internal links (swift.org/migration is a URL, not a repo path).
  - Quick reference "Not" column is the banned-pattern list. Highest-value bans for agents: `Task.detached`, `DispatchQueue.global()`, semaphore across `await`, `@unchecked Sendable` as a silencer, `any P` by default, `print` for diagnostics, XCTest for new tests, `remove(at:)` in a loop.

---

## Cross-skill routing card

Use this when a phrase hits more than one skill. First match wins.

1. **Language is Swift** (or a Swift diagnostic) → `write-swift`. Stop. Do not add a motion skill unless they also have a web target.
2. **React Native / Expo / Reanimated / haptics** → sibling `animate-expo`. Not mobile-native, not write-swift.
3. **Phone browser tells** (tap flash, stuck hover, 100vh/dvh, input zoom, notch, pull-to-refresh, theme-color, touch-action, "fine in Chrome, wrong on my phone", PWA chrome) → `mobile-native`. If the remaining ask is the motion design, hand off to `animate` or `apple-design`.
4. **Named GSAP / ScrollTrigger / timeline / useGSAP / SplitText / scrub / pin** → `ui-ux-motion-gsap-*`. Do not let `pick-ui-library` replace GSAP with Motion when the user asked for GSAP. Do not let Emil's 300ms rule Block a scrub.
5. **Explicit "which library / what package" for a task on the curated list** → `pick-ui-library`, and only because it was invoked on purpose (`disable-model-invocation`). Off-list (drawers/Vaul, Radix-already-installed, forms, dates): say the list doesn't cover it.
6. **Several versions to flip through** → `prototype` (explicit invoke) + PICKER.md verbatim. Dependencies inside that run → `pick-ui-library`. Promotion → `keep`.
7. **"What could be animated / feel more alive / what's missing"** → `find-animation-opportunities`. Cap 5–7. Require the rejected list. Implementation handoff is `improve-animations plan <suggestion>`, then an executor, then `review-animations`.
8. **"Improve / audit the animations / motion roadmap / make this app feel better"** → `improve-animations`. Not a single diff. Pause before writing every plan. `execute` then `review-animations`.
9. **"Review this animation diff / block or approve"** → `review-animations` (explicit) + STANDARDS.md. Decline non-motion.
10. **"Should it animate, what curve, teach me the craft, visual critique"** → `emil-design-eng`. One-off questions and non-motion polish. Not the audit, not the verdict, not the phone platform layer.
11. **Build this one animation now** → sibling `animate` (web) — not in this batch, but every handoff points there for implementation. Jank-only → sibling `animation-performance`. Name of an effect → sibling `animation-vocabulary`. Sonner API bugs → sibling `ask-sonner`. Apple materials/type/gesture feel on the web → sibling `apple-design`. Worst-case data → sibling `break-ui`.
12. **Look, brand, layout system, "expensive," brutalist, minimal, landing page** → `ui-ux-taste-*` / `ui-ux-design` / `ui-ux-pro-max`. Emil's frequency gate still vetoes perpetual motion on controls people hit all day. `gpt-taste` and `stitch-design-taste` (GSAP + perpetual micro-motion) lose that argument on product UI and can win on a rare marketing beat.

**Known conflicts a router should not try to "average":**

- UI under 300ms vs modals/drawers 200–500ms vs checklist "squash anything over 300ms to 150–250ms." Per-element table wins for drawers and modals. Dropdowns stay 150–250ms. Marketing may be longer.
- Entrance easing is ease-out, except Sonner's documented `ease` and the 400ms toast examples. Don't spread the exception.
- `scale(0)` replacement is a band (`0.9–0.97`) plus opacity, not one holy number. Press scale is `0.97` (range `0.95–0.98`), a different knob.
- find-animation-opportunities recommends accordion **height** animation and also says transform/opacity only. review-animations will flag height. Don't auto-execute that row.
- Framer/Motion `x`/`y`/`scale` "not hardware-accelerated" is asserted by emil-design-eng, AUDIT, and STANDARDS. Sibling `animation-performance` owns the hardware-accelerated path and was not read here. For jank, prefer that sibling over repeating the shorthand ban as gospel.
- `pick-ui-library` (motion) vs `gsap-react` / `gsap-core` (recommend GSAP). Split on scroll/timeline/framework-agnostic vs React UI springs/layout/exit. Explicit library name wins.
- Asymmetry applies to press/hold/destructive confirm (2s linear vs 200ms ease-out), not to every enter/exit pair. Toasts should be spatially symmetric.
- `disable-model-invocation` on pick-ui-library, prototype, and review-animations is mandatory. The other five may auto-trigger. All eight dump a one-line ready message if invoked with no question — always pass the user question in.
