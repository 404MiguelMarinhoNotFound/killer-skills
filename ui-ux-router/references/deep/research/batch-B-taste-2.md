# UI/UX skill research — Batch B (taste set 2)

Reader scope: decision-grade notes for a future `ui-ux-router`. No skill files were edited. Every file in the six folders was read start to finish (Read tool, paged on the long files). Line counts below are the Read-tool / `Get-Content` counts (blank lines included). `Measure-Object -Line` counts (blanks excluded) are in parentheses.

Coverage confirmation:

| File | Bytes | Total lines (non-blank) | Read range |
|---|---:|---:|---|
| `skills/ui-ux/ui-ux-taste-image-to-code/SKILL.md` | 37,670 | 1228 (968) | 1–400, 401–820, 821–1228 |
| `skills/ui-ux/ui-ux-taste-imagegen-frontend-web/SKILL.md` | 37,841 | 987 (797) | 1–400, 401–800, 790–987 |
| `skills/ui-ux/ui-ux-taste-imagegen-frontend-mobile/SKILL.md` | 41,791 | 1465 (1194) | 1–400, 401–800, 801–1200, 1200–1465 |
| `skills/ui-ux/ui-ux-taste-brandkit/SKILL.md` | 16,790 | 798 (595) | 1–400, 401–798 |
| `skills/ui-ux/ui-ux-taste-redesign-existing-projects/SKILL.md` | 15,238 | 178 (143) | 1–178 |
| `skills/ui-ux/ui-ux-taste-stitch-design-taste/SKILL.md` | 12,035 | 184 (155) | 1–184 |
| `skills/ui-ux/ui-ux-taste-stitch-design-taste/DESIGN.md` | 12,174 | 121 (103) | 1–121 |

Each of those six folders contains only the files listed. No scripts, assets, references, or extra markdown. None of the six skills link to each other or to any other skill in the repo. If more than one is loaded at once they will contradict each other (see the cheat sheet at the end).

Frontmatter on every `SKILL.md` is only `name` and `description`. No `tools`, `globs`, `license`, or other fields. `DESIGN.md` has no frontmatter.

Folder names are prefixed `ui-ux-taste-*`. Frontmatter `name` drops that prefix. A router should match both.

---

### ui-ux-taste-image-to-code

- **Path / files:**
  - `skills/ui-ux/ui-ux-taste-image-to-code/SKILL.md` — 37,670 bytes, 1228 lines. Single file. A Codex-oriented website pipeline: generate section reference images, deeply analyze them, then implement frontend that matches those images. Sections 1–38.

- **Frontmatter:**
  - name: `image-to-code`
  - description: "Elite website image-to-code skill for Codex. For visually important web tasks, it must first generate the design image(s) itself, deeply analyze them, then implement the website to match them as closely as possible. In Codex, it must prefer large, readable, section-specific images instead of tiny compressed boards, generate fresh standalone images for sections or detail views instead of cropping old ones, avoid lazy under-generation, avoid cards-inside-cards-inside-cards UI, and keep the hero clean, spacious, readable, and visible on a small laptop."

- **What it does (purpose):**
  This is an image-first website art-direction and implementation skill, written specifically for Codex. The model must generate its own premium, analyzable website section images, inspect them like a spec, and only then write frontend that is visually faithful to those images. The image is the source of truth; code is the translation layer. It exists to stop two failure modes: unreadable multi-section collage boards, and generic coded reinterpretations that drift away from a strong visual. It is a website skill (heroes, landings, marketing, editorial, product, portfolio), not a mobile-app skill. It repeats the same Codex image-count rule in several sections (4, 10, 18, 36, 38); the operational core is "one large fresh image per section inside Codex, then extract, then code."

- **Mode:** image-generation + image-to-code + generate-new-UI. It also claims redesigns "where visual quality matters," but the method is regenerate-via-images then implement, not an in-place audit of an existing codebase.

- **Platform & stack scope:**
  Websites only: hero sections, landing pages, marketing sites, startup sites, editorial brand pages, product pages, portfolio sites, premium multi-section sites. No framework is required or named (no React, Next.js, Tailwind, or shadcn). No mobile, iOS, Android, or Google Stitch. Assumes an environment that can generate images and then write code. The word "Codex" is the environment, not a library. Outside Codex, compact multi-section boards are explicitly still allowed; inside Codex they are discouraged. No image-model name (no DALL·E, Flux, Midjourney, gpt-image). No CSS tokens, hex palette, or font-family strings are mandated.

- **Aesthetic stance / opinions:**
  Premium, art-directed, readable, spacious, implementation-friendly, anti-generic. Defaults are high variance and art direction with low density and very high spacing, clarity, and image count. The hero must be a clean opening scene, not a crowded dashboard. Nested cards and fake technical chrome are treated as the main visual enemy. Imagery is a core material, but it must sit in stable, repeatable frames a frontend model can rebuild. Faithfulness beats "improvement": do not restyle the generated design into a safer template while coding.

- **Key contents:**

  **Default dials (section 1)** — use unless the user clearly overrides; do not ask the user to edit the file:
  - `DESIGN_VARIANCE: 8` (1 rigid/conventional → 10 art-directed/asymmetric)
  - `VISUAL_DENSITY: 3` (1 airy → 10 packed)
  - `ART_DIRECTION: 8` (1 safe commercial → 10 bold statement)
  - `IMPLEMENTATION_CLARITY: 9` (1 moodboard → 10 buildable UI reference)
  - `IMAGE_USAGE_PRIORITY: 9` (1 typographic → 10 image-led)
  - `SPACING_GENEROSITY: 9` (1 tight → 10 breathable)
  - `ANALYSIS_PRECISION: 10` (1 vibe → 10 deep extraction)
  - `IMAGE_GENERATION_EAGERNESS: 10` (1 few images → 10 as many as extraction needs)
  - `UI_SIMPLICITY_DISCIPLINE: 9` (1 many micro-elements → 10 aggressively reduce chrome)
  - Prompt mapping: "clean" lowers density and raises clarity; "crazy creative" raises variance and art direction; "premium SaaS" keeps clarity high and art direction controlled; "editorial" allows stronger type and asymmetry.

  **Mandatory order (sections 2, 10, 36):** infer section count → generate section images → extra detail images → fresh standalone regen of unclear sections → deep inspection → extract text, type, spacing, color, layout, buttons, components → implement to match → invent missing details only when the image is ambiguous. Do not start with freeform coding. Do not describe a site without generating the reference when generation is available.

  **Image count (sections 3, 4, 18):** better too many clear images than one compressed board. Inside Codex, 1 requested section = 1 image, scaling linearly through 10+ sections. One complex section = primary image plus optional detail images. One unclear section = regenerate as a new standalone image. Do not default to a giant collage, a long tiny-text board, or one image of many sections if that hurts extraction. Outside Codex, compact multi-section composition is still allowed "when appropriate."

  **No cropping (sections 5, 6):** do not crop a hero, pricing block, cards, or detail out of an earlier board. Cropping destroys spacing, type scale, margins, proportions, and button clarity. Fresh generation must keep the same palette, type mood, button style, radius logic, image treatment, and brand world, but with larger text and clearer spacing. It is the same design, rendered more analyzably.

  **Detail images (section 7):** second or third extraction images are encouraged for hero type/CTA, pricing cards, testimonials, navbar, feature cards, footer/CTA, typography-and-spacing studies.

  **What to extract before code (sections 8–9, 21–25):** exact readable text (headline, subhead, CTAs, section titles, pricing labels, feature names, testimonial names/roles, nav, footer); type character, scale, line count, wrapping, alignment, tracking feel, serif vs sans, calm vs aggressive; spacing between headline/subhead, text/buttons, cards, section padding, gutters, card padding, image-to-text, nav, CTA; button size/shape/radius/fill vs outline/icon/hierarchy; card structure, badges, dividers, shadows, borders, pills, inputs; background, panels, accents, text hierarchy, border color, shadow mood, image grade, gradient restraint. Goal is faithful spacing logic, not pixel OCR. If text or buttons are too small, generate another image rather than guessing. Do not flatten type into a generic coded hierarchy. Do not replace the extracted palette with default web colors.

  **Combinatorial engine (section 12)** — pick one of each and commit; these are visual cues, not code:
  - Theme (1 of 4): Pristine Light, Deep Dark, Bold Studio Solid, Quiet Premium Neutral.
  - Background (1 of 4): technical grid/dots, solid field with soft gradient, full-bleed cinematic imagery, tactile texture.
  - Type (1 of 6): clean grotesk, refined grotesk, expressive display, compressed statement, editorial serif+sans, Swiss rational hierarchy. No specific family names (no Geist, Satoshi, Inter).
  - Hero architecture (1 of 6): cinematic centered minimalist, asymmetric split, floating polaroid scatter, inline typography behemoth, editorial offset, massive image-first with restrained text.
  - Section system (1 of 6): modular bento, alternating editorial blocks, poster-like stacked storytelling, gallery-led cadence, Swiss grid, asymmetric premium marketing flow.
  - Signature components: choose exactly 4 from this 11-item list: diagonal staggered square masonry, 3D cascading card deck, hover-accordion slice layout, pristine gapless bento, infinite brand marquee strip, turning polaroid arc, vertical rhythm lines, off-grid editorial layout, product UI panel stack, split testimonial quote wall, layered image crop frames. (The sibling web skill's 12th item, "Oversized Metrics Strip," is absent here. There are no per-component execution writeups.)
  - Motion-implied language: choose exactly 2 of: scrubbing text reveal, pinned narrative section, staggered float-up, parallax image drift, smooth accordion expansion, cinematic fade-through.

  **Hero and first view (sections 14–15):** strong single focal point; headline ideally 1 line, 2 is very good, 3 maximum, never 4+ or paragraph-like. No pills, fake stats, badges, tiny logos, micro-labels, or pseudo-system text. Explicitly called out as useless clutter: "00 orchestration layer," tiny technical status pills, decorative runtime markers, pseudo-enterprise microcopy, operator/control-room labels. First screen must stay readable on a small laptop: clear headline, readable support copy, visible primary CTA, one balanced focal visual. Do not expose the whole product above the fold.

  **Anti-nested-box and clutter (sections 16–17):** no giant rounded section wrappers, no cards-inside-cards-inside-cards, no dashboard compartment stacking, no box prisons. Prefer open layout, fewer stronger containers, one primary framing move.

  **Internal image system (sections 19–20):** hero media, editorial crops, product visuals, framed photography, layered image cards, galleries. Deliberate image count; not one hero image and then a text desert. Images inside the site sit in fixed-aspect, repeatable frames with consistent radius. No random sizes or uncontrolled collage unless requested.

  **Implementation discipline (sections 26–28):** copy the reference. Preserve layout, spacing rhythm, section order, text/image balance, type mood, component style, cleanliness. The goal is "visually faithful," not "inspired by." Anti-drift: do not simplify into default templates, do not compress generous spacing, do not swap distinctive sections for generic rows, do not reintroduce nested boxes. Ambiguity order: (1) visible design language (2) layout and spacing (3) component family (4) mood and polish (5) extra detail image (6) fresh standalone regen (7) only then the most implementation-friendly faithful version. Do not fill gaps with generic defaults early.

  **Anti-slop (section 29), banned unless explicitly requested:**
  - Layout: one giant unreadable collage; endless centered sections; identical repeated card rows; cloned left-text/right-image blocks; fake complexity; purposeless empty space; nested cards; giant rounded wrappers; overcompartmentalized dashboards.
  - Visual: default purple/blue AI gradients; glowing edges; floating blobs; glassmorphism stacked without reason; random futuristic details; noise that hides layout.
  - Type: giant heading + weak tiny subcopy; too many font moods; awkward breaks; lazy all-caps; generic gradient headlines.
  - Copy bans: unleash, elevate, revolutionize, next-gen, seamless, transformative platform.
  - Fake brands: Acme, Nexus, Flowbit, Quantumly, NovaCore.
  - Fake complexity: pseudo-enterprise control labels, decorative system markers, filler status microcopy, operator/runtime/orchestration jargon unless that is the actual product.
  - Density: over-packed sections, card overload, tiny gaps between major sections, walls of content.

  **Rhythm and spacing (sections 30–32):** vary density, image-to-text ratio, alignment, scale, whitespace, card grouping, background intensity, and tempo, while keeping spacing even and analyzable. Page should feel open, composed, balanced, confident, breathable.

  **Default section packs (section 33)** — in Codex these become one image per section, not one sheet:
  - 4: Hero, Features, Social proof/testimonial, CTA.
  - 8: Hero, Trust bar, Features, Product showcase, Benefits/use cases, Testimonials, Pricing, CTA.
  - 12: Hero, Trust bar, Feature grid, Product preview, Problem/solution, Benefits, Workflow, Metrics/proof/integration, Testimonials, Pricing, FAQ, CTA+footer.
  - Unlike the web image skill, this file does **not** say "landing page with no count defaults to 6" or "full website defaults to 8." It says infer the count. If the user gives no number, the pack list is suggestive, not a hard default.

  **Consistency (section 34):** same brand world, type scale, spacing, CTA styling, icon mood, image treatment, tonal language, component family across images. Image 8 must not become a different website.

  **Clarity check (section 35):** 21 internal questions. The distinctive ones versus the web skill: was the design generated first; were images deeply analyzed; was image count lazy; were unclear sections regenerated instead of cropped; was Codex compression avoided; were nested boxes removed; is the first screen clean on a small laptop; were pills and fake technical micro-labels reduced.

  **Response behavior (section 36):** 22 ordered steps ending in "create the final files only after the full analysis pass." Do not ask unnecessary follow-ups if a strong interpretation exists.

  **Examples (section 37):**
  - "make me one hero section for an AI startup" → 1 hero image, optional closer extraction image, no crop, then implement the hero.
  - "design me an 8-section landing page" → 8 section images, extra details, regen unclear ones, then implement the full site.
  - "premium creative agency website with 4 sections" → 4 images, very clean hero, then implement.

- **Explicit triggers / when to use:** Section 11 triggers image-first when the user asks for a beautiful hero, a premium landing page, a creative website, a redesign, a more modern website, a more aesthetic interface, a polished marketing page, a portfolio site, a startup site where visual taste matters, a multi-section website concept, or anything described mainly in visual terms. Also the opening list: heroes, landings, marketing, startup, editorial brand, product, portfolio, premium multi-section sites, redesigns where visual quality matters. Direct-code-first is "more acceptable" only when the task is mostly technical, a bug fix, the user already provides a precise design system, or the task is structural rather than visual.

- **Explicit exclusions / when not to use:**
  - Not for mobile apps, native screens, or phone flows (that is the mobile image skill, which names this skill as an exclusion).
  - Not for bug fixes, structural refactors, or work where a precise design system is already supplied.
  - Not the right tool when image generation is unavailable: the skill makes generation mandatory for visual work and defines no fallback.
  - Not an audit-and-patch of an existing repo. "Redesign" here means a new visual reference plus a new implementation.
  - Not a brand-guidelines board, logo system, or `DESIGN.md` for Google Stitch.
  - Not "the user already supplied a screenshot/Figma frame; convert that artifact." The procedure generates new images and treats those as the source of truth. A user-provided mock is never a step in the workflow.
  - The name `image-to-code` will false-trigger on "turn this screenshot into React." Route that elsewhere unless the user wants a fresh art-directed concept that is then coded.

- **Inputs it expects / outputs it produces:**
  - Input: a visual website brief (site type, optional section count, vibe words). No screenshot required. No existing repo required.
  - Intermediate output: one or more generated section images, plus detail/regen images, plus an internal extraction (text, type, spacing, color, components).
  - Final output: implemented website files that match the images, created only after analysis. Does not produce `DESIGN.md`. Does not produce a written audit.

- **Dependencies / tools / scripts:** Requires image generation to be available, then a coding environment. Names Codex repeatedly. No script, no MCP server, no package list, no font CDN, no icon library.

- **Overlaps & conflicts:**
  - **vs imagegen-frontend-web:** Near-fork. Same theme/hero/section engines, same 4/8/12 packs, same slop copy and fake-brand list, same "choose 4 components and 2 motions." Web is images-only and stricter: always one horizontal image per section, hard defaults (landing = 6, full site = 8), aspect ratios, composition-anchor quotas, narrative spine, second-read moment, CTA and background-mode variation, gradient allow/ban lists, conversion path. This skill adds analysis and code, allows multi-section boards outside Codex, uses density 3 / spacing 9 (web is density 4 / spacing 8), and lacks web's layout-variation and conversion dials. It has three extra dials (analysis precision, generation eagerness, UI simplicity). Its signature list has 11 items, not 12. Hero constraint here is line count (1–3 lines); web's is word count (5–10 words). Loading both will double-generate and disagree about whether a collage is ever legal and whether code should be written.
  - **vs imagegen-frontend-mobile:** Disjoint platform. Mobile explicitly excludes "image-to-code," websites, and code. Do not co-route.
  - **vs brandkit:** Brandkit makes one identity-deck image (logo, swatches, type specimen). This skill makes website section comps and then code. A brand kit is not a landing page. Sequence only if the user wants identity first and a site second; they are different outputs.
  - **vs stitch-design-taste:** Stitch writes a semantic `DESIGN.md` for Google Stitch and does not generate images or site code. This skill never mentions Stitch. Shared anti-slop vocabulary (purple gradients, centered repetition, nested cards, fake brands) but Stitch is far more numeric (hex, 1400px, 44px, spring 100/20, banned Inter). This skill will not satisfy "give me a DESIGN.md."
  - **vs redesign-existing-projects:** Direct trigger collision. This skill lists "a redesign" and "a more modern website" as image-first triggers. Redesign says scan the existing codebase, diagnose, patch in place, do not rewrite, keep the current CSS stack. Prefer redesign when a repo exists and behavior must survive. Prefer this skill when the user wants a new visual concept generated as images and then built. Redesign encourages negative-margin overlap and "true glassmorphism"; this skill treats stacked glass and container prisons as slop and does not ask for overlap.
  - **vs design-taste-frontend / v1 (not read in this batch):** Those are the likely greenfield code-taste siblings. Use them when the user wants tasteful frontend code without an image-generation step. Use this skill only when the pipeline must be generate-image → analyze → match in code.
  - **vs minimalist / brutalist taste skills:** This skill can dial toward clean or editorial, but it is a general premium art-direction pipeline, not a doctrine file for those aesthetics.
  - **vs Emil motion skills and GSAP skills:** Motion here is "implied energy" in the image (pick 2), not implementation. Do not route scroll, spring-library, or animation-review requests here.
  - **vs ui-ux-pro-max / ui-ux-design:** Those are reference catalogs. This skill does not look anything up.

- **Router signals:**
  - Route here: "image first then code the website," "generate the design and implement it," "Codex landing page," "build a premium marketing site from a visual concept," "hero section then code it," "8-section landing page, make it real," "art-directed portfolio site in code," "don't give me a generic template, design it then build it," "section reference images and a faithful implementation," "startup site where taste matters, then implement."
  - Do not route here: "convert this screenshot / Figma / pasted mock to code" (it will ignore the supplied image and generate a new one), "upgrade my existing repo without rewriting," "mobile app screens," "logo and brand guidelines board," "write DESIGN.md for Stitch," "just the images, no code," "fix this CSS bug," "add GSAP scroll animation," "audit accessibility of my current page."

- **Quality notes:**
  - The filename/frontmatter promise "image-to-code" reads like screenshot-to-code. The body is generate-your-own-images-then-code. Highest misroute risk in this batch.
  - Heavy internal duplication: the one-image-per-section Codex rule is restated in sections 4, 10, 18, 36, and 38. Sections 29–32 closely track imagegen-web's slop, type, rhythm, and spacing sections, with small omissions (no "powerful solution" copy ban; no marquee/KPI slop section).
  - "Infinite brand marquee strip" is an allowed signature component. The web sibling later bans infinity logo strips. This file never reconciles marquee-as-component vs marquee-as-slop.
  - No fallback if image generation is unavailable, despite the workflow being mandatory for visual tasks.
  - No named fonts, hex values, breakpoints, or stack. An implementer can satisfy the letter of the skill with almost any CSS approach, which makes output less comparable to Stitch/redesign.
  - "Outside Codex, compact boards are allowed" vs the web skill's absolute ban is an unresolved fork, not a documented handoff.
  - No truncation. The file ends cleanly at section 38. No broken links. No scripts.

---

### ui-ux-taste-imagegen-frontend-web

- **Path / files:**
  - `skills/ui-ux/ui-ux-taste-imagegen-frontend-web/SKILL.md` — 37,841 bytes, 987 lines. Single file. Elite website image art direction. Sections plus two "READ FIRST" banners. Ends at section 21. Images only; the workflow never tells the model to write code.

- **Frontmatter:**
  - name: `imagegen-frontend-web`
  - description: "Elite frontend image-direction skill for generating premium, conversion-aware website design references. CRITICAL OUTPUT RULE — generate ONE separate horizontal image FOR EVERY section. A landing page with 8 sections produces 8 images. Never compress multiple sections into one image. Enforces composition variety (not always left-text / right-image), background-image freedom, varied CTAs, varied hero scales (giant / mid / mini minimalist), narrative concept spine, second-read moments, and a single consistent palette across all images. Optimized for landing pages, marketing sites, and product comps that developers or coding models can accurately recreate."

- **What it does (purpose):**
  This skill turns a website brief into a set of premium, horizontal, one-section-per-image design comps that a developer or coding model could rebuild. It is an art director, not an implementer. The hardest rule, repeated at the top and in section 5, is that a page with N sections produces N separate horizontal images, announced in order ("Section 1 of 8: Hero"), never one tall full-page slice and never a collage. It also forces composition variety so the model does not collapse into left-text/right-image heroes, purple glow, and identical card rows. A single palette, type family, radius, and image grade must hold across every frame so the set reads as one site. Conversion still matters: every section has a job in a hook → proof → educate → convert funnel, even when the design is artistic.

- **Mode:** image-generation. Reference comps for later coding, but this skill itself stops at images.

- **Platform & stack scope:**
  Desktop/web marketing and product sites: landing pages, marketing sites, product pages, portfolios, hero sections, full website templates, fintech/SaaS/agency/e-commerce comps. Output aspect is horizontal only: 16:9, 16:10, or 21:9 (hero usually 16:9 or 21:9; denser sections may be 16:10). No React, Tailwind, Stitch, or mobile mockups. "Mobile-implied fidelity" means the desktop comp should visually suggest tap-friendly targets, readable captions, and a sane single-column stack — it does not generate phone screens. No image-model product is named. If the model can render only one image per call, it must continue sequentially in the same response until the set is complete.

- **Aesthetic stance / opinions:**
  Awwwards-level, art-directed, premium, memorable, structured, readable, breathable, implementation-friendly. Anti-defaults: centered dark hero, purple/blue AI glow, floating blobs, dashboard-card spam, beige-serif "luxury," messy "creative," text-only pages, cloned sections. Left-text/right-image is legal but is called the most overused AI pattern and should not be the first instinct. Backgrounds are a primary tool (full-bleed, duotone, diptych, vignette), not a risk — except when the brief demands restraint. Gradients are allowed when they are low-chroma and palette-matched; rainbow, purple-to-blue, pink-to-orange, neon, and gradient text are slop. Mini-minimalist sections are confident restraint, not weakness. One disciplined "second-read" motif per page. Do not ship default "neutral SF startup" when the brief names an industry or region.

- **Key contents:**

  **Hard output rule (top + section 5):**
  - 1 section → 1 image; 4 → 4; 8 → 8; 12 → 12.
  - "landing page" with no count → 6 sections → 6 images.
  - "full website template" / "full website" / "marketing site" → 8 images.
  - "product page" or "portfolio" with no count → 6 images.
  - "hero" → 1 image.
  - Never combine sections, never one tall page slice, never one "best" image plus a skip, never a collage substituted for the set.
  - If the count is ambiguous, default high.
  - Announce: commit out loud ("Generating N horizontal images, one per section") and label each "Section X of N: <name>".
  - This rule "overrides any model default that wants to collapse output into a single image."
  - Section size should vary on purpose: some large and art-directed, some mini and mostly negative space, some medium editorial. Spacing between sections still feels even.

  **Hero composition bias (top + section 4):** Before using left-text/right-image, consider centered over background, bottom-left over image, bottom-right, top-left lead, stacked center, image-as-canvas, off-grid editorial, mini minimalist, or right-text/left-image. Pre-output check: "Am I drafting text-left/image-right out of habit?" Absolute hero rules: strong opening scene, clean, not overcrowded, headline usually 5–10 strong words not a paragraph, concise support copy, negative space and contrast, no pills/fake stats/badges/tiny logos. Prefer medium/normal/light elegance, tight tracking, controlled line count, strong scale contrast. Avoid extra-bold shouting, gradient text as fake premium, 6-line startup headings. No giant meaningless outline numbers, cheap SVG filler, AI blobs, random orbs. Use type, crops, layout tension, materials, framing.

  **Dials (section 1):**
  - `DESIGN_VARIANCE: 8` (1 rigid/symmetrical → 10 artsy/asymmetric)
  - `VISUAL_DENSITY: 4` (1 gallery-airy → 10 packed)
  - `ART_DIRECTION: 8` (1 safe → 10 bold)
  - `IMPLEMENTATION_CLARITY: 9`
  - `IMAGE_USAGE_PRIORITY: 9`
  - `SPACING_GENEROSITY: 8`
  - `LAYOUT_VARIATION: 8` (1 same anchor repeats → 10 bold variety)
  - `CONVERSION_DISCIPLINE: 8` (1 pure moodboard → 10 funnel + premium)
  - User brief always overrides. Do not ask the user to edit the file.

  **Brief-to-direction mapping (section 1):**
  - minimalist / clean / typography-only / swiss / ultra simple → Hero Scale Mini Minimalist; solid surfaces, subtle texture, optional one color-blocked diptych; skip or softest gradient; stacked center; skip the "must include full-bleed" rule.
  - editorial / magazine / art-directed / fashion → Mid Editorial or Giant Statement; editorial side-image, duotone, atmospheric grade; subtle tonal gradients; off-grid offset; strong type contrast.
  - cinematic / atmospheric / premium / luxury / bold → Giant Statement; full-bleed with tonal overlay, soft radial vignette + product, micro-noise gradient; cinematic palette-matched gradients; bottom-left over image, centered low, or image-as-canvas.
  - SaaS / product / dashboard / fintech / infra → Mid Editorial; solid + inline asset, flat block + detail crop, occasional side-image; very subtle gradients; product framing and trust; slightly higher implementation clarity.
  - agency / creative studio / portfolio → Giant Statement or Mini Minimalist, chosen decisively not averaged; vary full-bleed, diptych, duotone; editorial color washes; off-grid, poster-like.
  - e-commerce / shop / store / product page → Mid Editorial, product-led; full-bleed product photo, vignette + crop, flat block + detail; gradients must not compete with the product; unmistakable CTAs.
  - Silent brief → defaults plus confident background variety; pick one Hero Scale decisively.
  - Never force full-bleed where the brief asks for restraint; never strip atmosphere where the brief asks for it.

  **Combinatorial engine (section 2)** — one choice per category, executed clearly, not mashed:
  - Theme (1 of 4): Pristine Light (off-white/cream/paper, sharp dark text); Deep Dark (charcoal/graphite/zinc, elegant glow only when justified); Bold Studio Solid (oxblood, royal blue, forest, vermilion, or emerald with crisp UI); Quiet Premium Neutral (bone, sand, taupe, stone, smoke).
  - Background character (1 of 4): subtle technical grid/dots; pure solid with soft ambient gradient; full-bleed cinematic imagery with contrast control; quiet textured paper/material.
  - Type character (1 of 6), described as likenesses not CSS stacks: Satoshi-like clean grotesk; Neue-Montreal-like refined grotesk; Cabinet/Clash-like expressive display; Monument-like compressed statement; elegant editorial serif + sans; Swiss rational sans with strong hierarchy. "Never drift into boring default web typography." Inter is not named.
  - Hero architecture (1 of 6): Cinematic Centered Minimalist; Asymmetric Split; Floating Polaroid Scatter; Inline Typography Behemoth; Editorial Offset; Massive Image-First with restrained text.
  - Section system (1 of 6): strict modular bento; alternating editorial blocks; poster-like stacked storytelling; gallery-led cadence; Swiss grid; asymmetric premium marketing flow.
  - Signature components: exactly 4 of 12: Diagonal Staggered Square Masonry, 3D Cascading Card Deck, Hover-Accordion Slice Layout, Pristine Gapless Bento Grid, Infinite Brand Marquee Strip, Turning Polaroid Arc, Vertical Rhythm Lines, Off-Grid Editorial Layout, Product UI Panel Stack, Split Testimonial Quote Wall, Oversized Metrics Strip, Layered Image Crop Frames.
  - Motion-implied (exactly 2): scrubbing text reveal, pinned narrative, staggered float-up, parallax image drift, smooth accordion expansion, cinematic fade-through. Explicitly "not coding instructions."
  - Composition anchor (1 per section; at least 3 different anchors on the site; do not open on the AI default): Centered statement; Top-left lead with support bottom-right; Bottom-left text over background image; Bottom-right CTA cluster; Left-third caption + right-two-thirds visual (classic — sparingly, never twice in a row); Right-third + left-two-thirds (inverted classic); Centered low (text in lower 40% over the image); Off-grid editorial offset; Stacked center (label/headline/sub/CTA all centered); Image-as-canvas with text in a clean safe area.
  - Background mode (1 per section, must vary): solid + inline asset; subtle texture/paper/grid; full-bleed image + tonal overlay (text stays readable); editorial side-image 50/50, 60/40, or 40/60, invertible; image as entire visual + text in a safe area; flat color block + small product/detail crop; cinematic tonal gradient (palette-matched, low chroma); atmospheric photo with a single-tone grade; duotone (two-color, palette-locked); soft radial vignette + product crop; micro-noise gradient over solid; color-blocked diptych.
  - CTA variation (vary at least once; primary action stays unmistakable): classic primary pill; outline/ghost; underlined inline link with arrow; banner-style full-width; oversized headline + tiny CTA hint; CTA as caption under a strong visual.
  - Hero scale (pick 1 for the page): Giant Statement (massive type, large image, dominant first viewport); Mid Editorial (balanced, cinematic, not screen-filling); Mini Minimalist (tiny logo + short statement + thin CTA, almost no image, lots of negative space).
  - Narrative spine (pick 1, thread through visuals and short copy): Artifact/collectible; Journey/pilgrimage; Tool/precision instrument; Living system/garden; Stage/spotlight; Archive/dossier.
  - Second-read moment (exactly 1, must aid scan order or brand recall): asymmetric bleed that still respects hierarchy; one oversized punctuation or numeral; a single unexpected material switch (paper vs gloss vs metal); a narrow vertical side-rail editorial note; a macro crop that carries brand color. No gimmick-for-gimmick.

  **Frontend reference rule (section 3):** every image must show layout, hierarchy, spacing, type scale, rhythm, CTA priority, component styling, image treatment, and the design system. No vague abstract art when the request is frontend. Default to website comps, not mood art, unless mood art is explicitly requested.

  **Image-first art direction (section 7):** images are mandatory material, not decoration. Prefer art-directed photography, product imagery, editorial imagery, crops, framed panels, layered compositions, image-led heroes, storytelling blocks. Several sections of a multi-section page should include imagery. A hero should usually contain a strong visual. Avoid tiny useless thumbnails, random decorative images, one hero image then a text-only rest of page, and fake UI panels used instead of visual variety. Do not become text-only or card-only unless the user explicitly wants that.

  **Creativity escalation (section 6):** do not settle for the first obvious layout. Actively increase at least 3 of: stronger composition, more distinctive type, more confident scale contrast, more memorable hero, more interesting image treatment, more expressive section rhythm, more original framing/cropping, more art-directed tension, more surprising but clear structure. Bold and controlled. Asymmetry only when it improves the page. Do not confuse creativity with clutter or density.

  **Anti-slop (section 8):**
  - Layout: endless centered sections; identical card rows; cloned left-text/right-image; lifeless perfect symmetry; fake complexity; empty decorative space with no purpose.
  - Visual: default purple/blue AI gradients; too many glowing edges; floating spheres/blobs; glassmorphism stacked without reason; random futuristic details; over-rendered noise hiding the layout.
  - Type: giant heading + weak tiny subcopy; too many font moods; awkward line breaks; lazy all-caps; gradient headline as a shortcut for premium.
  - Copy bans: unleash, elevate, revolutionize, next-gen, seamless, powerful solution, transformative platform.
  - Fake brands: Acme, Nexus, Flowbit, Quantumly, NovaCore, "obvious nonsense wordmarks."
  - Density: over-packed sections, card overload, tiny spacing between major sections, filling every empty area, walls of content.
  - Carousel/marquee slop: infinity logo strips repeating the same 6 blobs; unreadable "trusted by" mosquito-logo tickers; auto-play hero dots with no semantic purpose.
  - Data/KPI slop: three identical stat columns (the examples given are "99% satisfaction, $10 saved, ∞ scale") unless the user asked for KPIs; fake dashboards with pointless charts.

  **Component execution notes (section 11)** exist for only 8 of the 12 signature components: masonry should feel curated not messy; 3D card deck tactile not gimmicky; accordion slices imply interaction through proportion; bento is gapless and mathematical, mixing large visual blocks with smaller dense panels; polaroid arc is styled not scrapbook-random; off-grid stays readable; product UI stacks imply a product story and avoid generic fake dashboards; vertical rhythm lines must not become clutter. No writeups for marquee, testimonial wall, metrics strip, or layered crop frames.

  **Spacing (sections 10 and 12):** vary rhythm (density, image-to-text, alignment, scale, whitespace, card grouping, background intensity, tempo) without random jumps. Slightly more blank space between sections than a default AI page. Even vertical spacing unless there is a strong reason. Denser sections separated by calmer ones. Smaller sections still get enough surrounding space. Feel: open, composed, balanced, confident, breathable.

  **Color and material (section 13):** one palette for the whole site: 1 primary brand anchor, 1 secondary supporting tone, 1 accent used sparingly for CTA/highlight, plus a neutral scale (background, surface, text, hairline). No full theme swap per section. Full-bleed photos must be graded to the palette; overlays keep text readable; the accent stays the accent on every background. Allowed gradients: low-chroma ink→graphite, cream→sand, ivory→warm grey; single-hue atmospheric grades; soft vignettes and radial depth; noise-textured gradients; editorial color washes. Banned gradients: rainbow/mesh blobs; purple-to-blue "AI" defaults; pink-to-orange "creator" defaults; purposeless neon and glow halos; gradient text; gradients that compete with imagery. Do not retreat to plain white by default when the brief wants atmosphere. Materials when appropriate: paper, glass, brushed metal, soft blur, tactile matte, editorial photo grade — structure must stay readable.

  **Media (section 14):** allowed art-directed product visuals, refined editorial photography, UI crops, abstract forms with structural purpose, framed objects, premium texture, campaign visuals. Avoid irrelevant scenery, stock clichés, decorative junk, visuals that overpower hierarchy.

  **Section packs (section 15):** identical 4, 8, and 12-item lists as image-to-code (Hero through CTA+footer). These are content menus. The count rule in section 5 still governs how many images.

  **Continuity (sections 5 and 16):** across frames, lock palette, accent, type family and scale, CTA family (style may vary, identity may not), radius, image treatment (grade, materials, framing), tonal voice. Variation allowed in composition anchor, background mode, section size/density, and which second-read moment appears. Over-variation that breaks brand recall is failure.

  **Clarity check (section 17):** 21 questions. Distinctive ones: exactly one second-read moment; anchors and background modes mixed; hero scale executed; conversion path hook → proof → action; palette consistent; each image horizontal and one-section-only; image count equals section count; hero is not a reflexive left-text/right-image. If the count is wrong, regenerate the missing sections.

  **Extra edge (section 18), apply unless the user opts out:**
  - Vary foreground/background intensity at least twice (lighter → richer → calmer).
  - One unmistakable primary action per major viewport tier; secondaries must look secondary (scale, outline, ghost).
  - At least two distinct image crops across a multi-section site (macro product + environment, or portrait editorial + widescreen artifact).
  - Charts, sparklines, and graphs only for analytics, pricing, infra, or observability brands. Otherwise proof is human: quotes, receipts, timelines, workflow screenshots.
  - Match palette and type temperament to a named industry or region.
  - Composition reject rules: same anchor more than 2 sections in a row; same background mode more than 3 in a row; a non-minimalist set where every section is inline-asset and no full-bleed ever appears. Non-minimalist multi-section sites need at least one full-bleed or duotone/atmospheric background and at least one mini-minimalist section. For minimalist/typography-only/swiss/ultra-simple briefs, that push is suspended.

  **Response behavior (section 19):** 16 steps (numbering is broken: two items numbered 5, then 7, so item 6 is missing). Ends at generate every labeled image. "Do not stop early. Do not summarize. Do not return only one image." Do not ask unnecessary follow-ups.

  **Examples (section 20):**
  - "make a hero section for an AI startup" → 1 horizontal image; Mid Editorial or Giant Statement; bottom-left text over full-bleed product/atmosphere; dark tonal overlay; outlined inline CTA + small label; Deep Dark or Bold Studio Solid; one accent; no dashboard spam; no purple glow.
  - "design 8 sections for a fintech website" → 8 images; Mid Editorial; anchors vary (centered low, right-third caption, bottom-left over a chart visual, stacked center for the close); background mix includes solid, one full-bleed, and an editorial side-image; one palette such as ink + paper + one accent; path hook → proof bar → features → use case → testimonial → pricing → FAQ → final CTA.
  - "creative agency landing page, 12 sections" → 12 images; Giant or Mini, decisive; off-grid 2–3 times; full-bleed at hero and showcase, side-image at case studies, solid + accent for process; one bold accent throughout; closing CTA is mini minimalist with a single primary action.

- **Explicit triggers / when to use:** The skill body says "when the user asks for a frontend design" and then generates images. The description scopes it to premium website design references, landing pages, marketing sites, and product comps. Trigger when the deliverable is the pictures: a hero comp, a sectioned landing-page concept, a full website visual template, a portfolio or product-page art direction, "Awwwards-style" website frames, "give me the sections as separate images."

- **Explicit exclusions / when not to use:**
  - The body never says "do not write code" as bluntly as the mobile skill, but the workflow has no implementation step and section 2 says the engine is not coding instructions. If the user wants files, components, or a running page, this skill is the wrong terminal skill (hand to image-to-code or a code taste skill after, or instead).
  - Not mobile app screens, phone mockups, onboarding flows, or iOS/Android UI.
  - Not a logo system or brand-guidelines board (one grid image of an identity).
  - Not Google Stitch `DESIGN.md`.
  - Not an in-place redesign of an existing codebase.
  - Not a single combined moodboard, contact sheet, or tall full-page render. Those outputs violate the primary rule.
  - Not abstract mood art unless the user explicitly asks for mood art.

- **Inputs it expects / outputs it produces:**
  - Input: a website brief (type, vibe, optional section count, industry). No screenshot, no repo, no brand tokens required. References are not a defined ingest step (unlike brandkit).
  - Output: N horizontal images, one per section, labeled, sharing one palette and type system. No code, no DESIGN.md, no token export.

- **Dependencies / tools / scripts:** An image generator capable of multiple sequential images in one response. No named model, no script, no MCP, no font files.

- **Overlaps & conflicts:**
  - **vs image-to-code:** Same DNA, stricter image contract, no code. See the previous skill for dial and list deltas. Additional conflicts: this file bans marquee tickers and fake KPI trios, while still offering "Infinite Brand Marquee Strip" and "Oversized Metrics Strip" as signature components. image-to-code allows Codex-external collages; this file never does. This file's landing-page default is 6 images; image-to-code has no such default. Hero copy length differs (5–10 words here vs 1–3 lines there). If the user says "design and build," do not stop in this skill.
  - **vs imagegen-frontend-mobile:** Platform split is clean. Web = horizontal website sections, no device frame. Mobile = phone mockups, flows, no websites. A "responsive landing page" is still this skill, not mobile. An "app onboarding" is mobile, not this skill. Do not satisfy a website request with phone frames or a mobile request with 16:9 sections.
  - **vs brandkit:** Brandkit's default is one 3×3 (or 2×3) board containing logo, construction, swatches, type, and a small UI fragment. This skill forbids putting many sections in one frame and is not about the logo. "Brand guidelines" and "identity deck" go to brandkit. "Landing page sections" stay here. Brandkit allows two accents and, for voice brands, lilac/purple glow; this skill allows one accent and bans purple-blue AI gradients.
  - **vs stitch:** Both want premium non-generic marketing UI and both ban 3-equal-card rows, purple neon, and AI copy. Stitch's output is a markdown design system for Google Stitch, with banned Inter, max-width 1400px, and no overlapping elements. This skill's output is images, and several of its hero options put text over images (bottom-left over background, image-as-canvas, centered low). That overlay approach conflicts with Stitch's "text must never overlap images" rule. Do not feed these images to Stitch as if they already obey DESIGN.md.
  - **vs redesign-existing-projects:** Redesign edits a repo. This skill does not read a repo. Shared dislike of equal card rows, purple gradients, and centered sameness. Redesign wants overlap via negative margins and recommends glassmorphism; this skill treats stacked glass as slop and does not prescribe overlap as a code technique.
  - **vs design-taste-frontend (unread here):** Likely the code implementation of similar taste. Route code requests there or to image-to-code. Route "show me comps" here.
  - **vs minimalist-ui / brutalist-ui (unread):** This skill already has an explicit minimalist/swiss/typography-only mapping that suspends full-bleed. A request whose whole point is the minimalist or brutalist doctrine should still be checked against those skills; a request for minimalist website pictures can stay here.
  - **vs motion skills:** Motion is implied in the still image only.

- **Router signals:**
  - Route here: "one image per section," "landing page comps," "horizontal hero frames," "Awwwards website references," "8 section images," "marketing site mock, no code," "don't use the left-text right-image hero," "full-bleed website concept," "product page visual," "portfolio page as separate section renders," "website template images," "fintech marketing site concepts."
  - Do not route here: "now code it," "implement in Next.js," "match this in Tailwind" (hand off), "iOS screens," "app flow," "brand kit," "logo board," "DESIGN.md," "redesign my current CSS," "one tall full-page mockup," "put the whole site in a single image," "screenshot to code."

- **Quality notes:**
  - Section 19 numbering bug: the response steps go 1, 2, 3, 4, 5, 5, 7… Item 6 was never numbered. The second "5" is the visual-combination step. The procedure is still recoverable.
  - Internal contradiction: "Infinite Brand Marquee Strip" is a recommended signature component (section 2) and infinity logo strips / unreadable trusted-by tickers are banned slop (section 8). The file never says how a marquee can be the component without being the slop.
  - Section 11 documents 8 of 12 signature components and drops marquee, split testimonial wall, oversized metrics strip, and layered image crop frames.
  - The description's example "a landing page with 8 sections produces 8 images" is consistent with the count rule, but an unspecified "landing page" defaults to 6, not 8. Only "full website" / "marketing site" default to 8. Easy to misread the description as "landing pages are 8."
  - "Does not write code" is implied, not stated as a hard ban. A model can obey the banners and still start coding. The mobile skill is explicit; this one should be treated as images-only by the router anyway.
  - No hex codes, no breakpoint pixels, no font files. Type guidance is "Satoshi-like" / "Neue-Montreal-like," which is not implementable as a unique family without a later skill.
  - No truncation. Ends cleanly at section 21. Duplicates the hard rule at top and in section 5 on purpose.
  - No cross-reference to image-to-code, so nothing tells the model to stop before coding.

---

### ui-ux-taste-imagegen-frontend-mobile

- **Path / files:**
  - `skills/ui-ux/ui-ux-taste-imagegen-frontend-mobile/SKILL.md` — 41,791 bytes, 1465 lines. Single file. Longest in the batch. Sections 1–38. Mobile screen and flow images only.

- **Frontmatter:**
  - name: `imagegen-frontend-mobile`
  - description: "Elite mobile app image-generation skill for creating premium, app-native screen concepts and flows. Designed for iOS, Android, and cross-platform mobile products. Prioritizes clean hierarchy, comfortably readable text, strong multi-screen consistency, controlled color palettes, non-generic creative direction, textured surfaces, image-led composition, tasteful custom iconography, and clean phone mockup framing. By default, screens should be shown inside a subtle premium iPhone or similar phone mockup with a visible frame, while the main focus stays on the app content itself. This skill generates images only. It does not write code."

- **What it does (purpose):**
  This skill is an art director for premium, app-native mobile screen images and multi-screen flows. It generates the screens directly, locks an internal design bible so later screens cannot drift, and presents them in a consistent phone mockup whose frame stays visible but does not overpower the UI. It is explicitly not a website skill and explicitly not a coding skill. It spends as much space on consistency, readability, safe areas, and logical flow as on visual novelty. "Not always simple, always clean" is the complexity rule: richer imagery and texture are encouraged, clutter and tiny type are not. Category biases retune the same system for fintech, health, productivity, social, commerce, and wellness rather than forcing one look.

- **Mode:** image-generation. The description and sections 3, 36, and 38 forbid code.

- **Platform & stack scope:**
  iOS-native premium, Android-native premium, or cross-platform premium neutral. The model must pick one and stay there. Default frame: clean iPhone-style for iOS or neutral premium, Android-style for Android-native, subtle generic phone for cross-platform. No SwiftUI, React Native, Flutter, or HTML — the skill names those only to ban them. No website, landing page, or desktop dashboard. No Google Stitch. No named image model. No required pixel size for type (the rule is qualitative: if text feels small, it is unfinished). No safe-area pixel insets are specified; awareness is visual.

- **Aesthetic stance / opinions:**
  App-native, premium, calm, readable, believable, flow-aware, art-directed, non-generic, palette-controlled, consistent. Anti-defaults listed up front: fake fintech dashboards with random charts; one pretty screen plus filler; too many floating cards, pills, and tags; no safe-area awareness; weak navigation; phone-sized websites; gradient-heavy Dribbble clones; purposeless glassmorphism; tiny type; too much above the fold; cloned onboarding; fake complexity; sterile flat backgrounds; generic palettes; purple-blue startup clichés; random bright colors; generic developer-tool icon sets; empty "simplicity"; design-system drift across a set; inconsistent device frames; frames that dominate the content. Texture, photography, and custom-feeling icons are part of taste, not optional garnish. Lucide-like line icons are the template tell to avoid.

- **Key contents:**

  **Dials (section 1),** all defaulted high except density and texture:
  - `DESIGN_VARIANCE: 8`
  - `VISUAL_DENSITY: 3` (airy)
  - `ART_DIRECTION: 9`
  - `PLATFORM_AWARENESS: 9`
  - `FLOW_VARIETY: 8`
  - `IMAGE_GENERATION_EAGERNESS: 10`
  - `SPACING_GENEROSITY: 9`
  - `CLARITY_DISCIPLINE: 10`
  - `IMAGE_CREATIVITY: 9`
  - `TEXTURE_STRENGTH: 7`
  - `COLOR_PALETTE_DISCIPLINE: 10`
  - `NON_GENERICITY: 10`
  - `COMPLEXITY_WITH_CONTROL: 8`
  - `CONSISTENCY_STRENGTH: 10`
  - `FLOW_LOGIC_DISCIPLINE: 10`
  - `MOCKUP_FRAME_DISCIPLINE: 9`
  - `TEXT_READABILITY_PRIORITY: 10`
  - `CONTENT_FIRST_MOCKUP_BALANCE: 10`
  - `MIN_TEXT_SIZE_DISCIPLINE: 10`
  - Prompt mapping: "clean" lowers density and raises clarity; "premium iOS" biases elegant restraint and native hierarchy; "Android" biases stronger Material-like structure, app bar, and navigation clarity; "creative social app" raises variance and image creativity without losing readability; "fintech," "health," or "productivity" raise trust, calm, and structure. Do not force ultra-simple minimalism. Do not be lazy with screen count.

  **Platform mode (section 2):** choose one before drawing.
  - iOS: cleaner top areas, tab-bar clarity, safe areas, elegant spacing, restrained chrome, calm hierarchy, native-feeling sheets and cards, polished not overdecorated.
  - Android: stronger component rhythm, clearer app bar, bottom navigation clarity, sheet logic, card/list structure, slightly firmer framing, more explicit state clarity.
  - Cross-platform neutral: clean safe areas, universal navigation, clear hierarchy, less platform ornament, broadly buildable.
  - Do not mix iOS and Android patterns carelessly.

  **Screen count (sections 3–4):** the deliverable is images, not a prose description. 1/2/3/5/7 requested screens → that many images. Onboarding → multiple distinct screens, not one. Auth → separate sign-in / sign-up / recovery when useful. "App concept" → a meaningful set, not one hero mockup. Better many readable screens than one tiny-text board. Extra detail images or clean regens when a detail is unclear.

  **No crop (section 5):** do not crop settings, onboarding copy, or a small card out of a previous board. Generate a fresh screen or detail render in the same design language.

  **Design bible (section 6), lock before screen 2:** platform mode, device frame style, device scale, palette logic, type mood, type scale rhythm, spacing system, corner radius logic, icon style, illustration/imagery treatment, texture intensity, decorative asset language, navigation model, card and list behavior, button styling, shadow language. Screen 3, 4, or 5 must not become a different app.

  **Consistency vs variation (sections 7 and 32):** keep brand mood, type hierarchy, palette, safe areas, navigation, component family, surface, card treatment, background logic, image framing, decorative accents, device presentation, product identity, core spacing, mockup quality. Vary composition, feature emphasis, image placement, screen purpose, visual tempo, top-area composition, image-to-text balance, density, card vs list, CTA placement, module proportions, background treatment, texture intensity, creative-asset use. Varied but unified. Do not randomize for its own sake.

  **Logical flow (section 8):** screens are a walkthrough, not a loose collection. Example orders: onboarding → auth → home; home → browse → detail; profile → settings → edit profile; cart → checkout → confirmation; dashboard → activity → detail; welcome → permissions → personalized home. Internally answer why screen 2 follows screen 1.

  **Mockup frame (sections 9–10):** device frame is on by default. Remove it only if the user explicitly asks for raw screen-only output, the concept clearly benefits from borderless presentation, or they want UI sheets/assets instead of full phone compositions. Rules: one device style across the set unless mixed devices are requested; consistent scale; centered or disciplined alignment; even outer margins; the phone must not touch canvas edges; no awkwardly cropped frames; no inconsistent bezels or random frame sizes; soft controlled shadows; the frame supports the UI and does not overpower it. Multiple phones in one composition: same scale, equal gutters, clean alignment, no random overlap unless explicitly art-directed. Borderless fallback still needs equal outer margins.

  **Onboarding (section 11):** multiple distinct screens; vary image/text/CTA balance; short copy; first screen especially clean. Avoid 3 identical icon+headline slides, too much copy, giant meaningless blobs, fake motivational filler, early rating/review prompts, cluttered first-run.

  **First screen (section 12):** applies to onboarding, home, auth, intro, welcome, and dashboard. One focal point; controlled top area; short headline; do not bury the CTA; must work on a normal phone without feeling cramped; imagery behind text needs fades, masks, or scrims. Prefer 1–3 short lines, concise support, one next action. Avoid a wall of text, micro-labels, overlapping cards, fake enterprise complexity, and "a website hero inside a phone frame."

  **Safe area and navigation (sections 13–14):** respect status bar, top bar/title, bottom navigation, home indicator, sheet docking, gesture space. Do not put critical UI in unsafe zones. Do not make edge-to-edge posters with no functional logic. Use tab bar/bottom nav for major sections, stack feel for drill-down, sheets for secondary tasks, segmented controls for local switching, app bars where useful. Do not overload bottom nav, hide the main path, or make every action equal.

  **Clean layout (section 15):** no box-in-box-in-box, no floating surfaces everywhere, no 5 levels of framing, no dashboard clutter, no tiny widgets packed together, no fake OS labels, no decorative pills and micro-status. Prefer fewer clearer containers and one strong structural move.

  **Imagery, texture, type-over-image, assets (sections 16–19):**
  - Use photography-led onboarding, editorial blocks, image-backed headers, lifestyle/product imagery, scenic backgrounds, illustration entry screens, layered media cards, bold covers, strips/shelves/carousels, background images partly revealed behind type. No lazy filler thumbnails.
  - Textures allowed: soft film grain, subtle noise, paper, light speckle, brushed/frosted, tonal gradient fog, clouded ambient depth, tactile matte, faint grid, blurred photographic layers. Texture supports mood and must not overwhelm text.
  - Image-behind-text: fade to transparent, bottom-to-top gradient, side fade masks, soft blur behind text, partial bleed masked into the background color, edge-to-edge visual with a scrim under headline and CTA. Especially for onboarding, welcome, media, fashion/travel/lifestyle, premium commerce, social, editorial. No raw image under unprotected text, no muddy overlays, no heavy gradient stacks.
  - Creative assets allowed: micro-illustrations, simple geometric motifs, tiny line-art, restrained vector icons, dotted guides, arcs, orbital lines, tasteful starbursts, calm abstract marks, mini diagrams, product-relevant icons, clean sticker accents when suitable. A few are good. No sticker spam, childish doodles unless the brand wants them, or meaningless SVG art.

  **Iconography (section 20):** do not default to generic developer-style or Lucide-like packs, overused dev-tool symbols, or mixed weights. Prefer a custom-feeling, brand-appropriate system with consistent stroke or filled logic and product-specific choices.

  **Anti-AI-tells (section 21):**
  - Visual: purple-blue fintech gradients everywhere; random glass cards; purposeless ambient blobs; fake neon premium; generic Dribbble floating widgets; oversized corner radii on everything; glossy surfaces without hierarchy.
  - Layout: fake chart-dashboard spam; repeated stat cards with no product reason; a home of 12 fighting widgets; cloned screens; giant empty cards; phone-shaped websites.
  - Copy bans: "elevate your life," "unlock your potential," "next-gen finance," "seamless control," "smarter than ever," "transform your day."
  - Fake brands: Acme, NovaCore, Flowbit, Quantix, VeloPay.
  - Clutter: too many pills, badges, tiny labels; fake system markers; meaningless avatar rows; random charts; decorative toggles with no meaning.

  **Style engine (section 22)** — commit to one of each:
  - Theme (1 of 8): pristine light, deep dark, soft wellness neutral, premium monochrome, rich accent-driven, editorial luxe, playful consumer color, calm productivity minimal.
  - Type (1 of 5): clean system-like sans, refined grotesk, expressive premium display + clean body, soft humanist sans, sharper product sans. No family names.
  - Structure (1 of 8): list-led utility, card-led modular, dashboard-led overview, media-led storytelling, profile-led identity, commerce browse/detail, chat-led, wellness calm blocks.
  - Image art direction (1 of 8): editorial photography, cinematic lifestyle, soft illustration-led, tactile abstract, premium product imagery, mixed photo + vector, moody atmospheric backdrops, collage-lite layered imagery.
  - Texture (1 of 8): ultra-subtle grain, matte paper, foggy gradient atmosphere, soft noise wash, blurred image haze, clean flat with one textured hero area, tactile monochrome, low-opacity technical pattern.
  - Palette logic (1 of 8): restrained monochrome + one accent; warm neutral + sharp dark contrast; cool mineral + clean highlight; editorial cream/charcoal/muted accent; rich dark + refined warm accent; wellness soft with controlled saturation; bright consumer with disciplined balance; desaturated premium + one bold hit.
  - Signature components: exactly 4 of 18: large hero metric card, compact stat strip, modular collection grid, media carousel, layered profile header, premium segmented control, bottom action sheet, framed product card stack, progress ring block, message bubble system, settings group cells, photo-led card strip, sticky mini player, collection shelf, habit tracker block, checkout summary card, journal entry card, achievement tile row.
  - Decorative assets: exactly 2 of 10: minimal line icon cluster, abstract orbit lines, dotted arc accents, starburst micro-motif, rounded sticker accent, tiny directional arrow system, fine-grid motif, soft waveform, clean badge glyphs, mini geometric markers.
  - Motion-implied: exactly 2 of 7: springy card lift, sheet rise, tab transition calmness, staggered list reveal, soft dashboard fade-up, parallax header drift, carousel glide. Image cues, not code.

  **Color, originality, complexity (sections 23–25):** one or two accents do the work. Avoid muddy combinations, generic startup gradients, default purple-blue unless specifically justified, random rainbow saturation. Bold, soft, dark, editorial, playful, luxurious, and atmospheric are all allowed if clean. Do not settle for generic fintech, wellness pastel, social-feed clone, productivity dashboard clone, or personality-free ecommerce. Simplicity is not the goal; cleanliness is. Rich layering, depth, imagery, and multiple visual zones are allowed. Noisy complexity, clutter disguised as creativity, and unreadable UI are not. The slogan in the file is "not always simple / always clean."

  **Image system and frames (sections 26–27):** images are not mandatory on every screen. Push them for social, ecommerce, travel, wellness, editorial, food, fashion, content, creator, and marketplace apps. Types: onboarding heroes, profile imagery, product imagery, collection thumbnails, editorial crops, photo-led cards, covers, shelves, galleries, background images under faded text, masked headers, atmospheric layers. Stable aspect ratios and repeatable crops. No filler thumbnails, no one pretty screen and then no imagery, no proportion drift, no collage chaos unless requested.

  **Text and spacing (sections 28–31):** short, believable labels and titles; no lorem overload, long paragraphs, or inspirational filler. If text feels small, the design is unfinished: simplify, cut content, add space, enlarge type, split to another screen, or regenerate. Readable beats clever, dense, and decorative. Strong title/body/label contrast; do not make every screen an oversized headline or every weight the same. Generous space between major blocks; touch-friendly; calm. Separate dense screens from calmer ones in the flow.

  **Category bias (section 33):**
  - Fintech: trust, calm spacing, clear numbers, restrained accents, less fake chart spam, transaction clarity, subtle texture.
  - Health/fitness: calm structure, strong metric hierarchy, motivating but not noisy, readable progress, airy spacing, optimistic imagery or wellness texture.
  - Productivity: clarity, list/card discipline, simple navigation, calm density, strong task hierarchy, minimal but premium visuals.
  - Social: profile and feed rhythm, media moments, hierarchy between creation and browsing, more flow variety, more expressive imagery.
  - Commerce: browse/detail/cart clarity, strong product imagery, stable card proportions, clean checkout, tasteful editorial treatment.
  - Wellness/lifestyle: softer materials, calm type, less noise, breathing room, elegant imagery, tactile backgrounds and soft fades.

  **Regeneration triggers (section 34):** text too small; spacing unclear; navigation feels fake; screen looks like a website; UI crowded; onboarding repetitive; image framing inconsistent; cards too nested; first screen noisy; flow lacks variation; backgrounds too flat; imagery weak or missing; bad fade/mask; decorative assets absent or bland; creative elements too timid; palette generic or muddy; boringly oversimplified; set loses consistency; device framing uneven or sloppy. Do not accept the first mediocre render.

  **Quality check (section 35):** 27 questions. Distinctive ones: feels like an app not a website in a phone; safe areas respected; enough screens; not a lazy under-count; box-in-box absent; flow coherent and logical; creative imagery/texture present; fades protect type; icons not library-default; phone border present, evenly padded, and not stealing attention; text not tiny; design clean without being boringly simple.

  **Response behavior (section 36):** 28 steps from infer category and platform, through design bible, generation, detail renders, mockup discipline, and refinement. Hard ending: "Do not switch into coding mode. Do not write implementation instructions. Do not collapse a requested flow into one lazy collage."

  **Examples (section 37):**
  - "make a premium fitness app" → iOS or cross-platform; multiple screens; clean first screen; calm spacing and metric hierarchy; no fake chart spam; tasteful texture; consistent mockups; readable type.
  - "design a 5-screen ecommerce app" → exactly 5 images; browse, detail, and cart or checkout logic; strong product imagery; fixed media frames; not a generic commerce template; consistent frames; no default icon language.
  - "onboarding flow for a social app" → multiple varied screens; short copy; clean first screen; push imagery, texture, and fades; distinctive but clean palette; logical progression; consistent mockups with balanced outer margins.

- **Explicit triggers / when to use:** The opening "this skill is for" list: onboarding flows, auth flows, home dashboards, profile, settings, chat, ecommerce, fintech, health and fitness, productivity, social, utilities, multi-screen app concepts, premium mobile redesigns. Also any request whose output is mobile screen images or a flow shown on phones.

- **Explicit exclusions / when not to use (stated):**
  - websites
  - landing pages
  - desktop dashboards
  - image-to-code
  - frontend implementation
  - code generation
  - SwiftUI, React Native, Flutter, HTML
  - answering with only text when images can be generated
  - omitting the device frame by default
  Also clearly implied: logo/brand-kit boards, Google Stitch docs, in-repo CSS refactors, GSAP/Emil animation implementation.

- **Inputs it expects / outputs it produces:**
  - Input: app category, optional platform (iOS/Android/cross-platform), optional screen count, vibe. No screenshot required. No codebase.
  - Output: one or more phone-mockup screen images, optional detail renders, a logical flow when multiple screens are requested. Images only. No code, no spec file, no token JSON.

- **Dependencies / tools / scripts:** Image generation only. No script, no icon package install, no font license, no device-frame asset file in the repo (the frame is drawn by the image model).

- **Overlaps & conflicts:**
  - **vs imagegen-frontend-web:** Cleanest split in the batch. Web = horizontal section comps of sites, one image per section, no phone. Mobile = phone-framed app screens and flows, images only, code forbidden in plain language. "Landing page" is web even if it should imply mobile stacking. "App," "onboarding," "tab bar," "iOS," "Android" are mobile even if the user says "screens." Web bans purple-blue gradients outright; mobile bans them "unless specifically justified" and also bans purple-blue fintech gradients as a tell. Web fake brands include Nexus and Quantumly; mobile uses Quantix and VeloPay instead, and shares Acme, NovaCore, Flowbit. Web hero is 5–10 words; mobile first screen is 1–3 short lines.
  - **vs image-to-code:** Mobile names this exclusion. image-to-code will generate website images and then write code. Never chain mobile → image-to-code inside one response; the mobile skill says not to write implementation instructions at all. A later, separate coding task would need a different skill the user did not get from this file (no React Native or SwiftUI guidance exists here).
  - **vs brandkit:** A phone corner crop or app icon may appear inside a brandkit board as an identity application. That is not this skill. This skill is a product flow with navigation, safe areas, and multiple screens. Brandkit's dark-developer and voice modes use cyan/lilac glows that this skill treats as generic. If the user wants the logo and the app, brandkit first (one board), then this skill (the flow), as two routes, not one blended image.
  - **vs stitch:** Stitch is a web/app-agnostic semantic design doc with desktop-leaning rules (1400px container, hamburger collapse under 768px, CSS grid). It can describe mobile-responsive web. It does not produce phone mockups and it does not target iOS/Android component patterns (tab bar vs app bar). Stitch bans overlapping text and images; this skill encourages controlled image-behind-text with fades. Stitch bans emojis, Inter, and pure black with numbers; this skill never mentions Inter, emojis, or hex.
  - **vs redesign-existing-projects:** Redesign can upgrade an existing app's code in any CSS stack, including a mobile web app, without a rewrite. This skill's "premium mobile redesigns" means new screen images of the redesigned app, not patches to a repo. If the user has a React Native or web app repo and says "upgrade it," prefer redesign (or a code taste skill). If they want to see the new mobile UI, use this skill and do not code.
  - **vs ui-ux-motion-mobile-native / write-swift (unread Emil skills):** Those are implementation skills. This skill will refuse to write Swift. Route "implement the iOS app" and "review the animation" away from here.
  - **vs responsive/PWA skills:** A PWA or responsive website is not this skill.

- **Router signals:**
  - Route here: "iOS app screens," "Android app mock," "onboarding flow images," "5-screen ecommerce app," "premium fitness app concept," "phone mockup," "auth flow screens," "mobile fintech UI images," "don't write code, show the app," "tab bar app concept," "cross-platform mobile screens," "profile settings chat screens," "app redesign comps."
  - Do not route here: "build the SwiftUI," "React Native code," "Flutter implementation," "landing page," "marketing site," "desktop dashboard," "turn these screens into code," "website hero," "brand guidelines," "logo," "DESIGN.md for Stitch," "fix my existing mobile CSS," "one collage of every screen" (it forbids lazy collages, but a set of separate images is correct).

- **Quality notes:**
  - The exclusion list is the clearest in the batch. No ambiguity about code.
  - No numeric type ramp, safe-area insets, or corner-radius tokens, despite a 10-point readability dial. "Too small" is a feeling, so two runs can disagree.
  - "Material-like" for Android is a bias, not a Material 3 spec (no color roles, no tonal palettes, no component measurements).
  - Lucide is named as a thing to avoid; no replacement library is named (Phosphor and Heroicons appear only in the redesign skill).
  - Signature list includes "large hero metric card" and "compact stat strip" while anti-tells ban repeated stat cards and fake chart spam. Context is supposed to decide, but the file doesn't say when a metric card stops being a fake stat.
  - "Premium mobile redesigns" in the include list collides with redesign-existing-projects if the router only keyword-matches "redesign."
  - Very long and repetitive (consistency is restated in sections 6, 7, 32, 35, 36, 38). Not truncated. No broken links. No scripts.
  - Does not say what to do if image generation is unavailable, other than the implication that text-only answers are failure.

---

### ui-ux-taste-brandkit

- **Path / files:**
  - `skills/ui-ux/ui-ux-taste-brandkit/SKILL.md` — 16,790 bytes, 798 lines. Single file. No YAML beyond the two frontmatter fields. An image-generation skill for identity boards, not product UI and not a written guidelines PDF/markdown spec.

- **Frontmatter:**
  - name: `brandkit`
  - description: "Premium brand-kit image generation skill for creating high-end brand-guidelines boards, logo systems, identity decks, and visual-world presentations. Trained for minimalist, cinematic, editorial, dark-tech, luxury, cultural, security, gaming, developer-tool, and consumer-app brand systems. Optimized for intentional logo concepting, refined composition, sparse typography, strong symbolic meaning, premium mockups, art-directed imagery, and flexible grid layouts."

- **What it does (purpose):**
  This skill makes one premium brand-kit image that argues why a brand exists: metaphor, logo, and how the system scales across UI, print, image, and detail. The model is cast as identity art director, logo designer, visual-system strategist, and presentation designer. Quality bar is a serious identity-studio guidelines deck: dark charcoal canvas, gridded panels, sparse type, large negative space, memorable simple marks, UI mockups used only as brand applications, texture (halftone, grain, scanline, print), and one strong idea per board. It is not a landing-page generator and not a multi-section website comp. Default deliverable is a single overview image, usually a 3×3 grid.

- **Mode:** image-generation. Identity / brand-system presentation. Not design-system-doc (it does not write `DESIGN.md` or a token file, despite "guidelines" in the description).

- **Platform & stack scope:**
  Presentation boards, not a product surface. Panels may depict browser chrome, terminal frames, app headers, phone corner crops, dashboards fragments, print, packaging, badges, and posters. Those are identity applications, and the skill says mockups are not feature demos. No React, Tailwind, Stitch, iOS, or Android implementation. No required aspect beyond default `4:3` or `16:10`. No font names, no hex codes, no scripts. If the user supplies reference images, match their quality and rhythm, not their content.

- **Aesthetic stance / opinions:**
  Intentional, premium, minimal, coherent, strategic, visually expensive, system-driven, presentation-ready. Anti-outputs: generic logos, random mockups, messy AI moodboards, decoration without a metaphor. Logo must be simple, memorable, symbolic, scalable, ownable, balanced, and usable as icon, wordmark, badge, UI mark, and pattern. Avoid generic lightning bolts unless strongly justified, random animals, fake luxury crests, copied famous marks, overcomplicated symbols, clipart, meaningless sparkles, inconsistent logo variants. The mark should feel researched and reduced. Very little text. Quieter and sharper beats loud SaaS. Accents are muted but powerful and must repeat across panels. One accent can carry the system, but the color model also allows a secondary accent (this disagrees with Stitch and redesign). Generic purple-blue AI glow is discouraged "unless appropriate," and the voice mode actively uses lilac glow, so purple is not globally banned.

- **Key contents:**

  **Five questions every board must answer:** What does the brand represent? What is the core metaphor? How does the logo express it? How does the system scale across UI, print, image, and detail? Why does the whole thing feel ownable?

  **Reference style DNA (quality bar, not a fixed style):** dark charcoal outer canvas; clean grid boards; strong gutters; restrained density; very sparse typography; large negative space; cinematic atmosphere; simple memorable marks; UI mockups as applications; browser chrome / app headers / terminal frames; image-led panels with subtle overlays; halftone, grain, scanline, or print texture; geometric construction diagrams; small labels and page numbers; muted powerful accents; logo repeated across touchpoints; one strong idea per board.

  **Default output:** one brand-kit overview image. Default layout `3×3`. Default aspect `4:3` or `16:10`. Clean presentation grid, consistent gutters, minimal text, connected panels. Allowed layouts: `3×3` full identity system; `2×3` cinematic brand deck; `2×2` compact concept board; `1×3` horizontal brand strip; `4×2` wide contact sheet; custom when requested.

  **Strategy-before-pixels:** infer category, audience, product function, emotional promise, cultural position, trust level, visual world, symbolic metaphor, and what to avoid. Do not pick symbols randomly. Category → symbol table:
  - Developer tool → building, speed, precision, control → cursor, frame, bolt, scaffold, grid.
  - AI assistant → delegation, intelligence, clarity → spark, orbit, signal, path, node.
  - Security → protection, vigilance, boundary → shield, eye, seal, protected core.
  - Gaming/betting → chance, reward, tension, speed → dice, gem, card, signal, trophy.
  - Voice AI → sound, rhythm, command, flow → waveform, mic, orb, speech path.
  - Compliance → trust, order, rules, protection → seal, dog, badge, document, shield.
  - Drone/robotics → flight, control, vision, mission → wing, owl, crosshair, path, zone.
  - Luxury/editorial → taste, material, ritual, restraint → monogram, seal, paper, emboss, mark.
  - Productivity → focus, momentum, clarity → path, check, block, calendar, light.

  **Logo methods — use one, or combine two maximum:**
  1. Monogram + meaning. Examples: `K` + kite/frame/direction; `N` + path/folded system; `S` + sound wave/speech flow; `A` + ascent/architecture/momentum. Use negative space, cuts, folds, or geometry. Not a boring letter icon.
  2. Product action, made abstract: build → frame/scaffold/block/cursor; protect → shield/boundary/watch; convert → switch/arrow/transformation; speak → waveform/mic/pulse; hunt threats → eye/raptor/radar/trace; automate → loop/handoff/path.
  3. Metaphor fusion, subtle and readable. Examples: owl + drone vision; shield + mountain; moon + waveform; dog + compliance seal; dice + mobile game economy; cursor + lightning speed; kite + product frame.
  4. Negative space: hidden arrow, protected center, cutout initial, internal path, folded corner, eye formed by crossing shapes. Must be crisp.
  5. Construction geometry: circles, diagonal cuts, grids, frames, modular blocks, layered cards, orbital paths, crosshairs, measured linework. One panel may show the construction.

  **Board rhythm:** do not make every panel equally loud. Sequence quiet, functional, emotional, technical, atmospheric, detailed. A strong board uses a large calm cover, one digital mockup, one image-led atmosphere panel, one system/construction panel, one physical or icon application, one quiet tagline panel.

  **Default 3×3 panel system (use if no layout is specified):**
  1. Logo cover — large logo and wordmark, minimal title, strong negative space.
  2. Logo construction — symbol breakdown, grid, geometry, or negative-space logic.
  3. Digital application — browser chrome, app header, terminal, dashboard fragment, or app icon.
  4. Brand essence — one short tagline, large readable type, sparse composition.
  5. Color system — swatches, gradient strips, color discs, material chips, or palette cards.
  6. Typography — large type specimen, alphabet row, or primary/secondary pairing.
  7. Physical application — card, folder, badge, poster, label, seal, packaging, or object mockup.
  8. Image direction — cinematic landscape, product crop, halftone poster, editorial scene, or material texture.
  9. System detail — UI chips, input bar, command line, icon row, badge system, component strip, or pattern.

  **2×3 reference-style layout:** (1) logo/wordmark, centered or offset, extremely minimal; (2) browser/product surface — browser bar, app frame, prompt input, or URL field; (3) command/functional panel — terminal, prompt bar, input state, install command, dashboard fragment; (4) atmosphere/campaign image — halftone landscape, cinematic image, product-world visual, art-directed photo; (5) symbol/construction/badge — mark in a target, seal, geometric frame, icon construction; (6) tagline/system promise — one short line, large type, quiet background. Should feel like a premium mini-deck.

  **Eight visual modes:**
  - Dark Developer / Builder — dev tools, coding agents, infra, automation, AI builders. Near-black panels, monospace accents, command lines, terminals, prompt bars, subtle grid, cyan/blue/coral/lime accents, pixel or CRT texture if appropriate. Logo: cursor+frame, bolt+build speed, scaffold+monogram, terminal glyph, modular construction. Mood: precise, sharp, confident, builder-native.
  - Dark Product / Operator — business tools, growth, sales agents, automation, productivity. Black/dark red/amber, glowing UI chips, card systems, segmented flows, icon rows, reward/progress motifs, minimal hero text. Logo: signal, gift, path, operator mark, switch, loop, command system. Mood: fast, operational, tactical, premium.
  - Dark Nature / Calm System — strategy, travel, wellness, climate, quiet premium SaaS. Deep green, lime accent, misty landscapes, image UI circles, soft overlays, calm page labels, dark editorial grid. Logo: path, leaf, moon, horizon, compass, portal, folded mark. Mood: calm, trustworthy, focused.
  - Dark Security / Threat Intelligence — security, compliance, monitoring, network. Black/navy, shield forms, radar lines, threat labels, subtle motion traces, red/blue alert chips, controlled gradients. Logo: shield, raptor, eye, watch, boundary, protected core. Mood: serious, vigilant, precise.
  - Light Editorial / Compliance — legal, privacy, compliance, documents, trust. Warm ivory, paper texture, small serif labels, seals/badges, palette object, calm stationery, deep blue/red/gold accents. Logo: seal, dog, shield, document, stamp, monogram. Mood: trustworthy, refined, institutional but modern.
  - Luxury / Beauty / Fashion — beauty, fashion, hospitality, premium services. Ivory/stone/espresso, serif wordmark, elegant monogram, paper grain, embossing, product labels, editorial crops, soft shadows. Logo: monogram, seal, petal, vessel, ritual object, refined typographic mark. Mood: tasteful, adult, expensive.
  - Voice / Communication — voice AI, chat, assistants, speech, audio. Dark indigo, lilac glow, waveform, mic motif, phone crop, command input, app icon. Logo: wave+initial, sound orb, speech path, microphone abstraction, pulse ring. Mood: fluid, intelligent, intimate.
  - Cultural / Experimental — music, creative tools, events, gaming-adjacent, cultural products. Halftone, CRT, analog print, bold accent, poster panels, unexpected crops, simple punchy logo. Logo: custom wordmark, icon with attitude, symbolic mascot, print-inspired mark. Mood: memorable, creative, still controlled.

  **Premium detail language (use sparingly):** small page numbers, tiny footer labels, alignment marks, construction lines, subtle crosshair grids, thin rules, browser bars, rounded rectangles, image masks, soft shadows, low-opacity texture, halftone, one highlighted word, one accent chip, one strong icon state. Detail should reward looking closer.

  **Text rules:** very little text. Good: brand name, one tagline, one URL, one command, 2–5 section labels, short UI chips. Bad: long paragraphs, tiny fake body copy, lots of menu items, lorem ipsum, dense explanations, unreadable labels. Text must be large enough and sparse enough to render well.

  **Tagline examples the skill calls good:** "What will you build today?"; "Nothing random."; "Your network. Our watch."; "Build better."; "On guard."; "Every mission under control."; "Everything operators need."; "Clarity builds confidence." Avoid generic corporate slogans, long marketing copy, buzzword soup, fake inspirational fluff. It does not publish the Elevate/Seamless word list used by the other skills.

  **Image direction:** cinematic mountains, dusk skies, landscapes with brand overlays, halftone clouds, CRT screen scenes, dark product closeups, dramatic object crops, textured paper, moody architecture, abstract but controlled systems. Avoid generic stock people, random office photos, cliché robots, overbusy scenes, unrelated imagery. Images match palette and metaphor.

  **Mockup direction:** browser chrome, URL bar, terminal, command prompt, app icon, phone corner crop, card stack, badge, seal, folder, UI chips, dashboard fragment, input bar, product label. Avoid full fake dashboards with too much data, cheap glossy mockups, random device overload, busy app screens, excessive icons.

  **Color:** one dominant palette. Default roles: base, primary accent, secondary accent, neutrals. Named reference palettes (no hex): black + cyan + muted coral; black + red + cream + blue; forest green + lime + fog gray; navy + white + steel; ivory + deep blue + red + gold; black + lilac + soft purple; black + amber + red; charcoal + white + pale blue. Accents must repeat across panels. No random rainbow unless requested. No generic purple-blue AI glow unless appropriate. One accent can carry the entire system (tension with the secondary-accent slot).

  **Anti-generic never-list:** random floating icons, generic startup gradients, overdesigned logos, meaningless blobs, messy collages, fake tiny UI, inconsistent logo marks, too many colors, cheap neon, stock-template brand boards, corporate PowerPoint slides, soulless SaaS dashboards.

  **Reference usage:** if the user provides references, extract layout rhythm, grid, spacing, type scale, density, logo placement, amount of text, image treatment, accent logic, and system behavior. Do not copy exact logo, brand name, composition, slogan, or unique visual asset. References are quality training, not templates.

  **Internal prompt template (section "PROMPT TEMPLATE"):** the model should structure the image prompt as: premium brand-kit overview for "[BRAND NAME]"; strategy block (category, audience, personality, core metaphor, logo idea); layout (`3×3` / `2×3` / custom) on a dark or light canvas with strong gutters; the nine panel types; visual mode; disciplined palette; style line "premium, sparse, cinematic, intentional, polished, brand-guidelines deck, no clutter, no copied real-world logos"; typography "readable, minimal, high hierarchy, no tiny fake text"; logo "professional, symbolic, simple, ownable… repeated consistently across panels."

  **Final standard:** the image should look like a premium identity deck, a senior designer's presentation board, a brand-system case study, a visual launch direction, or a professional logo concept board. Result: clean, strategic, symbolic, minimal, coherent, premium, art-directed, implementation-friendly, stronger than normal AI brand visuals. "Implementation-friendly" here means a designer could build the system from the board, not that this skill emits code.

- **Explicit triggers / when to use:** Brand guidelines boards, logo systems, identity decks, visual-world presentations, logo concepting, brand kits for the trained categories (minimalist, cinematic, editorial, dark-tech, luxury, cultural, security, gaming, developer-tool, consumer-app). Default when the user names a brand and wants to see the identity system. Also when they upload references and want a board at that quality level.

- **Explicit exclusions / when not to use:**
  - Not stated as a ban list, but the body excludes generic logos, random mockups, messy moodboards, full product demos, busy dashboards, and copied marks.
  - Not a multi-section website (that would violate "one image" and "mockups are not feature demos").
  - Not mobile flow screens.
  - Not a written `DESIGN.md`, token JSON, or CSS variable file.
  - Not an audit of an existing site.
  - Not the place for long marketing copy or a full UI kit.

- **Inputs it expects / outputs it produces:**
  - Input: brand name plus whatever can be inferred (category, audience). Optional reference images. Optional layout (`3×3`, `2×3`, `2×2`, `1×3`, `4×2`, custom).
  - Output: usually one brand-kit overview image. No markdown spec, no logo SVG, no code, no font files.

- **Dependencies / tools / scripts:** Image generation. The prompt template is internal text, not a script. No MCP, no font licenses, no logo library.

- **Overlaps & conflicts:**
  - **vs stitch-design-taste:** Both are "design system" artifacts and both talk about color, type, and UI fragments. They are different outputs. Stitch writes `DESIGN.md` prose plus hex/roles so Google Stitch can generate screens. Brandkit draws one visual board so a human can see the identity. Stitch maxes at 1 accent and saturation under 80%, bans purple/neon, bans Inter, bans generic serif, bans serif in dashboards, bans overlap. Brandkit allows a secondary accent, uses lilac/soft purple and "lilac glow" for voice brands, wants serif wordmarks for luxury and small serif labels for compliance, and never mentions Inter. Stitch's canonical palette is a UI theme (canvas, ink, one signal color). Brandkit's palette is a brand world (black+cyan+coral, ivory+blue+red+gold, etc.). Route "DESIGN.md" and "Stitch" to stitch. Route "logo," "identity deck," "brand board" here. A full program could be brandkit (image) then stitch (semantic doc), but neither skill says to do that, and their color rules would need a human to reconcile.
  - **vs imagegen-frontend-web:** Web forbids one image containing many sections and wants N horizontal section comps. Brandkit requires one image containing many panels. Do not let the web hard rule fire on a brand-kit request, and do not let brandkit collapse a landing page into a 3×3. Web's left-text/right-image lecture is irrelevant here. Shared enemy is generic purple SaaS gradients, but brandkit's voice mode exempts lilac.
  - **vs imagegen-frontend-mobile:** Mobile wants a flow of phone-framed product screens. Brandkit may show one phone corner or app icon as a touchpoint. "Design my app" is mobile. "Design my app's brand" is brandkit. Mobile bans Lucide-like icons and tiny type; brandkit also wants sparse large type but will show construction diagrams and tiny page numbers on purpose ("premium detail should reward looking closer"), which conflicts with mobile's "if text feels small, it is unfinished" if someone mixes the skills.
  - **vs image-to-code:** image-to-code will generate a website and then code it. Brandkit stops at one identity image. No shared workflow.
  - **vs redesign-existing-projects:** Redesign restyles an existing product UI (fonts, color, states, layout) in the current codebase. It tells you to replace Inter with Geist/Satoshi/etc. Brandkit invents a new mark and world as an image. Use redesign to upgrade a live site that already has a brand. Use brandkit to concept the brand. Redesign's one-accent and no-purple rules are stricter than brandkit's voice and secondary-accent rules.
  - **vs gpt-taste / high-end-visual-design / minimalist / brutalist (unread):** Brandkit already covers minimalist, luxury, editorial, dark-tech, and cultural modes as brand boards. Those other skills are probably UI doctrines. Don't send "brutalist website" here unless the user asked for the brand board.

- **Router signals:**
  - Route here: "brand kit," "brand guidelines board," "identity deck," "logo system," "logo concepts," "visual identity," "wordmark and mark," "brand world," "3x3 brand board," "show the logo across touchpoints," "developer tool brand," "luxury brand identity," "security company logo," "voice AI brand," "style tile," "brand presentation board."
  - Do not route here: "landing page," "8 website sections," "code the site," "iOS screens," "DESIGN.md," "Google Stitch," "redesign my existing app," "design system tokens in CSS," "full dashboard demo," "just a wordmark SVG."

- **Quality notes:**
  - "Guidelines" in the description can misroute toward stitch or a written brand book. The body only generates an image.
  - Secondary accent is in the default color model, while "one accent can carry the entire system" is also stated. Unresolved.
  - Purple policy is softer than every sibling: banned as generic AI glow "unless appropriate," then specified for the voice mode (dark indigo, lilac glow, black + lilac + soft purple). A router that applies a global "no purple" taste rule will fight this skill on voice/audio brands.
  - Serif is encouraged for luxury and compliance. Stitch and the frontend taste cluster ban generic serif and ban serif in product UI. No font names are given, so "serif wordmark" will often become a generic serif the other skills forbid.
  - Lightning bolts are discouraged, then "cursor + lightning speed" is a fusion example. Minor self-contradiction.
  - No hex, no type scale, no exclusion section, no output-count exception for "give me 5 logo directions" (custom layout is allowed, but the default is still one board). A user asking for multiple distinct logo options may get one board with one mark unless the router adds an instruction the skill does not contain.
  - "Dog" as a compliance symbol is an odd specific example, repeated in the logo logic. Not a broken file, but a strong prior that can leak into unrelated compliance brands.
  - No truncation. Ends at the final output standard. No links, no scripts. Does not mention Stitch, Codex, or sibling skills.

---

### ui-ux-taste-redesign-existing-projects

- **Path / files:**
  - `skills/ui-ux/ui-ux-taste-redesign-existing-projects/SKILL.md` — 15,238 bytes, 178 lines. Single file. Short line count because the lines are long audit bullets. Title in the body is "Redesign Skill." No other files.

- **Frontmatter:**
  - name: `redesign-existing-projects`
  - description: "Upgrades existing websites and apps to premium quality. Audits current design, identifies generic AI patterns, and applies high-end design standards without breaking functionality. Works with any CSS framework or vanilla CSS."

- **What it does (purpose):**
  This skill upgrades a project that already exists. The sequence is scan the codebase, diagnose it against a long anti-generic audit, then apply targeted fixes in the current styling system. It explicitly refuses a from-scratch rewrite and a framework migration. The audit covers typography, color, layout, interaction states, content, component clichés, icons, code quality, and things AI usually forgets (legal links, 404, skip link, validation). A second half lists high-impact upgrade techniques (motion, asymmetry, glass, grain) and a 7-step fix priority ordered by visual impact versus risk. It is the only skill in this batch whose input is a repository rather than a blank brief.

- **Mode:** redesign-existing + review-audit. The audit is not a standalone report; the skill tells the model to list findings and then fix them.

- **Platform & stack scope:**
  Existing websites and apps. "Any CSS framework or vanilla CSS." Named styling methods to detect: Tailwind, vanilla CSS, styled-components, "etc." If Tailwind, check v3 vs v4 before touching config (no actual v3/v4 migration notes are provided). If there is no framework, use vanilla CSS. Do not migrate frameworks or styling libraries. Before adding a library, read the dependency file. Check imports actually exist in `package.json`. Semantic HTML is required. No React, Next.js, Vue, or mobile-native requirement. Works for marketing pages and for data dashboards (it says dense layouts are appropriate for dashboards, not for marketing). Placeholder images: `https://picsum.photos/seed/{name}/1920/1080` when real assets are missing. No image-generation tool. No Stitch.

- **Aesthetic stance / opinions:**
  Premium by removing AI fingerprints and adding hierarchy, texture, and states, while leaving behavior alone. One accent, saturation under 80%, one gray family (warm or cool, not both), off-black instead of pure black, tinted shadows, a single light direction, grain or micro-pattern instead of sterile flat vectors, asymmetry instead of everything-centered, overlap and depth via negative margins, optical rather than purely mathematical alignment. Inter is the font to replace, not a legal font. Lucide and Feather are the "default AI icon" tell. Three equal feature cards are "the most generic AI layout." Purple/blue AI gradients are "the most common AI design fingerprint." Glassmorphism is a recommended upgrade if it includes a 1px inner border and inner shadow, which conflicts with the image skills' glass ban. Copy should be plain, specific, active, sentence case, and free of hype.

- **Key contents:**

  **Workflow:** (1) Scan — framework, styling method, current patterns. (2) Diagnose — run the audit and list every generic pattern, weak point, and missing state. (3) Fix — targeted upgrades in the existing stack. Do not rewrite from scratch.

  **Typography audit and fixes:**
  - Replace browser defaults or Inter-everywhere with a font that has character. Named options: `Geist`, `Outfit`, `Cabinet Grotesk`, `Satoshi`. Editorial/creative: serif header + sans body. No named serif is required, and serif is not banned in dashboards (Stitch bans it).
  - Headlines need presence: larger display size, tighter letter-spacing, reduced line-height, heavy and intentional.
  - Body width about 65 characters. Increase line-height for readability.
  - Don't stop at Regular 400 and Bold 700. Add Medium 500 and SemiBold 600.
  - Data: monospace or `font-variant-numeric: tabular-nums`.
  - Negative tracking on large headers; positive tracking on small caps or labels.
  - Don't use all-caps subheaders everywhere. Try lowercase italics, sentence case, or small-caps.
  - Orphans: `text-wrap: balance` or `text-wrap: pretty`.

  **Color and surfaces:**
  - No pure `#000000`. Use off-black, charcoal, or tinted dark: `#0a0a0a`, `#121212`, or a dark navy.
  - Accent saturation below 80%. Desaturate so accents sit with neutrals.
  - One accent only. Remove the rest.
  - One gray family. Tint all grays with one hue. Do not mix warm and cool grays.
  - Replace purple/blue AI gradients with neutral bases and a single considered accent.
  - Tint `box-shadow` to the background hue (example: dark blue shadow on a blue background), not pure black at low opacity.
  - Add subtle noise, grain, or micro-pattern. Break perfectly even linear 45-degree gradients with radial, noise, or mesh gradients.
  - One consistent light direction for all shadows.
  - No random dark band in a light page or the reverse. Don't drop `#111` into the middle of a cream page. If contrast is needed, use a slightly darker shade of the same palette. Commit to full dark mode or stay consistent.
  - Empty flat sections need background imagery (blurred, overlaid, or masked), patterns, or ambient gradients. Picsum URL above is the approved placeholder. Hero, feature, and CTA backgrounds are explicitly encouraged.

  **Layout:**
  - Break center/symmetry with offset margins, mixed aspect ratios, or left-aligned headers over centered content.
  - Replace three equal feature cards with a 2-column zig-zag, asymmetric grid, horizontal scroll, or masonry.
  - Replace `height: 100vh` with `min-height: 100dvh` (iOS Safari jump).
  - Replace complex flexbox percentage math with CSS Grid.
  - Add a max-width container around 1200–1440px with auto margins. (Stitch's example uses 1400px, inside this range.)
  - Don't force equal card heights when content length varies; masonry is allowed.
  - Vary radius: tighter on inner elements, softer on containers.
  - Create depth with negative margins and overlap. This is a prescribed fix, not a ban.
  - Optical vertical padding: bottom often needs to be slightly larger than top.
  - Dashboards do not have to use a left sidebar. Alternatives: top nav, floating command menu, collapsible panel.
  - Marketing pages: double the spacing. Dense is for data dashboards.
  - In card groups, pin CTAs to the bottom so they share a baseline.
  - In pricing/comparison columns, feature lists start at the same Y. Shared elements (titles, descriptions, prices, buttons) align across items.
  - Optical corrections of 1–2px for icons next to text, play buttons in circles, and text in buttons.

  **Interactivity and states:**
  - Hover: background shift, slight scale, or translate.
  - Active/pressed: `scale(0.98)` or `translateY(1px)`.
  - Transitions 200–300ms. No zero-duration instant changes.
  - Visible focus rings are an accessibility requirement.
  - Skeleton loaders that match layout shape, not generic circular spinners.
  - Designed empty states ("getting started"), not blank dashboards.
  - Inline form errors. Do not use `window.alert()`.
  - No dead `href="#"`. Link them or visually disable them.
  - Active nav state for the current page.
  - `scroll-behavior: smooth` on anchors.
  - Animate only `transform` and `opacity`. Do not animate `top`, `left`, `width`, `height`.

  **Content bans and replacements:**
  - No "John Doe" or "Jane Smith." Use diverse, realistic names.
  - No fake round numbers `99.99%`, `50%`, `$100.00`. Use messy data: `47.2%`, `$99.00`, `+1 (312) 847-1928`.
  - No "Acme Corp," "Nexus," "SmartFlow." Invent contextual brand names.
  - Never use: Elevate, Seamless, Unleash, Next-Gen, Game-changer, Delve, Tapestry, "In the world of...".
  - No exclamation marks in success messages. No "Oops!" errors. Example: "Connection failed. Please try again."
  - Active voice: "We couldn't save your changes."
  - Don't give every blog post the same date. Unique avatars per person. No lorem ipsum. Sentence case, not Title Case On Every Header.

  **Component clichés to replace:**
  - Generic card (border + shadow + white). Remove the border, or use only background, or only spacing. Cards exist only when elevation communicates hierarchy.
  - Don't always pair one filled button with one ghost. Add text links or tertiary styles.
  - Pill "New" / "Beta" badges → square badges, flags, or plain text.
  - Accordion FAQs → side-by-side list, searchable help, or inline progressive disclosure.
  - 3-card testimonial carousels with dots → masonry wall, embedded social posts, or a single rotating quote.
  - 3-tower pricing: emphasize the recommended tier with color, not extra height.
  - Modals for everything → inline editing, slide-over panels, expandable sections.
  - Avatar circles only → squircles or rounded squares.
  - Sun/moon theme toggle → dropdown, system preference, or settings.
  - 4-column footer link farm → main paths plus legally required links.

  **Iconography:** Don't use Lucide or Feather exclusively. Prefer Phosphor, Heroicons, or a custom set. Don't use a rocket for "Launch" or a shield for "Security"; try bolt, fingerprint, spark, vault. Standardize stroke width. Always include a favicon. No stock "diverse team" photos; use real team photos, candids, or a consistent illustration style.

  **Code quality:** semantic elements `nav`, `main`, `article`, `aside`, `section`. No inline styles mixed with classes. No hardcoded pixel widths; use `%`, `rem`, `em`, `max-width`. Meaningful `alt` text; the skill says never leave `alt=""` or `alt="image"` on meaningful images (it does not discuss empty alt for decorative images). No z-index `9999`; use a scale in theme/variables. Remove commented-out dead code. Verify imports exist. Add `title`, description, `og:image`, and social meta.

  **Strategic omissions to add:** privacy and terms links, a way back on every page, a branded 404, client-side validation for email/required/format, a skip-to-content link, cookie consent where jurisdiction requires it.

  **Upgrade techniques (optional high-impact, not all required):**
  - Type: variable-font weight/width animation on scroll or hover; outlined-to-fill on scroll; text mask reveals over video or imagery.
  - Layout: broken grid / bleed / calculated randomness; aggressive whitespace; parallax card stacks that stick and stack; split-screen scroll in opposite directions.
  - Motion: smooth scroll with inertia (decouple from browser defaults); staggered entry (Y translation + opacity, never mount everything at once); spring physics instead of linear easing; scroll-driven masks, wipes, or draw-on SVG.
  - Surface: "true glassmorphism" beyond `backdrop-filter: blur` — add a 1px inner border and a subtle inner shadow for edge refraction; spotlight borders that follow the cursor; fixed `pointer-events: none` grain overlay; colored tinted shadows.

  **Fix priority (impact vs risk):**
  1. Font swap (biggest instant win, lowest risk)
  2. Color palette cleanup
  3. Hover and active states
  4. Layout and spacing (grid, max-width, consistent padding)
  5. Replace generic components
  6. Loading, empty, and error states
  7. Polish type scale and spacing

  **Rules:** stay on the existing stack; don't break functionality; test after every change; check dependencies before new libraries; Tailwind v3 vs v4 check; vanilla CSS if no framework; small reviewable diffs, not big rewrites.

- **Explicit triggers / when to use:** "When applied to an existing project." The description: upgrades existing websites and apps, audits current design, identifies generic AI patterns, applies standards without breaking functionality. Any CSS stack.

- **Explicit exclusions / when not to use:**
  - Do not rewrite from scratch. Do not migrate frameworks or styling libraries.
  - Do not use it for a greenfield brief with no codebase. There is nothing to scan.
  - Do not add libraries casually.
  - Not an image generator, not a brand-kit board, not a Stitch `DESIGN.md`.
  - "Double the spacing" is for marketing pages; the skill itself says not to do that to data dashboards.
  - Cookie consent is conditional ("if required by jurisdiction"), not universal.

- **Inputs it expects / outputs it produces:**
  - Input: an existing project (framework, CSS method, components, copy). The model must read the code.
  - Intermediate: a written diagnosis listing generic patterns, weak points, and missing states.
  - Output: small, in-place code/CSS changes. No new repo, no DESIGN.md, no generated images. Picsum is only a placeholder URL inside existing img tags when real assets are missing.

- **Dependencies / tools / scripts:** The existing project's styling system. Optional icon sets named but not vendored: Phosphor, Heroicons. Fonts named but not loaded: Geist, Outfit, Cabinet Grotesk, Satoshi (Cabinet Grotesk and Satoshi are commonly commercial/Fontshare; the skill gives no install or license step). Picsum as a placeholder host. No local script.

- **Overlaps & conflicts:**
  - **vs design-taste-frontend / v1 (not in this batch):** Stitch's opening sentence says it translates "battle-tested anti-slop frontend engineering directives" into Stitch language. Those directives match this file's catalog almost term-for-term (Inter, Geist/Outfit/Cabinet Grotesk/Satoshi, 65 characters, one accent, saturation under 80%, no pure black, no purple/blue gradient, no 3 equal cards, `100dvh`, skeletons, Acme/Nexus, Elevate/Seamless/Unleash/Next-Gen). Redesign is that taste applied as an audit-and-patch. design-taste-frontend is the likely greenfield code skill. Router rule: existing repo + "upgrade / clean up / make this less generic" → this skill. New page from a blank prompt → design-taste-frontend (or image-to-code if images must come first). Do not let design-taste-frontend rewrite a working app, and do not let this skill invent a new app.
  - **vs stitch-design-taste:** Shared bans and the same font list, 65-character measure, one accent, <80% saturation, off-black, anti-3-column, `min-height: 100dvh`, skeleton loaders, transform/opacity only, fake names and round numbers. Conflicts: this skill prescribes negative-margin overlap and layering; Stitch bans overlapping elements and absolute stacking. This skill recommends true glassmorphism and mesh gradients; Stitch bans neon/outer glow and excessive gradient text (mesh is closer to the image skills' banned rainbow meshes). This skill does not ban emojis, custom cursors, or serif in dashboards; Stitch does. This skill's container is 1200–1440px; Stitch's example is 1400px. This skill's press feedback matches Stitch (`scale(0.98)` / 1px translate). This skill never mentions spring stiffness 100 / damping 20; it only says "spring physics." Output differs: code patches vs `DESIGN.md`. Stitch is for new Stitch screens. This skill is for an existing repo. Do not generate a DESIGN.md when the user asked to fix their CSS.
  - **vs image-to-code:** Trigger collision on the word "redesign." image-to-code will generate new images and re-implement. This skill forbids rewrites. Prefer this skill when files exist and must keep working. image-to-code has no audit checklist and no Tailwind v3/v4 rule.
  - **vs imagegen-web and imagegen-mobile:** Those produce pictures and must not edit the repo. Their glass, blob, and glow bans are stricter than this skill's upgrade menu (glass, mesh, spotlight borders, parallax, inertia scroll). This skill names Phosphor and Heroicons; mobile only bans Lucide-like icons and does not name a replacement. This skill names fonts; the image skills mostly don't.
  - **vs brandkit:** Brandkit concepts a new identity as one image and allows two accents plus serif/lilac. This skill enforces one accent on an existing UI and replaces Inter. Use brandkit when there is no logo yet. Use this skill when the product UI looks generic and the brand already exists.
  - **vs Emil/GSAP motion skills:** This skill includes motion upgrades (inertia scroll, stagger, spring, scroll masks, variable fonts) but no GSAP API, no Emil principles, no performance budget beyond transform/opacity. If the user asks to improve animations with GSAP or to review motion, use those skills. If they ask to make an existing page feel less generic and motion is one tactic, this skill can apply the light version.
  - **vs responsive / PWA / web-design-guidelines skills:** This skill has one responsive rule (`100dvh`) and a focus-ring rule, not a full responsive or a11y spec. Don't treat it as the responsive-design skill.

- **Router signals:**
  - Route here: "redesign my existing site," "upgrade this project," "audit the current UI," "it looks like generic AI," "replace Inter," "fix the purple gradient," "don't rewrite it," "keep Tailwind, make it premium," "add empty and error states," "the three feature cards look templated," "polish the existing app," "scan the codebase and improve the design."
  - Do not route here: "new landing page from scratch," "generate section images," "brand kit," "logo," "DESIGN.md," "Google Stitch," "iOS mockups," "rewrite it in Next.js," "migrate from CSS modules to Tailwind," "only review, don't change code" (the skill tells you to fix, though the diagnose step can be stopped by the user), "GSAP timeline," "convert this screenshot."

- **Quality notes:**
  - `alt=""` ban is stricter than normal a11y practice (decorative images often should have empty alt). The skill says "on meaningful images," so the intent is fine, but the sentence is easy to over-apply.
  - Tailwind v3 vs v4 is a checkpoint with zero guidance on what differs.
  - Fonts Cabinet Grotesk and Satoshi have no loading instructions or license warning. Geist and Outfit are easier to self-host/Google. A model can "swap the font" by naming a family that never loads.
  - Glassmorphism and mesh gradients are recommended here and banned or tightly limited in the image skills and partly in Stitch. This is a real aesthetic fork, not a wording drift.
  - Negative-margin overlap is required taste here and forbidden in Stitch.
  - "Double the spacing" is not a measured token. Combined with "test after every change," the skill is qualitative.
  - Picsum is an external dependency and a known placeholder look; Stitch's DESIGN.md uses `picsum.photos/seed/{id}/800/600` (different size) plus SVG avatars.
  - No emoji ban, no "scroll to explore" ban, no hero line-count rule. Those live in Stitch and the image skills.
  - Copy ban includes "Delve" and "Tapestry," which the image skills do not list. Image skills include "revolutionize" and "transformative platform," which this file does not.
  - No truncation. 178 lines, complete through the closing rules. No scripts. No links except the picsum URL pattern.

---

### ui-ux-taste-stitch-design-taste

- **Path / files:**
  - `skills/ui-ux/ui-ux-taste-stitch-design-taste/SKILL.md` — 12,035 bytes, 184 lines. Procedure for writing a Stitch-oriented `DESIGN.md`.
  - `skills/ui-ux/ui-ux-taste-stitch-design-taste/DESIGN.md` — 12,174 bytes, 121 lines. A filled example titled "Design System: Taste Standard," not an empty template. It is the concrete default system (dials, hex, type, components, hero, layout, responsive, motion, bans).

- **Frontmatter:**
  - SKILL.md name: `stitch-design-taste`
  - SKILL.md description: "Semantic Design System Skill for Google Stitch. Generates agent-friendly DESIGN.md files that enforce premium, anti-generic UI standards — strict typography, calibrated color, asymmetric layouts, perpetual micro-motion, and hardware-accelerated performance."
  - DESIGN.md: no frontmatter. First lines are `# Design System: Taste Standard` and `**Skill:** stitch-design-taste`.

- **What it does (purpose):**
  This skill writes a `DESIGN.md` that Google Stitch can read as the single source of truth for new screens. Stitch is described as interpreting "Visual Descriptions" plus exact color, type, and behavior values, so the doc must be natural language and precise numbers, not a Tailwind class dump. The skill encodes atmosphere, a calibrated palette, type rules, component behavior, layout, responsive collapse, motion intent, and an explicit ban list. The bundled `DESIGN.md` is a worked default ("Taste Standard") with the dials already set. Motion is documented for a later coding agent because Stitch itself generates static screens and does not animate. The skill does not generate images, does not edit an existing repo, and does not export Figma.

- **Mode:** design-system-doc + planning. Downstream of it is image-generation inside Google Stitch (screens), but this skill's own output is markdown. Motion notes are implementation intent for Cursor, Antigravity, or Gemini CLI after export.

- **Platform & stack scope:**
  Google Stitch at `https://labs.google/stitch`. Optional Stitch MCP Server for Cursor, Antigravity, or Gemini CLI — mentioned, not specified (no tool names, no install steps). The generated doc is semantic, for Stitch's agent. Responsive web is assumed: mobile-first collapse under 768px, viewports 375, 390, 768, 1024, 1440. CSS concepts appear as values Stitch and a later coding agent should honor (`clamp()`, `min-height: 100dvh`, CSS Grid, max-width 1400px). The motion section mentions "Isolated Client Components," which is React/Next vocabulary leaking into a Stitch doc. Dashboards vs marketing are distinguished (serif banned in dashboards; monospace numbers when density > 7). Not iOS/Android native. Not a brand-kit board.

- **Aesthetic stance / opinions:**
  Premium, anti-generic, high-agency, opinionated, "not a neutral template." Default dials in both files: variance/creativity high, density gallery-to-balanced, motion fluid but not theatrical. The DESIGN.md voice: "clinical yet warm — like a well-lit architecture studio." One accent, saturation under 80%, Zinc/Slate neutrals, no pure black, no AI purple/blue neon, no warm/cool gray mixing. Inter is banned for premium/creative work. Generic serifs are banned; dashboards are sans-only. Heroes are asymmetric and may use inline image typography (photos sitting between words at type height) but text must never overlap images. One primary CTA. No "Scroll to explore." Cards are large-radius and quiet, or replaced by dividers in dense UI. Perpetual micro-motion is part of the taste (pulse, typewriter, float, shimmer) even though Stitch can't play it. Hardware rule: transform and opacity only.

- **Key contents:**

  **What DESIGN.md must encode (skill section "The Goal"):** (1) visual atmosphere — mood, density, philosophy; (2) color calibration — neutrals, accents, banned patterns with hex; (3) typographic architecture — stacks, scale, anti-patterns; (4) component behaviors — buttons, cards, inputs, states; (5) layout — grid, spacing, responsive strategy; (6) motion — engine, spring, perpetual micro-interactions; (7) anti-patterns — banned AI clichés.

  **Dials:**
  - Skill section 1 uses three dials. Density: "Art Gallery Airy" 1–3, "Daily App Balanced" 4–7, "Cockpit Dense" 8–10. Variance: "Predictable Symmetric" 1–3, "Offset Asymmetric" 4–7, "Artsy Chaotic" 8–10. Motion: "Static Restrained" 1–3, "Fluid CSS" 4–7, "Cinematic Choreography" 8–10. Default baseline: Variance 8, Motion 6, Density 4. Adapt from the user's vibe.
  - DESIGN.md adds a fourth dial, Creativity, and renames motion to "Motion Intent." Table defaults: Creativity 8, Density 4, Variance 8, Motion Intent 6. Creativity 1 = ultra-minimal, Swiss, silent, monochrome; 5 = balanced with personality; 10 = expressive, editorial, bold type experiments, inline images in headlines, strong asymmetry. The note says Creativity 1–3 produces Notion-like interfaces and 7–10 expects inline image typography, dramatic scale contrast, and editorial layouts. The skill's analysis section never names the Creativity dial. The example file does.

  **Color rules (skill):** each color gets a descriptive name, hex, and functional role. Max 1 accent. Saturation below 80%. AI purple/blue neon banned — no purple button glows, no neon gradients. Absolute neutral bases (Zinc/Slate) with one high-contrast accent. One palette for the whole output; no warm/cool gray fluctuation. Never `#000000`; use Off-Black, Zinc-950, or Charcoal.

  **Canonical palette in DESIGN.md (the numbers a router can quote):**
  - Canvas White `#F9FAFB` — primary background, "warm-neutral, never clinical blue-white."
  - Pure Surface `#FFFFFF` — cards.
  - Charcoal Ink `#18181B` — primary text, described as Zinc-950. Not pure black.
  - Steel Secondary `#71717A` — body, descriptions, metadata, described as Zinc-500.
  - Muted Slate `#94A3B8` — tertiary, timestamps, disabled.
  - Whisper Border `rgba(226,232,240,0.5)` — 1px structural lines.
  - Diffused Shadow `rgba(0,0,0,0.05)` — "wide-spreading, 40px blur, -15px offset." Later written as `0 20px 40px -15px rgba(0,0,0,0.05)`.
  - Pick exactly one accent: Emerald Signal `#10B981` (growth, success, positive dashboards); Electric Blue `#3B82F6` (productivity, SaaS, dev tools); Deep Rose `#E11D48` (creative, editorial, fashion); Amber Warmth `#F59E0B` (community, social, warm products).
  - Banned colors: purple/violet neon gradients; `#000000`; accents above 80% saturation; mixed warm/cool gray systems.
  - Measured HSL saturation of those four accents (sRGB): Emerald 84.1%, Electric Blue 91.2%, Deep Rose 77.2%, Amber 92.1%. Three of the four recommended accents break the skill's own "< 80%" rule. Only Deep Rose complies. See quality notes.
  - Gray-family mix: `#18181B` and `#71717A` are Tailwind Zinc, `#94A3B8` and `rgb(226,232,240)` are Tailwind Slate, `#F9FAFB` is Tailwind Gray-50. The one-gray-family rule is not met by the example.

  **Typography (skill + DESIGN.md):**
  - Display/headlines: track-tight, controlled scale, hierarchy via weight and color, not screaming size. DESIGN.md: families `Geist`, `Satoshi`, `Cabinet Grotesk`, or `Outfit`; tracking `-0.025em`; weight 700–900; leading `1.1`; `Inter` banned for premium contexts.
  - Body: relaxed leading, max 65 characters per line. DESIGN.md: same family at weight 400, leading `1.65`, 65ch, color `#71717A`.
  - Scale: display `clamp(2.25rem, 5vw, 3.75rem)`; body `1rem/1.125rem`; mono metadata `0.8125rem`.
  - Mono: `Geist Mono` or `JetBrains Mono` for code, metadata, timestamps. When density exceeds 7, all numbers use monospace.
  - Serif ban: `Times New Roman`, `Georgia`, `Garamond`, `Palatino` banned. If a serif is needed for editorial/creative, only `Fraunces`, `Gambarino`, `Editorial New`, or `Instrument Serif`. Serif is always banned in dashboards and software UIs.
  - Dashboard pairing: sans only, `Geist` + `Geist Mono` or `Satoshi` + `JetBrains Mono`.
  - Skill responsive line: body minimum `1rem`/`14px`. DESIGN.md clarifies: body stays `1rem` minimum, never shrink body below `14px`. Those are different floors (16px vs 14px). Headlines scale with `clamp()` and must stay readable at 375px.

  **Hero (skill section 4 + DESIGN.md section 5):**
  - Signature technique: inline image typography. Small contextual photos between words or letters, at type height, rounded, acting as punctuation. Example in DESIGN.md: "We build [photo of hands typing] digital [photo of screen] products."
  - No overlapping: text never overlaps images or other text. No z-index stacking of content, no absolute-positioned headlines over images. Every element has its own zone.
  - Banned filler: "Scroll to explore," "Swipe down," "Discover more below" (DESIGN.md adds that third phrase), scroll arrows, bouncing chevrons.
  - Centered heroes banned when variance exceeds 4. At the default variance 8, centered heroes are banned. Use split screen 50/50, left-aligned text / right visual, or asymmetric whitespace.
  - Maximum one primary CTA. No secondary "Learn more." No redundant micro-copy under the headline.
  - On mobile, inline typography images stack below the headline instead of staying inline.

  **Components:**
  - Buttons: tactile push, no neon outer glow, no custom cursors. DESIGN.md: primary = accent fill with white text; secondary = ghost/outline; active = `-1px translateY` or `scale(0.98)`; hover = background shift, never glow.
  - Cards: only when elevation communicates hierarchy. Tint shadows to the background hue (skill). High-density: replace cards with `border-top` dividers or negative space. DESIGN.md: radius `2.5rem` ("generously rounded"), white fill, 1px whisper border, shadow `0 20px 40px -15px rgba(0,0,0,0.05)`, padding `2rem–2.5rem`. The example shadow is pure black, which violates the tint-the-shadow rule.
  - Inputs: label above, optional helper, error below. No floating labels. DESIGN.md: error in Deep Rose, focus ring in the accent color with `2px` offset, `0.5rem` gap in the label-input-error stack.
  - Navigation: sleek, sticky. Icons may scale on hover. Dock magnification optional. No hamburger on desktop. Horizontal with generous spacing. Mobile: slide-in or full-screen overlay. "No tiny hamburger icons without labels."
  - Loaders: skeletons matching layout dimensions and radii, shimmer, not circular spinners.
  - Empty states: composed illustrations or icon compositions with guidance, not "No data" / "No data found."
  - Errors: inline. DESIGN.md: red accent underline or border plus a clear recovery action.

  **Layout:**
  - No overlapping elements, no absolute-positioned content stacking, no `calc()` percentage hacks. CSS Grid over flexbox math. The example bans `calc(33% - 1rem)` specifically.
  - Contain at max-width 1400px, centered. Horizontal padding `1rem` mobile, `2rem` tablet, `4rem` desktop.
  - Full-height sections: `min-height: 100dvh` or `min-h-[100dvh]`. Never `h-screen` / `height: 100vh`.
  - Banned: generic "3 equal cards horizontally." Use 2-column zig-zag, asymmetric grid, or horizontal scroll. DESIGN.md also specifies bento: Row 1 is 3 columns, Row 2 is 2 columns at a 70/30 split, and each tile contains a perpetual micro-animation. That "Row 1: 3 columns" can be mistaken for the banned equal-card row; the skill distinguishes bento tiles from three equal feature cards, but the wording is close.
  - Mobile under 768px: all multi-column layouts collapse to a single column. No exceptions. `width: 100%`, `padding: 1rem`, `gap: 1.5rem`. Horizontal overflow is a critical failure. Buttons full-width on mobile. Cards/bento become stacked full-width cards with `1rem` internal padding.
  - Vertical section gaps: `clamp(3rem, 8vw, 6rem)`.
  - Touch targets: minimum 44px.
  - Test every element at 375px (iPhone SE), 390px (iPhone 14), 768px (iPad), 1024px (small laptop), 1440px (desktop). The skill's shorter responsive section names 375, 768, and 1440 as the hard set; DESIGN.md adds 390 and 1024.

  **Motion (skill section 8 + DESIGN.md section 8):**
  - Stitch generates static screens. DESIGN.md says this section is intent for the coding agent (Antigravity, Cursor, etc.) when the export becomes a live product.
  - Spring default: `stiffness: 100, damping: 20`. No linear easing.
  - Perpetual micro-interactions on every active component: Pulse, Typewriter, Float, Shimmer. DESIGN.md: pulse on status dots, typewriter on search bars, float on feature icons, shimmer on loading.
  - Staggered reveals. DESIGN.md: `animation-delay: calc(var(--index) * 100ms)`. Never instant mount.
  - Layout transitions via shared element IDs.
  - Animate only `transform` and `opacity`. Never `top`, `left`, `width`, `height`. Grain/noise only on fixed, `pointer-events: none` pseudo-elements.
  - CPU-heavy loops isolated in leaf components so parents don't re-render. Target 60fps minimum.
  - Skill template also says "Isolated Client Components" for CPU-heavy animation.

  **Anti-patterns to encode as NEVER DO (skill list):** no emojis; no Inter; no generic serif (Times, Georgia, Garamond — skill's short list here omits Palatino, which is banned in the type section); no `#000000`; no neon/outer glow; no oversaturated accents; no excessive gradient text on large headers; no custom mouse cursors; no overlapping elements; no 3-column equal card layouts; no "John Doe," "Acme," "Nexus"; no fake round numbers `99.99%`, `50%`; no "Elevate," "Seamless," "Unleash," "Next-Gen"; no "Scroll to explore" / "Swipe down" / scroll arrows / bouncing chevrons; no broken Unsplash links — use `picsum.photos` or SVG avatars; no centered heroes for high-variance projects.

  **DESIGN.md anti-pattern list adds or tightens:** no emojis in UI, code, or alt text; serif alternatives named again (`Fraunces`, `Instrument Serif` — Gambarino and Editorial New are only in the type section); fake names also include "Sarah Chan" and "SmartFlow"; fake numbers also include `1234567`, with the same organic examples `47.2%` and `+1 (312) 847-1928`; copy ban adds "Revolutionize"; picsum pattern is `picsum.photos/seed/{id}/800/600` or SVG UI Avatars; no generic `shadcn/ui` defaults — customize radii, colors, shadows; no z-index spam except Navbar, Modal, Overlay; no `h-screen`; no circular spinners.

  **Required DESIGN.md section order in the skill's template:** (1) Visual Theme & Atmosphere (2) Color Palette & Roles (3) Typography Rules (4) Component Stylings (5) Layout Principles (6) Motion & Interaction (7) Anti-Patterns. The template's color example uses Canvas White `#F9FAFB`, Pure Surface `#FFFFFF`, Charcoal Ink `#18181B`, Muted Steel `#71717A`, Whisper Border `rgba(226,232,240,0.5)`, and a placeholder accent. Cards in the template are "generously rounded (2.5rem)."

  **The bundled DESIGN.md does not follow that 7-part template.** It inserts Configuration dials, then: 1 Atmosphere, 2 Color, 3 Type, 4 Components, 5 Hero, 6 Layout, 7 Responsive, 8 Motion, 9 Anti-Patterns. Hero and Responsive are missing as numbered sections in the skill template even though the skill's instructions say to define both.

  **Best practices:** descriptive names ("Deep Charcoal Ink (#18181B)," not "dark text"); functional roles; consistent terminology; exact hex, rem, and px in parentheses; opinionated, not neutral.

  **Pitfalls:** don't say "rounded-xl" without translating it ("generously rounded corners"); don't omit hex; don't skip functional roles; don't write a vague atmosphere; don't drop the ban list; don't default to generic safe designs. Start with atmosphere, then patterns, semantic color names, hierarchy, then bans.

- **Explicit triggers / when to use:** The user wants a `DESIGN.md` for Google Stitch, a semantic design system Stitch can use to generate screens, or a premium anti-generic spec (type, color, components, motion) prior to Stitch screen generation. Prerequisites: access to Stitch; optionally the Stitch MCP with Cursor, Antigravity, or Gemini CLI. The bundled DESIGN.md is what "use the taste standard" should emit or adapt.

- **Explicit exclusions / when not to use:**
  - Not for coding a site directly (motion is deferred to a coding agent; Stitch output is static).
  - Not for editing an existing repo in place (that is redesign-existing-projects).
  - Not for generating the images itself (no image tool is invoked by this skill; Stitch does the screen generation later).
  - Not for logo/identity boards.
  - Not for iOS/Android native mockups.
  - Skill implies: don't write Tailwind-only jargon without a plain-language translation; don't ship a neutral unopinionated style guide.
  - Serif dashboards and Inter-based premium UIs are out of policy.
  - Centered heroes are out when variance > 4, which includes the default.

- **Inputs it expects / outputs it produces:**
  - Input: a project vibe / intent so the dials and accent can be chosen. No screenshot required. No codebase required.
  - Output: a `DESIGN.md` in the skill's structure (atmosphere, palette with hex and roles, type, components, layout, motion, bans), adapted from the Taste Standard. The repo already contains one example DESIGN.md. The skill does not say to overwrite that file; a router should treat the example as a reference and the skill as a generator of a project-specific doc. This research pass did not create or edit either file.
  - It does not produce images, code, or a brand board.

- **Dependencies / tools / scripts:** Google Stitch (`https://labs.google/stitch`). Optional unnamed Stitch MCP Server. Later coding step assumes a React-like client (the "Client Components" phrase) but doesn't import a motion library. Spring numbers are given without naming Framer Motion vs React Spring. No local script. Fonts are named only.

- **Overlaps & conflicts:**
  - **vs brandkit:** See brandkit notes. Short version: Stitch = semantic UI spec for screens; brandkit = one identity image. Accent count (1 vs up to 2), purple (banned vs allowed for voice), serif (banned in product UI vs required for luxury), and output type all conflict. Stitch's inline-image headline is a UI technique; brandkit's image panels are brand applications. Do not satisfy "make a brand kit" by writing DESIGN.md, or "make a Stitch system" by drawing a 3×3 logo board.
  - **vs redesign-existing-projects:** Same anti-slop family and the same four display fonts. Use Stitch when the next tool is Google Stitch and the output is a spec for new screens. Use redesign when the next edit is the user's current CSS. Overlap policy conflicts (banned here, encouraged there). Glass and mesh are not upgrade techniques here. Redesign has no emoji ban and no shadcn ban; this file bans both generic shadcn defaults and emojis. Redesign's fix priority (font, color, states, layout) is a code sequence; this file has no code sequence.
  - **vs imagegen-frontend-web:** Both art-direct marketing pages and ban 3-up equal cards, purple neon, and hype copy. Web produces N horizontal images and explicitly wants text over full-bleed images (bottom-left, centered low, image-as-canvas). This skill bans text overlapping images and bans centered heroes at default variance. Web has no Inter ban and no hex system. Web's "inline typography behemoth" is a cousin of this skill's inline image typography, but web also allows text sitting on photos, which this skill forbids. If the user will paste a spec into Stitch, use this skill. If they want to see comps from an image model, use web. Do not do both and expect the images to obey DESIGN.md.
  - **vs image-to-code:** That skill generates images and writes a site, with Codex-specific image counts. It has no DESIGN.md and no Stitch prerequisite. Its density default is 3 vs this system's 4. It allows centered cinematic heroes as one of six architectures; at this system's default variance those are banned.
  - **vs imagegen-frontend-mobile:** Different medium. This skill's responsive rules are for web layouts collapsing at 768px, not for iOS tab bars or Android app bars. Mobile encourages image-behind-text; this skill forbids overlap. A Stitch doc will not produce the phone-mockup set the mobile skill requires.
  - **vs design-taste-frontend (unread):** This skill claims to translate those frontend directives into Stitch's language. For a normal React/Tailwind build, design-taste-frontend is probably the direct skill. Use this one when the consumer is Stitch or a DESIGN.md. The "Client Components" line shows the source material was a React codebase.
  - **vs full-output-enforcement (unread):** Unknown. This skill already has a strict output schema. A router should not need a second schema skill unless that one adds rules this file lacks.
  - **vs motion skills:** Spring 100/20, 100ms stagger, 60fps, transform/opacity only. No GSAP, no ScrollTrigger, no Emil review checklist. Perpetual infinite loops on "every active component" may conflict with motion-performance skills that discourage infinite animation. Flag that for the router: this skill wants perpetual micro-loops; a performance skill may ban them.

- **Router signals:**
  - Route here: "DESIGN.md," "Google Stitch," "Stitch design system," "semantic design system," "screen spec for Stitch," "anti-generic design tokens in prose," "Taste Standard," "write the design language before we generate screens," "Stitch MCP," "labs.google/stitch," "no Inter, give me the spec," "inline image typography hero spec."
  - Do not route here: "generate the images yourself," "brand kit board," "logo," "redesign my existing repo," "edit these React files," "iOS app mockups," "one image per website section," "implement the animation in GSAP," "shadcn theme code" (it bans default shadcn but doesn't ship a theme file).

- **Quality notes:**
  - Template vs example drift is the main defect. SKILL.md's output template has 7 sections and 3 dials. DESIGN.md has a Creativity dial plus Hero and Responsive sections, 9 numbered sections, and extra bans (shadcn, z-index, Sarah Chan, SmartFlow, Revolutionize, 1234567, alt-text emoji ban, Discover more below). A model that follows only the template will drop the hero and responsive sections the instructions said to write.
  - Saturation contradiction, measured: the rule is saturation below 80%, but the only approved accents are Emerald `#10B981` at 84.1%, Electric Blue `#3B82F6` at 91.2%, Deep Rose `#E11D48` at 77.2%, Amber `#F59E0B` at 92.1%. Electric Blue is also the "SaaS/dev tools" choice inside a system that bans "AI Purple/Blue Neon." A blue CTA is allowed; a neon blue glow is not. The file never draws that line with numbers.
  - Shadow contradiction: rules say tint shadows to the background hue and never use pure black; the example shadow is `rgba(0,0,0,0.05)`.
  - Gray-family contradiction: Zinc + Slate + Gray in one palette while mixing warm/cool gray systems is banned.
  - Body-size contradiction: skill says minimum `1rem`/`14px` in one slash; DESIGN.md says body stays `1rem` and also never goes below `14px`.
  - Bento "Row 1: 3 columns" sits next to a ban on 3-column equal cards. Implementers can easily produce the banned layout while citing the bento line.
  - "No overlapping" vs the signature inline images: inline images between words are required at high creativity, and overlap is banned. That is coherent only if "between" means in-flow, not overlaid. The file does explain this, but it is the easiest rule to break.
  - Stitch MCP and Antigravity are named with no tool schema, package, or steps. The URL `https://labs.google/stitch` is the only concrete integration.
  - Fonts `Gambarino`, `Editorial New`, `Cabinet Grotesk`, and `Satoshi` are distinctive and often commercial. No fallback stack is provided.
  - Perpetual infinite animations on every active component, including typewriter search bars, will fight typical performance and "respect prefers-reduced-motion" guidance. Reduced motion is never mentioned. 60fps is the only performance number.
  - No truncation. Both files end cleanly. No scripts. The skill does not tell the agent to edit the bundled DESIGN.md; that file is a sample, but nothing labels it "example — do not treat as the only allowed palette" except the dial instructions at its top ("Adjust these dials before using this design system"). A model may copy Taste Standard verbatim for every project, including the Electric Blue/Emerald choices that break the saturation cap.

---

## Batch-level router cheat sheet

Load one primary skill. These six were written as isolated forks and will fight if stacked.

| User wants | Route |
|---|---|
| Website section images only, one horizontal frame per section, no code | `imagegen-frontend-web` |
| Mobile app screen images or a phone-framed flow, no code | `imagegen-frontend-mobile` |
| Generate website images, analyze them, then write the frontend (Codex-style) | `image-to-code` |
| One identity board: logo, construction, swatches, type specimen | `brandkit` |
| A `DESIGN.md` for Google Stitch | `stitch-design-taste` |
| Audit and patch an existing site/app in its current CSS stack | `redesign-existing-projects` |

Decision traps:

1. **"Redesign"** hits image-to-code (generate a new visual and rebuild), imagegen-mobile ("premium mobile redesigns" as images), and redesign-existing-projects (in-place code). Tie-break: existing repo and "don't break it" → redesign-existing-projects. Phone UI pictures → mobile. New website concept that should be coded → image-to-code. New website pictures only → imagegen-web.
2. **"Image to code" / "screenshot to code"** sounds like `image-to-code` but that skill generates its own images and ignores the user's artifact. Do not route supplied screenshots, Figma frames, or pasted mocks there.
3. **"Design system" / "guidelines"** hits stitch (markdown spec) and brandkit (one image). "DESIGN.md" or "Stitch" decides stitch. "Logo" or "brand board" decides brandkit.
4. **"Landing page"** with no "code" verb → imagegen-web, default 6 images. With "full website" or "marketing site" → 8 images. With "build/implement" → image-to-code, which has no 6-vs-8 default.
5. **Code without images** (React, Tailwind, "make the page") is not owned by this batch. Likely `ui-ux-taste-design-taste-frontend` or v1, which this batch did not read. Stitch's intro says it translates those directives. Redesign is the existing-repo variant of the same bans.
6. **Do not co-load imagegen-web and image-to-code.** They share engines but disagree on collage legality, hero copy length, density (4 vs 3), and whether to write code.
7. **Accent and purple policy is not global.** Stitch and redesign: one accent, saturation < 80%, purple/blue AI gradient banned. Brandkit: secondary accent allowed, lilac glow required for voice brands. Image skills: ban purple-blue defaults; mobile allows a justified exception. Stitch's own example accents are mostly above 80% saturation.
8. **Overlap policy is not global.** Redesign wants negative-margin overlap. Stitch bans overlap. Imagegen-web wants text over full-bleed photos. Mobile wants faded image-behind-text. image-to-code wants clean open sections and stable media frames.
9. **Glass, mesh, and marquee** are upgrades in redesign, slop in the image skills, and only partly restricted in Stitch. Web lists an infinite marquee as a signature component and also bans marquee slop.
10. **Motion implementation** belongs to the Emil and GSAP skills, not this batch. This batch only sets taste: spring 100/20 and 100ms stagger in Stitch, 200–300ms and `scale(0.98)` in redesign, and "pick 2 implied energies" in the image skills. Stitch wants perpetual loops; performance skills may not.
11. **Fonts named as requirements** only in stitch and redesign: Geist, Outfit, Cabinet Grotesk, Satoshi; mono Geist Mono or JetBrains Mono; editorial serifs Fraunces, Gambarino, Editorial New, Instrument Serif. Inter is banned by Stitch and should be replaced by redesign. Image skills and brandkit do not name Inter. Several of the "required" families are commercial and have no install steps.
12. **Icon libraries:** only redesign names replacements (Phosphor, Heroicons) and bans relying on Lucide/Feather. Mobile bans Lucide-like icons with no replacement. Others are silent.
13. **None of the six reference sibling skill files.** The router has to be the thing that stops them from all loading.
