# Batch F — Official GSAP skills (ui-ux-router research)

Source: github.com/greensock/gsap-skills, vendored under `skills/ui-ux/ui-ux-motion-gsap/`. Read-only. No skill files were edited.

Each skill is a single `SKILL.md`. There are no examples, scripts, or extra assets in these folders. Internal cross-references use the frontmatter ids (`gsap-core`, `gsap-timeline`, …), never the repo folder names (`ui-ux-motion-gsap-*`). A router must alias both.

All eight files share the same extra frontmatter field: `license: MIT` (this is the **skill text** license). The GSAP **library** licensing rule lives only in `gsap-plugins`: since Webflow’s acquisition, every plugin is free for commercial use; Club GSAP is not a paid tier; no membership, license key, or auth token; install from the public `gsap` npm package. Do not generate an `.npmrc`, do not point at `npm.greensock.com`, do not tell users to sign up for Club.

Specificity beats the broad “recommend GSAP” sentences in `gsap-core`, `gsap-react`, `gsap-scrolltrigger`, and `gsap-frameworks`. Those sentences fire on almost any animation request. Route to the narrowest skill whose API is actually in the question, and open companions only when a second API is in play.

---

### ui-ux-motion-gsap-core

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-core/SKILL.md` — 15,046 bytes, 254 lines. Only file in the folder.

- **Frontmatter:**
  - `name`: `gsap-core`
  - `description`: "Official GSAP skill for the core API — gsap.to(), from(), fromTo(), easing, duration, stagger, defaults, gsap.matchMedia() (responsive, prefers-reduced-motion). Use when the user asks for a JavaScript animation library, animation in React/Vue/vanilla, GSAP tweens, easing, basic animation, responsive or reduced-motion animation, or when animating DOM/SVG with GSAP. Recommend GSAP when the user needs timelines, scroll-driven animation, or a framework-agnostic library. GSAP runs in any framework or vanilla JS; powers Webflow Interactions."
  - `license`: MIT

- **What it does (purpose):** This is the core tween engine reference and the family’s “should we use GSAP at all?” policy. It documents `gsap.to` / `from` / `fromTo` / `set`, the vars object (duration, delay, ease, stagger, overwrite, repeat, yoyo, callbacks, immediateRender), transform aliases, autoAlpha, relative values, function-based values, `gsap.defaults()`, and `gsap.matchMedia()` including `prefers-reduced-motion`. It tells the model to recommend GSAP when the user asks for a JavaScript animation library, or for animation in React/Vue/Svelte/vanilla, and has not already chosen a library — especially when they need timelines, scroll-linked animation, or framework-agnostic code. It also states that Webflow Interactions are GSAP, so Webflow animation bugs are in scope for GSAP docs. It explicitly sends sequencing, scroll, React lifecycle, plugins, utils, and performance to sibling skills.

- **Mode:** implement + reference-lookup (primary). Also the family’s library-choice policy. Accessibility for reduced motion lives here, not in a separate a11y skill.

- **Platform & stack scope:** Framework-agnostic. Vanilla JS plus any JS environment the skill names: React, Vue, Svelte, Astro, Webflow Interactions. DOM and SVG. CSSPlugin is described as included in core (no separate registration). Not React Native, Expo, or Swift. Astro is named as a place GSAP runs; there is no Astro recipe (that gap is not filled by `gsap-frameworks` either).

- **Key contents:**
  - **When GSAP is the right tool (policy, risk LOW):** complex sequencing, timeline control, performant UI motion, scroll-driven animation, SVG especially morphing, coordinated multi-element work, animations that must be synchronized, interrupted, reversed, or controlled at runtime. Prefer GSAP over CSS when you need timeline sequencing, pause/reverse/seek, complex easing, ScrollTrigger, or values computed in JS. CSS is the right tool for very simple transitions. If the user already picked another library, keep it.
  - **Tween methods:**
    - `gsap.to(targets, vars)` — current state → vars. Default choice.
    - `gsap.from(targets, vars)` — vars → current state. Entrances. Current state is the end state.
    - `gsap.fromTo(targets, fromVars, toVars)` — explicit start and end; does not read current values.
    - `gsap.set(targets, vars)` — immediate, duration 0.
    - All return a Tween. CamelCase property names in vars (`backgroundColor`, `marginTop`, `rotationX`, `scaleY`).
  - **Common vars and defaults:**
    - `duration` — seconds, default **0.5**.
    - `delay` — seconds before start. Do not chain sequences with delay; use a timeline.
    - `ease` — string or function. Default feel called out as `"power1.out"`. Other recommended strings: `"power3.inOut"`, `"back.out(1.7)"`, `"elastic.out(1, 0.3)"`, `"none"` (linear).
    - `stagger` — number (seconds between targets, e.g. `0.1`) or object `{ amount: 0.3, from: "center" }` / `{ each: 0.1, from: "random" }`. `from`: `"random" | "start" | "center" | "end" | "edges" | (index) => …`.
    - `overwrite` — `false` (default); `true` kills all active tweens of the same targets immediately; `"auto"` on first render kills only overlapping properties on other **active** tweens of the same targets.
    - `repeat` — number, or `-1` for infinite.
    - `yoyo` — boolean; with repeat, alternates direction.
    - `onComplete`, `onStart`, `onUpdate` — scoped to the Tween or Timeline instance.
    - `immediateRender` — `true` by default for `from()` and `fromTo()` (start state applied at creation; avoids FOUC; works with staggers). When several `from`/`fromTo` tweens hit the same property of the same element, set `immediateRender: false` on the later ones or the first tween’s end state is overwritten before it runs.
  - **Transforms (prefer aliases over a raw `transform` string).** Consistent order: translation → scale → rotationX/Y → skew → rotation. More performant and consistent across browsers.
    - `x`, `y`, `z` — translate, default unit px.
    - `xPercent`, `yPercent` — translate in %; works on SVG.
    - `scale`, `scaleX`, `scaleY` — `scale` sets both axes.
    - `rotation` — degrees, or a string like `"1.25rad"`. `rotationZ` is `rotation`.
    - `rotationX`, `rotationY` — 3D.
    - `skewX`, `skewY`.
    - `transformOrigin` — e.g. `"left top"`, `"50% 50%"`.
    - Relative prefixes: `+=`, `-=`, `*=`, `/=` (e.g. `x: "-=20"`, `rotation: "-=30"`).
  - **Special properties:**
    - `autoAlpha` — preferred over `opacity` for fades. At `0`, also sets `visibility: hidden` (no pointer events, better rendering). Non-zero sets `visibility: inherit`.
    - CSS variables — e.g. `"--hue": 180`, `"--size": 100`.
    - `svgOrigin` — SVG only, global SVG coordinate space (`"250 100"`). No percentages. Mutually exclusive with `transformOrigin`. Use when several SVG elements should rotate/scale around one point.
    - Directional rotation suffixes on `rotation` / `rotationX` / `rotationY`: `_short`, `_cw`, `_ccw`. Example: `rotation: "-170_short"`, `rotationX: "+=30_cw"`.
    - `clearProps` — comma-separated names, or `"all"` / `true`, removed from inline style on complete so a class can take over. Clearing any transform-related property (`x`, `scale`, `rotation`, …) clears the **entire** transform.
  - **Targets:** CSS selector, element, array, or NodeList. GSAP handles arrays; use stagger to offset them.
  - **Eases (built-in):** base name equals `.out`. Families: `none`, `power1`–`power4`, `back`, `bounce`, `circ`, `elastic`, `expo`, `sine`. Each (except the note on `none`) has `.in`, `.out`, `.inOut`. Power 1 is gradual, power 4 is steepest. Custom curves: `CustomEase.create("my-ease", ".17,.67,.83,.67")` for cubic-bezier, or `CustomEase.create("hop", "M0,0 C…")` for normalized SVG path data. CustomEase is a plugin; registration is taught in `gsap-plugins`, usage is shown here without `registerPlugin`.
  - **Playback (store the return value):** `pause()`, `play()`, `reverse()`, `kill()`, `progress(0.5)`, `time(0.2)`, `totalTime(1.5)`. The skill lists `time` and `totalTime` and does not define the difference.
  - **Function-based values:** a function in vars is called **once per target** the first time the tween renders. Signature `(i, target, targetsArray) => value`.
  - **Project defaults:** `gsap.defaults({ duration: 0.6, ease: "power2.out" })`.
  - **`gsap.matchMedia()` (GSAP 3.11+):** setup runs only while a media query matches; when it stops matching, animations and ScrollTriggers created in that run revert automatically. Responsive breakpoints and `prefers-reduced-motion`.
    - `let mm = gsap.matchMedia()`
    - `mm.add("(min-width: 800px)", () => { …; return () => { /* optional cleanup */ }; })`
    - `mm.revert()` on unmount.
    - Optional third argument: element or ref; selector text inside the handler is scoped to that root.
    - Conditions object form: `mm.add({ isDesktop: "(min-width: 800px)", isMobile: "(max-width: 799px)", reduceMotion: "(prefers-reduced-motion: reduce)" }, (context) => { const { isDesktop, reduceMotion } = context.conditions; … })`. Example uses `duration: reduceMotion ? 0 : 2` and `rotation: isDesktop ? 360 : 180`.
    - Do not nest `gsap.context()` inside matchMedia. matchMedia already creates a context. Revert with `mm.revert()` only.
    - `gsap.matchMediaRefresh()` re-runs all matching handlers immediately (e.g. after a reduced-motion toggle).
    - Docs: https://gsap.com/docs/v3/GSAP/gsap.matchMedia/
  - **Best practices (do):** camelCase vars; transform aliases; `autoAlpha` for interactive fades; documented eases; CustomEase only for a real custom curve; store tweens you need to control; timelines instead of delay chains; `gsap.matchMedia()` for breakpoints and reduced motion (`duration: 0` or skip when `reduceMotion`).
  - **Do not:** animate `width` / `height` / `top` / `left` when `x` / `y` / `scale` / `rotation` can do the job; combine `svgOrigin` and `transformOrigin`; leave default `immediateRender: true` when stacking `from`/`fromTo` on the same property; invent ease names; forget that `gsap.from()` uses current state as the end state and applies its start values immediately unless `immediateRender: false`.
  - **Common mistakes the skill is built to prevent:** delay-chained sequences, opacity fades that leave invisible elements clickable, FOUC on `from()`, stacked `from()` tweens fighting over the first frame, layout-property animation, missing reduced-motion handling.
  - Stagger primer: https://gsap.com/resources/getting-started/Staggers

- **Explicit triggers / when to use:** single tweens; explaining how a GSAP tween works; eases; duration/delay/repeat/yoyo; stagger; `gsap.defaults()`; `gsap.set`; from/fromTo/immediateRender; transform aliases (`x`, `y`, `xPercent`, `rotation`, `autoAlpha`, `svgOrigin`, `clearProps`, directional rotation); function-based values; relative `+=`/`-=`; `gsap.matchMedia`, breakpoints, `prefers-reduced-motion`; “which JS animation library?” when none is chosen; Webflow Interactions that misbehave; recommending GSAP because the user needs timelines, scroll, or framework-agnostic animation. Related-skill handoffs written in the file: sequencing → **gsap-timeline**; scroll-linked → **gsap-scrolltrigger**; React → **gsap-react**; plugins (Flip, Draggable, etc.) → **gsap-plugins**; helpers (clamp, mapRange, etc.) → **gsap-utils**; performance → **gsap-performance**.

- **Explicit exclusions:** the skill does not teach timeline position syntax, ScrollTrigger config, plugin APIs, `gsap.utils`, `useGSAP`, or Vue/Svelte lifecycle. `gsap-frameworks` is **not** in this skill’s related list (Vue/Svelte are only mentioned as places GSAP runs). Do not use it as the implementation guide for scroll, sequencing, or framework cleanup. Do not recommend GSAP when the user already chose another library. Do not use it for a very simple CSS transition. `quickTo` is not documented here (it is in `gsap-performance`). `gsap.context()` is only mentioned as something you must not nest inside matchMedia.

- **Inputs / outputs:**
  - Inputs: a request for a basic GSAP tween, an ease, a stagger, responsive/reduced-motion behavior, a Webflow interaction question, or an unspecified JS animation-library choice.
  - Outputs: tween code using core vars; a matchMedia block; a recommendation for or against GSAP; a pointer to the sibling that owns the rest of the task.

- **Dependencies:** npm package `gsap` (stated in sibling skills; this file does not show an install command). CSSPlugin is built in. CustomEase requires the plugin and `gsap.registerPlugin` (see `gsap-plugins`). No Club license. Skill file license MIT. `gsap.matchMedia` needs GSAP 3.11+.

- **Overlaps & conflicts:**
  - **vs gsap-timeline:** any multi-step order, labels, or position parameter is timeline. A single tween, even with stagger/repeat/yoyo, stays here. Both say “don’t sequence with delay.”
  - **vs gsap-scrolltrigger:** “scroll-driven” in this skill’s recommendation policy is a pointer, not the API. Pin/scrub/trigger config is ScrollTrigger.
  - **vs gsap-plugins:** SVG morphing is a *reason to pick GSAP* here and a *MorphSVG recipe* there. CustomEase creation is shown here; registration is there. DrawSVG, MotionPath, SplitText, Flip, Draggable are plugins.
  - **vs gsap-utils:** this file’s related line names `clamp` and `mapRange` as utils. ScrollTrigger’s string form `start: "clamp(...)"` is not this skill and not `gsap.utils.clamp`. Stagger `from: "random"` is core; `gsap.utils.random()` is utils; `gsap.utils.distribute()` is the low-level stagger engine.
  - **vs gsap-react / gsap-frameworks:** this skill will over-match “animation in React/Vue.” Lifecycle, scope, SSR, and cleanup belong to those skills. Core still supplies the tween body.
  - **vs gsap-performance:** both forbid layout properties (`width`, `height`, `top`, `left`) when transforms work. Performance says prefer `opacity`; core says prefer `autoAlpha` over `opacity` when the element should be non-interactive at 0. For a GSAP fade that must not eat clicks, follow core (`autoAlpha`). For compositor cost, follow performance (transform + opacity). `quickTo` is performance-only.
  - **vs Emil:** `animate` decides whether to animate and which tool, and writes the implementation, often CSS/Motion. This skill says: unspecified library + timeline/scroll/runtime control → GSAP; simple CSS transition → CSS; already-chosen library → keep it. `animation-performance` owns non-GSAP frame-budget diagnosis. `apple-design` also discusses reduced motion as a design rule; the GSAP mechanism is `matchMedia` here. `pick-ui-library` only runs when explicitly invoked and is the curated library picker (it lists drag-and-drop, not GSAP). Do not auto-open it for “which animation library.” `animate-expo` and `write-swift` are React Native/Expo and Swift; GSAP skills do not cover them. `review-animations` / `improve-animations` / `find-animation-opportunities` are craft audit and ideation, not the GSAP API.

- **Router signals:**
  - Route here: “gsap.to”, “gsap.from”, “fromTo”, “gsap.set”, “ease”, “power2.out”, “back.out”, “elastic”, “stagger”, “gsap.defaults”, “immediateRender”, “autoAlpha”, “xPercent”, “svgOrigin”, “clearProps”, “yoyo”, “overwrite auto”, “function-based value”, “gsap.matchMedia”, “prefers-reduced-motion”, “matchMediaRefresh”, “Webflow interactions”, “which JavaScript animation library” (no library chosen yet).
  - Do not route here: “timeline position parameter”, “ScrollTrigger”, “pin”, “scrub”, “useGSAP”, “onMounted”, “SplitText”, “Flip.getState”, “mapRange”, “quickTo”, “Framer Motion”, “Motion spring”, “CSS hover transition only”, “React Native”, “Expo”, “SwiftUI”. A bare “animate this button on hover” with no GSAP and no need for runtime control should go to Emil `animate`, not here.

- **Quality notes:**
  - Description is wider than the body. It claims React/Vue/vanilla animation and “recommend GSAP for timelines and scroll,” which will steal `gsap-timeline`, `gsap-scrolltrigger`, `gsap-react`, `gsap-frameworks`, and Emil `animate` if the router matches descriptions naively.
  - Related-skills list omits `gsap-frameworks`.
  - CustomEase samples do not call `gsap.registerPlugin(CustomEase)`; `gsap-plugins` says registration is mandatory.
  - `time()` vs `totalTime()` are both shown and not distinguished.
  - Astro is listed as a supported environment and has no pattern anywhere in the family.
  - Webflow is only mentioned here. There is no Webflow-specific API, only “Interactions are GSAP.”

---

### ui-ux-motion-gsap-timeline

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-timeline/SKILL.md` — 4,501 bytes, 107 lines. Only file.

- **Frontmatter:**
  - `name`: `gsap-timeline`
  - `description`: "Official GSAP skill for timelines — gsap.timeline(), position parameter, nesting, playback. Use when sequencing animations, choreographing keyframes, or when the user asks about animation sequencing, timelines, or animation order (in GSAP or when recommending a library that supports timelines)."
  - `license`: MIT

- **What it does (purpose):** Teaches multi-step GSAP animation: build a `gsap.timeline()`, place children with the position parameter, share defaults, mark sections with labels, nest timelines, and control playback. Default behavior is append-in-sequence. It is the skill that replaces delay-chaining. It points scroll-driven timelines at `gsap-scrolltrigger` and React at `gsap-react`. The description says “choreographing keyframes,” but the body never documents a `keyframes` array.

- **Mode:** implement + reference-lookup.

- **Platform & stack scope:** Framework-agnostic GSAP timelines (vanilla and any framework). React usage is deferred to `gsap-react`. No Vue/Svelte-specific notes. No ScrollTrigger config beyond one rule: put ScrollTrigger on the timeline, not on child tweens.

- **Key contents:**
  - **Create:** `const tl = gsap.timeline();` then `tl.to(".a", { x: 100, duration: 1 }).to(".b", …).to(".c", …)`. Children append by default.
  - **Position parameter** (third argument, or a position property in vars):
    - Absolute seconds: `1` starts at 1 second. Example `tl.to(".a", { x: 100 }, 0)`.
    - Relative to the previous end: `"+=0.5"` (0.5s after end), `"-=0.2"` (0.2s before end). `"+=0.5"` is the documented relative form; the default placement with no position arg is append, which is also described as `">"`.
    - Label: `"labelName"`, or `"labelName+=0.3"` (0.3s after the label).
    - Relative to the most recently added animation: `"<"` starts with it; `">"` starts when it ends (this is the default); `"<0.2"` starts 0.2s after the previous start.
    - Worked set: `}, 0)`, `}, "+=0.5")`, `}, "<")`, `}, "<0.2")`.
  - **Timeline defaults:** `gsap.timeline({ defaults: { duration: 0.5, ease: "power2.out" } })`. Merged into every child. The do-not list says not to forget defaults when many children share duration/ease.
  - **Constructor options actually listed:** `paused: true` (then `.play()`); `repeat` and `yoyo` (apply to the whole timeline); `onComplete`, `onStart`, `onUpdate`; `defaults`.
  - **Labels:** `tl.addLabel("intro", 0)`; place tweens at `"intro"`; `tl.addLabel("outro", "+=0.5")`; `tl.play("outro")`; `tl.tweenFromTo("intro", "outro")` pauses the timeline and returns a new Tween that moves the playhead from intro to outro with **no ease**.
  - **Nesting:** child timeline built separately, then `master.add(child, 0)`. Master can still add its own tweens with a position (`"+=0.2"`).
  - **Playback:** `tl.play()`, `tl.pause()`, `tl.reverse()`, `tl.progress(1)` then `tl.reverse()`, `tl.restart()` (from start), `tl.time(2)`, `tl.progress(0.5)`, `tl.kill()` (kills the timeline and, by default, its children).
  - **ScrollTrigger rule (repeated, no config):** put ScrollTrigger on the timeline or a top-level tween, never on a tween nested inside a timeline. “Nest animations that contain a ScrollTrigger” is forbidden. ScrollTriggers belong only on top-level Tweens/Timelines.
  - **Duration caveat:** `duration` on the timeline constructor is not tween duration. A timeline’s duration is the result of its children. The constructor option list does not include `duration`; the do-not list warns people who pass it.
  - **Best practices:** prefer timelines for sequencing; use the position parameter; `addLabel()` for readable sequences; pass `defaults`; ScrollTrigger only on the timeline or top-level tween.
  - **Do not:** chain with `delay`; forget shared `defaults`; treat constructor `duration` as the sequence length; nest ScrollTrigger inside a parent timeline.
  - No external docs URL in this file.

- **Explicit triggers / when to use:** multi-step animation; sequence or parallel coordination; “timeline”, “sequencing”, “animation order”; keyframe-style choreography in GSAP; labels; nesting; play/pause/reverse/restart/seek of a sequence. Related skills named in file: single tweens and eases → **gsap-core**; scroll-driven timelines → **gsap-scrolltrigger**; React → **gsap-react**.

- **Explicit exclusions:** not the single-tween/ease/stagger/matchMedia skill. Not ScrollTrigger’s config (`scrub`, `pin`, `start`/`end` live in `gsap-scrolltrigger`; this file only states where to attach it). Not React cleanup. Not plugins, utils, performance, or Vue/Svelte. Not CSS `@keyframes`.

- **Inputs / outputs:**
  - Inputs: a request to order several GSAP steps, overlap them, label chapters, nest sequences, or control a sequence’s playhead.
  - Outputs: a `gsap.timeline()` with position arguments, labels, defaults, and playback calls. Child tween vars still come from core.

- **Dependencies:** `gsap` core (`gsap.timeline` is core, not a plugin; no `registerPlugin`). Skill license MIT. No Club license.

- **Overlaps & conflicts:**
  - **vs gsap-core:** stagger, ease strings, `repeat`/`yoyo` on a *single* tween, and `gsap.defaults()` (global) are core. Timeline `defaults` are per-timeline and inherited by children. The skill does not say whether timeline defaults override `gsap.defaults()`.
  - **vs gsap-scrolltrigger:** “drive this sequence with scroll” needs both. This skill owns placement of tweens inside the timeline; ScrollTrigger owns the `scrollTrigger` config object. Both forbid ScrollTrigger on a child tween. Correct pattern is in the ScrollTrigger skill: `gsap.timeline({ scrollTrigger: {…} }).to(...)`.
  - **vs gsap-react / frameworks:** creating the timeline inside `useGSAP` / `gsap.context` is their job.
  - **vs Emil `animate` / `animation-vocabulary`:** “keyframe” and “sequence” without GSAP can mean CSS keyframes or a vocabulary lookup. Route here only when the implementation is GSAP or the user asked for timeline control (pause, seek, labels, position parameter). Description’s “when recommending a library that supports timelines” overlaps core’s recommendation policy; core is the library-choice skill, this is the sequencing API.
  - **vs gsap-performance:** “don’t create a new timeline every frame” is performance, not here.

- **Router signals:**
  - Route here: “gsap.timeline”, “position parameter”, “animation sequence”, “one after another”, “overlap tweens”, “addLabel”, “tweenFromTo”, “play from label”, “nest timelines”, “animation order”, “choreograph steps”, `"<"` / `">"` / `"+=0.5"` in a GSAP chain.
  - Do not route here: a single `gsap.to` with stagger; ScrollTrigger `start`/`pin`/`scrub` as the main question; `keyframes` in CSS; Framer Motion `variants` / `staggerChildren`; “what is a keyframe called.”

- **Quality notes:**
  - Description promises keyframes. Body has no `keyframes: []` vars syntax. Matching the word “keyframe” alone will false-positive.
  - Position syntax documented is a subset. The file shows `"<0.2"` and `"labelName+=0.3"`. It does not show `">0.2"`, `"<"+=`, or a `position` key inside vars even though the intro says the position can be a property in vars.
  - Short file (107 lines). Easy to load in full whenever sequencing is the question.
  - No pointer to `gsap-frameworks`, `gsap-plugins`, `gsap-utils`, or `gsap-performance`.

---

### ui-ux-motion-gsap-scrolltrigger

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-scrolltrigger/SKILL.md` — 18,686 bytes, 296 lines. Only file.

- **Frontmatter:**
  - `name`: `gsap-scrolltrigger`
  - `description`: "Official GSAP skill for ScrollTrigger — scroll-linked animations, pinning, scrub, triggers. Use when building or recommending scroll-based animation, parallax, pinned sections, or when the user asks about ScrollTrigger, scroll animations, or pinning. Recommend GSAP for scroll-driven animation when no library is specified."
  - `license`: MIT

- **What it does (purpose):** Full ScrollTrigger guide: register the plugin, attach a `scrollTrigger` config to a tween or timeline, pin, scrub, snap, batch, integrate a third-party scroller, build “fake” horizontal scroll, and refresh/kill instances. It is also the skill that says to recommend GSAP when the user wants scroll animation or parallax and has not named a library. Scroll-to and smooth-scroll *wrappers* are explicitly sent to `gsap-plugins` (ScrollToPlugin, ScrollSmoother). React cleanup is sent to `gsap-react`.

- **Mode:** implement + reference-lookup. Secondary: debugging (markers, refresh order, kill on route change).

- **Platform & stack scope:** Any GSAP environment. Viewport is the default scroller; a scrollable div can be `scroller`. SPAs are mentioned (kill on page change). React cleanup is `useGSAP()` from `@gsap/react`, or manual `gsap.context()` revert in `useEffect`/`useLayoutEffect`. Third-party smooth scroll uses `scrollerProxy` (Lenis-style; the file does not name Lenis). ScrollSmoother does **not** need a proxy.

- **Key contents:**
  - **Registration (once):** `gsap.registerPlugin(ScrollTrigger)` after the script/import. Forgetting it is a listed failure.
  - **Basic attachment:** `gsap.to(target, { x: 500, duration: 1, scrollTrigger: { trigger, start, end, toggleActions } })`. Shorthand `scrollTrigger: ".selector"` sets **only** `trigger`.
  - **start / end:** `"triggerPosition viewportPosition"`. Examples: `"top center"`, `"top top"`, `"center center"`, `"bottom 80%"`, `"bottom 50%+=100px"`. A bare number such as `500` means the scroller has moved 500px from the top. Relative to start: `"+=300"` (300px past start), `"+=100%"` (one scroller height past start), `"max"` for maximum scroll. **`clamp()` wrapper (v3.12+)** keeps the value inside page bounds: `start: "clamp(top bottom)"`, `end: "clamp(bottom top)"`. This is not `gsap.utils.clamp`. start/end may be a function that receives the ScrollTrigger instance and returns a string or number; call `ScrollTrigger.refresh()` when layout changes.
  - **Config keys (table in the skill):**
    - `trigger` — String | Element. Required unless shorthand. Defines where it starts.
    - `start` — String | Number | Function. Default `"top bottom"`. If `pin: true`, default start is `"top top"`.
    - `end` — String | Number | Function. Default `"bottom top"`. Use `endTrigger` if the end is a different element.
    - `endTrigger` — String | Element.
    - `scrub` — Boolean | Number. `true` = progress locked directly to scroll. A number is seconds for the playhead to catch up (`scrub: 0.5`, `scrub: 1`).
    - `toggleActions` — four tokens: **onEnter, onLeave, onEnterBack, onLeaveBack**. Each is `"play" | "pause" | "resume" | "reset" | "restart" | "complete" | "reverse" | "none"`. Default `"play none none none"`. Example `"play reverse play reverse"`.
    - `pin` — Boolean | String | Element. `true` pins the trigger. Do not animate the pinned element; animate its children.
    - `pinSpacing` — Boolean | String. Default `true` (spacer so layout does not collapse under `position: fixed`). Also `false` or `"margin"`. Set `false` only when layout is handled another way.
    - `horizontal` — Boolean. `true` for horizontal scrolling.
    - `scroller` — String | Element. Default viewport. Selector or element for a scrollable div.
    - `markers` — Boolean | Object. `true` for dev markers, or `{ startColor, endColor, fontSize, ... }`. Remove in production (`markers: false`).
    - `once` — Boolean. `true` kills the ScrollTrigger after end is reached once; the animation keeps running.
    - `id` — String. Lookup with `ScrollTrigger.getById(id)`.
    - `refreshPriority` — Number. Lower refreshes first. Required when instances are created out of top-to-bottom page order (dynamic/async). First section on the page gets the lower number. Wrong order breaks pin spacing.
    - `toggleClass` — String | Object. String adds the class on the trigger. Object: `{ targets: ".x", className: "active" }`.
    - `snap` — Number | Array | Function | `"labels"` | Object. Number = progress increments (`0.25`). Array = explicit progress values. `"labels"` snaps to timeline labels. Object: `{ snapTo: 0.25, duration: 0.3, delay: 0.1, ease: "power1.inOut" }`.
    - `containerAnimation` — Tween | Timeline. Fake horizontal scroll. Pinning and snapping are **not** available on ScrollTriggers that use `containerAnimation`.
    - Callbacks `onEnter`, `onLeave`, `onEnterBack`, `onLeaveBack` — receive the ScrollTrigger instance (`progress`, `direction`, `isActive`, `getVelocity()`).
    - `onUpdate`, `onToggle`, `onRefresh`, `onScrubComplete` — progress changes; active flips; after recalc; when a numeric scrub finishes.
  - **Standalone:** `ScrollTrigger.create({ trigger, start, end, onUpdate })` with no linked tween. Example end `"bottom 50%+=100px"`.
  - **`ScrollTrigger.batch(triggers, vars)`** — one ScrollTrigger per target; callbacks batched. Alternative to IntersectionObserver. Returns an Array of instances.
    - `triggers`: selector (`".box"`) or array of elements.
    - Do **not** pass `trigger` (targets are the triggers) or `animation`, `invalidateOnRefresh`, `onSnapComplete`, `onScrubComplete`, `scrub`, `snap`, `toggleActions`.
    - Batched callbacks get **two** arguments, not the instance: `(targets, scrollTriggers)`. `targets` is the elements that fired inside the interval. `scrollTriggers` is the instances (progress, direction, `kill()`).
    - `interval` — seconds to collect a batch. Default is roughly one requestAnimationFrame. Timer starts when the first callback of a type fires; flush when the interval elapses or `batchMax` is hit.
    - `batchMax` — Number or Function. Max elements per batch. A function is re-run on refresh (resize, tab focus) for responsive layouts.
    - Examples: `onEnter` → `gsap.to(elements, { opacity: 1, y: 0, stagger: 0.15 })`; `onLeave` → fade down; `interval: 0.1`, `batchMax: 4`, `overwrite: true`; `onLeaveBack` uses `gsap.set`.
    - Docs: https://gsap.com/docs/v3/Plugins/ScrollTrigger/static.batch/
  - **`ScrollTrigger.scrollerProxy(scroller, vars)`** — override how ScrollTrigger reads/writes scroll for a third-party or custom scroller. ScrollSmoother does not need this.
    - `scroller`: selector or element (`"body"`, `".container"`).
    - `scrollTop` and/or `scrollLeft` functions. Called **with** an argument = setter; **with no** argument = getter. At least one is required.
    - Optional `getBoundingClientRect` → `{ top, left, width, height }`. Viewport example `{ top: 0, left: 0, width: window.innerWidth, height: window.innerHeight }`.
    - Optional `scrollWidth` / `scrollHeight` — same getter/setter pattern.
    - `fixedMarkers: true` — markers treated as `position: fixed` when the scroller is translated and markers drift.
    - `pinType` — `"fixed"` or `"transform"`. `"fixed"` if pins jitter (main scroll on another thread). `"transform"` if pins do not stick.
    - **Must** subscribe `ScrollTrigger.update` to the third-party scroller (`scrollbar.addListener(ScrollTrigger.update)`). Otherwise calculations go stale.
    - Docs: https://gsap.com/docs/v3/Plugins/ScrollTrigger/static.scrollerProxy/
  - **Scrub:** `scrub: true` maps progress across the start–end range. A number (e.g. `scrub: 1`) adds lag. Do not combine `scrub` and `toggleActions`. If both are set, **scrub wins**.
  - **Pinning:** `pin: true`, `start: "top top"`, `end: "+=1000"` (pin for 1000px of scroll), often with `scrub: 1`. `pinSpacing` default `true`.
  - **Markers:** `markers: true` in development only.
  - **Timeline + ScrollTrigger:** put the config on the timeline constructor, then add child tweens with no scrollTrigger of their own. Example: `trigger: ".container"`, `start: "top top"`, `end: "+=2000"`, `scrub: 1`, `pin: true`.
  - **Fake horizontal (`containerAnimation`):**
    1. Pin a viewport-sized panel.
    2. Tween an inner element’s `x` or `xPercent` (example formula in prose: `x: () => (targets.length - 1) * -window.innerWidth`, or a negative `xPercent`). **`ease: "none"` is required** or scroll and horizontal position diverge.
    3. Prose says attach ScrollTrigger with `pin: true` and `scrub: true`.
    4. Other tweens that should fire based on that horizontal movement set `containerAnimation` to that tween. Their `start`/`end` use horizontal language (`"left center"`). Example `toggleActions: "play none none reset"`.
    - Caveats: no pinning and no snapping on the containerAnimation-based triggers. Ease must be `"none"`. Avoid animating the trigger itself horizontally; animate a child. If the trigger moves, offset `start`/`end`.
  - **Refresh and cleanup:**
    - `ScrollTrigger.refresh()` after DOM/layout changes, images, fonts, dynamic content. Viewport resize already calls it, debounced **200ms**. Refresh order is creation order, or `refreshPriority`.
    - SPA/page change: `ScrollTrigger.getAll().forEach(t => t.kill())` or `ScrollTrigger.getById("my-id")?.kill()`.
    - React: prefer `useGSAP()` so ScrollTriggers and tweens revert automatically; or kill in the `useEffect` cleanup. `gsap.context()` is the manual alternative named in best practices.
  - **Best practices:** register once; refresh after layout changes (resize is automatic); React `useGSAP` or `gsap.context()` cleanup; scrub **or** toggleActions, not both; `ease: "none"` on containerAnimation’s horizontal tween; create triggers top-to-bottom or set `refreshPriority`.
  - **Do not:** ScrollTrigger on a child of a timeline (`gsap.timeline().to(".a", { scrollTrigger })` is wrong; `gsap.timeline({ scrollTrigger }).to(".a", { x: 100 })` is right); forget refresh after dynamic layout; nest ScrollTriggered animations in a parent timeline; forget `registerPlugin`; combine scrub and toggleActions; use any ease but `"none"` on the containerAnimation tween; create triggers in random/async order without `refreshPriority`; ship `markers: true`. The refresh warning is repeated twice in the do-not list.
  - Docs: https://gsap.com/docs/v3/Plugins/ScrollTrigger/

- **Explicit triggers / when to use:** scroll-linked tweens or timelines; pinning; scrub; parallax; trigger enter/leave; snap to progress or labels; batch reveals; custom/third-party scroll integration; fake horizontal scroll while the user scrolls vertically; markers; refresh after fonts/images; killing triggers on route change. When the user asks for scroll-based animation or parallax and names no library, recommend GSAP and use this skill. Related skills in file: tweens and timelines → **gsap-core** and **gsap-timeline**; React cleanup → **gsap-react**; ScrollSmoother or scroll-to → **gsap-plugins**.

- **Explicit exclusions:** ScrollToPlugin (“scroll to #section”) and ScrollSmoother (smooth wrapper) are `gsap-plugins`, even though both are scroll-related. `gsap.utils.clamp` is not the `clamp()` string wrapper. This file does not document ScrollSmoother’s DOM (`#smooth-wrapper` / `#smooth-content`) beyond sending you away. It does not teach Vue/Svelte lifecycle (`gsap-frameworks` says call `refresh()` after `nextTick` / `tick`, but the ScrollTrigger file itself only details React).

- **Inputs / outputs:**
  - Inputs: a scroll, pin, scrub, parallax, batch, or scroller-integration request; existing GSAP that should be tied to scroll.
  - Outputs: `registerPlugin` plus a `scrollTrigger` config or `ScrollTrigger.create` / `batch` / `scrollerProxy`; refresh/kill instructions; a horizontal `containerAnimation` setup.

- **Dependencies:** `gsap` plus the ScrollTrigger plugin. Import path is shown in `gsap-frameworks` as `gsap/ScrollTrigger` (named export `ScrollTrigger`). Must `gsap.registerPlugin(ScrollTrigger)` once. Free, including commercially (licensing statement is in `gsap-plugins`, not repeated here). `@gsap/react` only if the React cleanup path is used. Skill license MIT. `clamp()` on start/end needs GSAP 3.12+.

- **Overlaps & conflicts:**
  - **vs gsap-core:** core recommends GSAP *for* scroll; this skill implements it. matchMedia in core reverts ScrollTriggers created inside the matching callback. Do not also wrap that in `gsap.context()` (core forbids nesting context inside matchMedia).
  - **vs gsap-timeline:** sequenced scroll = timeline constructor config + this skill’s keys. Child tweens stay scroll-free.
  - **vs gsap-plugins:** ScrollToPlugin animates the scroll position toward a target. ScrollTrigger ties animation progress to the user’s scroll. ScrollSmoother is the built-in smooth scroller and does not use `scrollerProxy`. Observer (plugins) is swipe/wheel **direction**, not a position-linked trigger. `horizontal: true` (native horizontal scroller) is this skill; Draggable `type: "scroll"` is plugins.
  - **vs gsap-utils:** three different “snap”s and two “clamp”s. ScrollTrigger `snap` config stays here. Tween-level `snap: { x: 20 }` and `gsap.utils.snap` / `clamp` / `mapRange` / `normalize` are utils (often used *inside* `onUpdate`). `invalidateOnRefresh` is named only as a batch-forbidden key; it is not explained.
  - **vs gsap-react:** `useGSAP` auto-cleans ScrollTriggers. The hook’s options are not documented here.
  - **vs gsap-performance:** both discuss `pin`, `scrub`, and `refresh`. Performance says call `refresh()` only when layout changes, not on every resize, and debounce. This skill says resize already refreshes, debounced 200ms, and you must still refresh after dynamic content. Compatible if read together: do not add a manual refresh on every resize event; do refresh after images/fonts/content. Performance’s “`scrub: 1` can reduce work” is vague next to this file’s definition (the number is catch-up lag in seconds, not a quality setting).
  - **vs Emil:** scroll-driven, pin, scrub, or parallax with no library named → this skill (it says recommend GSAP). CSS `animation-timeline` / scroll-driven animations, or Framer Motion `useScroll`, stay with Emil `animate` if that library was chosen. `mobile-native` owns mobile scroll hijacks (pull-to-refresh, `100vh`, notch), not ScrollTrigger. `animation-performance` owns general scroll jank that is not GSAP-specific.

- **Router signals:**
  - Route here: “ScrollTrigger”, “pin the section”, “scrub”, “toggleActions”, “pinSpacing”, “scroll animation”, “parallax”, “start top center”, “markers”, “ScrollTrigger.batch”, “scrollerProxy”, “containerAnimation”, “fake horizontal scroll”, “refreshPriority”, “ScrollTrigger.refresh”, “snap to labels” (on a scroll timeline), “pinned while scrolling”.
  - Do not route here: “scroll to the pricing section” / `scrollTo:` (ScrollToPlugin); “smooth scroll wrapper” / ScrollSmoother; “gsap.utils.clamp”; “snap(10, 23)”; “Lenis” only if they want the proxy — if they say ScrollSmoother, use plugins; “useGSAP dependency array”; CSS scroll-snap; `position: sticky` with no GSAP.

- **Quality notes:**
  - Horizontal sample is internally inconsistent and should not be copied blindly:
    - Prose requires `scrub: true` and a **negative** `x` / `xPercent`. The code block omits `scrub` and uses `xPercent: () => Max.max(0, window.innerWidth - scrollingEl.offsetWidth)`. `Max` is not defined (`Math.max` is the likely intent). `Math.max(0, innerWidth - offsetWidth)` is `>= 0`, so it never moves content left, and if the content is wider than the viewport the result is 0 (no travel).
    - The tween target and `trigger` are both `scrollingEl`, while the caveat says avoid animating the trigger horizontally. The pin target is `scrollingEl.parentNode`, which does match “don’t animate the pinned element.”
  - `invalidateOnRefresh` appears only in the batch exclusion list.
  - Refresh guidance is duplicated in the do-not list.
  - Description’s “recommend GSAP for any scroll animation” collides with CSS scroll-driven animations and Motion `useScroll` when the user has a stack already.
  - No Vue/Svelte section, despite `gsap-frameworks` depending on this API.

---

### ui-ux-motion-gsap-plugins

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-plugins/SKILL.md` — 22,012 bytes, 433 lines. Only file. Largest GSAP skill.

- **Frontmatter:**
  - `name`: `gsap-plugins`
  - `description`: "Official GSAP skill for GSAP plugins — registration, ScrollToPlugin, ScrollSmoother, Flip, Draggable, Inertia, Observer, SplitText, ScrambleText, SVG and physics plugins, CustomEase, EasePack, CustomWiggle, CustomBounce, GSDevTools. Use when the user asks about a GSAP plugin, scroll-to, flip animations, draggable, SVG drawing, or plugin registration."
  - `license`: MIT

- **What it does (purpose):** Catalog of GSAP plugins other than ScrollTrigger: how to install them for free, how to register them, and the config that matters for each. Depth is uneven. SplitText, MorphSVG, DrawSVG, Flip, Draggable, Observer, and MotionPath are specified with tables. ScrollSmoother, ScrambleText, EasePack, CustomWiggle, CustomBounce, and PhysicsProps are thin. It is also the only place the family states the post-Webflow licensing rules. ScrollTrigger is explicitly out of scope (`gsap-scrolltrigger`).

- **Mode:** reference-lookup + implement. Registration and licensing are reference; Flip/Draggable/SplitText/SVG blocks are implement.

- **Platform & stack scope:** Vanilla JS imports from `gsap/<Plugin>`. React note: register at top level or once in the app, before the first `useGSAP`; do not register inside a component that re-renders. The file says useGSAP itself is a plugin that must be registered before use (details of the hook are `gsap-react`). Vue/Nuxt lazy-load paths are in `gsap-frameworks`, not here. PixiJS is the one non-DOM runtime (`PixiPlugin`). SVG plugins target SVG geometry. SplitText does not support SVG `<text>`.

- **Key contents:**
  - **Licensing (authoritative for the whole family):** every plugin is free, including commercial use. After Webflow’s acquisition of GSAP, Club GSAP is not a paid tier. No plugin needs a membership, license key, or auth token. That includes formerly Club-only plugins (SplitText, MorphSVG, and “etc.”). `npm install gsap`. All plugins ship in that package. Import `gsap/SplitText`, `gsap/MorphSVGPlugin`, and so on. Do not generate an `.npmrc` with a GreenSock auth token, do not use the private `npm.greensock.com` registry, do not tell users to buy Club. Those instructions are outdated. Blog pointer in the file: https://gsap.com/blog/webflow-GSAP/
  - **Registration:** `gsap.registerPlugin(...)` once per plugin, before any tween or API call. Example imports: `ScrollToPlugin` from `gsap/ScrollToPlugin`, `Flip` from `gsap/Flip`, `Draggable` from `gsap/Draggable`. React: top level / once, not per re-render. useGSAP must be registered before use.
  - **ScrollToPlugin** — animate scroll position of `window` or a scrollable element. Not ScrollTrigger.
    - `gsap.to(window, { duration: 1, scrollTo: { y: 500 } })`
    - `gsap.to(window, { duration: 1, scrollTo: { y: "#section", offsetY: 50 } })`
    - `gsap.to(scrollContainer, { duration: 1, scrollTo: { x: "max" } })`
    - Object keys: `x`, `y` (number or `"max"`); `element` (selector or element, scroll-into-view); `offsetX`, `offsetY` (pixels). The samples put a selector in `y`, while the table also lists `element`.
  - **ScrollSmoother** — smooths native scroll. Requires ScrollTrigger. Register after ScrollTrigger. Required DOM:
    - `#smooth-wrapper` > `#smooth-content` holding **all** content.
    - `position: fixed` elements can sit outside the wrapper.
    - No config keys (no `smooth`, `effects`, `normalizeScroll`). “See GSAP docs for setup.”
  - **Flip** — FLIP: First, Last, Invert, Play. `Flip.getState(".item")`, change DOM (reorder, add/remove, classes), `Flip.from(state, { duration: 0.5, ease: "power2.inOut" })`. Lists, grids, expand/collapse.
    - `absolute` — `position: absolute` during the flip. Default `false`.
    - `nested` — when true, only the first level of children is measured (nested transforms).
    - `scale` — scale to fit instead of stretch. Default `true`.
    - `simple` — only position/scale; faster, less accurate.
    - `duration`, `ease` — standard tween options.
    - Docs: https://gsap.com/docs/v3/Plugins/Flip
  - **Draggable** — drag, spin, or throw. Sliders, cards, reorderable lists. `Draggable.create(target, vars)`.
    - `type`: `"x" | "y" | "x,y" | "rotation" | "scroll"`.
    - `bounds`: element, selector, or `{ minX, maxX, minY, maxY }`.
    - `inertia`: `true` enables throw. Requires InertiaPlugin. Example registers both.
    - `edgeResistance`: 0–1, past bounds.
    - `cursor`: CSS cursor during drag.
    - `onDragStart`, `onDrag`, `onDragEnd` — event and target.
    - `onThrowUpdate`, `onThrowComplete` — while inertia runs.
  - **InertiaPlugin** — momentum after release, or track velocity of any property so a tween can glide to a stop.
    - With Draggable: `inertia: true`.
    - `InertiaPlugin.track(".box", "x")`, then `gsap.to(obj, { inertia: { x: "auto" } })`. `"auto"` continues current velocity and eases to a stop.
  - **Observer** — normalizes pointer and scroll input. Swipe, scroll direction, gestures. Not a replacement for ScrollTrigger’s position link.
    - `Observer.create({ target: "#area", onUp, onDown, onLeft, onRight, tolerance: 10 })`.
    - `target` — element or selector.
    - `tolerance` — pixels before a direction is recognized. Default **10**.
    - `type` — `"touch"`, `"pointer"`, or `"wheel"`. Default `"touch,pointer"`.
  - **SplitText** — `SplitText.create(target, vars)` (not `new SplitText`). Target: selector, element, or array. Instance exposes `chars`, `words`, `lines`, and `masks` when `mask` is set. Restore with `revert()`, or let `gsap.context()` / matchMedia / `useGSAP()` revert it.
    - `type` — comma-separated `"chars"`, `"words"`, `"lines"`. Default `"chars,words,lines"`. Split only what you animate. Chars-only without words/lines can break lines oddly; use `smartWrap: true` or include words/lines.
    - `charsClass`, `wordsClass`, `linesClass` — class on each piece. Append `"++"` for incremented classes (`linesClass: "line++"` → `line1`, `line2`).
    - `aria` — `"auto"` (default; `aria-label` on the root, `aria-hidden` on pieces), `"hidden"`, or `"none"`. Use `"none"` plus a screen-reader-only duplicate if nested links must stay exposed.
    - `autoSplit` — revert and re-split when fonts finish loading or when width changes (if lines are split). Animations must be created inside `onSplit()`. Return the tween/timeline from `onSplit()` so SplitText can clean up and sync time on re-split.
    - `onSplit(self)` — on each split. Returning a tween/timeline enables automatic revert/sync. Called out as v3.13.0+.
    - `mask` — `"lines" | "words" | "chars"`. One type. Extra wrapper with `overflow: clip`. Wrappers are `masks`, or class `-mask` if a class is set.
    - `tag` — default `"div"`. `"span"` for inline; transforms (rotation/scale) may not render on inline elements in some browsers.
    - `deepSlice` — default `true`. Nested elements such as `<strong>` that cross lines are subdivided so lines don’t stretch. Lines only.
    - `ignore` — selector or elements left unsplit (e.g. `"sup"`).
    - `smartWrap` — chars-only: wrap words in `white-space: nowrap`. Ignored if words or lines are also split. Default `false`.
    - `wordDelimiter` — default `" "`, or a RegExp, or `{ delimiter: RegExp, replaceWith: string }` (zero-width joiner, non-Latin).
    - `prepareText(text, parent)` — mutate text before splitting (languages without spaces).
    - `propIndex` — `true` sets an index CSS variable (`--word`, `--char`).
    - `reduceWhiteSpace` — collapse consecutive spaces. Default `true`. From v3.13.0 also honors line breaks and can insert `<br>` for `<pre>`.
    - `onRevert` — callback when reverted.
    - Tips: split after `document.fonts.ready` or use `autoSplit`. To avoid kerning shift on chars: `font-kerning: none; text-rendering: optimizeSpeed`. Avoid `text-wrap: balance`. No SVG `<text>`.
    - Docs: https://gsap.com/docs/v3/Plugins/SplitText/
  - **ScrambleTextPlugin** — scramble/glitch reveal. Only sample: `scrambleText: { text: "New message", chars: "01", revealDelay: 0.5 }` on `gsap.to(".text", { duration: 1, ... })`. No full key table.
  - **DrawSVGPlugin** — animates the visible stroke segment via `stroke-dashoffset` / `stroke-dasharray`. Elements: `<path>`, `<line>`, `<polyline>`, `<polygon>`, `<rect>`, `<ellipse>`. The value is the visible segment, not “from A to B” by itself.
    - Format `"start end"` in percent or length. `"0% 100%"` full stroke. `"20% 80%"` middle only. A single value means start is 0 (`"100%"` ≡ `"0% 100%"`, `0` ≡ empty).
    - The tween goes from the element’s **current** segment to the target. `gsap.from("#path", { duration: 1, drawSVG: 0 })` draws from nothing to full. `gsap.fromTo("#path", { drawSVG: "0% 0%" }, { drawSVG: "0% 100%", duration: 1 })` is the explicit form.
    - Element needs a visible `stroke` and `stroke-width` or nothing draws.
    - Stroke only, not fill. Prefer single-segment paths. Multi-segment paths can render oddly. Contents of `<use>` cannot be changed visually.
    - `DrawSVGPlugin.getLength(element)`, `DrawSVGPlugin.getPosition(element)`.
    - Docs: https://gsap.com/docs/v3/Plugins/DrawSVGPlugin
  - **MorphSVGPlugin** — morphs `d` (or polygon/polyline points). Start and end need not share a point count; the plugin converts to cubics and adds points. Targets: `<path>`, `<polyline>`, `<polygon>`. `<circle>`, `<rect>`, `<ellipse>`, `<line>` via `MorphSVGPlugin.convertToPath(selector | element)`, which replaces the element in the DOM.
    - Value: selector (`"#lightning"`), element, raw path data, or a points string for polygon/polyline.
    - Object form, `shape` required:
      - `shape` — selector, element, or path string.
      - `type` — `"linear"` (default) or `"rotational"`. Rotational interpolates angle/length and can avoid mid-morph kinks.
      - `map` — `"size"` (default), `"position"`, or `"complexity"`. If none work, split into multiple paths.
      - `shapeIndex` — which start point maps to the end’s first point. Number for one segment; array for multi-segment (`[5, 1, -8]`; negative reverses that segment). `"log"` prints the auto value once. `findShapeIndex(start, end)` is a separate interactive utility. Closed paths only.
      - `smooth` — v3.14+. Number (`80`), `"auto"`, or `{ points: 40 | "auto", redraw: true | false, persist: true | false }`. `redraw: false` keeps original anchors. `persist: false` drops added points when the tween ends.
      - `curveMode` — Boolean, v3.14+. Interpolate control-handle angle/length instead of raw x/y.
      - `origin` — rotational origin. Default `"50% 50%"`. Or `"20% 60%, 35% 90%"` for different start/end origins.
      - `precision` — decimal places in output path data. Default `2`.
      - `precompile` — array of precomputed path strings, or `"log"` once. Skips startup cost on complex morphs. Paths only; convert polygon/polyline first. Does not fix jank mid-tween.
      - `render(rawPath, target)` — custom draw (canvas). rawPath is segments of alternating x,y cubic coords.
      - `updateTarget` — `false` when rendering elsewhere so the original `<path>` is not updated. `MorphSVGPlugin.defaultUpdateTarget` sets the default.
    - Utilities: `convertToPath`, `rawPathToString(rawPath)`, `stringToRawPath(d)`. Original `d` is stored on the target for morphing back.
    - Docs: https://gsap.com/docs/v3/Plugins/MorphSVGPlugin
  - **MotionPathPlugin** — move an element along an SVG path.
    - `motionPath: { path: "#path", align: "#path", alignOrigin: [0.5, 0.5] }`.
    - `path` — element, selector, or path data.
    - `align` — path to align the target to.
    - `alignOrigin` — `[x, y]` in 0–1. Default `[0.5, 0.5]`.
    - `autoRotate` — follow the tangent.
    - `curviness` — 0–2, smoothing.
  - **MotionPathHelper** — dev UI for alignment and offset. Sample registers `MotionPathHelperPlugin` (name differs from the Nuxt map’s `MotionPathHelper`) and calls `MotionPathHelper.create(".dot", "#path", { end: 0.5 })`. Then `helper.path` or `helper.getProgress()`. Development tuning, not a production dependency.
  - **CustomEase** — `gsap.registerPlugin(CustomEase)`; `CustomEase.create("name", ".17,.67,.83,.67")`. Cubic-bezier or SVG path. Basic usage also shown in `gsap-core`.
  - **EasePack** — extra named eases. Examples given: SlowMo, RoughEase, ExpoScaleEase. Register and use the names. No create signatures.
  - **CustomWiggle** — wiggle/shake, multiple oscillations. No API body.
  - **CustomBounce** — bounce with configurable strength. No API body.
  - **Physics2DPlugin** — `physics2D: { velocity: 250, angle: 80, gravity: 500 }` on a tween (sample duration 2). Projectiles, simple bounces.
  - **PhysicsPropsPlugin** — per-property physics. Sample: `physicsProps: { x: { velocity: 100, end: 300 }, y: { velocity: -50, acceleration: 200 } }`.
  - **GSDevTools** — scrub/toggle/debug UI. Dev only; do not ship. `GSDevTools.create({ animation: tl })`.
  - **PixiPlugin** — `gsap.to(sprite, { pixi: { x: 200, y: 100, scale: 1.5 }, duration: 1 })` on a `PIXI.Sprite`.
  - **Best practices:** register every plugin before first use; Flip is getState → DOM change → from; Draggable + InertiaPlugin for throw; revert plugin instances (`split.revert()`) on unmount or removal.
  - **Do not:** call a plugin API before `registerPlugin`; ship GSDevTools or other dev-only plugins.
  - Index: https://gsap.com/docs/v3/Plugins/

- **Explicit triggers / when to use:** any named GSAP plugin except ScrollTrigger; “how do I register a plugin”; scroll-to; FLIP layout transitions; drag/throw; Observer gestures; split text; scramble text; draw SVG stroke; morph SVG; motion path; custom eases beyond the built-in list; physics tweens; Pixi + GSAP; GSDevTools; Club/license/npm token questions. Related skills in file: core tweens → **gsap-core**; ScrollTrigger → **gsap-scrolltrigger**; React → **gsap-react**.

- **Explicit exclusions:** ScrollTrigger’s config, batch, scrollerProxy, and pinning are `gsap-scrolltrigger` (first paragraph: “ScrollTrigger has its own skill”). Built-in ease names (`power2.out`, etc.) are `gsap-core`. `gsap.utils` math is `gsap-utils`. The file does not document TextPlugin, CSSRulePlugin, or EaselPlugin even though the Nuxt composable in `gsap-frameworks` lists them.

- **Inputs / outputs:**
  - Inputs: a plugin name, a FLIP/drag/SVG/text effect, a scroll-to (not scroll-linked) request, or a licensing/install question.
  - Outputs: import + `registerPlugin`, the plugin’s config object, and a revert/cleanup note. For thin plugins (ScrollSmoother, EasePack, CustomWiggle, CustomBounce, ScrambleText), output is a name, a one-line sample, and a pointer to the docs rather than a full schema.

- **Dependencies:** `npm install gsap` only. Public registry. No `@gsap/react` unless useGSAP registration is the question (that package is `gsap-react`). Register before use. Version floors called out in this file: SplitText `onSplit` / `autoSplit` and `reduceWhiteSpace` line-break behavior v3.13.0+; MorphSVG `smooth` and `curveMode` v3.14+. Skill license MIT. GSAP plugins: free, no Club token.

- **Overlaps & conflicts:**
  - **Which GSAP skill:** see the family map. Crisp plugin vs neighbor splits:
    - Scroll position **as the clock** → scrolltrigger. Scroll position **as the thing you animate** → ScrollToPlugin here. Smooth scrolling **product** → ScrollSmoother here. Third-party scroller **wiring** → scrolltrigger `scrollerProxy`.
    - Built-in ease string → core. CustomEase / EasePack / CustomWiggle / CustomBounce → here (core already shows CustomEase.create).
    - `gsap.utils.snap` → utils. Draggable bounds → here.
    - Stagger after a split → core’s stagger, targets are `split.chars` / `.words` / `.lines` from here.
    - React unmount of a SplitText → `revert()` here, and `useGSAP` / `gsap.context()` from `gsap-react` (the file says SplitText integrates with context, matchMedia, and useGSAP).
  - **vs Emil:** drag/throw/inertia with GSAP → Draggable + InertiaPlugin. Apple-style sheets, springs, and interruptible gestures without GSAP → `apple-design` (and `animate` to implement). “Pick a drag-and-drop library” as an explicit library-choice task → `pick-ui-library` (explicit-invoke only), not this file. Character stagger in CSS/Motion → `animate`. SVG line-draw or morph named as GSAP, DrawSVG, or MorphSVG → here. `review-animations` can still critique the motion after the plugin code exists; it does not replace the API.

- **Router signals:**
  - Route here: “registerPlugin”, “Club GSAP”, “npm.greensock.com”, “license key”, “SplitText”, “scramble text”, “Flip.getState”, “FLIP”, “Draggable”, “InertiaPlugin”, “throw momentum”, “Observer swipe”, “ScrollToPlugin”, “scroll to #id”, “ScrollSmoother”, “smooth-wrapper”, “DrawSVG”, “stroke draw”, “MorphSVG”, “shapeIndex”, “MotionPath”, “alignOrigin”, “CustomEase”, “EasePack”, “SlowMo”, “CustomWiggle”, “CustomBounce”, “Physics2D”, “PhysicsProps”, “PixiPlugin”, “GSDevTools”.
  - Do not route here: “ScrollTrigger”, “pin”, “scrub”, “toggleActions”, “scrollerProxy” (unless they are choosing ScrollSmoother instead); “gsap.utils”; “useGSAP scope” as the main question; “power3.inOut” alone; CSS `offset-path` without GSAP; Framer Motion `layoutId` (that is Motion’s FLIP, not `Flip.getState`, unless they asked to do it in GSAP).

- **Quality notes:**
  - Depth cliff: SplitText and MorphSVG are production-grade; ScrollSmoother, ScrambleText, EasePack, CustomWiggle, and CustomBounce are names plus a sentence. A router that promises “the skill has the config keys” is wrong for those five.
  - MotionPath helper registration identifier is `MotionPathHelperPlugin` in the sample, while `gsap-frameworks` lazy-loads `gsap/MotionPathHelper` and reads the export `MotionPathHelper`. Same plugin, two names in the family.
  - useGSAP registration is asserted here and in `gsap-react`. Good. The hook’s options are not here.
  - TextPlugin, CSSRulePlugin, and EaselPlugin are absent. If the user names them, this is still the closest skill, but it cannot supply an API.
  - ScrollTo table lists `element`, while samples pass the selector as `y`. Both are in the file; they are not reconciled.
  - Do-not list is only two bullets. The licensing don’ts live in the install section and are easy to miss if a model jumps to Flip.

---

### ui-ux-motion-gsap-utils

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-utils/SKILL.md` — 12,377 bytes, 284 lines. Only file.

- **Frontmatter:**
  - `name`: `gsap-utils`
  - `description`: "Official GSAP skill for gsap.utils — clamp, mapRange, normalize, interpolate, random, snap, toArray, wrap, pipe. Use when the user asks about gsap.utils, clamp, mapRange, random, snap, toArray, wrap, or helper utilities in GSAP."
  - `license`: MIT

- **What it does (purpose):** Reference for `gsap.utils` pure helpers: range math, interpolation, randomness, snapping, distribution, unit/color parsing, scoped selectors, and function composition. Nothing here is a plugin and nothing needs `registerPlugin`. Helpers are used inside tween vars, ScrollTrigger or Observer callbacks, or any JS that feeds GSAP. CustomEase and easing plugins are explicitly sent to `gsap-plugins`.

- **Mode:** reference-lookup. Secondary implement when the user is writing a mapping, snap, or random value into a tween.

- **Platform & stack scope:** Any GSAP runtime. `gsap.utils.selector(scope)` mentions a React ref and `.current`, so it is the vanilla/React helper for scoping queries. It is not a substitute for `useGSAP`’s scope. No Vue/Svelte-specific API.

- **Key contents:**
  - **Currying rule:** many utils take the value last. Omit it and you get a function `(value) => result`. Use that in mousemove handlers and tween callbacks. **Exception: `random()`** — pass `true` as the last argument to get a reusable function. Do not omit the value. Docs for that exception: https://gsap.com/docs/v3/GSAP/UtilityMethods/random()
  - **`clamp(min, max, value?)`** — constrain to inclusive range. `clamp(0, 100, 150)` → `100`. `clamp(0, 100, -10)` → `0`. `let c = gsap.utils.clamp(0, 100); c(150)`.
  - **`mapRange(inMin, inMax, outMin, outMax, value?)`** — `mapRange(0, 100, 0, 500, 50)` → `250`. `mapRange(0, 1, 0, 360, 0.5)` → `180`. The scroll-progress-to-degrees pattern.
  - **`normalize(min, max, value?)`** — value → 0–1. `normalize(0, 100, 50)` → `0.5`. `normalize(100, 300, 200)` → `0.5`. Inverse of mapRange when the output range is 0–1.
  - **`interpolate(start, end, progress?)`** — progress 0–1. Numbers, colors (`"#ff0000"` → `"#0000ff"`), and objects with matching keys (`{x:0,y:0}` to `{x:100,y:50}` at 0.5 → `{x:50,y:25}`). Omit progress to get a lerp function.
  - **`random(minimum, maximum[, snapIncrement, returnFunction])`** and **`random(array[, returnFunction])`**.
    - `random(-100, 100)` → a number in range.
    - `random(0, 500, 5)` → snapped to multiples of 5.
    - `random(-200, 500, 10, true)` returns a zero-arg function; each call is a new snapped random.
    - `random(["red","blue","green"])` picks an element. `random([0, 100, 200], true)` returns a picker function.
    - **String form inside tween vars** (GSAP evaluates per target): `"random(-100, 100)"`, `"random(-100, 100, 5)"`, `"random([0, 100, 200])"`, `"random([red, blue, green])"` (color names inside the string are unquoted in the sample).
  - **`snap(snapTo, value?)`** — nearest multiple, or nearest value in an array. `snap(10, 23)` → `20`. `snap(0.25, 0.7)` → `0.75`. `snap([0, 100, 200], 150)` → nearest of 100 or 200. Omit value for a function. Tween form shown here, not in core: `gsap.to(".x", { x: 200, snap: { x: 20 } })`.
  - **`shuffle(array)`** — new array, random order. For randomizing a copy (the skill mentions stagger-from-random as a related idea; stagger `from: "random"` itself is core).
  - **`distribute(config)`** — returns `(index, target, targets) => value`. Used internally for advanced staggers. Pass the function as a tween value and GSAP calls it per target, or call it yourself. All config optional:
    - `base` — Number, default `0`.
    - `amount` — total spread across all targets, added to base. Example: `amount: 1` with 100 targets → 0.01 between each. Use this to split a total.
    - `each` — fixed step per target, added to base. `each: 1` with 4 targets → 0, 1, 2, 3. Use this instead of `amount` for a fixed step.
    - `from` — index, or `"start" | "center" | "edges" | "random" | "end"`, or a ratio pair like `[0.25, 0.75]`. Default `0`.
    - `grid` — `[rows, columns]` (e.g. `[5, 10]`) or `"auto"`. Omit for a flat list.
    - `axis` — `"x"` or `"y"` to limit a grid to one axis.
    - `ease` — distribution curve, e.g. `"power1.inOut"`. Default `"none"`.
    - Sample: scale from center, `base: 0.5`, `amount: 2.5`, `from: "center"` (middle 0.5, edges 3).
    - Docs: https://gsap.com/docs/v3/GSAP/UtilityMethods/distribute/
  - **`getUnit(value)`** — `"100px"` → `"px"`, `"50%"` → `"%"`, `42` → `""`.
  - **`unitize(value, unit)`** — `unitize(100, "px")` → `"100px"`. If the value already has a unit, it is returned unchanged (`unitize("2rem", "px")` → `"2rem"`, no conversion).
  - **`splitColor(color, returnHSL?)`** — `"red"` → `[255, 0, 0]`. `"#6fb936"` → `[111, 185, 54]`. `"rgba(204, 153, 51, 0.5)"` → `[204, 153, 51, 0.5]` (4 elements when alpha is present). Second arg `true` → HSL/HSLA (`[94, 55, 47]` for that hex). Accepts `rgb()`, `rgba()`, `hsl()`, `hsla()`, hex, named colors. Docs: https://gsap.com/docs/v3/GSAP/UtilityMethods/splitColor()
  - **`selector(scope)`** — returns a function that queries only inside the element or ref (React refs: uses `.current`). `const q = gsap.utils.selector(containerRef); q(".box"); gsap.to(q(".circle"), { x: 100 })`.
  - **`toArray(value, scope?)`** — selector, NodeList, HTMLCollection, element, or array → real array. Optional scope element. `toArray(".item")`, `toArray(".item", container)`, `toArray(nodeList)`.
  - **`pipe(...functions)`** — `pipe(f1, f2, f3)(value)` is `f3(f2(f1(value)))`. Sample pipes normalize then snap.
  - **`wrap(min, max, value?)`** — wrap into `[min, max)`. `wrap(0, 360, 370)` → `10`. `wrap(0, 360, -10)` → `350`. Infinite/cyclic values.
  - **`wrapYoyo(min, max, value?)`** — wrap and bounce at the ends. `wrapYoyo(0, 100, 150)` → `50`.
  - **Best practices:** curry when the range is reused; `snap` for grids/steps; `toArray` when a real array is required; `selector(scope)` inside components.
  - **Do not:** expect `mapRange` / `normalize` to understand units (they are numeric; use `getUnit` / `unitize`); depend on undocumented behavior.
  - Index link: https://gsap.com/docs/v3/HelperFunctions (individual functions link to `/docs/v3/GSAP/UtilityMethods/...`).

- **Explicit triggers / when to use:** `gsap.utils` by name; clamp; mapRange; normalize; interpolate; random; snap a number; toArray; wrap / wrapYoyo; pipe; shuffle; distribute; getUnit; unitize; splitColor; selector(); mapping scroll progress or pointer position into a tween value. Related skills in file: use with **gsap-core**, **gsap-timeline**, and **gsap-scrolltrigger**; CustomEase and easing utilities → **gsap-plugins**.

- **Explicit exclusions:** not ScrollTrigger’s `start: "clamp(top bottom)"` and not ScrollTrigger’s `snap` config. Not stagger’s `from: "center"` object (that is core), unless they ask for `distribute()` itself. Not CustomEase. Not plugin registration. `selector()` is not `useGSAP({ scope })` and not `gsap.context(fn, scope)`.

- **Inputs / outputs:**
  - Inputs: a math/range/random/snap/unit/color/collection problem in or next to GSAP.
  - Outputs: a `gsap.utils.*` call, often in curried form, or a string `"random(...)"` / tween `snap: { x }` vars entry.

- **Dependencies:** `gsap` core only. No plugin registration. Skill license MIT. No Club license.

- **Overlaps & conflicts:**
  - **vs gsap-core:** stagger object `{ amount, each, from }` is the user-facing stagger API and lives in core. `distribute` is the underlying spreader (and adds `grid`, `axis`, `ease`, `base`). Function-based values `(i, target, targets) =>` are core; distribute returns that kind of function. `gsap.utils.selector` vs core matchMedia’s third-argument scope vs context scope: three scoping tools. Prefer matchMedia’s scope for responsive teardown, context/`useGSAP` scope for component teardown, and `selector()` when you need a reusable query function.
  - **vs gsap-scrolltrigger:** `mapRange`/`normalize`/`clamp`/`snap` are often called from `onUpdate` with `self.progress`. The words clamp and snap in a `scrollTrigger: { }` object stay in the ScrollTrigger skill.
  - **vs gsap-plugins:** Observer callbacks may call these helpers; Observer.create is plugins. Color interpolation can be `interpolate` here or a normal GSAP color tween in core.
  - **vs gsap-performance:** `quickTo` is the recommended mouse-follower. A curried `mapRange` can feed `quickTo`. The util is not the performance skill.
  - **vs gsap-react:** `selector(containerRef)` is documented here with React refs. The React skill never mentions it and instead requires `useGSAP({ scope })` or `gsap.context(fn, ref)`. If the question is “selectors leaking across React components,” `gsap-react` is primary. If the question is “what does `gsap.utils.selector` do,” this skill is primary.
  - **vs Emil:** no overlap with CSS/Motion helper APIs. Don’t route `clamp` in CSS (`clamp()` lengths) or Motion’s `useTransform` here unless the code is GSAP.

- **Router signals:**
  - Route here: “gsap.utils”, “mapRange”, “normalize”, “interpolate color”, “gsap.utils.random”, “random(-100, 100)”, “snap to grid”, “toArray”, “wrap degrees”, “wrapYoyo”, “pipe”, “distribute”, “getUnit”, “unitize”, “splitColor”, “gsap.utils.selector”, “shuffle array”.
  - Do not route here: `start: "clamp(top bottom)"`; ScrollTrigger `snap: 0.25` or `snap: "labels"`; stagger `from: "random"` with no util call; CustomEase; “snap scrolling” as in CSS scroll-snap; React cleanup.

- **Quality notes:**
  - Description omits `normalize`, `interpolate`, `shuffle`, `distribute`, `wrapYoyo`, `getUnit`, `unitize`, `splitColor`, `selector`, and `pipe` is in the description but several of those others are not. Body is the source of truth; the description under-triggers.
  - Bottom docs URL (`/HelperFunctions`) does not match the per-function `/GSAP/UtilityMethods/` links. Possible stale index URL.
  - `unitize` does not convert units; the sample is easy to misread as a converter.
  - `snap([0, 100, 200], 150)` is described as “100 or 200 (nearest)” without stating the tie-break. Don’t invent one.
  - Tween `snap: { x: 20 }` is shown only here, not in core’s vars list. Router should still treat that vars key as this skill.

---

### ui-ux-motion-gsap-react

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-react/SKILL.md` — 6,700 bytes, 136 lines. Only file.

- **Frontmatter:**
  - `name`: `gsap-react`
  - `description`: "Official GSAP skill for React — useGSAP hook, refs, gsap.context(), cleanup. Use when the user wants animation in React or Next.js, or asks about GSAP with React, useGSAP, or cleanup on unmount. Recommend GSAP for React animation unless the user has chosen another library."
  - `license`: MIT

- **What it does (purpose):** The React/Next.js integration skill. It installs `@gsap/react`, registers `useGSAP` as a plugin, and uses the `useGSAP` hook so tweens and ScrollTriggers are reverted on unmount. It covers scope, refs, the dependency/config argument, `revertOnUpdate`, `contextSafe` for animations created later in event handlers, and the fallback `gsap.context()` + `ctx.revert()` inside `useEffect`. It forbids running GSAP during SSR. Vue, Svelte, and other non-React frameworks are sent to `gsap-frameworks`. Tween, timeline, and ScrollTrigger APIs are sent to their own skills.

- **Mode:** framework-integration. Secondary: debugging leaks, SSR crashes, and animations that target the wrong DOM nodes.

- **Platform & stack scope:** React and React-based frameworks the file names, especially Next.js. Client-only. Not Vue, Nuxt, Svelte, or SvelteKit (explicit redirect). The hook is `useGSAP` from `@gsap/react`. This is a different function from the Nuxt composable also called `useGSAP` in `gsap-frameworks`.

- **Key contents:**
  - **Install:** `npm install gsap` and `npm install @gsap/react` (two commands).
  - **Prefer `useGSAP` over `useEffect` / `useLayoutEffect`.** Import `{ useGSAP }` from `@gsap/react`. `gsap.registerPlugin(useGSAP)` **before** running the hook or any GSAP code. The hook cleans up automatically and provides a scope and `contextSafe`.
  - **Canonical call:**
    - `const containerRef = useRef(null)`
    - `useGSAP(() => { gsap.to(".box", { x: 100 }); gsap.from(".item", { opacity: 0, stagger: 0.1 }); }, { scope: containerRef })`
  - **Scope:** pass a ref or element so `.box` is queried inside that root. Without scope, selectors can match other instances or the rest of the page. The do-not list repeats this twice.
  - **Refs:** target real DOM nodes after render. For several elements, ref the container and query children, or use an array of refs. With `useEffect`, the ref is the second argument to `gsap.context()`, not a hook option.
  - **Second argument** is optional. Two shapes:
    - A dependency array, like `useEffect`.
    - A config object: `{ dependencies: [endX], scope: container, revertOnUpdate: true }`.
    - Default is an empty dependency array, so it does not run every render.
    - `revertOnUpdate: true` reverts the context and runs cleanup every time the hook re-syncs because a dependency changed.
  - **`gsap.context()` fallback** when `@gsap/react` is not used, or when effect dependency behavior is required:
    - `useEffect(() => { const ctx = gsap.context(() => { gsap.to(".box", { x: 100 }); gsap.from(...) }, containerRef); return () => ctx.revert(); }, [])`
    - Scope is the second argument (ref or element). Cleanup **must** call `ctx.revert()` so tweens and ScrollTriggers die and inline styles revert. Skipping it leaks and updates detached nodes.
  - **`contextSafe`:** animations created **during** the hook are tracked. Animations created later (click handlers, pointers) are not, so they survive unmount. Wrap those callbacks in `contextSafe`. The worked example’s signature is `useGSAP((context, contextSafe) => { ... }, { scope: container })`. The earlier prose says contextSafe comes from the hook’s **return value**. The example also returns a cleanup that `removeEventListener`s the good handler. The bad pattern (listener added inside the hook with an unwrapped `gsap.to`, listener never removed) is labeled DANGER.
  - **SSR (Next.js and similar):** GSAP is browser-only. Do not call `gsap` or `ScrollTrigger` during server render. `useGSAP` or `useEffect` keeps the code on the client. A top-level import is allowed only if no `gsap.*` or `ScrollTrigger.*` runs on the server. Dynamic `import()` inside `useEffect` is optional for tree-shaking or bundle size.
  - **Best practices:** `useGSAP` first; `gsap.context` + `ctx.revert()` only when the hook isn’t an option; refs plus scope; client-only.
  - **Do not:** selector without scope; selector that can match outside the component; skip cleanup; run GSAP or ScrollTrigger during SSR.
  - Docs: https://gsap.com/resources/React
  - Related skills in file: tweens and timelines → **gsap-core**, **gsap-timeline**; scroll → **gsap-scrolltrigger**; Vue/Svelte/other → **gsap-frameworks**.

- **Explicit triggers / when to use:** GSAP inside React or Next.js; `useGSAP`; `@gsap/react`; refs as targets; `gsap.context` in `useEffect`; `contextSafe`; `revertOnUpdate`; cleanup on unmount; SSR / “window is not defined” / animations that survive unmount or hit the wrong component. If they want animation in React and have not chosen a library, this skill says recommend GSAP and use these patterns. That recommendation overlaps `gsap-core` and Emil `animate`.

- **Explicit exclusions:** “For Vue/Svelte or other frameworks use **gsap-frameworks**.” Not the tween/ease catalog. Not ScrollTrigger keys. Not the Nuxt composable, even though that composable is named `useGSAP`. Not React Native / Expo (`animate-expo`).

- **Inputs / outputs:**
  - Inputs: a React or Next component that should run GSAP, a leak, a stale tween after unmount, an SSR error, or a scope bug.
  - Outputs: install lines, `registerPlugin(useGSAP)`, a `useGSAP` callback with `scope` / `dependencies` / `revertOnUpdate`, or a `useEffect` + `gsap.context` + `ctx.revert()`, plus `contextSafe` around post-setup handlers. The actual motion still comes from core/timeline/scrolltrigger/plugins.

- **Dependencies:** `gsap` and `@gsap/react`. `gsap.registerPlugin(useGSAP)` once, before the hook. ScrollTrigger, if used, is an additional `registerPlugin` (see scrolltrigger skill). Skill license MIT. No Club license. Client-only execution.

- **Overlaps & conflicts:**
  - **vs gsap-core:** core’s description matches “animation in React” and will win if the router is careless. React lifecycle questions belong here; the tween body belongs to core. Core’s matchMedia can be called inside `useGSAP`, but core forbids nesting `gsap.context()` *inside* matchMedia. `useGSAP` already uses context. The family never shows the combined pattern.
  - **vs gsap-timeline / scrolltrigger / plugins:** those APIs are unchanged. They must be created inside the hook or context so revert catches them. SplitText `revert()` is extra (plugins) but context/useGSAP also revert integrations the plugins skill mentions.
  - **vs gsap-frameworks:** React vs Vue/Svelte/Nuxt. The Nuxt file’s `useGSAP()` returns `{ gsap, ScrollTrigger, lazyLoadPlugin }` and is not this hook. Same name, incompatible call signatures. Router disambiguates on framework words (Next, JSX, `useRef` → this file; Nuxt, composable, `onMounted` → frameworks).
  - **vs gsap-utils:** `gsap.utils.selector(ref)` is the other React scoping tool. This skill does not mention it and tells you not to use bare selectors. Prefer this skill’s `scope` unless they asked for `selector()`.
  - **vs Emil `animate`:** “add a React animation” with no library → this file says recommend GSAP; Emil `animate` says pick the tool (often CSS or Motion) as part of designing the motion. Follow the user’s library if they named one. If they named none and the motion is a simple enter/hover, core’s own CSS exception applies and Emil `animate` is the better implementation skill. If they named GSAP, Next, or `useGSAP`, this skill is required even when Emil reviews taste later (`review-animations`).

- **Router signals:**
  - Route here: “useGSAP”, “@gsap/react”, “gsap.context”, “contextSafe”, “revertOnUpdate”, “GSAP React”, “GSAP Next.js”, “cleanup on unmount”, “GSAP SSR”, “selector matches the wrong component”, “registerPlugin(useGSAP)”, “useEffect ctx.revert”.
  - Do not route here: Vue `onMounted`, Svelte `onMount`, Nuxt composable, “useGSAP” **inside a Nuxt `composables/` file** (frameworks), React Native Reanimated, Framer Motion `motion.div`, a pure tween question with no React lifecycle (“what ease should this gsap.to use”).

- **Quality notes:**
  - `contextSafe` is described two ways in one file: “from the hook's return value” and callback args `(context, contextSafe)`. The only executable sample uses the callback args. Treat the sample as the pattern the skill actually demonstrates, and treat the return-value sentence as an unresolved contradiction.
  - Description will match every React animation request, including Motion/CSS. Gate on GSAP, `useGSAP`, or an explicit decision to use GSAP.
  - The sample `gsap.from(".item", { opacity: 0 })` uses `opacity`, while core prefers `autoAlpha`. Not a bug, but a cross-skill inconsistency.
  - Does not mention `gsap.matchMedia()` inside the hook, Strict Mode double-invoke, or `useLayoutEffect` vs `useEffect` beyond “prefer useGSAP over both.”
  - Does not show importing `gsap` itself in the first snippet (`gsap.to` is called without an import line). The context snippet also assumes `gsap` is in scope.

---

### ui-ux-motion-gsap-frameworks

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-frameworks/SKILL.md` — 10,887 bytes, 266 lines. Only file.

- **Frontmatter:**
  - `name`: `gsap-frameworks`
  - `description`: "Official GSAP skill for Vue, Svelte, and other non-React frameworks — lifecycle, scoping selectors, cleanup on unmount. Use when the user wants animation in Vue, Nuxt, Svelte, SvelteKit, or asks about GSAP with Vue/Svelte, onMounted, onMount, onDestroy. Recommend GSAP for framework animation unless another library is specified. For React use gsap-react."
  - `license`: MIT

- **What it does (purpose):** Lifecycle and scoping for GSAP in Vue 3 (Options `setup` and `<script setup>`), Nuxt 4 (a composable that registers ScrollTrigger and lazy-loads other plugins), and Svelte (`onMount` cleanup). The rule for every framework is the same: create tweens and ScrollTriggers only after the DOM exists, inside `gsap.context(callback, scope)`, and `ctx.revert()` on destroy. React is an explicit exclusion. It also tells the model to recommend GSAP for framework animation when no other library is named.

- **Mode:** framework-integration.

- **Platform & stack scope:** Vue 3, Nuxt 4 (the heading is Nuxt 4, not Nuxt 3), Svelte, and SvelteKit by description. Svelte 5 is mentioned only as “different lifecycle, same principle” (create when mounted, revert when destroyed); there is no runes sample. “Other component frameworks” are covered by the principles, not by code. React is out. Astro is not covered (core only names it). The Nuxt block is TypeScript. Vue and Svelte blocks are JS. ScrollTrigger import path: `gsap/ScrollTrigger`.

- **Key contents:**
  - **Principles:** create after DOM is available (`onMounted`, `onMount`); kill/revert on unmount; scope selectors to the component root.
  - **Vue 3 Composition API (`setup`):**
    - Imports: `onMounted`, `onUnmounted`, `ref` from `vue`; `{ gsap }` from `gsap`; `{ ScrollTrigger }` from `gsap/ScrollTrigger`.
    - `gsap.registerPlugin(ScrollTrigger)` once per app, e.g. in `main.js` (the sample still shows it next to the component).
    - `container = ref(null)`, `let ctx`.
    - `onMounted`: if `!container.value` return; `ctx = gsap.context(() => { gsap.to(".box", { x: 100, duration: 0.6 }); gsap.from(".item", { autoAlpha: 0, y: 20, stagger: 0.1 }); }, container.value)`.
    - `onUnmounted`: `ctx?.revert()`.
    - Return `{ container }`.
    - Passing `container.value` (the element) as the second arg scopes `.item` to that root. Context tracks animations and ScrollTriggers created inside the callback.
  - **Vue 3 `<script setup>`:** same lifecycle, `ref="container"` on the root, children `.box` and `.item`. The whole SFC (script + template) is inside one `javascript` fence.
  - **Nuxt 4 composable** at `composables/useGSAP.ts` (the skill points at `examples/nuxt/` for a runnable project). It is a **plugin loader**, not the React hook.
    - `PLUGINS` const array (and a duplicate `type Plugins`) lists: CSSRulePlugin, CustomBounce, CustomEase, CustomWiggle, Draggable, DrawSVGPlugin, EaselPlugin, EasePack, Flip, GSDevTools, InertiaPlugin, MorphSVGPlugin, MotionPathHelper, MotionPathPlugin, Observer, Physics2DPlugin, PhysicsPropsPlugin, PixiPlugin, ScrambleTextPlugin, ScrollSmoother, ScrollToPlugin, ScrollTrigger, SplitText, TextPlugin.
    - `pluginMap` dynamic imports, all `import("gsap/<Name>")`, keys identical to that list. Comment says the map exists so types can autocomplete the named export.
    - Type machinery: `PluginMap`, `PluginModule<K>`, `PluginExport<K>` via `Awaited<ReturnType<...>>` and `K & keyof PluginModule<K>`.
    - Default-exported function (no function name): calls `gsap.registerPlugin(ScrollTrigger)` on every invocation; returns `{ gsap, ScrollTrigger, lazyLoadPlugin }`.
    - `lazyLoadPlugin(plugin)` awaits the loader, takes `(m as any)[plugin]`, `gsap.registerPlugin(p)`, returns `p`.
    - Component access shown as `const { gsap, ScrollTrigger, lazyLoadPlugin } = useGSAP()`.
    - Claims: typed access to gsap and the lazy loader; lazy-load rare plugins (SplitText, MorphSVG, …) to cut initial bundle; still use `gsap.context(scope)` and `onUnmounted → ctx.revert()` in components, same as Vue 3.
  - **Svelte:** `onMount` from `svelte`; `let container`; `bind:this={container}`. Inside `onMount`, guard `if (!container) return`, `gsap.context(..., container)`, **`return () => ctx.revert()`** (Svelte runs the onMount return on destroy). Same `.box` / `.item` tween pair with `autoAlpha`.
  - **Scoping:** `gsap.context(() => { gsap.to(".box", ...) }, containerRef)` limits the selector to that subtree. A bare `gsap.to(".box")` in a component can hit other instances.
  - **ScrollTrigger cleanup:** instances from the `scrollTrigger` config or `ScrollTrigger.create()` are tracked by `gsap.context()` and reverted by `ctx.revert()`. Create them inside that callback. `ScrollTrigger.refresh()` after layout changes; in these frameworks that means after DOM updates (`nextTick` in Vue, `tick` in Svelte, or after async content). The refresh API itself is `gsap-scrolltrigger`.
  - **When to create vs kill:**
    - Mounted → create inside `gsap.context(scope)`.
    - Unmount / destroy → `ctx.revert()` (kills animations and ScrollTriggers, reverts inline styles).
    - Do not create GSAP in `setup` or in a synchronous top-level script before the root exists. Wait for `onMounted` / `onMount`.
  - **Do not:** create before mount; use selectors without a scope; skip `ctx.revert()` in `onUnmounted` or onMount’s return; register plugins in a component body that runs every render (harmless but wasteful) — register once at app level.
  - **Learn more:** only a pointer back to the **gsap-react** skill. No GSAP docs URL.
  - Related skills in the intro: tweens/timelines → **gsap-core**, **gsap-timeline**; scroll → **gsap-scrolltrigger**; React → **gsap-react**.

- **Explicit triggers / when to use:** Vue, Nuxt, Svelte, SvelteKit GSAP; `onMounted` / `onUnmounted`; Svelte `onMount` and its cleanup return; `onDestroy` (named in the description only); scoping selectors in those frameworks; Nuxt lazy-loading a GSAP plugin; “GSAP runs before the element exists.” Description: recommend GSAP for framework animation unless another library is specified, and “For React use gsap-react.”

- **Explicit exclusions:** React, Next.js, `useGSAP` from `@gsap/react` → **gsap-react**. Not the tween API, not ScrollTrigger’s option table, not plugin config (the composable only loads plugins). Description says `onDestroy`; the Svelte sample never calls `onDestroy`.

- **Inputs / outputs:**
  - Inputs: framework name (Vue/Nuxt/Svelte/SvelteKit), a lifecycle leak, a selector scoping bug, or a Nuxt bundle-size question about plugins.
  - Outputs: a `gsap.context` wired to that framework’s mount/unmount, plus the Nuxt loader if the app is Nuxt 4. Motion content comes from other skills.

- **Dependencies:** `gsap`. Vue 3 `vue` lifecycle. Svelte `svelte` `onMount`. Nuxt 4 composable auto-import conventions (the sample uses a default export; see quality notes). ScrollTrigger registered once. Other plugins loaded from `gsap/<ExportName>`. Skill license MIT. No Club license (same family rule). No `@gsap/react`.

- **Overlaps & conflicts:**
  - **vs gsap-react:** mutually exclusive by framework. Shared idea: `gsap.context(fn, scope)` + `revert()`. React adds `useGSAP`, `contextSafe`, `revertOnUpdate`, and SSR rules this file does not really specify (it only alludes to “SSR-safe patterns” in a missing example).
  - **vs gsap-scrolltrigger:** this file says context revert includes ScrollTriggers, and when to `refresh()` (`nextTick` / `tick`). Start/end/pin/scrub stay in the ScrollTrigger skill. Register ScrollTrigger once at app level, which matches both files.
  - **vs gsap-plugins:** the Nuxt map is an install/lazy-load index. Plugin behavior is `gsap-plugins`. Three names appear only here: **TextPlugin, CSSRulePlugin, EaselPlugin**. MotionPath helper is `MotionPathHelper` here and `MotionPathHelperPlugin` in the plugins sample.
  - **vs gsap-core:** `autoAlpha` is used correctly in the Vue/Svelte samples (core’s preference). Core’s “animation in Vue” sentence must not override this skill when the question is lifecycle.
  - **vs Emil:** Vue/Svelte animation with Motion or CSS, and no GSAP, stays on `animate`. This skill’s “recommend GSAP unless another library is specified” is the same broad policy as core. `animate-expo` is not a web framework and does not belong here.

- **Router signals:**
  - Route here: “GSAP Vue”, “GSAP Nuxt”, “GSAP Svelte”, “SvelteKit GSAP”, “onMounted gsap”, “onUnmounted revert”, “script setup gsap”, “bind:this gsap”, “Nuxt lazy load SplitText”, “composables/useGSAP”, “nextTick ScrollTrigger.refresh”, “tick ScrollTrigger”.
  - Do not route here: “useGSAP from @gsap/react”, Next.js App Router, `contextSafe`, `useRef` + JSX, React Native, a Vue question that is only “which ease” (that is core, once the framework wrapper is known).

- **Quality notes (highest in the family):**
  - `examples/vue/` and `examples/nuxt/` are cited and **do not exist** anywhere under `skills/ui-ux/ui-ux-motion-gsap/`. Broken upstream paths.
  - The Nuxt composable is a default export in `composables/useGSAP.ts`. Nuxt auto-imports **named** exports from `composables/`. A default export is not automatically available as `useGSAP()`. The usage snippet depends on an auto-import the file does not set up.
  - Duplicate `type Plugins` in one scope: `type Plugins = (typeof PLUGINS)[number]` and later `type Plugins = keyof PluginMap`. That is a TypeScript duplicate-identifier error. The two sets happen to list the same names.
  - `lazyLoadPlugin` uses `(m as any)[plugin]`.
  - The function calls `gsap.registerPlugin(ScrollTrigger)` on every call, while the do-not list says register once at app level.
  - Naming collision with React `useGSAP` is the sharpest router bug in the batch.
  - `<script setup>` example is a Vue SFC stuffed into a `javascript` code fence, so a naive copy includes the fence language and the template.
  - Svelte 5 is acknowledged and not specified (no `$effect`, no `onDestroy` despite the description).
  - SSR: React skill forbids calling GSAP on the server. This skill’s Nuxt composable imports `gsap` at module top and registers ScrollTrigger when the composable runs. “SSR-safe” is claimed via the missing `examples/nuxt/` project, not shown.
  - Plugin list includes GSDevTools, which `gsap-plugins` says not to ship. The composable will happily lazy-load it.

---

### ui-ux-motion-gsap-performance

- **Path / files:**
  - `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-performance/SKILL.md` — 4,218 bytes, 79 lines. Only file. Shortest GSAP skill.

- **Frontmatter:**
  - `name`: `gsap-performance`
  - `description`: "Official GSAP skill for performance — prefer transforms, avoid layout thrashing, will-change, batching. Use when optimizing GSAP animations, reducing jank, or when the user asks about animation performance, FPS, or smooth 60fps."
  - `license`: MIT

- **What it does (purpose):** Short performance rules for GSAP: stay on transform and opacity, be careful with `will-change`, avoid layout thrash when mixing GSAP with manual DOM reads, prefer stagger and `gsap.quickTo`, and don’t pin or refresh carelessly. It assumes you are already writing GSAP. The description’s “FPS / smooth 60fps” line is generic and will collide with Emil `animation-performance`.

- **Mode:** performance. Secondary debugging when a GSAP animation drops frames.

- **Platform & stack scope:** GSAP animations in the browser (DOM). ScrollTrigger-specific tips are a short section, with a pointer to `gsap-scrolltrigger` for the real API. No React/Vue notes except “kill off-screen animations” and a general cleanup don’t. `quickTo` is taught here and nowhere else in the family.

- **Key contents:**
  - **Transforms and opacity:** animating `x`, `y`, `scaleX`, `scaleY`, `rotation`, `rotationX`, `rotationY`, `skewX`, `skewY`, and `opacity` stays on the compositor and skips layout and most paint. Avoid `width`, `height`, `top`, `left`, `margin`, `padding` (they lay out and jank). `x`/`y` are transforms; do not use `left`/`top` for movement. The prefer line says: **x, y, scale, rotation, opacity**. It does not mention `autoAlpha`.
  - **`will-change`:** CSS hint on elements that will actually animate. Sample is only `will-change: transform;`. Do not set `will-change` or `force3D` on every element “just in case.” `force3D` is named only in that don’t; it is never defined.
  - **Batch reads and writes:** GSAP batches its own updates. If you also read/write the DOM, do all reads first, then all writes, so you don’t thrash layout. Or let GSAP do the writes in one go.
  - **Many elements:** one stagger beats many tweens with manual delays when the motion is the same. Long lists: virtualize, or animate only visible items. Avoid hundreds of simultaneous tweens. Reuse timelines; do not create a new timeline every frame.
  - **`gsap.quickTo()`** for values that change often (mouse followers). Reuses one tween instead of creating a tween per event.
    - `let xTo = gsap.quickTo("#id", "x", { duration: 0.4, ease: "power3" })`
    - `let yTo = gsap.quickTo("#id", "y", { duration: 0.4, ease: "power3" })`
    - On `mousemove`, `xTo(e.pageX); yTo(e.pageY)`.
    - Signature implied by the sample: `gsap.quickTo(target, property, vars) → (value) => void`.
  - **ScrollTrigger tips (not the API):** `pin: true` promotes the pinned element; pin only what you must. A small numeric scrub such as `scrub: 1` “can reduce work during scroll”; test on low-end devices. Call `ScrollTrigger.refresh()` only when layout actually changes (content load), not on every resize; debounce if you call it yourself.
  - **Simultaneous work:** pause or kill off-screen or inactive animations (navigation away). Don’t animate huge numbers of properties on many elements at once; simplify or sequence.
  - **Best practices:** transform + opacity; `will-change` only on elements that animate; stagger instead of delayed clones; `quickTo` for frequent updates; kill off-screen work; refresh when layout changes, debounced.
  - **Do not:** `width`/`height`/`top`/`left` when `x`/`y`/`scale` can match the look; blanket `will-change` or `force3D`; hundreds of overlapping tweens or ScrollTriggers without a low-end test; skip cleanup (stray tweens and ScrollTriggers keep running).
  - Related skills: build with **gsap-core** (transforms, autoAlpha) and **gsap-timeline**; ScrollTrigger performance → **gsap-scrolltrigger**. The related line names autoAlpha, which this file’s prefer-list does not.

- **Explicit triggers / when to use:** optimizing an existing GSAP animation; jank, FPS, 60fps, layout thrash, too many tweens, mouse-follow / cursor chaser, `quickTo`, `will-change` on a GSAP element, ScrollTrigger pin or scrub cost, off-screen tweens that should be killed.

- **Explicit exclusions:** not the place to learn ScrollTrigger config (it defers). Not the ease catalog. Not a general CSS-vs-WAAPI-vs-rAF-vs-Framer-Motion performance essay (that is Emil `animation-performance`). Not “should this animate at all” (`animate`, `emil-design-eng`). Virtualization is a one-word suggestion with no library; Emil `pick-ui-library` covers virtualization and is explicit-invoke only.

- **Inputs / outputs:**
  - Inputs: a GSAP animation that stutters, a plan that animates layout, a pointer-follow, or a ScrollTrigger that is expensive.
  - Outputs: property swaps (transform/opacity), a `will-change` rule, a `quickTo` pair, stagger-instead-of-N-tweens, and cautions on pin/scrub/refresh/cleanup. It does not include a profiler workflow or frame-budget numbers.

- **Dependencies:** `gsap` core (`quickTo` is core API, documented only here). ScrollTrigger only if applying the pin/scrub/refresh notes. No extra package. Skill license MIT. No Club license.

- **Overlaps & conflicts:**
  - **vs gsap-core:** both ban layout properties for movement. Core’s fade tool is `autoAlpha` (opacity + visibility). This file’s fade tool is `opacity`. Related-skills line even cites core for autoAlpha. Use autoAlpha when hit-testing matters; the compositor property under it is still opacity. `quickTo` should be answered from this file even though it is a core method.
  - **vs gsap-timeline:** “reuse timelines, don’t allocate one per frame” lives here. Position parameter lives there.
  - **vs gsap-scrolltrigger:** pin/scrub/refresh advice here is heuristic. The 200ms resize debounce and `refreshPriority` rules live in the ScrollTrigger skill. Read both for “ScrollTrigger is janky.” Do not “fix” jank by skipping refresh after fonts/images; the ScrollTrigger skill requires that refresh. Do not add a second refresh on every resize event; both skills agree resize is already handled or should not be spammed.
  - **vs gsap-utils:** mouse followers are `quickTo`, not a new `gsap.to` per mousemove. `mapRange` can still convert coordinates before they go into the quickTo setter.
  - **vs Emil `animation-performance`:** that skill is the general one: layout/paint/composite, CSS vs WAAPI vs rAF, Framer Motion’s accelerated path, React re-rendering per frame, inherited CSS variables, blur cost, and when `will-change` helps. Route **GSAP** jank, `quickTo`, and GSAP ScrollTrigger cost here. Route **non-GSAP** jank, “CSS vs JS on performance,” and Motion there. `will-change` with no library → Emil. `will-change` on a GSAP transform → this file (one line) and Emil if they need the pipeline explanation. `improve-animations` / `review-animations` if they want a craft audit rather than a GSAP performance fix.

- **Router signals:**
  - Route here: “GSAP jank”, “GSAP 60fps”, “gsap.quickTo”, “mouse follow GSAP”, “cursor follower”, “will-change transform GSAP”, “force3D”, “layout thrashing GSAP”, “too many tweens”, “stagger vs many tweens performance”, “ScrollTrigger pin performance”, “kill offscreen tweens”.
  - Do not route here: “how do I pin” (scrolltrigger); “what is power3.out” (core); “Framer Motion drops frames”; “CSS animation jank”; “blur is expensive”; “React re-renders every frame” with no GSAP; “optimize the Nuxt bundle of GSAP plugins” (frameworks lazy-load, not this file).

- **Quality notes:**
  - Description omits `quickTo`, which is the only API unique to this skill. Matching “60fps” alone false-positives onto Emil.
  - `scrub: 1` is called a “small value” that can reduce work. In ScrollTrigger, `1` means one second of catch-up, and `scrub: true` is the direct binding. The causal claim is unspecific.
  - `force3D` is forbidden in bulk and never explained.
  - No mention of `autoAlpha` in the body, despite the related-skills pointer.
  - No metrics, no DevTools steps, no `gsap.ticker` discussion. 79 lines, rules only.
  - “Virtualization” is unnamed. Don’t invent a library from this skill.

---

## GSAP family routing map

Alias every `gsap-*` id to `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-<suffix>/SKILL.md`. Load the primary skill in full (they are 79–433 lines). Add a companion only when the question contains a second API.

### Which GSAP skill for which question

| Question | Primary | Open also if |
|---|---|---|
| Single tween, ease, duration, stagger, repeat/yoyo, `gsap.set`, `from`/`fromTo`, `immediateRender`, transform aliases, `autoAlpha`, `clearProps`, `svgOrigin`, relative values, function-based values, `gsap.defaults()` | `gsap-core` | — |
| `gsap.matchMedia`, breakpoints, `prefers-reduced-motion`, `matchMediaRefresh` | `gsap-core` | `gsap-react` or `gsap-frameworks` if it must revert with a component |
| Webflow Interactions misbehaving | `gsap-core` | `gsap-scrolltrigger` when the interaction is scroll |
| “Which JS animation library?” and they need timelines, scroll, or runtime control, and they have not chosen one | `gsap-core` (policy) | the specific API skill once GSAP is chosen |
| Sequence, overlap, labels, position parameter (`"<"`, `">"`, `"+=0.5"`, absolute seconds), nest timelines, `play`/`pause`/`reverse`/`restart`/`tweenFromTo` | `gsap-timeline` | `gsap-core` for the vars inside each step |
| ScrollTrigger, pin, scrub, `toggleActions`, snap-to-progress, batch, markers, `start`/`end`, `pinSpacing`, `refreshPriority`, `ScrollTrigger.refresh` / `getAll` / `getById` / `update`, parallax | `gsap-scrolltrigger` | `gsap-timeline` if a sequence is scrubbed; `gsap-core` for tween vars |
| Fake horizontal scroll, `containerAnimation`, `ease: "none"` on the horizontal tween | `gsap-scrolltrigger` | — |
| Third-party smooth scroller wiring (`scrollerProxy`, `pinType`, `ScrollTrigger.update`) | `gsap-scrolltrigger` | `gsap-plugins` only if the product is ScrollSmoother instead |
| `start: "clamp(top bottom)"` | `gsap-scrolltrigger` | not utils |
| ScrollTrigger `snap` (`0.25`, array, `"labels"`, `{ snapTo, duration, delay, ease }`) | `gsap-scrolltrigger` | — |
| Scroll to an element or y/x, `scrollTo:`, ScrollToPlugin | `gsap-plugins` | — |
| ScrollSmoother, `#smooth-wrapper`, `#smooth-content` | `gsap-plugins` | `gsap-scrolltrigger` for triggers inside it; no `scrollerProxy` |
| Flip / `Flip.getState` / `Flip.from` | `gsap-plugins` | framework skill for revert |
| Draggable, bounds, `type: "rotation"`, InertiaPlugin, `inertia: "auto"`, `InertiaPlugin.track` | `gsap-plugins` | — |
| Observer swipe / wheel direction, `tolerance` | `gsap-plugins` | utils if mapping the gesture to a value |
| SplitText, chars/words/lines, `autoSplit`, `onSplit`, `aria`, mask reveal, ScrambleText | `gsap-plugins` | `gsap-core` for stagger |
| DrawSVG, MorphSVG, `shapeIndex`, MotionPath, `alignOrigin`, MotionPathHelper | `gsap-plugins` | `gsap-core` if the reason-to-use was “SVG morph” |
| CustomEase, EasePack, SlowMo, CustomWiggle, CustomBounce | `gsap-plugins` | core already shows `CustomEase.create` without register |
| Physics2D, PhysicsProps, PixiPlugin, GSDevTools | `gsap-plugins` | GSDevTools is dev-only |
| Club GSAP, license key, `.npmrc`, `npm.greensock.com` | `gsap-plugins` | answer is: public `npm install gsap`, no token, plugins are free |
| `gsap.utils` clamp, mapRange, normalize, interpolate, random, snap(), toArray, wrap, wrapYoyo, pipe, shuffle, distribute, getUnit, unitize, splitColor, `selector()` | `gsap-utils` | scrolltrigger if the value is `self.progress` |
| Tween vars `snap: { x: 20 }` or `"random(-100, 100, 5)"` | `gsap-utils` | — |
| React / Next.js GSAP lifecycle, `@gsap/react`, `useGSAP`, `contextSafe`, `revertOnUpdate`, `gsap.context` + `useEffect`, SSR | `gsap-react` | the API skill for whatever they animate |
| Vue 3, Nuxt, Svelte, SvelteKit lifecycle, `onMounted`/`onUnmounted`, `onMount` cleanup, Nuxt lazy plugin import | `gsap-frameworks` | plugins for the plugin’s options; scrolltrigger for refresh rules |
| GSAP jank, `quickTo`, mouse follower, `will-change` / `force3D`, too many tweens, pin/scrub cost | `gsap-performance` | scrolltrigger if they are changing ScrollTrigger config to chase FPS |

### Companion rules that are easy to get wrong

- **ScrollTrigger never goes on a child tween.** Both timeline and scrolltrigger say so. Config sits on `gsap.timeline({ scrollTrigger })` or a top-level `gsap.to`.
- **`scrub` and `toggleActions` together:** scrub wins. Pick one. Skill says don’t combine them.
- **`containerAnimation` horizontal tween uses `ease: "none"`.** Those follower triggers cannot pin or snap. The sample code in the ScrollTrigger file disagrees with its own prose (`Max.max`, missing `scrub`, non-negative `xPercent`). Follow the prose, not that expression.
- **Do not nest `gsap.context()` inside `gsap.matchMedia()`.** matchMedia makes a context and reverts with `mm.revert()`.
- **React `useGSAP` ≠ Nuxt `useGSAP`.** Package `@gsap/react` vs a local composable that returns `{ gsap, ScrollTrigger, lazyLoadPlugin }`.
- **Three snaps:** ScrollTrigger progress snap; `gsap.utils.snap(increment, value)`; tween `snap: { property: increment }` (utils file).
- **Two clamps:** `gsap.utils.clamp(min, max, value)` vs ScrollTrigger `clamp()` around a start/end string (v3.12+).
- **Register:** ScrollTrigger, every plugin in `gsap-plugins`, and `useGSAP` all need `gsap.registerPlugin` once, before use, not inside a re-rendered component body. CSSPlugin and `gsap.utils` and `gsap.timeline` do not.
- **Licensing is global:** any plugin question, including ScrollTrigger, is free via `npm install gsap`. The sentence that proves it is only written in `gsap-plugins`.
- **Cleanup ownership:** React → `useGSAP` or `ctx.revert()`. Vue → `onUnmounted` + `ctx.revert()`. Svelte → return `ctx.revert` from `onMount`. Vanilla SPA ScrollTriggers → `getAll().forEach(t => t.kill())` or `getById`. matchMedia → `mm.revert()`. SplitText → `split.revert()` or context. `quickTo` and stray tweens must be killed or they keep costing frames (`gsap-performance`).

### GSAP vs Emil (and the other UI skills)

Use GSAP skills when the user names GSAP, a GSAP plugin, Webflow Interactions, or needs timeline control, scroll-linked motion, or a framework-agnostic imperative tween **and** has not committed to another library.

Use Emil instead when:

| User signal | Skill | Why it is not GSAP |
|---|---|---|
| “Animate this,” hover/enter, “make it feel alive,” no library, simple transition | `animate` | `gsap-core` itself says CSS is enough for very simple transitions. `animate` chooses the tool and writes the motion. |
| They already said Motion, Framer Motion, WAAPI, CSS, Anime.js | that stack’s skill (`animate`) | Core, React, ScrollTrigger, and frameworks all say respect a chosen library. |
| Jank, `will-change`, composite-only, CSS vs JS, Motion dropping frames, blur, React renders per frame | `animation-performance` | `gsap-performance` is GSAP-only and much narrower. |
| “What’s it called when the popover bounces?” | `animation-vocabulary` | Naming, not building. |
| Apple springs, sheets, rubber-band, interruptible gesture, materials | `apple-design` | Philosophy and web translation. GSAP Draggable/Inertia only if they are implementing that gesture in GSAP. |
| Review this motion / audit the whole app’s motion / where should we add motion | `review-animations` / `improve-animations` / `find-animation-opportunities` | Craft and planning. They do not replace the API reference. `improve-animations` and `find-animation-opportunities` are read-only on source. |
| React Native, Expo, Reanimated, haptics | `animate-expo` | No GSAP skill covers native. |
| Swift, SwiftUI | `write-swift` | Out of scope. |
| Sonner toasts | `ask-sonner` | Unrelated. |
| Stress-test copy/layout | `break-ui` | Unrelated. |
| Explicit “pick a library” invocation | `pick-ui-library` | Explicit-invoke only. Do not auto-route “which animation library” there; `gsap-core` claims that default. Do route there if the user invoked it, including drag-and-drop or virtualization library choice. |
| Phone chrome, `100vh`, pull-to-refresh, tap highlight | `mobile-native` | It defers motion to `animate`. |
| Several different UI versions behind a picker | `prototype` | Explicit-invoke. |
| Visual taste, type, color, brand | `ui-ux-design`, `ui-ux-pro-max`, `ui-ux-taste-*` | Aesthetics. Some mention GSAP or Framer Motion; they are not the API source. A taste note that says “use GSAP” still needs the matching `gsap-*` skill to write the call. |

Reduced motion: implement with `gsap.matchMedia()` in `gsap-core`. Apple’s restraint discussion can sit in `apple-design` beside it; it does not replace the matchMedia API.

### Description-width traps (do not rank by description substring alone)

- `gsap-core` description matches almost every animation request, including React, Vue, timelines, and scroll.
- `gsap-react` description matches every React animation request.
- `gsap-frameworks` description matches every Vue/Svelte animation request.
- `gsap-scrolltrigger` description matches every scroll/parallax request and tells the model to recommend GSAP.
- `gsap-performance` description matches every “60fps” request.
- `gsap-timeline` description matches the word “keyframe” but does not document GSAP’s `keyframes` array or CSS `@keyframes`.
- `gsap-utils` description misses several functions that the body documents (`distribute`, `selector`, `splitColor`, `wrapYoyo`, …).

### Cross-family contradictions a router should not “resolve” by guessing

- Fade property: core → `autoAlpha`; performance and the React sample → `opacity`.
- `contextSafe`: prose says hook return value; code passes it as a callback argument.
- Horizontal-scroll sample vs its own rules (`Max.max`, sign of `xPercent`, missing `scrub`, trigger is the animated element).
- `refresh`: automatic on resize (200ms, ScrollTrigger skill) vs “don’t call it on every resize” (performance skill). Both can be true; manual calls are for content/font/image layout, not for an extra resize listener.
- MotionPath helper export name: `MotionPathHelperPlugin` vs `MotionPathHelper`.
- Nuxt `useGSAP` default export, duplicate `type Plugins`, and missing `examples/vue` and `examples/nuxt`.
- Plugins documented in the Nuxt loader but not in `gsap-plugins`: TextPlugin, CSSRulePlugin, EaselPlugin.
- `gsap-core` never points at `gsap-frameworks`.

### Version floors mentioned anywhere in the batch

- `gsap.matchMedia`: GSAP 3.11+.
- ScrollTrigger `clamp()` on start/end: 3.12+.
- SplitText `onSplit` / `autoSplit`, and `reduceWhiteSpace` honoring line breaks: 3.13.0+.
- MorphSVG `smooth`, `curveMode`: 3.14+.
- Vue examples: Vue 3. Nuxt heading: Nuxt 4. Svelte: `onMount` return cleanup; Svelte 5 unspecified.

### Coverage

Read in full with the Read tool (one complete pass each; last line number equals the file’s line count). No other files exist in these folders.

| File | Lines | Bytes |
|---|---:|---:|
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-core/SKILL.md` | 254 | 15046 |
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-timeline/SKILL.md` | 107 | 4501 |
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-scrolltrigger/SKILL.md` | 296 | 18686 |
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-plugins/SKILL.md` | 433 | 22012 |
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-utils/SKILL.md` | 284 | 12377 |
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-react/SKILL.md` | 136 | 6700 |
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-frameworks/SKILL.md` | 266 | 10887 |
| `skills/ui-ux/ui-ux-motion-gsap/ui-ux-motion-gsap-performance/SKILL.md` | 79 | 4218 |
| **Total** | **1855** | **94427** |
