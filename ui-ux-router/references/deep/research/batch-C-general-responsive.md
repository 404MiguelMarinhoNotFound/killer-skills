# Batch C — general UI craft, design-system search, audit, and responsive/PWA

Research notes for a future `ui-ux-router`. No skill files were edited. Taste-* , motion, and GSAP skills were not read; overlap comments about them use only their names plus what this batch actually contains.

Folder layout: all seven skills in this batch now live under `skills/ui-ux/`. When these notes were written, five of them were top-level under `skills/`; they were moved when the router was made the top-level entry point.

Frontmatter `name` does not always match the folder name. Route on the folder the repo actually has, but match user text against the frontmatter description.

| Folder | Frontmatter `name` | Source (`skills/sources.json`) |
|---|---|---|
| `skills/ui-ux/ui-ux-design` | `ui-ux-design` | **Not in sources.json.** In-file attribution: Arvind Menon, MIT, Copyright 2026 |
| `skills/ui-ux/ui-ux-pro-max` | `ui-ux-pro-max` | **Not in sources.json.** No author, license, or repo URL anywhere in the skill |
| `skills/ui-ux/ui-ux-web-design-guidelines` | `web-design-guidelines` | vercel-labs/agent-skills `skills/web-design-guidelines`. Frontmatter author: vercel |
| `skills/ui-ux/ui-ux-responsive-design` | `responsive-design` | wshobson/agents `plugins/ui-design/skills/responsive-design` |
| `skills/ui-ux/ui-ux-design-responsive` | `design-responsive` | shreyas-makes/agent-skills `design-responsive` |
| `skills/ui-ux/ui-ux-mobile-responsiveness` | `mobile-responsiveness` | hoodini/ai-agents-skills `skills/mobile-responsiveness` |
| `skills/ui-ux/ui-ux-pwa-development` | `pwa-development` | alinaqi/claude-bootstrap `skills/pwa-development` |

---

### ui-ux-design

- **Path / files:**
  - `skills/ui-ux/ui-ux-design/SKILL.md` — 121 lines, 4,226 bytes. Workflow, output bar, six aesthetic directions, anti-patterns, checklist, recovery table.
  - `skills/ui-ux/ui-ux-design/REFERENCES.md` — 323 lines, 7,854 bytes. Token-level implementation reference (color, type, spacing, components, motion).
  - `skills/ui-ux/ui-ux-design/references/REFERENCES.md` — 323 lines, 7,854 bytes. **Byte-identical duplicate** of the root `REFERENCES.md` (SHA256 `C0833D5D…C2709563`; `fc /b` reported no differences).
  - `skills/ui-ux/ui-ux-design/LICENSE` — 21 lines, 1,069 bytes. MIT. Copyright (c) 2026 Arvind Menon.
- **Frontmatter:**
  - `name: ui-ux-design`
  - `description:` "Create production-grade frontend interfaces with strong UX and visual craft. Use this skill whenever the user is building or improving any UI — web components, pages, dashboards, forms, landing pages, modals, navigation, or any visual interface element. Trigger on phrases like 'build a form', 'create a dashboard', 'design a component', 'make a landing page', 'make it look better', 'improve the UI', 'add a button', 'style this', 'fix the layout', or any request that involves writing HTML/CSS or frontend code. Also trigger when the user asks about accessibility, color contrast, responsive design, or typography choices."
  - `compatibility:` Designed for Claude Code-compatible agents. Uses Claude-specific hooks; other Agent Skills products may ignore these extensions. `allowed-tools` is optional and may be handled differently across clients.
  - `allowed-tools: Read Write Edit`
  - Body footer: License MIT; **Author: Arvind Menon**.
- **What it does (purpose):** This is a generate-and-improve skill whose output is working frontend code, not a design doc. It forces a four-step loop: assess problem/users/aesthetic/constraints, pull concrete tokens from REFERENCES, generate code with full interaction states, then run a checklist. The aesthetic menu is only six named directions, and the skill tells the model to pick one strong direction rather than mix them. It is explicitly anti-generic-AI: no default purple gradients, no Inter/Roboto/system fonts, no cookie-cutter cards. Accessibility is a delivery bar (WCAG AA, focus, labels, reduced motion), not a separate audit workflow.
- **Mode:** generate-new-UI; also redesign-existing when the user says "improve the UI" / "make it look better" / "fix the layout". Light reference-lookup via REFERENCES.md. Not a formal review-audit (no `file:line` findings format). Not design-system-generation in the catalog sense.
- **Platform & stack scope:** Web UI. HTML/CSS is the assumed output, with CSS variables. No framework requirement. "Framework, brand, accessibility level" are constraints to notice, not stacks with their own guides. Mobile-first is required but there is no breakpoint implementation guide. Claude Code hooks are mentioned in compatibility and then never defined.
- **Aesthetic stance / opinions:** Opinionated craft, not neutral.
  - Pick **one** of: Minimalism (productivity, portfolios, internal dashboards), Glassmorphism (dashboards, tech, experimental), Neubrutalism (creative, startups, brand-forward), Editorial (content, publications), Organic (consumer, wellness, education, community), Dark Mode (only if the product already supports it or the user asks; no washed-out gray-on-gray).
  - Do not mix directions unless the user wants eclectic.
  - Anti-patterns: purple/blue gradients on white; Inter/Roboto/system fonts everywhere; cookie-cutter cards; rounded rectangles with soft shadows on everything; color-only meaning; removed focus outlines; errors without a fix.
  - "Avoid purple as a default accent unless it fits the product." The shipped default accent is still blue (`#2563eb` / `#1d4ed8`), so the palette is conventional once the purple ban is applied.
  - Spacing should create hierarchy before borders and shadows. Dense productivity UIs get tighter spacing; editorial/marketing get looser spacing. Mobile should collapse, not merely scale down.
- **Key contents:**
  - **Workflow:** (1) internal reasoning: problem, users, aesthetic, constraints. (2) consult REFERENCES for palette, font pairing, component patterns, spacing/type tokens. (3) working code with hover/focus/active/disabled/loading/error, semantic HTML, mobile-first, CSS variables. (4) checklist.
  - **Output bar:** contrast 4.5:1 text and 3:1 UI components; visible focus outline; touch targets minimum **44×44px**; `prefers-reduced-motion`; every input has a label; empty state = helpful message + clear action; error = what happened + how to fix.
  - **Recovery:** user hates direction → propose 2–3 alternatives from the six; looks generic → anti-pattern check + distinctive type; a11y → contrast/focus/semantics; missing states → walk the checklist.
  - **REFERENCES — color:** zinc-like neutrals `--gray-50 #fafafa` through `--gray-900 #18181b`. Accents: blue-600 `#2563eb`, blue-700 `#1d4ed8`, green-600 `#16a34a`, amber-600 `#d97706`, red-600 `#dc2626`, teal-600 `#0d9488`. Semantic map defaults primary to blue-600. Dark theme `[data-theme="dark"]`: background `#0a0a0b`, surface `#141416`, elevated `#1c1c1f`, border `#27272a`, text `#fafafa` / secondary `#a1a1aa`.
  - **REFERENCES — type pairings:** modern product Geist or IBM Plex Sans + JetBrains Mono or IBM Plex Mono; editorial Playfair Display (or other high-contrast serif); friendly consumer DM Sans or Nunito; brand-forward Cabinet Grotesk or Satoshi. Scale: sm 0.875rem, base 1rem, lg 1.125rem, xl 1.25rem, 2xl 1.5rem, 3xl 1.875rem, 4xl 2.25rem. Leading 1.25 / 1.5 / 1.625. Weights 400/500/600/700. Body usually **≥16px**. Do not default to Inter/Roboto/system fonts unless the project already uses them.
  - **REFERENCES — spacing:** 4, 8, 16, 24, 32, 48, 64 px. Containers sm/md/lg/xl = **640 / 768 / 1024 / 1280 px**. Radius 4 / 6 / 8 / 12 / 9999.
  - **REFERENCES — components:** buttons need primary vs secondary, all states, 44×44, icon-only needs an accessible name. Inputs: visible label, placeholder is not the label, error is style + text, **16px text on mobile inputs to avoid iOS zoom**. Cards: only make the whole card a control if the whole surface behaves like one; do not max out border + elevation + spacing together. Empty/loading/error as above; loading must not shift layout.
  - **Snippets:** `.focus-ring:focus-visible` outline 2px solid primary, offset 2px. Classic `.sr-only` clip pattern.
  - **Motion:** 150ms / 250ms / 400ms. Ease-out `cubic-bezier(0.16, 1, 0.3, 1)`, in-out `cubic-bezier(0.65, 0, 0.35, 1)`. Animate opacity, transform, shadow before layout properties. Reduced-motion media query sets animation/transition duration to **0.01ms** and iteration count 1. Do not hide essential actions behind hover only.
  - **External links (verification/assets only):** WebAIM contrast checker, Google Fonts, Fontshare, Coolors, Heroicons, Lucide.
  - SKILL links point at `references/REFERENCES.md` (and `#aesthetic-directions`). That path resolves. The root copy is redundant.
- **Explicit triggers / when to use:** Building or improving any visual interface: components, pages, dashboards, forms, landing pages, modals, nav, buttons, "style this", "make it look better", HTML/CSS. Description also claims accessibility, contrast, responsive design, and typography questions.
- **Explicit exclusions / when not to use:** None written. Router should still **not** send here when a narrower skill is the actual job (see overlaps). The description is greedy and will false-positive on audit, PWA, container-query, and industry-palette requests.
- **Inputs it expects / outputs it produces:** Input: a UI request plus whatever framework/brand/a11y constraints exist in the conversation. It does not define CLI args. Output: working code, CSS variables, states, and a completed checklist. Not a persisted design-system file.
- **Dependencies / tools / scripts:** No scripts. No network fetch. `allowed-tools` is Read, Write, Edit. External URLs are human references, not runtime fetches. No Python.
- **Overlaps & conflicts:**
  - **vs ui-ux-pro-max:** Both want to own "build UI". Design is a small fixed craft system (6 looks, one zinc/blue token set, author-owned anti-generic rules) and then writes code. Pro-max is a 67-style / 96-palette search engine that must be queried before implementation and can persist `MASTER.md`. Send industry/product-type palette and stack-guideline work to pro-max. Send "make this component look crafted and accessible" with no catalog lookup to ui-ux-design. They **conflict**: this skill bans Inter and default purple; pro-max's fallback fonts are Inter/Inter and many palettes are indigo/purple (Micro SaaS `#6366F1`, AI platform, gaming). This skill says do not mix aesthetics; pro-max style priorities are usually two styles joined with `+`.
  - **vs taste-* (unread, by name):** Those skills are narrower doctrines (brand kit, high-end visual, brutalist, minimalist, image-to-code, imagegen web/mobile, redesign-existing, output enforcement). If the user names that doctrine, prefer the taste skill. ui-ux-design's Neubrutalism/Minimalism/Editorial are short heuristics, not those full doctrines. Redesign-of-an-existing-product visual system is closer to `ui-ux-taste-redesign-existing-projects` than to this skill's generic "improve the UI".
  - **vs the four responsive skills:** Description says to trigger on "responsive design", but the only responsive content is "mobile-first", "collapse gracefully", container max-widths, 44px targets, and 16px inputs. Technique questions (container queries, `clamp()`, `dvh`, breakpoint strategy) go to `ui-ux-responsive-design`. Adapting an existing layout across devices/print/email goes to `ui-ux-design-responsive`. React/Tailwind mobile nav, swipe, safe-area snippets go to `ui-ux-mobile-responsiveness`.
  - **vs ui-ux-web-design-guidelines:** This skill builds and self-checks. The Vercel skill reviews existing files and emits `file:line` findings. "Review my UI" is the Vercel skill, even though this description says "improve the UI".
  - **vs motion skills:** Motion here is three durations and a reduced-motion kill switch. Named motion/GSAP work does not belong here.
- **Router signals:**
  - Route here: "build a form", "create a dashboard", "design a component", "make a landing page", "add a button", "style this", "make it look better", "write the HTML/CSS", "production-grade UI", "glassmorphism dashboard", "neubrutalism marketing page", "editorial layout", "organic wellness UI", "empty and error states", "WCAG AA while building".
  - Do **not** route here: "review my UI", "audit accessibility", "check against Vercel guidelines", "service worker", "offline PWA", "manifest.json", "container queries", "fluid type scale", "adapt this desktop app to print", "email template 600px", "pick a fintech palette", "persist a design system", "shadcn guidelines", "GSAP", "brutalist taste skill", "image to code".
- **Quality notes:**
  - Root `REFERENCES.md` and `references/REFERENCES.md` are exact duplicates. SKILL links only the `references/` copy. Safe to treat either as canonical; do not let a router load both.
  - Compatibility claims "Claude-specific hooks" but the skill defines none.
  - Description over-claims responsive/a11y/typography as triggers. Those topics have better siblings.
  - Default primary is Tailwind-blue, which sits next to its own "don't look generic" rule. The anti-generic lever is typography and direction, not the color tokens.
  - Not in `sources.json`. Attribution is only the in-file author line and LICENSE.

---

### ui-ux-pro-max

- **Path / files:**
  - `skills/ui-ux/ui-ux-pro-max/SKILL.md` — 289 lines, 10,640 bytes. Python workflow, domains, stacks, professional-UI rules, pre-delivery checklist.
  - `scripts/search.py` — 114 lines, 5,478 bytes. CLI. BM25 search, design-system generation, optional persist.
  - `scripts/core.py` — 253 lines, 10,227 bytes. CSV config, BM25, domain auto-detect, stack search.
  - `scripts/design_system.py` — 1,067 lines, 43,614 bytes. Multi-domain aggregation, reasoning rules, ASCII/markdown formatters, `MASTER.md` + page override persistence.
  - `data/*.csv` and `data/stacks/*.csv` — catalogs below. No LICENSE, no README, no author string.
- **Frontmatter:**
  - `name: ui-ux-pro-max`
  - `description:` "Comprehensive design guide for web and mobile applications. Contains 67 styles, 96 color palettes, 57 font pairings, 99 UX guidelines, and 25 chart types across 13 technology stacks. Searchable database with priority-based recommendations."
  - No other frontmatter. Counts in that sentence match the CSVs (verified).
- **What it does (purpose):** This is a local search engine plus a design-system generator. The model is told to classify product type, style keywords, industry, and stack, then **always** run `search.py --design-system` before writing UI. That command searches product, style, color, landing, and typography, then applies a matching row from `ui-reasoning.csv` to pick pattern, style priority, color mood, type mood, effects, and anti-patterns. Optional `--persist` writes a master file and optional per-page overrides. Follow-up searches hit a single domain or a stack CSV. The skill also hard-codes a professional-UI checklist (no emoji icons, cursor, contrast, responsive widths) that is duplicated inside the generator output.
- **Mode:** design-system-generation; reference-lookup; planning (the recommendation is an input to implementation, and the skill says "then implement"). It also tells the model to run on review/fix/improve, but it is not an audit tool. Secondary generate-new-UI only after the search.
- **Platform & stack scope:** Web and mobile, plus native stacks in the data. Default stack if unspecified: **`html-tailwind`**. Stacks the CLI actually accepts (13): `html-tailwind`, `react`, `nextjs`, `astro`, `vue`, `nuxtjs`, `nuxt-ui`, `svelte`, `swiftui`, `react-native`, `flutter`, `shadcn`, `jetpack-compose`. SKILL.md's "Available stacks" list omits `astro`, `nuxtjs`, and `nuxt-ui`, but `--help` includes them. Requires Python 3 on PATH (verified **Python 3.11.0**). Stdlib only: `csv`, `argparse`, `json`, `pathlib`, `math`, `re`, `collections`, `datetime`, `os`, `io`, `sys`. No pip dependencies. No network calls inside the scripts.
- **Aesthetic stance / opinions:** Catalog-driven, not a single taste. It will recommend brutalism, neumorphism, cyberpunk, claymorphism, OLED dark, or Swiss minimalism depending on the query. Strong local opinions that apply to every result:
  - No emoji as icons. Use Heroicons, Lucide, or Simple Icons. Fixed 24×24 viewBox, `w-6 h-6`.
  - Hover must not shift layout (no scale transforms). Color/opacity transitions. `transition-colors duration-200`. Not instant, not slower than 500ms.
  - `cursor-pointer` on clickable cards.
  - Light mode: body text `#0F172A` (slate-900), muted text at least `#475569` (slate-600), glass cards `bg-white/80` or more opaque, borders `border-gray-200` not `border-white/10`.
  - Floating navbar inset (`top-4 left-4 right-4`), not glued to the viewport edges. Consistent `max-w-6xl` or `max-w-7xl`.
  - Contrast 4.5:1. Test **375, 768, 1024, 1440**. No horizontal scroll on mobile. `prefers-reduced-motion`.
  - Checklist also says "use theme colors directly (`bg-primary`) not `var()` wrapper", which fights `ui-ux-design`'s CSS-variable approach.
- **Key contents:**
  - **Documented commands** (SKILL uses `python3` and the path `.cursor/skills/ui-ux/ui-ux-pro-max/scripts/search.py`, which **does not exist in this repo**). Working invocation here:

    `python skills/ui-ux/ui-ux-pro-max/scripts/search.py "<query>" [flags]`

  - **Flags (from `--help`, which exits 0):**
    - positional `query` (required)
    - `--domain` / `-d`: `style`, `color`, `chart`, `landing`, `product`, `ux`, `typography`, `icons`, `react`, `web`
    - `--stack` / `-s`: the 13 stacks above. Help text still says "(html-tailwind, react, nextjs)" but choices are all 13.
    - `--max-results` / `-n`: default **3**
    - `--json`
    - `--design-system` / `-ds`
    - `--project-name` / `-p`
    - `--format` / `-f`: `ascii` (default) or `markdown`
    - `--persist` (writes files)
    - `--page` (page override)
    - `--output-dir` / `-o` (default: cwd)
  - **There is no `--domain prompt`.** SKILL.md and the `search.py` docstring list a `prompt` domain. Argparse rejects it. The word "prompt" inside a query is only a keyword that auto-detects the `style` domain.
  - **`--domain icons` works** even though SKILL.md's domain table omits icons. `react` and `web` are in both the table and the CLI.
  - **Design-system pipeline** (`design_system.py`):
    1. Search `product` (1 hit) and take `Product Type` as the category.
    2. Find a `ui-reasoning.csv` row: exact `UI_Category`, then substring, then keyword overlap. If none: pattern "Hero + Features + CTA", styles Minimalism + Flat Design, color mood Professional, type mood Clean, severity MEDIUM.
    3. Re-search style (3), color (2), landing (2), typography (2). Style query is the user query plus the first two style-priority names.
    4. Pick the style result whose `Style Category` best matches the priority list (exact/substring, else keyword score). Color, type, and landing just take result 0.
    5. Emit pattern, style, five color roles, heading/body fonts, effects, anti-patterns, and a fixed checklist.
    - Fallbacks if a domain misses: primary `#2563EB`, secondary `#3B82F6`, CTA `#F97316`, background `#F8FAFC`, text `#1E293B`, fonts **Inter / Inter**.
  - **Reasoning file:** 100 rows. Columns: `No`, `UI_Category`, `Recommended_Pattern`, `Style_Priority`, `Color_Mood`, `Typography_Mood`, `Key_Effects`, `Decision_Rules` (JSON string), `Anti_Patterns`, `Severity` (almost all HIGH, a few MEDIUM). Categories are a near-superset of the 96 product types, with extra/relabeled rows such as Startup Landing, SaaS Dashboard, B2B SaaS Enterprise, Fintech (Banking), Education (vs Educational App). Style priorities often name styles that are **not exact** `styles.csv` categories (`Minimal`, `Clean Science`, `Holographic/HUD`, `High Imagery`, `Data-Dense`, `Heat Map`). Matching is fuzzy, so the winner can be a partial name hit.
  - **Persistence:** code writes `design-system/<project-slug>/MASTER.md` and, with `--page`, `design-system/<project-slug>/pages/<page>.md`. MASTER includes color table with CSS variables, spacing tokens 4/8/16/24/32/48/64, shadows sm–xl, button/card/input/modal CSS, style notes, page pattern, anti-patterns, checklist. Page overrides re-search style/ux/landing and guess layout (1400px dense dashboard vs 800px minimal vs 1200px standard) plus a page-type label from keywords (dashboard, checkout, settings, landing, auth, pricing, blog, PDP, search, empty/404). **Path docs disagree:** SKILL.md and argparse help say `design-system/MASTER.md` and `design-system/pages/`. The MASTER template itself tells the reader to look at `design-system/pages/[page-name].md`, omitting the project slug the writer just used. `--persist` help text is stale.
  - **BM25** (`core.py`): k1=1.5, b=0.75. Tokenizer lowercases, strips punctuation, **drops tokens of length ≤ 2**. So a query that is only "ui" or "ai" or "id" matches nothing. Auto-domain uses raw substring keywords before BM25 and defaults to `style` when nothing hits. Domain keyword hints include color/palette/hex, chart words, landing/cta/hero, product industries, style names, ux/a11y/animation, font words, icon library names, React perf words, and aria/focus/semantic for `web`.
  - **Search output** truncates any field longer than **300 characters**. Style rows are huge, so `--domain style` results lose the implementation checklist. The design-system formatter copies only the short fields it knows about.
  - **Verified run:** `python skills\ui-ux\ui-ux-pro-max\scripts\search.py "beauty spa wellness service" --design-system -p "Serenity Spa" -f markdown` exited 0 and printed a real system: pattern name "Hero-Centric + Social Proof" (from reasoning), sections fallback "Hero > Features > CTA" and CTA "Above fold" (landing search missed, so those two strings are hardcoded defaults), style Soft UI Evolution, colors primary `#EC4899` / secondary `#F9A8D4` / CTA `#8B5CF6` / bg `#FDF2F8` / text `#831843` ("Soft pink + lavender luxury", which is colors.csv row Beauty/Spa/Wellness Service), type Lora / Raleway, anti-patterns "Bright neon colors", "Harsh animations", "Dark mode". `--help` also works. Persist was **not** run, so no files were written.
  - **CSV inventory** (counts are `Import-Csv` / `csv.DictReader` data rows, not physical line counts):

    **`styles.csv`** — 67 rows, ~96 KB, 68 physical lines. Columns: No, Style Category, Type, Keywords, Primary Colors, Secondary Colors, Effects & Animation, Best For, Do Not Use For, Light Mode ✓, Dark Mode ✓, Performance, Accessibility, Mobile-Friendly, Conversion-Focused, Framework Compatibility, Era/Origin, Complexity, AI Prompt Keywords, CSS/Technical Keywords, Implementation Checklist, Design System Variables. Search uses Style Category, Keywords, Best For, Type, AI Prompt Keywords. Types: General, Landing Page, BI/Analytics. Complexity Low/Medium/High. Names: Minimalism & Swiss Style, Neumorphism, Glassmorphism, Brutalism, 3D & Hyperrealism, Vibrant & Block-based, Dark Mode (OLED), Accessible & Ethical, Claymorphism, Aurora UI, Retro-Futurism, Flat Design, Skeuomorphism, Liquid Glass, Motion-Driven, Micro-interactions, Inclusive Design, Zero Interface, Soft UI Evolution, Hero-Centric Design, Conversion-Optimized, Feature-Rich Showcase, Minimal & Direct, Social Proof-Focused, Interactive Product Demo, Trust & Authority, Storytelling-Driven, Data-Dense Dashboard, Heat Map & Heatmap Style, Executive Dashboard, Real-Time Monitoring, Drill-Down Analytics, Comparative Analysis Dashboard, Predictive Analytics, User Behavior Analytics, Financial Dashboard, Sales Intelligence Dashboard, Neubrutalism, Bento Box Grid, Y2K Aesthetic, Cyberpunk UI, Organic Biophilic, AI-Native UI, Memphis Design, Vaporwave, Dimensional Layering, Exaggerated Minimalism, Kinetic Typography, Parallax Storytelling, Swiss Modernism 2.0, HUD / Sci-Fi FUI, Pixel Art, Bento Grids, Spatial UI (VisionOS), E-Ink / Paper, Gen Z Chaos / Maximalism, Biomimetic / Organic 2.0, Anti-Polish / Raw Aesthetic, Tactile Digital / Deformable UI, Nature Distilled, Interactive Cursor Design, Voice-First Multimodal, 3D Product Preview, Gradient Mesh / Aurora Evolved, Editorial Grid / Magazine, Chromatic Aberration / RGB Split, Vintage Analog / Retro Film. Rows include emoji in Performance/Accessibility cells. Output columns omit Do Not Use For, Light/Dark flags, Mobile-Friendly, Conversion-Focused, Era/Origin even though those columns exist.

    **`colors.csv`** — 96 rows. Columns: No, Product Type, Primary (Hex), Secondary (Hex), CTA (Hex), Background (Hex), Text (Hex), Border (Hex), Notes. **`Border (Hex)` is never returned** (`output_cols` skips it) and the design system never uses it. Search columns are only Product Type and Notes. Product types (each one palette): SaaS (General), Micro SaaS, E-commerce, E-commerce Luxury, Service Landing Page, B2B Service, Financial Dashboard, Analytics Dashboard, Healthcare App, Educational App, Creative Agency, Portfolio/Personal, Gaming, Government/Public Service, Fintech/Crypto, Social Media App, Productivity Tool, Design System/Component Library, AI/Chatbot Platform, NFT/Web3 Platform, Creator Economy Platform, Sustainability/ESG Platform, Remote Work/Collaboration Tool, Mental Health App, Pet Tech App, Smart Home/IoT Dashboard, EV/Charging Ecosystem, Subscription Box Service, Podcast Platform, Dating App, Micro-Credentials/Badges Platform, Knowledge Base/Documentation, Hyperlocal Services, Beauty/Spa/Wellness Service, Luxury/Premium Brand, Restaurant/Food Service, Fitness/Gym App, Real Estate/Property, Travel/Tourism Agency, Hotel/Hospitality, Wedding/Event Planning, Legal Services, Insurance Platform, Banking/Traditional Finance, Online Course/E-learning, Non-profit/Charity, Music Streaming, Video Streaming/OTT, Job Board/Recruitment, Marketplace (P2P), Logistics/Delivery, Agriculture/Farm Tech, Construction/Architecture, Automotive/Car Dealership, Photography Studio, Coworking Space, Cleaning Service, Home Services (Plumber/Electrician), Childcare/Daycare, Senior Care/Elderly, Medical Clinic, Pharmacy/Drug Store, Dental Practice, Veterinary Clinic, Florist/Plant Shop, Bakery/Cafe, Coffee Shop, Brewery/Winery, Airline, News/Media Platform, Magazine/Blog, Freelancer Platform, Consulting Firm, Marketing Agency, Event Management, Conference/Webinar Platform, Membership/Community, Newsletter Platform, Digital Products/Downloads, Church/Religious Organization, Sports Team/Club, Museum/Gallery, Theater/Cinema, Language Learning App, Coding Bootcamp, Cybersecurity Platform, Developer Tool / IDE, Biotech / Life Sciences, Space Tech / Aerospace, Architecture / Interior, Quantum Computing, Biohacking / Longevity, Autonomous Systems, Generative AI Art, Spatial / Vision OS, Climate Tech. Example: SaaS primary `#2563EB`, CTA `#F97316`, bg `#F8FAFC`, text `#1E293B`, note "Trust blue + orange CTA contrast".

    **`products.csv`** — 96 rows. Columns: No, Product Type, Keywords, Primary Style Recommendation, Secondary Styles, Landing Page Pattern, Dashboard Style (if applicable), Color Palette Focus, Key Considerations. Search uses Product Type, Keywords, Primary Style Recommendation, Key Considerations. **Key Considerations is searched but not output.** Recommendations are pairs like "Glassmorphism + Flat Design" (SaaS), "Soft UI Evolution + Neumorphism" (beauty/spa), "Cyberpunk UI + Dark Mode (OLED)" (cybersecurity). Some recommended names are not exact style-catalog names (Biotech "Clean Science", Space "Holographic / HUD", Architecture "High Imagery").

    **`landing.csv`** — 27 data rows (31 physical lines; some fields contain newlines). Columns: No, Pattern Name, Keywords, Section Order, Primary CTA Placement, Color Strategy, Recommended Effects, Conversion Optimization. **Recommended Effects is not in `output_cols`.** Patterns: Hero + Features + CTA, Hero + Testimonials + CTA, Product Demo + Features, Minimal Single Column, Funnel (3-Step Conversion), Comparison Table + CTA, Lead Magnet + Form, Pricing Page + CTA, Video-First Hero, Scroll-Triggered Storytelling, AI Personalization Landing, Waitlist/Coming Soon, Comparison Table Focus, Pricing-Focused Landing, App Store Style Landing, FAQ/Documentation Landing, Immersive/Interactive Experience, Event/Conference Landing, Product Review/Ratings Focused, Community/Forum Landing, Before-After Transformation, Marketplace / Directory, Newsletter / Content First, Webinar Registration, Enterprise Gateway, Portfolio Grid, Horizontal Scroll Journey. First row asks for CTA contrast "at least 7:1", which is stricter than the 4.5:1 checklist.

    **`typography.csv`** — 57 rows. Columns: No, Font Pairing Name, Category, Heading Font, Body Font, Mood/Style Keywords, Best For, Google Fonts URL, CSS Import, Tailwind Config, Notes. Categories: Sans + Sans (24), Serif + Sans (13), Display + Sans (10), Serif + Serif (2), Mono + Sans (2), Mono + Mono (2), and one each of Display + Serif, Script + Sans, Script + Serif, Display + Mono. Pairings include Classic Elegant (Playfair Display / Inter), Modern Professional (Poppins / Open Sans), Tech Startup (Space Grotesk / DM Sans), Minimal Swiss (Inter / Inter), Wellness Calm (Lora / Raleway), Developer Mono (JetBrains Mono / IBM Plex Sans), Premium Sans (Satoshi / General Sans), plus locale-specific Noto families (VI, JP, KR, TC, SC, Arabic, Thai, Hebrew), Accessibility First (Atkinson Hyperlegible), Neubrutalist Bold (Lexend Mega / Public Sans), Gen Z Brutal (Anton / Epilogue). Google Fonts URLs and `@import` CSS are stored per row. This **contradicts ui-ux-design**, which forbids defaulting to Inter/Roboto; several pairings use Inter or Roboto on purpose.

    **`charts.csv`** — 25 rows. Columns: No, Data Type, Keywords, Best Chart Type, Secondary Options, Color Guidance, Performance Impact, Accessibility Notes, Library Recommendation, Interactive Level. Output columns drop Performance Impact. Libraries named: Chart.js, Recharts, ApexCharts, D3.js. Types: trend→line, compare→bar, part-to-whole→pie/donut (warns pie is weak a11y above 5 slices), scatter/bubble, heatmap, geo choropleth, funnel/sankey, gauge/bullet, forecast band, anomaly line, treemap, waterfall, radar, candlestick, network, box plot, waffle, sunburst, decomposition tree, 3D scatter, streaming area, word cloud, process map.

    **`ux-guidelines.csv`** — 99 rows. Columns: No, Category, Issue, Keywords, Platform, Description, Do, Don't, Code Example Good, Code Example Bad, Severity. Categories: Accessibility 11, Forms 10, Animation 8, Interaction 8, Performance 8, Responsive 8, Layout 7, Navigation 6, Touch 6, Typography 6, Feedback 6, Content 4, AI Interaction 3, Spatial UI 2, Sustainability 2, Search 2, Onboarding 1, Data Entry 1. Platforms: Web, Mobile, All, VisionOS. High-severity examples: smooth scroll, back button, excessive motion, reduced motion, loading states, hover vs tap, z-index, content jumping, touch target, focus, error feedback, confirmation dialogs, contrast, color-only, alt, ARIA, keyboard, form labels, image optimization. **Numeric rules worth routing on:** touch target minimum **44×44** (`min-h-[44px] min-w-[44px]`; bad example `w-6 h-6`); touch gap minimum **8px** (`gap-2`; bad `gap-0` or `gap-1`); body text minimum **16px** on mobile (`text-base`, not `text-xs`); use **`dvh`** not `100vh` (`min-h-dvh`); micro-interactions **150–300ms**, not longer than 500ms for UI; test widths **320, 375, 414, 768, 1024, 1440**; line-height **1.5–1.75** (`leading-relaxed` 1.625); line length **65–75 characters** (`max-w-prose`); type scale example **12 14 16 18 24 32**; `touch-action: manipulation` for tap delay; `inputmode` for mobile keyboards. **Internal contradiction:** the Duration Timing "good" snippet is `transition-all duration-200`, while SKILL.md says `transition-colors duration-200` and `web-interface.csv` flags `transition: all` as an anti-pattern.

    **`icons.csv`** — 100 rows, all Lucide, outline style, with `import { X } from 'lucide-react'` snippets. Columns: No, Category, Icon Name, Keywords, Library, Import Code, Usage, Best For, Style. Categories: Navigation 8, Action 12, Status 8, Communication 5, User 5, Media 7, Commerce 7, Data 6, Files 7, Layout 6, Social 6, Device 5, Security 6, Location 4, Time 4, Development 4 (includes `github`). Not in the SKILL domain table, but `--domain icons` is valid.

    **`react-performance.csv`** — 44 rows. Same column shape as UX. Categories: JS Perf 12, Rerender 7, Rendering 6, Async Waterfall 5, Bundle Size 5, Server 5, Client 2, Advanced 2. Issues include defer await, Promise.all, better-all, suspense, barrel imports, dynamic import, React.cache, LRU, SWR dedup, memo, derived state, functional setState, `content-visibility`, hydration flicker, `toSorted`. Severities from Low through Critical. This is React/Next performance, not visual design.

    **`web-interface.csv`** — 30 rows. Same columns. A **partial local copy** of Vercel Web Interface Guidelines, with severity and code samples. Issues: icon button labels, form labels, keyboard handlers, semantic HTML, aria-live, decorative icons, visible focus, never remove outline, checkbox hit target, autocomplete, input types, never block paste, spellcheck, submit stays enabled, inline errors, virtualize lists, avoid layout reads, batch DOM, preconnect, lazy images, URL state, deep linking, confirm destructive, unicode, text overflow, nbsp, no zoom disable, no transition-all, outline replacement, no hardcoded dates. Severities Critical down to None. The dedicated `ui-ux-web-design-guidelines` skill fetches a **larger live** rule list (191 lines) and is the right audit tool. Use `--domain web` only as a lookup inside this database.

    **Stack CSVs** — shared columns: No, Category, Guideline, Description, Do, Don't, Code Good, Code Bad, Severity, Docs URL. Search columns: Category, Guideline, Description, Do, Don't.

    | File | Rows | Category mix |
    |---|---|---|
    | html-tailwind.csv | 55 | Animation 4, Z-Index 3, Layout 7, Images 5, Typography 4, Colors 5, Spacing 3, Forms 4, Responsive 3, Buttons 4, Cards 3, Accessibility 3, Performance 3, Plugins 2, Interactivity 1, Customization 1 |
    | react.csv | 53 | State, Effects, Rendering, Components, Props, Events, Forms, Hooks, Context, Performance, ErrorHandling, Testing, Accessibility, TypeScript, Patterns |
    | nextjs.csv | 52 | Routing, Rendering, DataFetching, Images, Fonts, Metadata, API, Middleware, Environment, Performance, Link, Config, Deployment, Security |
    | astro.csv | 53 | Architecture, Routing, Components, Styling, Data, Performance, ViewTransitions, SEO, Integrations, TypeScript, Markdown, API, Security, Build |
    | vue.csv | 49 | Composition API / script setup, Reactivity, Watchers, Props, Emits, Lifecycle, Composables, Templates, Pinia-style state, Router, Performance, TS, Testing, Forms, A11y, SSR |
    | nuxtjs.csv | 58 | Routing, Rendering, DataFetching (8), Lifecycle, Server, State, SEO, Middleware, ErrorHandling, Link, AutoImports, Plugins, Environment, Performance |
    | nuxt-ui.csv | 50 | Installation, Components, Icons, Theming, Forms, Overlays, Dashboard, Tables, Navigation, Feedback, Color Mode, Customization, Performance, A11y, Content, AI/Chat, Editor, Links, Loading. Docs point at ui.nuxt.com |
    | svelte.csv | 53 | Reactivity including `$state` runes, Props, Bindings, Events, Lifecycle, Stores, Slots, Styling, Transitions, Actions, SvelteKit, Performance, TS, A11y |
    | shadcn.csv | 60 | Setup (`npx shadcn@latest init/add`), Theming, Components, Dialog, Sheet, Form, Select, Command, Table, DataTable, Tabs, Accordion, Toast, Popover, DropdownMenu, Tooltip, Skeleton, AlertDialog, Sidebar, Chart, Blocks, A11y, Performance, Customization, Patterns |
    | swiftui.csv | 50 | Views, State, Observable, Layout, Modifiers, Navigation, Lists, Forms, Async, Animation, Preview, Performance, A11y, Testing, Architecture |
    | react-native.csv | 51 | Components, Styling, Navigation, State, Lists, Performance, Images, Forms, Touch, Animation, Async, A11y, Testing, Native |
    | flutter.csv | 52 | Widgets, State, Layout, Lists, Navigation, Async, Theming, Animation, Forms, Performance, A11y, Testing, Platform, Packages |
    | jetpack-compose.csv | 52 | Composable, State, SideEffect, Architecture, Lifecycle, Navigation, Performance, Theming, Layout (10), Testing, Preview, DI, A11y, Animation, Modularization, Interop, Debug |

  - **MASTER.md spacing/shadows the generator always emits** (not from CSV): space xs–3xl = 4/8/16/24/32/48/64 px. Shadows: sm `0 1px 2px rgba(0,0,0,0.05)`, md `0 4px 6px rgba(0,0,0,0.1)`, lg `0 10px 15px rgba(0,0,0,0.1)`, xl `0 20px 25px rgba(0,0,0,0.15)`. Buttons: CTA-colored primary, 12×24 padding, radius 8, 200ms, hover `translateY(-1px)` — which is a layout shift, contradicting the SKILL "don't shift layout" rule. Cards hover `translateY(-2px)`. Inputs `font-size: 16px`, border `#E2E8F0`, radius 8. Modal max-width 500px, width 90%, overlay `rgba(0,0,0,0.5)` plus `backdrop-filter: blur(4px)`.
- **Explicit triggers / when to use:** SKILL says any UI/UX request: design, build, create, implement, review, fix, improve. Practically it is the right skill when the user names a **product type or industry**, wants a palette/font pairing/landing structure/chart/icon, wants stack do/don't rules, or wants a persisted design system. Description keywords: 67 styles, 96 palettes, 57 font pairings, 99 UX guidelines, 25 charts, 13 stacks.
- **Explicit exclusions / when not to use:** None written. Router exclusions: do not use it as the accessibility auditor (that fetch-and-review skill is `ui-ux-web-design-guidelines`); do not use it as the CSS responsive cookbook; do not use it for service workers; do not prefer it over a taste-* doctrine the user named; do not run `--persist` unless the user wants files written into the working tree.
- **Inputs it expects / outputs it produces:** Input: a keyword query (product + industry + style words), optional project name, page name, stack, domain. Output: markdown or ASCII box with pattern, style, five hex roles, Google font import, effects, anti-patterns, checklist. Domain/stack search returns up to N CSV rows as markdown (or JSON). Persist output: `design-system/<slug>/MASTER.md` and optional page override. The model is then expected to implement.
- **Dependencies / tools / scripts:** Python 3 required. Verified working with `python` on Windows (3.11.0). Scripts do not fetch the network. `--persist` writes into cwd unless `-o` is set. UTF-8 stdout wrapper exists specifically because Windows cp1252 cannot print the emoji in the CSVs. No third-party packages.
- **Overlaps & conflicts:**
  - **vs ui-ux-design:** See that skill. Pro-max is the industry catalog and the thing to run first when the product type matters. ui-ux-design is the craft/code skill with a hostile stance toward Inter, purple, and mixed styles. Pro-max checklist breakpoints are 375/768/1024/1440; ui-ux-design container widths are 640/768/1024/1280 and it never names 375 or 1440.
  - **vs taste-*:** Pro-max will invent a style from a database (including brutalism, minimalism, maximalism, editorial). If the user asked for the taste skill's specific doctrine or an image-to-code/imagegen pipeline, use that skill. Pro-max is the better default when the user says "SaaS dashboard for healthcare, give me a system".
  - **vs ui-ux-web-design-guidelines:** `--domain web` searches 30 local rows derived from the same Vercel rules. The other skill fetches the full live `command.md` and reviews files. "Audit this component" → web-design-guidelines. "What does the database say about focus outlines while generating a system" → pro-max.
  - **vs responsive skills:** UX csv has a Responsive category (mobile-first, those six test widths, 16px, dvh, horizontal scroll, tables) but no container-query or fluid-type teaching. Stack `html-tailwind` has 3 responsive rows and mentions `@container`. Deep CSS technique still belongs to `ui-ux-responsive-design`.
  - **vs pwa:** UX performance rows mention caching in one line. Real service-worker/Workbox work belongs to `ui-ux-pwa-development`. Pro-max forbids emoji icons; the PWA offline sample uses a satellite emoji.
- **Router signals:**
  - Route here: "design system for a fintech app", "palette for a spa", "font pairing for luxury ecommerce", "what chart for a funnel", "landing page sections for a webinar", "shadcn form guidelines", "Next.js image rules", "SwiftUI layout guidelines", "Jetpack Compose state", "persist MASTER.md", "ui-ux-pro-max", "67 styles", "industry aesthetic".
  - Do **not** route here: "review my UI against the guidelines", "file:line audit", "container query deep dive", "fluid clamp scale", "convert this page to print", "service worker cache strategy", "make a hamburger nav in React" (unless they also want a full design system), "follow the brutalist taste skill", "GSAP timeline".
- **Quality notes:**
  - Script **works**. `--help` and the documented spa `--design-system -f markdown` query both succeeded. Python 3.11, no installs.
  - Documented path `.cursor/skills/ui-ux/ui-ux-pro-max/scripts/search.py` is wrong for this repo. Use `skills/ui-ux/ui-ux-pro-max/scripts/search.py`. SKILL says `python3`; on this machine `python` is the interpreter that ran.
  - `prompt` domain is documented and not implemented.
  - SKILL stack list is missing astro, nuxtjs, nuxt-ui. CLI has them.
  - SKILL domain table is missing `icons`. CLI has it.
  - Persist paths in SKILL, argparse help, confirmation print, and MASTER.md logic header do not match each other. Implementation uses `design-system/<project-slug>/`.
  - Spa example shows a real generator bug/limitation: when landing BM25 returns nothing, the pattern **name** comes from reasoning ("Hero-Centric + Social Proof") but sections and CTA placement are hardcoded fallbacks ("Hero > Features > CTA", "Above fold"), so the box can describe a pattern that has no section list.
  - Color `Border` column and landing `Recommended Effects` are invisible to search output. Product `Key Considerations` is searched but not shown.
  - Style-priority strings often don't match `Style Category` exactly; selection is fuzzy.
  - `transition-all` is both recommended (ux-guidelines good example, and some generated CSS uses `transition: all 200ms ease` on buttons) and forbidden (SKILL professional rules, web-interface anti-pattern, Vercel live rules).
  - Card/button hover uses `translateY`, which moves layout, against the SKILL's own hover rule.
  - Default fonts Inter/Inter collide with ui-ux-design.
  - No license or author in the folder. Attribution unknown from the repo. Not in `sources.json`.
  - Physical line counts are higher than data-row counts for `landing.csv` (31 lines, 27 records) because of embedded newlines. Trust the DictReader counts above.

---

### ui-ux-web-design-guidelines

- **Path / files:**
  - `skills/ui-ux/ui-ux-web-design-guidelines/SKILL.md` only — 39 lines, 1,270 bytes. No local rule list, no references folder, no script.
- **Frontmatter:**
  - `name: web-design-guidelines` (folder name is `ui-ux-web-design-guidelines`)
  - `description:` "Review UI code for Web Interface Guidelines compliance. Use when asked to "review my UI", "check accessibility", "audit design", "review UX", or "check my site against best practices"."
  - `metadata.author: vercel`
  - `metadata.version: "1.0.0"`
  - `metadata.argument-hint: <file-or-pattern>`
- **What it does (purpose):** This is a review-only procedure. It does not design or generate a page. Every review must fetch the latest rules, read the files the user pointed at (or ask which files), check every fetched rule, and print terse findings. The local file contains **zero rules**; the rules live in the fetched document, which also defines the output format.
- **Mode:** review-audit. Not generate-new-UI, not redesign, not design-system-generation.
- **Platform & stack scope:** Web UI code (the fetched rules assume React/JSX as well as HTML: `htmlFor`, `onKeyDown`, `spellCheck`, `<Link>`, `autoFocus`, hydration, `nuqs`). No build step. Requires a tool that can fetch a URL (the skill says WebFetch) and a tool that can read the target files.
- **Aesthetic stance / opinions:** Neutral on visual style. It is opinionated about interface correctness and Vercel copy style: active voice, Title Case headings/buttons, numerals, specific button labels ("Save API Key" not "Continue"), second person, `&` when space is tight, ellipsis character `…` not `...`, curly quotes, tabular numbers, `text-wrap: balance` / `text-pretty`.
- **Key contents:**
  - **Procedure:** (1) Fetch the URL below before each review. (2) Read the argument files, or ask if none were given. (3) Apply all fetched rules. (4) Output in the format the fetched doc specifies.
  - **Exact fetch URL (runtime, every review):**

    `https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md`

  - Verified 2026-11-06: URL returns **8,055 bytes, 191 lines**. It is itself a review prompt ("Review these files for compliance: `$ARGUMENTS`"). If the fetch fails, this skill has nothing to audit against.
  - **Live rule sections and the concrete rules in them:**
    - **Accessibility:** icon-only buttons need `aria-label`; form controls need `<label>` or `aria-label`; interactive elements need keyboard handlers; `<button>` for actions and `<a>`/`<Link>` for navigation, not `<div onClick>`; images need `alt` (empty if decorative); decorative icons `aria-hidden="true"`; async updates `aria-live="polite"`; semantic HTML before ARIA (`button`, `a`, `label`, `table`); headings `h1`–`h6` in order plus a skip link; `scroll-margin-top` on heading anchors; meaningful media needs captions/transcripts; media controls need keyboard access.
    - **Focus:** visible `focus-visible:ring-*` or equivalent; never `outline-none` / `outline: none` without a replacement; prefer `:focus-visible` over `:focus`; `:focus-within` for compound controls; sticky headers/footers must not cover the focused element.
    - **Forms:** `autocomplete` + meaningful `name`; correct `type` (`email`, `tel`, `url`, `number`) and `inputmode`; never `onPaste` + `preventDefault`; clickable labels; `spellCheck={false}` on emails, codes, usernames; checkbox/radio label and control share one hit target; submit stays enabled until the request starts, then a spinner; inline errors and focus the first error; placeholders end with `…` and show a pattern; `autocomplete="off"` on non-auth fields; warn before leaving with unsaved changes (`beforeunload` or a router guard).
    - **Animation:** honor `prefers-reduced-motion`; animate only `transform` and `opacity`; never `transition: all`; set `transform-origin`; SVG transforms on a `<g>` with `transform-box: fill-box; transform-origin: center`; animations must be interruptible; autoplay motion **longer than 5 seconds** next to other content needs pause/stop/hide; muted decorative loops stop under reduced motion.
    - **Typography:** `…` not `...`; curly quotes; non-breaking spaces in `10 MB`, `⌘ K`, brand names; loading copy ends with `…`; `font-variant-numeric: tabular-nums` on number columns; `text-wrap: balance` or `text-pretty` on headings.
    - **Content handling:** `truncate`, `line-clamp-*`, or `break-words`; flex children need `min-w-0`; empty states; design for short, average, and very long user content.
    - **Images:** `<img>` needs explicit `width` and `height`; below-the-fold `loading="lazy"`; above-the-fold `priority` or `fetchpriority="high"`.
    - **Performance:** virtualize lists **over 50 items** (`virtua` or `content-visibility: auto`); no layout reads during render (`getBoundingClientRect`, `offsetHeight`, `offsetWidth`, `scrollTop`); batch DOM reads/writes; prefer uncontrolled inputs; `<link rel="preconnect">` for CDNs; preload critical fonts with `font-display: swap`; prefer `<video autoplay muted loop playsinline>` over animated GIF, with a still fallback; short loops need a Safari H.264 MP4 source, a reduced-motion condition, and a still.
    - **Navigation and state:** URL reflects filters, tabs, pagination, expanded panels; real links so Cmd/Ctrl/middle-click work; deep-link stateful UI (`nuqs` or similar if it is only `useState`); destructive actions need a confirm modal or an undo window.
    - **Touch:** `touch-action: manipulation`; set `-webkit-tap-highlight-color` on purpose; `overscroll-behavior: contain` in modals/drawers/sheets; `overscroll-behavior: none` on `<html>` only inside `@media (pointer: fine)` so coarse pointers keep pull-to-refresh; during drag, disable selection and set `inert`; gestures need a tap/click and keyboard alternative unless the gesture is the point; `autoFocus` sparingly, desktop only, one primary field, not on mobile.
    - **Safe areas:** full-bleed layouts use `env(safe-area-inset-*)`; avoid stray scrollbars; flex/grid instead of measuring in JS.
    - **Dark mode:** `color-scheme: dark` on `<html>`; `<meta name="theme-color">` matches the page background; native `<select>` needs explicit background and color for Windows dark mode.
    - **Locale:** `Intl.DateTimeFormat` and `Intl.NumberFormat`; language from `Accept-Language` / `navigator.languages`, not IP; `translate="no"` on brand names, code tokens, identifiers.
    - **Hydration:** inputs with `value` need `onChange`, or use `defaultValue`; guard date/time against server/client mismatch; `suppressHydrationWarning` only where required.
    - **Hover:** buttons and links need a hover state; hover/active/focus should be more prominent than rest.
    - **Copy:** active voice, Title Case, numerals, specific labels, errors that say how to fix, second person, `&` where tight.
    - **Anti-patterns to flag:** `user-scalable=no` or `maximum-scale=1`; blocking paste; `transition: all`; `outline-none` without a focus-visible replacement; `onClick` navigation without `<a>`; clickable `<div>`/`<span>`; images without dimensions; large `.map()` without virtualization; unlabeled inputs; icon buttons without `aria-label`; hardcoded date/number formats; unjustified `autoFocus`; GIF where video fits; gesture-only actions.
  - **Required output:** group by file, `file:line` (the doc says VS Code clickable), terse, no preamble. Example shape: `src/Button.tsx:42 - icon button missing aria-label`. A clean file is a check mark and the word pass. Skip explanation unless the fix is non-obvious.
- **Explicit triggers / when to use:** "review my UI", "check accessibility", "audit design", "review UX", "check my site against best practices", plus a file or glob in `argument-hint`.
- **Explicit exclusions / when not to use:** Not written, but the file never says to build or restyle. Do not route greenfield "build a dashboard" here. Do not route PWA, fluid type, or palette generation here. "Fix the audit findings" can leave this skill after the findings exist.
- **Inputs it expects / outputs it produces:** Input: a file path or glob; if missing, the model must ask. Output: `file:line` findings grouped by file, or a pass line. No code unless a one-line fix is non-obvious.
- **Dependencies / tools / scripts:** **Network fetch on every review** to the GitHub raw URL above. The skill names WebFetch. No Python, no local CSV. Offline, the skill cannot load rules. The fetched doc can change without this repo changing; a router should treat the rule list as remote and current, not as a frozen copy of these notes.
- **Overlaps & conflicts:**
  - **vs ui-ux-pro-max `web-interface.csv`:** 30 overlapping topics (labels, focus, paste, virtualize, transition-all, zoom, dates) stored locally with severities. This skill is the full live rubric and the mandated output format. Prefer this skill for audits. Pro-max's UX "good" example `transition-all` would be a finding under these rules.
  - **vs ui-ux-design:** That skill's checklist is a builder's self-check (44px, 4.5:1, reduced motion). It does not know Vercel copy rules, `file:line` output, hydration, `overscroll-behavior`, or the 50-item virtualize threshold. Building → ui-ux-design (or pro-max for the system). Reviewing existing code → this skill.
  - **vs responsive skills:** Overlap is safe-area insets, overflow, touch-action, and reduced motion. This skill flags those while reviewing. It does not teach container queries or breakpoint systems.
  - **vs taste-*:** No visual-direction rules. A taste skill can still produce code that fails this audit. They compose; they do not replace each other.
- **Router signals:**
  - Route here: "review my UI", "audit this component", "check accessibility", "Web Interface Guidelines", "Vercel guidelines", "file and line findings", "is this focus state ok", "check my site against best practices", a path or glob plus "review".
  - Do **not** route here: "build a landing page", "choose a palette", "make it responsive", "add a service worker", "design system for a bank", "container queries tutorial", "redesign the visual identity".
- **Quality notes:**
  - Local skill is a stub. All substance is remote. That is by design, and it is also a single point of failure.
  - Frontmatter name `web-design-guidelines` ≠ folder `ui-ux-web-design-guidelines`.
  - Source repo is vercel-labs/agent-skills; the rules URL is a **different** repo, `vercel-labs/web-interface-guidelines`.
  - Fetched copy uses `$ARGUMENTS` and its own frontmatter. The local skill says to follow the fetched output format, so the remote doc wins on format if they ever diverge.
  - No touch-target pixel size in the live rules (unlike 44px in the other skills). No breakpoint list.

---

### ui-ux-responsive-design

- **Path / files:**
  - `skills/ui-ux/ui-ux-responsive-design/SKILL.md` — 44 lines, 2,033 bytes. When-to-use list, eight best practices, seven common issues. Thin index.
  - `references/details.md` — 477 lines, 11,144 bytes. The only reference SKILL.md points at. Worked patterns: container queries, fluid type, CSS Grid, nav, images, tables, viewport units.
  - `references/breakpoint-strategies.md` — 591 lines, 11,249 bytes. **Not linked from SKILL.md.** Mobile-first philosophy, Tailwind/Bootstrap/minimalist scales, content breakpoints, tokens, `@supports`, component patterns, print CSS, preference queries, a Playwright-style test sketch.
  - `references/container-queries.md` — 564 lines, 10,477 bytes. **Not linked.** Containment, named containers, range syntax, cqi/cqw units, style queries, card/grid/widget/nav patterns, Tailwind `@container`, fallbacks, performance.
  - `references/fluid-layouts.md` — 538 lines, 11,269 bytes. **Not linked.** `clamp()` math, type scale, fluid spacing, container widths, auto-fit grid, sidebar/cluster/switcher, intrinsic sizing, `dvh`/`svh`/`lvh`, safe areas.
- **Frontmatter:**
  - `name: responsive-design`
  - `description:` "Implement modern responsive layouts using container queries, fluid typography, CSS Grid, and mobile-first breakpoint strategies. Use when building adaptive interfaces, implementing fluid layouts, or creating component-level responsive behavior."
  - No other fields.
- **What it does (purpose):** This is the CSS technique manual. SKILL.md tells the model to start mobile-first, prefer content breakpoints over device breakpoints, prefer fluid values, use container queries for component-level responsiveness, keep 44px touch targets, and use logical properties. When that index is not enough, it says to read `references/details.md`. The other three reference files are deeper versions of the same topics and are easy to miss because nothing links them. The material is worked CSS and some React/Tailwind examples, not a product-strategy essay and not an audit.
- **Mode:** reference-lookup; generate-new-UI (the examples are implementation patterns). Not a review format. Not design-system-generation.
- **Platform & stack scope:** Modern CSS in the browser. Examples use CSS custom properties, CSS Grid, Flexbox, container queries, and Tailwind (including `@tailwindcss/container-queries` and `@container` / `@md:` variants). Several examples are TSX React components. No requirement to be React. Container-query browser note in the deep dive: Chrome 105+, Firefox 110+, Safari 16+, with `@supports` fallbacks. Print CSS is included. No native iOS/Android layout system.
- **Aesthetic stance / opinions:** Neutral / principles-based. Opinions are technical: mobile-first, content breakpoints, fluid over fixed, container queries for components, logical properties (`inline`/`block`) for i18n, test on real devices, optimize images and lazy-load. No palette, no "don't use Inter", no industry styles.
- **Key contents:**
  - **SKILL best practices:** mobile-first; breakpoints from content not devices; fluid type and spacing; container queries at component level; test real devices; image performance and lazy load; **touch targets 44×44px**; logical properties.
  - **SKILL failure modes:** horizontal overflow; fixed px widths; **`100vh` on mobile browsers**; text too small on mobile; touch targets too small; images squishing (aspect-ratio); z-index overlays breaking across screens.
  - **Breakpoint scales (all in `breakpoint-strategies.md`, repeated as the Tailwind scale in `details.md`):**
    - Tailwind: **640, 768, 1024, 1280, 1536** (sm/md/lg/xl/2xl). Comments: landscape phones, tablets, laptops, desktops, large desktops.
    - Bootstrap 5: **576, 768, 992, 1200, 1400**.
    - Minimalist: base &lt; 600, medium **600**, large **1024**.
    - Content examples: sidebar beside content at **50rem**; 3-up cards at **65rem**.
    - Tokens also store container max-widths equal to those Tailwind widths (640 through 1536).
    - A `useBreakpoint()` hook treats `isMobile` as **&lt; 640**, `isTablet` as ≥640 and &lt;1024, `isDesktop` as ≥1024. That disagrees with `ui-ux-design-responsive`'s 768 tablet boundary and with `ui-ux-mobile-responsiveness`, which has no 640 step.
  - **Feature queries:** `@supports (display: grid)`, `container-type: inline-size`, `aspect-ratio: 16/9`, and a `gap` fallback using the lobotomized owl.
  - **Component patterns:** nav stacks until 768 or until a container is 600px; card grids 1/2/3/4 columns at base/640/1024/1280, or `repeat(auto-fit, minmax(min(100%, 280px), 1fr))`; hero `min-height` 50vh → 70vh at 768 → 80vh at 1024, title `clamp(2rem, 5vw + 1rem, 4rem)`; tables either `overflow-x: auto` with `min-width: 600px`, or below **639px** turn into blocks using `td::before { content: attr(data-label) }`.
  - **Print CSS:** hide nav/sidebar/footer/ads; force white background and black text; kill shadows; `page-break-after: avoid` on headings; `page-break-inside: avoid` on images and tables; append URLs after external links.
  - **Preference queries:** `prefers-color-scheme: dark`, `prefers-reduced-motion: reduce` (same 0.01ms hammer as ui-ux-design), `prefers-contrast: high`, `prefers-reduced-data: reduce` (swap hero video for an image).
  - **Container queries:** prefer `container-type: inline-size` over `size` (cheaper). Shorthand `container: card / inline-size`. Named queries so nested containers don't cross wires. Range syntax `@container (300px <= width <= 600px)`. Units: `cqw`, `cqh`, `cqi`, `cqb`, `cqmin`, `cqmax`. Practical type `clamp(1rem, 4cqi, 2rem)`. Style queries `@container style(--layout: stack)` are documented as limited support. Card pattern switches to row at container **400px**, image width 250px at **600px**. Widget chart height 150 → 200 at 300px → 250 at 500px. Nav shows labels at container 200px and goes horizontal at 600px. Tailwind: plugin `@tailwindcss/container-queries`, classes `@container`, `@md:flex-row`, named `@container/main` and `@lg/sidebar:`. Fallback: media query at 768, then `@supports` resets that and reapplies via `@container (min-width: 400px)`. Don't nest many containers.
  - **Fluid type in `fluid-layouts.md`** (min viewport assumed 320, max 1200 in the generator). Scale:
    - xs `clamp(0.75rem, 0.7rem + 0.25vw, 0.875rem)` (12–14px)
    - sm `clamp(0.875rem, 0.8rem + 0.375vw, 1rem)`
    - base `clamp(1rem, 0.9rem + 0.5vw, 1.125rem)` (**16–18px**)
    - lg through 5xl up to `clamp(3rem, 1.8rem + 6vw, 5rem)`
    - leading 1.25 / 1.5 / 1.75
    - JS helper `fluidType({ minFontSize, maxFontSize, minViewport=320, maxViewport=1200 })` returns a `clamp()` string. Slope formula is shown: for 16px at 320 to 24px at 1200, slope 8/880.
  - **`details.md` repeats a fluid scale that does not match `fluid-layouts.md`.** Examples: details `--text-xl` is `clamp(1.25rem, 1rem + 1.25vw, 1.5rem)` vs fluid-layouts `clamp(1.25rem, 1.1rem + 0.75vw, 1.5rem)`. details `--text-2xl` preferred term is `1.25rem + 1.25vw` vs `1.2rem + 1.5vw`. details `--space-xs` is `clamp(0.25rem, 0.2rem + 0.25vw, 0.5rem)` vs fluid-layouts `--space-xs` `clamp(0.5rem, 0.4rem + 0.5vw, 0.75rem)`. Same token names, different numbers. Prefer `fluid-layouts.md` as the fuller scale and treat `details.md` as the duplicate quick copy.
  - **Fluid spacing (`fluid-layouts.md`):** 3xs through 3xl, from `clamp(0.25rem, …, 0.375rem)` up to `clamp(4rem, 2.5rem + 7.5vw, 8rem)`, plus one-up pairs (`--space-md-lg` and similar).
  - **Container widths:** `--container-xs: min(100% - 2rem, 20rem)` through 2xl `min(100% - 4rem, 96rem)` (20, 30, 45, 65, 80, 96 rem). Full-bleed trick `width: 100vw; margin-inline: calc(-50vw + 50%)`.
  - **Layout patterns:** auto-fit grid `minmax(min(100%, 250px), 1fr)`; holy-grid with full-bleed columns; sidebar `flex-basis: 300px` plus `flex-grow: 999` and `min-width: 60%` on the content; cluster (wrap + gap); switcher `flex-basis: calc((30rem - 100%) * 999)`; `fit-content` / `min-content` / `max-content`; `width: min(90%, 1200px)`; modal `min(90vw, 600px)` and `max-height: min(90vh, 800px)`.
  - **Viewport units:** `100dvh` for full height, `100svh` minimum, `100lvh` maximum. `details.md` still shows `100vh` only to warn that it breaks on mobile. Safe-area padding via `env(safe-area-inset-*)` on all four sides. Fixed nav height `max(60px, 8vh)`.
  - **Responsive images (`details.md`):** `<picture>` art direction at 1024 and 768 with webp sources; `srcset` 400w/800w/1200w and `sizes="(max-width: 640px) 100vw, (max-width: 1024px) 50vw, 33vw"`; hero `fetchpriority="high"` and `loading="eager"`; product images `loading="lazy"`.
  - **Nav example:** hamburger hidden at `lg` (1024), `aria-expanded`, `aria-controls`, list absolute on small screens and `lg:static lg:flex-row`.
  - **Grid page skeleton:** one column; at 768, `1fr 300px` with sidebar; at 1024, `250px 1fr 300px` adding a nav column.
- **Explicit triggers / when to use:** Implementing mobile-first layouts; container queries; fluid type and spacing; CSS Grid/Flexbox layouts; breakpoint strategy for a design system; responsive images; adaptive nav; responsive tables.
- **Explicit exclusions / when not to use:** None written. Do not use for PWA/offline, visual taste, industry palettes, or a file-level a11y audit. Do not use as the cross-context adaptation planner (print/email/TV/input-method strategy lives in `ui-ux-design-responsive`, though print CSS does exist here).
- **Inputs it expects / outputs it produces:** Input: a layout problem. Output: CSS (and optionally React/Tailwind) implementing the patterns. No CLI, no persisted tokens file.
- **Dependencies / tools / scripts:** None. No fetch. References are local markdown. A model that only reads SKILL.md will miss three of the four reference files unless the router tells it to open them.
- **Overlaps & conflicts:**
  - **vs ui-ux-design-responsive:** This skill is **how to write the CSS**. That skill is **how to rethink an existing experience** for a new context (phone, tablet, desktop, TV, watch, print, email, touch vs mouse, slow network). This skill's numbers are Tailwind-like (640/768/1024/1280/1536) plus a warning that device breakpoints are the wrong mental model. That skill's default bands are mobile **320–767**, tablet **768–1023**, desktop **1024+**, and it also says not to use generic breakpoints blindly. Both say 44×44 and "test real devices". This skill has the print stylesheet; that skill has the print content strategy (page numbers, expand truncated content,  no interaction). Email (600px, inline CSS, tables) exists only in that skill. This skill does not tell the model to call `design-ui` or `meta-design-setup`.
  - **vs ui-ux-mobile-responsiveness:** That skill is a short React/Tailwind snippet sheet: breakpoints at **768 / 1024 / 1280** only, max-width **1200 then 1400**, a swipe handler (50px threshold), hamburger, safe-area, viewport meta, `useMediaQuery`. It has no container queries, no `@supports`, no print, no Bootstrap scale. Its fluid base maxes at **1.25rem (20px)**; this skill's base maxes at **1.125rem (18px)**. Overlap is real on mobile-first, clamp, and safe-area. Prefer this skill when the user asks for container queries, a type scale, or a breakpoint strategy. Prefer mobile-responsiveness when they want those specific React snippets and not the CSS theory.
  - **vs ui-ux-pwa-development:** Almost no overlap. PWA mentions responsive images and Core Web Vitals. Layout technique stays here. Offline/install/caching stays there.
  - **vs ui-ux-design / pro-max:** Those skills mention responsive testing widths and mobile-first in a checklist. They do not teach `clamp()` math, `cqi`, or container-query fallbacks. Pro-max test widths include 375 and 1440 and skip 640 and 1536. ui-ux-design containers stop at 1280.
  - **Inside this skill:** `details.md` duplicates the other three files and drifts numerically. SKILL.md only cites `details.md`.
- **Router signals:**
  - Route here: "container queries", "@container", "cqi", "fluid typography", "clamp font-size", "dvh svh lvh", "mobile-first breakpoints", "content-based breakpoints", "auto-fit minmax", "responsive table to cards", "srcset sizes", "logical properties", "every layout sidebar", "breakpoint strategy".
  - Do **not** route here: "review my UI", "spa color palette", "service worker", "Workbox", "adapt this email", "600px email", "hamburger menu in React" (that specific snippet is mobile-responsiveness), "swipe gesture hook", "make it look expensive", "design system for healthcare".
- **Quality notes:**
  - SKILL.md is an index. The useful content is the reference files, and three of them are orphaned.
  - Duplicate fluid scales disagree. Do not merge them blindly.
  - `useMediaQuery` in `breakpoint-strategies.md` uses `useState`/`useEffect` without showing the imports. Same pattern appears in `ui-ux-mobile-responsiveness`, which does import them.
  - `findBreakpoints()` mutates `element.style.width` in a loop and is a sketch, not production code.
  - Source: wshobson/agents. No author line inside the files.
  - Name collision risk: folder `ui-ux-responsive-design` vs sibling folder `ui-ux-design-responsive`. Frontmatter names `responsive-design` vs `design-responsive`. A router that matches on the substring "responsive design" will hit both. Use the differentiators above, not the shared words.

---

### ui-ux-design-responsive

- **Path / files:**
  - `skills/ui-ux/ui-ux-design-responsive/SKILL.md` — 204 lines, 7,403 bytes. One self-contained strategy guide. No references, no scripts.
- **Frontmatter:**
  - `name: design-responsive`
  - `description:` "Fix responsive UI behavior. Use for mobile, tablet, desktop, viewport, breakpoint, overflow, and adaptive layout issues. Not for general polish or visual direction."
  - `user-invocable: true`
  - `args:`
    - `target` (optional) — "The feature or component to adapt"
    - `context` (optional) — "What to adapt for (mobile, tablet, desktop, print, email, etc.)"
- **What it does (purpose):** This skill adapts an **existing** design to a different context. It is explicit that adaptation is not scaling: the model must name the source assumptions (large screen, mouse, fast network), the target (device, input, screen, connection, on-the-go vs desk, platform expectations), and what will not fit, will not work (hover on touch), or is inappropriate. It then gives strategy, not a CSS textbook, for mobile, tablet, desktop, print, and email, and ends with a verification matrix across real devices, orientations, browsers, OS, input methods, 320px, 4K, and throttled networks. The description's exclusion is the sharpest in this batch: **not for general polish or visual direction.**
- **Mode:** redesign-existing; planning. Some generate-new-UI if the adaptation is implemented, but the text is strategy. Not an audit report. Not a design-system generator.
- **Platform & stack scope:** Cross-platform on purpose: mobile, tablet, desktop, TV, watch, print, email; input via touch, mouse, keyboard, voice, gamepad; connection from fast wifi to slow 3G to offline. CSS techniques named but not taught in depth: Grid, Flexbox, container queries, `clamp()`, media queries, `srcset`/`picture`. No framework. **Hard dependency that is broken in this repo:** "Use the design-ui skill" for principles, anti-patterns, and the Context Gathering Protocol, and "if no design context exists yet, you MUST run meta-design-setup first." There is **no `design-ui` skill and no `meta-design-setup` skill anywhere under `skills/`.** A router that sends work here must not assume those steps can be executed.
- **Aesthetic stance / opinions:** Neutral on visual style, by its own exclusion. Opinions are about adaptation: do not hide core functionality on mobile; do not assume desktop means a powerful device; do not use a different information architecture per context; match platform expectations; remember landscape; do not copy generic breakpoints blindly; desktop machines can be touch screens too. Thumbs-first: controls in thumb reach, bottom sheets instead of dropdowns, bottom nav instead of top/side nav.
- **Key contents:**
  - **Mandatory prep (broken):** run design-ui's Context Gathering Protocol; if no design context, run meta-design-setup; also gather target platforms and usage contexts.
  - **Assess:** source context, target context (device, input, screen, connection, usage, expectations), challenges (won't fit / won't work / inappropriate).
  - **Mobile (desktop → phone):** single column; vertical stack; full-width instead of fixed widths; bottom nav; touch **44×44**, not hover-dependent; swipe for lists and carousels; bottom sheets instead of dropdowns; more space between targets; progressive disclosure; primary content first, secondary in tabs/accordions; shorter copy; text **16px minimum**; hamburger or bottom nav; sticky headers; back button in the flow.
  - **Tablet:** two columns, not one and not three; side panels; master-detail; change with portrait vs landscape; support touch and pointer; still **44×44** but denser than a phone; side drawers; multi-column forms allowed.
  - **Desktop (phone → desktop):** multi-column; side nav always visible; several panels at once; fixed widths with max-width so it does not stretch to 4K; hover for extra info; keyboard shortcuts; right-click menus; drag and drop; shift/cmd multi-select; show more information up front; wide data tables; richer charts.
  - **Print:** page breaks at logical points; remove nav, footer, and interactive elements; black and white or limited color; binding margins; expand shortened content (full URLs, hidden sections); page numbers, headers, footers; print date and title; charts become print-friendly.
  - **Email:** max width **600px**; single column; **inline CSS only**; **table-based layout** for client compatibility; large button CTAs not text links; no hover; deep-link into the web app for anything complex.
  - **Breakpoints it offers, then partially retracts:** Mobile **320–767**, Tablet **768–1023**, Desktop **1024+**, "or content-driven breakpoints (where design breaks)". Later NEVER: "Use generic breakpoints blindly (use content-driven breakpoints)". Both instructions are in the same file.
  - **Techniques named:** Grid/Flexbox reflow, container queries, `clamp()`, media queries, show/hide. `display: none` still downloads. Progressive enhancement. Lazy-load off-screen. `srcset` and `picture`.
  - **Touch:** 44×44, more spacing, remove hover-only interactions, add press feedback (ripples, highlights), thumb zone favors the bottom.
  - **Nav:** hamburger/drawer on mobile, bottom bar for mobile apps, persistent side nav on desktop, breadcrumbs on smaller screens.
  - **Verify:** real phones/tablets/desktops; portrait and landscape; Safari, Chrome, Firefox, Edge; iOS, Android, Windows, macOS; touch, mouse, keyboard; **320px and 4K**; throttled network.
  - **NEVER list:** hiding core features on mobile; equating desktop with power; different IA per context; breaking platform expectations; forgetting landscape; blind generic breakpoints; ignoring touch on desktop.
- **Explicit triggers / when to use:** "Fix responsive UI behavior." Mobile, tablet, desktop, viewport, breakpoint, overflow, adaptive layout. The args invite a target component plus a context such as print or email. Best when something already exists and is wrong in a new context.
- **Explicit exclusions / when not to use:** **"Not for general polish or visual direction."** Do not send "make it prettier", palette, typography taste, or a from-scratch visual identity here. Also the wrong tool for service workers and for a line-by-line Vercel audit.
- **Inputs it expects / outputs it produces:** Optional args `target` and `context`. Expects an existing design and a destination context. Output is an adaptation strategy and then the layout changes. It does not specify a file format. It wants a design context that the missing sibling skills were supposed to create.
- **Dependencies / tools / scripts:** No scripts and no network. **Broken skill dependencies:** `design-ui`, `meta-design-setup`. Neither exists in this repo. The rest of the file is usable without them.
- **Overlaps & conflicts:**
  - **vs ui-ux-responsive-design:** Strategy vs CSS cookbook. See the previous skill for the breakpoint mismatch (768-based bands here vs 640-based Tailwind scale there). Print exists in both, at different layers (content strategy here, stylesheet there). Container queries are named here and taught there. Email exists only here.
  - **vs ui-ux-mobile-responsiveness:** That skill will happily generate a new mobile-first React layout from snippets. This skill refuses to be "general polish" and wants a source context and a target context. Breakpoints roughly agree on 768 and 1024, but mobile-responsiveness adds a 1280/1400 large-desktop step and never mentions 320 as the start of the mobile band, print, or email. Swipe code lives there; swipe-as-strategy lives here. This skill states 44×44 and 16px; the mobile snippet skill states neither.
  - **vs ui-ux-pwa-development:** This skill mentions offline and slow 3G as context questions. It does not say how to cache. If the user wants the app to work offline, add `ui-ux-pwa-development`. If they only want the layout to survive a slow connection (progressive enhancement, lazy load), stay here.
  - **vs ui-ux-design:** That skill's description claims "fix the layout" and "responsive design". This skill's description says it is the one for viewport/breakpoint/overflow and **not** for polish. "Fix the layout" is ambiguous: visual mess → ui-ux-design; overflow and wrong context → this skill.
  - **vs pro-max:** Pro-max test set is 375/768/1024/1440. This skill's edge cases are 320 and 4K. Both are compatible checks, not the same scale.
- **Router signals:**
  - Route here: "fix responsive behavior", "this overflows on mobile", "adapt the desktop app to mobile", "tablet master-detail", "landscape", "bottom sheet instead of dropdown", "print stylesheet strategy", "email version", "600px email", "don't just scale it down", "thumb zone", "works on touch and mouse".
  - Do **not** route here: "make it look better", "choose fonts and colors", "glassmorphism", "audit a11y file:line", "container query syntax" (use ui-ux-responsive-design unless they also need the adaptation plan), "write a service worker", "new landing page from scratch" (unless the brief is specifically multi-context adaptation).
- **Quality notes:**
  - Clearest exclusion sentence in the batch. Highest-value distinction from ui-ux-design.
  - Mandatory prep references skills that are not in the repo. A router should not block on them.
  - Contradicts itself on generic breakpoints: it publishes 320/768/1024 bands and then forbids using generic breakpoints blindly.
  - No code samples. A model that needs `clamp()` syntax still needs `ui-ux-responsive-design`.
  - Frontmatter name `design-responsive` vs folder `ui-ux-design-responsive`. `user-invocable: true` with optional args, so it can be invoked directly.
  - Source: shreyas-makes/agent-skills. No author line in the file.

---

### ui-ux-mobile-responsiveness

- **Path / files:**
  - `skills/ui-ux/ui-ux-mobile-responsiveness/SKILL.md` — 235 lines, 5,536 bytes. Snippet cookbook only. No references folder.
- **Frontmatter:**
  - `name: mobile-responsiveness`
  - `description:` "Build responsive, mobile-first web applications. Use when implementing responsive layouts, touch interactions, mobile navigation, or optimizing for various screen sizes. Triggers on responsive design, mobile-first, breakpoints, touch events, viewport."
  - No other fields. No exclusions.
- **What it does (purpose):** This is a copy-ready snippet file for a mobile-first web app, aimed at React and Tailwind. It shows four CSS breakpoints, the matching Tailwind classes, two `clamp()` font variables, a horizontal swipe card, a hamburger overlay nav, iOS safe-area padding, the viewport meta tag, and a `useMediaQuery` hook. It does not discuss strategy, print, email, container queries, or accessibility beyond `aria-expanded` / `aria-label` on the menu button. It is the shortest path when the user wants those patterns dropped into a React app.
- **Mode:** generate-new-UI. Light reference-lookup (the snippets are the reference). Not an audit. Not a design system. Not a cross-context adaptation plan.
- **Platform & stack scope:** Mobile-first **web**. CSS parts are generic. The interactive parts are **React + TypeScript + Tailwind**: `className`, `useState`, `React.TouchEvent`, `md:` / `lg:` / `xl:` prefixes. It does not say "Tailwind required", but the second and fourth sections are useless without it. No native app guidance (no React Native, despite the word mobile).
- **Aesthetic stance / opinions:** Neutral / principles-based, and thin. The only opinion is mobile-first: base styles are the phone, `min-width` queries add tablet and desktop. No color system, no anti-generic rules. The nav example uses `bg-white` and a black 50% backdrop.
- **Key contents:**
  - **Breakpoints (mobile-first, no max-width queries):**
    - base: padding `1rem`, no media query
    - tablet: `min-width: 768px`, padding `2rem`
    - desktop: `min-width: 1024px`, padding `3rem`, `max-width: 1200px`, centered
    - large: `min-width: 1280px`, `max-width: 1400px`
  - **Tailwind mirror:** `p-4` → `md:p-8` → `lg:p-12` → `xl:max-w-6xl`. Heading `text-2xl` → `md:text-3xl` → `lg:text-4xl`. Comment equates Tailwind `md` with 768, `lg` with 1024, `xl` with 1280. No `sm` (640) and no `2xl` (1536), unlike `ui-ux-responsive-design`.
  - **Fluid type:** comment says 16px at a 320px viewport and 20px at 1200px:
    - `--font-size-base: clamp(1rem, 0.9rem + 0.5vw, 1.25rem)`
    - `--font-size-h1: clamp(2rem, 1.5rem + 2.5vw, 4rem)`
    - This base max (**1.25rem**) is larger than `ui-ux-responsive-design`'s base max (**1.125rem**) and the preferred term `0.9rem + 0.5vw` matches that skill's `--text-base` preferred term, but the caps differ.
  - **Swipe:** `minSwipeDistance = 50` px. Tracks `clientX` on touchstart/move. Left swipe if start−end &gt; 50; right swipe if start−end &lt; −50. Horizontal only. No vertical gesture, no pointer events, no keyboard alternative (the Vercel guidelines would flag a gesture-only action).
  - **Nav:** button `md:hidden`, `aria-expanded`, `aria-label="Toggle menu"`. Panel `fixed inset-0 bg-white z-50`, off-canvas with `-translate-x-full`, becomes `md:static md:flex-row` at 768. Backdrop `bg-black/50 z-40 md:hidden`. Links are plain `<a href>`. No focus trap, no Escape handler, no `overscroll-behavior`.
  - **Safe area:** `env(safe-area-inset-left/right/bottom)` on the container. Bottom nav `padding-bottom: max(1rem, env(safe-area-inset-bottom))`. No top inset (notch) on the container example, unlike the four-edge pattern in `ui-ux-responsive-design`.
  - **Viewport meta:** `width=device-width, initial-scale=1, viewport-fit=cover`. Does **not** set `maximum-scale=1` or `user-scalable=no` (those are Vercel anti-patterns, so this snippet is compatible).
  - **`useMediaQuery`:** `window.matchMedia`, listens to `change`, cleanup on unmount. Initial state is `false`, so first render is the desktop/false branch until the effect runs (hydration mismatch risk the Vercel rules call out, not mentioned here). Helpers: mobile `(max-width: 767px)`, tablet `(min-width: 768px) and (max-width: 1023px)`, desktop `(min-width: 1024px)`. Usage returns either `<MobileView />` or `<DesktopView />`, which is a different-component split rather than one fluid layout.
  - **Links:** web.dev/learn/design, MDN responsive design, MDN viewport-percentage lengths. Not fetched at runtime.
- **Explicit triggers / when to use:** Responsive layouts, touch interactions, mobile navigation, optimizing for screen sizes. Description trigger words: responsive design, mobile-first, breakpoints, touch events, viewport.
- **Explicit exclusions / when not to use:** None. Router should exclude audit, palette/design-system, PWA, print/email adaptation strategy, and container-query deep dives.
- **Inputs it expects / outputs it produces:** No args. Input is an implementation request. Output is the CSS/TSX patterns above, adapted to the app.
- **Dependencies / tools / scripts:** None. Assumes the project can use React and Tailwind for the TSX samples. No Python, no fetch.
- **Overlaps & conflicts:**
  - **vs ui-ux-responsive-design:** Snippets vs manual. Missing here: container queries, 640 and 1536, Bootstrap scale, print, `dvh`, picture/srcset, fluid spacing scale, logical properties. Present only here: ready-made swipe component, viewport meta, bottom-nav safe-area `max(1rem, env(...))`, Tailwind padding ladder with 1200/1400 max-widths. Breakpoint philosophy agrees (min-width, mobile-first) but the ladders differ.
  - **vs ui-ux-design-responsive:** That skill is the adaptation brief and explicitly not visual polish. This skill will build a new responsive shell without asking what the source context was. Use that skill to decide hamburger vs bottom nav vs master-detail; use this skill to paste the hamburger. 44px and 16px minimums are stated there and absent here (the fluid base starts at 16px, which implies it, but touch targets are never sized).
  - **vs ui-ux-pwa-development:** Viewport and mobile layout are not PWA. Do not send manifest/service-worker requests here. Both mention responsive images only on the PWA side; this file has no image section.
  - **vs ui-ux-design:** "Build a responsive page" could hit either. If they want a full crafted UI, ui-ux-design (or pro-max first). If they want the breakpoint ladder, the hook, the swipe, or the safe-area nav, this skill.
  - **vs Vercel audit rules:** the swipe component and the `useMediaQuery` first-render `false` are likely findings if reviewed later. Not a reason to avoid the skill; a reason not to treat its snippets as audit-clean.
- **Router signals:**
  - Route here: "mobile-first breakpoints", "Tailwind responsive padding", "hamburger nav", "useMediaQuery", "touch swipe", "safe area inset", "viewport-fit=cover", "iPhone notch padding", "bottom nav home indicator".
  - Do **not** route here: "container queries", "print stylesheet", "email 600px", "fix the adaptation strategy", "audit accessibility", "design system", "service worker", "React Native" (this is web), "fluid spacing scale", "dvh".
- **Quality notes:**
  - No 44px rule, despite every neighboring skill stating it. Easy to ship the `p-2` hamburger and undersized controls.
  - `useMediaQuery` starts at `false`, so SSR/first paint is the non-mobile branch. The desktop/mobile split in the sample unmounts one tree for the other.
  - Swipe has no keyboard alternative.
  - Safe-area example omits `safe-area-inset-top`.
  - Source: hoodini/ai-agents-skills. No author line.
  - Frontmatter name `mobile-responsiveness` vs folder `ui-ux-mobile-responsiveness`.

---

### ui-ux-pwa-development

- **Path / files:**
  - `skills/ui-ux/ui-ux-pwa-development/SKILL.md` — 960 lines, 26,275 bytes. Single cookbook: manifest, service worker, caching, Workbox, offline, install, push, share target, performance, testing, project tree, framework snippets.
- **Frontmatter:**
  - `name: pwa-development`
  - `description:` "Progressive Web Apps - service workers, caching strategies, offline, Workbox"
  - `when-to-use:` "When building PWA features - service workers, caching, offline support"
  - `user-invocable: false`
  - `paths:` `**/sw.*`, `**/service-worker.*`, `**/workbox-config.*`, `**/manifest.json`
  - `effort: medium`
- **What it does (purpose):** This skill builds a Progressive Web App: HTTPS, a service worker with a fetch handler, and a web app manifest so the site can install and run offline. It is a pattern catalog (hand-written Cache API plus Workbox, Vite/Next/CRA wiring, install prompt, push, background sync, share target) and a launch checklist. It is not a layout skill. The only responsive content is an image `srcset` example and Core Web Vitals thresholds inside the testing section. `user-invocable: false` plus `paths` means it is meant to attach when those files are in play, not as a general slash command.
- **Mode:** generate-new-UI is the wrong label. Better: **other — PWA implementation / offline architecture**. Also reference-lookup (strategy tables) and a manual test checklist that is adjacent to review-audit but not a code-review format.
- **Platform & stack scope:** Web apps that can register a service worker. HTTPS required; localhost allowed for development. Installability called out for Chrome. iOS standalone detection via `navigator.standalone`. Tooling: Workbox (`workbox-webpack-plugin`, `vite-plugin-pwa` / `@vite-pwa/vite-plugin`), Next.js via `next-pwa`, Create React App via `cra-template-pwa`. Vanilla `sw.js` is also shown. No UI framework is required for the Cache API samples.
- **Aesthetic stance / opinions:** Neutral on visual design. The offline page is an unstyled centered system-ui card (`#f5f5f5` / `#333` / button `#3367D6`) and uses a satellite emoji, which `ui-ux-pro-max` would reject as an icon. Opinions are architectural: Workbox is "recommended"; pick the cache strategy from the resource type; always have an offline fallback; don't let caches grow forever.
- **Key contents:**
  - **Three pillars:** HTTPS (localhost ok in dev); service worker (offline, cache, push); web app manifest (install).
  - **Chrome installability:** HTTPS or localhost; service worker with a **fetch** handler; manifest with `name`, icons **192 and 512**, `start_url`, and `display` of `standalone`, `fullscreen`, or `minimal-ui`.
  - **Manifest required/recommended:** `name`, `short_name`, `start_url` (suggest `/?source=pwa` for analytics), `display: standalone`, icons 192 and 512, **maskable** 512, `theme_color`, `background_color`. Enhanced example also has `scope`, `orientation: portrait-primary`, `dir`, `lang`, `categories`, icons at **72, 96, 128, 144, 152, 192, 384, 512**, screenshots wide `1280×720` and narrow `750×1334`, shortcuts, `share_target` (POST multipart, files `image/*`), `protocol_handlers` (`web+myapp`), `file_handlers` (`.txt`).
  - **Hand-rolled SW:** cache name `app-cache-v1`; precache `/`, `index.html`, css, js, `offline.html`; `skipWaiting()` on install; activate deletes other cache names and `clients.claim()`; fetch is cache-first then network, catch falls back to `offline.html`. Registration waits for `window` load, scope `/`.
  - **Strategy table:**

    | Strategy | Use |
    |---|---|
    | Cache First | CSS, JS, images |
    | Network First | API and dynamic content |
    | Stale While Revalidate | avatars, articles, slightly stale is ok |
    | Network Only | analytics, non-cacheable |
    | Cache Only | offline-only assets |

  - **Workbox + Vite:** `registerType: 'autoUpdate'`; `includeAssets` favicon, robots.txt, apple-touch-icon; `globPatterns` `**/*.{js,css,html,ico,png,svg}`. API `NetworkFirst`, cache `api-cache`, **maxEntries 100**, **maxAgeSeconds 86400 (24h)**. Images `CacheFirst`, cache `image-cache`, **maxEntries 50**, **30 days**. Manual Workbox image route uses **maxEntries 60** and 30 days (the Vite block says 50; the manual block says 60). API manual route **maxEntries 100**, **24h**. Navigations `NetworkFirst` cache name `pages`. `CacheableResponsePlugin` statuses `[0, 200]`.
  - **Offline UX:** `offline.html` with retry button; `online`/`offline` listeners and `navigator.onLine`; `document.body.dataset.connectionStatus`.
  - **Background sync:** Workbox `BackgroundSyncPlugin('formQueue', { maxRetentionTime: 24 * 60 })` which is **24 hours in minutes**, on POST `/api/submit`, strategy `NetworkOnly`. Client shows "Saved offline. Will sync when connected."
  - **Install prompt:** capture `beforeinstallprompt`, `preventDefault`, later `prompt()` and read `userChoice`. Clear on `appinstalled`.
  - **Standalone detection:** `matchMedia('(display-mode: standalone)')` or `navigator.standalone` (iOS).
  - **Push:** `Notification.requestPermission()`, `pushManager.subscribe({ userVisibleOnly: true, applicationServerKey })` with a VAPID key helper named but not defined in the snippet (`urlBase64ToUint8Array`). POST subscription to `/api/push/subscribe`. SW `push` handler shows title/body/icon `icon-192.png`/badge `badge-72.png`. `notificationclick` opens `data.url`.
  - **Share target:** SW intercepts POST `/share`, reads formData title/text/url, redirects to `/?shared=true&title=...`.
  - **Performance section (the only layout-adjacent part):** inline critical CSS; preload woff2 and the main script; load non-critical CSS with `media="print"` onload flip; image `srcset` at **400 / 800 / 1200** and `sizes="(max-width: 600px) 400px, (max-width: 1200px) 800px, 1200px"`; AVIF then WebP then JPEG; `loading="lazy"` `decoding="async"`; route-level dynamic `import()`.
  - **Lighthouse:** `npx lighthouse https://your-app.com --view`. Look at the PWA badge, performance, best practices, accessibility.
  - **Manual checklist:** install prompt on desktop Chrome, add to home screen, standalone launch; airplane-mode load, cached pages, offline fallback, background sync replay; **FCP &lt; 1.8s, LCP &lt; 2.5s, TTI &lt; 3.8s, CLS &lt; 0.1**; SW registers, precaches, updates, no stale cache; manifest fields, icons, theme color, splash.
  - **Update flow:** `registration.update()`; on `controllerchange`, `window.location.reload()`. Common-mistakes table: missing maskable icon, no offline fallback, caches that never expire, too-aggressive caching, no `skipWaiting` plus reload prompt, broken install criteria, no HTTPS, unbounded cache, stale API (use NetworkFirst), missing `/?source=pwa`.
  - **Project tree:** `public/manifest.json`, `sw.js`, `offline.html`, `robots.txt`, `icons/` at the sizes above plus `apple-touch-icon.png` and `favicon.ico`; `src/pwa/install.js`, `offline.js`, `push.js`; tests `manifest.test.js`, `sw.test.js`, `offline.test.js`.
  - **Frameworks:** `npm install next-pwa` with `dest: 'public'` and `disable` in development; `npx create-react-app my-pwa --template cra-template-pwa`; `npm install vite-plugin-pwa -D` pointing back at the Vite config. Note the install line in the Vite section is `vite-plugin-pwa` while the import example uses `@vite-pwa/vite-plugin`. Those are related packages but the file writes both names.
- **Explicit triggers / when to use:** The `when-to-use` sentence: building PWA features, service workers, caching, offline support. Also path globs for `sw`, `service-worker`, `workbox-config`, `manifest.json`. Description repeats those four topics plus Workbox.
- **Explicit exclusions / when not to use:** None written. `user-invocable: false` is a soft exclusion from casual invocation. Do not route general responsive layout, visual design, or a11y review here. "Make it work offline" **should** route here even if the user also says responsive.
- **Inputs it expects / outputs it produces:** No CLI args. Context is an app that needs installability or offline behavior, often with those files already present. Output: manifest JSON, service worker, Workbox config, install/push/offline helpers, and a test checklist. It does not generate icons; it names the files.
- **Dependencies / tools / scripts:** No local script. Runtime dependencies are the ones the snippets install (Workbox, vite-plugin-pwa, next-pwa). Lighthouse is invoked through `npx` when testing. No rule fetch. Push requires a server and a VAPID key the snippet does not generate.
- **Overlaps & conflicts:**
  - **vs the three responsive skills:** This is the odd one out. It does not define breakpoints, touch targets, container queries, or adaptation strategy. Shared edges: responsive images (400/800/1200, similar to `ui-ux-responsive-design`'s srcset), `viewport` only inside `offline.html` (`width=device-width, initial-scale=1.0`, **without** `viewport-fit=cover`), and performance. A request that is both "responsive" and "offline" needs **this skill plus one layout skill**, not this skill alone.
  - **vs ui-ux-design-responsive:** That skill lists offline/slow 3G as a context to design for. This skill is how the cache actually behaves. Use both only when the layout must change for offline and the worker must be written.
  - **vs ui-ux-pro-max:** Pro-max UX has a single "Caching" performance row. That is not a Workbox guide. Pro-max's emoji-icon ban conflicts with this file's offline emoji.
  - **vs ui-ux-web-design-guidelines:** An audit of the generated SW/offline page would still belong to the Vercel skill (alt text, emoji, button contrast, reduced motion are not discussed here). Core Web Vitals numbers live here; the Vercel doc does not list FCP/LCP/TTI/CLS thresholds.
- **Router signals:**
  - Route here: "PWA", "service worker", "Workbox", "offline fallback", "web app manifest", "maskable icon", "beforeinstallprompt", "add to home screen", "background sync", "push notification VAPID", "share target", "stale-while-revalidate", "cache first vs network first", "next-pwa", "vite-plugin-pwa".
  - Do **not** route here: "make the layout responsive", "container queries", "fix overflow", "hamburger menu", "choose a palette", "review UI code", "fluid type", "print CSS", "email template". "Cache" alone is ambiguous: HTTP cache headers or React Query are not this skill; Cache API / Workbox / offline is.
- **Quality notes:**
  - `user-invocable: false` but the body is a full tutorial. A router can still select it; the flag means it should not be offered as a generic user command.
  - Image cache max entries **50 vs 60** in two Workbox examples in the same file.
  - Package names `vite-plugin-pwa` and `@vite-pwa/vite-plugin` both appear.
  - `urlBase64ToUint8Array` is called and never defined.
  - Offline page uses an emoji and system-ui, below the bar of the other UI skills.
  - `offline.html` viewport omits `viewport-fit=cover`.
  - No license or author inside the file. Source: alinaqi/claude-bootstrap.
  - Frontmatter name `pwa-development` vs folder `ui-ux-pwa-development`.

---

## Cross-cutting routing rules for this batch

Use the first matching row.

1. **Review / audit existing UI code**, "file:line", Web Interface Guidelines, Vercel → `ui-ux-web-design-guidelines`. It must fetch `https://raw.githubusercontent.com/vercel-labs/web-interface-guidelines/main/command.md` (verified live, 191 lines). Do not substitute pro-max's 30-row `web-interface.csv` for a full audit.
2. **Service worker, manifest, offline, install, Workbox, push** → `ui-ux-pwa-development`, even if the word "responsive" also appears. Add a layout skill only if the layout itself is in scope.
3. **Container queries, `clamp()` / fluid type, `dvh`, CSS Grid patterns, breakpoint strategy as CSS** → `ui-ux-responsive-design`. Tell the implementer to read all four files under `references/`, not only `details.md`.
4. **Existing UI is wrong in a new context** (phone, tablet, desktop, landscape, print, email, touch vs hover, overflow) and the user is not asking for a new visual direction → `ui-ux-design-responsive`. Ignore the missing `design-ui` / `meta-design-setup` prerequisites. Email and print **strategy** live only here.
5. **React/Tailwind mobile shell**: hamburger, swipe, `useMediaQuery`, safe-area, viewport meta, the 768/1024/1280 ladder → `ui-ux-mobile-responsiveness`.
6. **Industry/product design system**, palette, font pairing, chart, landing sections, stack do/don't, persist `MASTER.md` → `ui-ux-pro-max`, and actually run the Python search. Default stack `html-tailwind`. Do not use the `.cursor/skills/...` path from SKILL.md.
7. **Build or restyle a component/page** with craft and a11y, no industry catalog and no named taste doctrine → `ui-ux-design`. One of six directions. Watch the greedy description: it claims responsive, contrast, and typography, which steps 3–5 and the audit skill handle better when those are the whole task.
8. **Named taste doctrine** (brutalist/minimalist/high-end/brandkit/image-to-code/imagegen/redesign-existing taste skills) or **motion/GSAP** → those skills, not this batch. Pro-max and ui-ux-design both contain weaker versions of "brutalism" and "minimalism"; they should lose to the dedicated taste skill when the user is asking for that doctrine.

**Numeric conflicts a router should not try to "average":**

| Topic | ui-ux-design | ui-ux-pro-max | ui-ux-responsive-design | ui-ux-design-responsive | ui-ux-mobile-responsiveness |
|---|---|---|---|---|---|
| Break / test widths | containers 640, 768, 1024, 1280 | test 375, 768, 1024, 1440; UX csv also 320, 414 | Tailwind 640, 768, 1024, 1280, 1536; also 600/1024 and Bootstrap 576/768/992/1200/1400 | bands 320–767, 768–1023, 1024+; also warns against generic bands; edges 320 and 4K | 768, 1024, 1280; max-width 1200 then 1400 |
| Touch target | 44×44 | 44×44, gap ≥8px | 44×44 | 44×44 | not stated |
| Body / input text | ≥16px; 16px inputs to stop iOS zoom | ≥16px on mobile; generated inputs 16px | fluid base caps at 18px | 16px minimum | fluid base caps at 20px |
| Full height | not specified | `dvh` not `100vh` | `dvh` / `svh` / `lvh` | not specified | not specified |
| Motion | 150 / 250 / 400 ms | 150–300 ms; SKILL forbids `transition: all`; UX csv good example uses it | reduced-motion 0.01ms | not specified | not specified |
| Email | no | no | no | 600px, inline CSS, tables | no |
| Icons | Heroicons or Lucide | Lucide/Heroicons/Simple Icons, no emoji | not specified | not specified | not specified |

**False-friend folder names:** `ui-ux-responsive-design` (CSS techniques, wshobson) and `ui-ux-design-responsive` (adapt an existing UI, shreyas-makes) are not duplicates. `ui-ux-mobile-responsiveness` is the React snippet sheet. `ui-ux-pwa-development` is offline/install, not layout.

---

## Coverage

Markdown and Python files were read start to finish with the Read tool. Line counts are logical lines (`StreamReader.ReadLine`), which match the files. CSV files were inventoried with `Import-Csv` / `csv.DictReader` (header, column list, data-row count, category and sample values), which is what the task asked for CSVs; physical line counts are listed so coverage can be checked.

| File | Lines | How covered |
|---|---|---|
| `skills/ui-ux/ui-ux-design/SKILL.md` | 121 | Read fully |
| `skills/ui-ux/ui-ux-design/REFERENCES.md` | 323 | Read fully |
| `skills/ui-ux/ui-ux-design/references/REFERENCES.md` | 323 | Read fully; SHA256-identical to the root copy |
| `skills/ui-ux/ui-ux-design/LICENSE` | 21 | Read fully |
| `skills/ui-ux/ui-ux-pro-max/SKILL.md` | 289 | Read fully |
| `skills/ui-ux/ui-ux-pro-max/scripts/search.py` | 114 | Read fully |
| `skills/ui-ux/ui-ux-pro-max/scripts/core.py` | 253 | Read fully |
| `skills/ui-ux/ui-ux-pro-max/scripts/design_system.py` | 1,067 | Read fully (paged) |
| `skills/ui-ux/ui-ux-pro-max/data/charts.csv` | 26 | Header + all 25 data types |
| `skills/ui-ux/ui-ux-pro-max/data/colors.csv` | 97 | Header + all 96 product-type palettes |
| `skills/ui-ux/ui-ux-pro-max/data/icons.csv` | 101 | Header + all 100 icon names by category |
| `skills/ui-ux/ui-ux-pro-max/data/landing.csv` | 31 | Header + all 27 pattern names (embedded newlines) |
| `skills/ui-ux/ui-ux-pro-max/data/products.csv` | 97 | Header + all 96 product types and primary styles |
| `skills/ui-ux/ui-ux-pro-max/data/react-performance.csv` | 45 | Header + all 44 issues |
| `skills/ui-ux/ui-ux-pro-max/data/styles.csv` | 68 | Header + all 67 style names, types, complexity |
| `skills/ui-ux/ui-ux-pro-max/data/typography.csv` | 58 | Header + all 57 pairings |
| `skills/ui-ux/ui-ux-pro-max/data/ui-reasoning.csv` | 101 | Header + all 100 UI categories |
| `skills/ui-ux/ui-ux-pro-max/data/ux-guidelines.csv` | 100 | Header + all 99 issues; numeric Do/Don't extracted |
| `skills/ui-ux/ui-ux-pro-max/data/web-interface.csv` | 31 | Header + all 30 issues |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/astro.csv` | 54 | Header + 53 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/flutter.csv` | 53 | Header + 52 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/html-tailwind.csv` | 56 | Header + 55 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/jetpack-compose.csv` | 53 | Header + 52 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/nextjs.csv` | 53 | Header + 52 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/nuxt-ui.csv` | 51 | Header + 50 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/nuxtjs.csv` | 59 | Header + 58 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/react-native.csv` | 52 | Header + 51 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/react.csv` | 54 | Header + 53 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/shadcn.csv` | 61 | Header + 60 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/svelte.csv` | 54 | Header + 53 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/swiftui.csv` | 51 | Header + 50 rows by category |
| `skills/ui-ux/ui-ux-pro-max/data/stacks/vue.csv` | 50 | Header + 49 rows by category |
| `skills/ui-ux/ui-ux-web-design-guidelines/SKILL.md` | 39 | Read fully |
| `skills/ui-ux/ui-ux-responsive-design/SKILL.md` | 44 | Read fully |
| `skills/ui-ux/ui-ux-responsive-design/references/breakpoint-strategies.md` | 591 | Read fully |
| `skills/ui-ux/ui-ux-responsive-design/references/container-queries.md` | 564 | Read fully |
| `skills/ui-ux/ui-ux-responsive-design/references/details.md` | 477 | Read fully |
| `skills/ui-ux/ui-ux-responsive-design/references/fluid-layouts.md` | 538 | Read fully |
| `skills/ui-ux/ui-ux-design-responsive/SKILL.md` | 204 | Read fully |
| `skills/ui-ux/ui-ux-mobile-responsiveness/SKILL.md` | 235 | Read fully |
| `skills/ui-ux/ui-ux-pwa-development/SKILL.md` | 960 | Read fully (paged) |

Also executed, not repo files: `python skills/ui-ux/ui-ux-pro-max/scripts/search.py --help` (exit 0) and the spa `--design-system -f markdown` example (exit 0, no `--persist`). Fetched the live guidelines URL once to record what an audit would actually apply (191 lines). Taste, motion, and GSAP skills were not read.
