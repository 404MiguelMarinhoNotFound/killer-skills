---
name: pptx-clean-slides
description: >
  Generate consulting-style PowerPoint slides from YAML, inspect/edit existing decks, and render
  slides to PNG for visual verification. Use this skill whenever the user wants to create, modify,
  or inspect a .pptx file — including generating table slides from structured data, editing text
  in existing slides, merging decks, or producing chart slides from JSON. Also triggers for phrases
  like "make a slide", "build a deck", "pptx table", "PowerPoint from data", or "consulting slide".
  Requires the `clean-slides` CLI (`pptx` command) to be installed.
compatibility: "Claude.ai, Cursor, Claude Code — any surface with bash access and pptx CLI installed"
---

# Clean Slides

Opinionated CLI for AI agents to generate consulting-quality PowerPoint slides.  
`pptx` is the entry point for all operations.

## Installation

```bash
pip install clean-slides          # or: pip install -e . in the repo
pptx init                         # bootstrap .clean-slides/ with bundled template
pptx init -t my-template.pptx    # bootstrap with your own template
```

`pptx init` creates `.clean-slides/template.pptx` and `.clean-slides/config.yaml`.  
All `pptx generate` commands under that directory tree auto-discover them — no flags needed.

---

## Command Reference

| Command | Purpose |
|---------|---------|
| `pptx generate <yaml...> -o out.pptx` | Generate slides from YAML specs (one slide per file) |
| `pptx charts <json> <out.pptx>` | Generate bar/waterfall charts from JSON (alpha) |
| `pptx validate <yaml...>` | Schema-check YAML before generating |
| `pptx verify <yaml...>` | Check sizing and overflow |
| `pptx show <file> [slide] [shape]` | Inspect: slide list → shape list → shape detail |
| `pptx layouts <file>` | List template layouts, placeholders, and content areas |
| `pptx theme <file>` | Show colour scheme (dk1, lt1, accent1…) |
| `pptx xml <file> <slide> <shape>` | Raw OOXML for debugging |
| `pptx edit <file> <slide> <shape> <text> --out out.pptx` | Edit shape text, preserve formatting |
| `pptx batch <file> <edits.json> --out out.pptx` | Batch-edit multiple shapes |
| `pptx add-slide <file> <layout> [--at N]` | Add a blank slide |
| `pptx delete-slide <file> <slide> --confirm` | Delete a slide |
| `pptx delete-shape <file> <slide> <shape>` | Delete a shape |
| `pptx insert <deck> <source> [--at N] [--slides 1,3-5]` | Merge slides from another file |
| `pptx render <file> <slides> [--out DIR] [--dpi N]` | Render to PNG |
| `pptx crop <png> <L> <T> <R> <B>` | Crop PNG using inch coordinates |
| `pptx init-config <template> -o config.yaml` | Auto-generate starter config from template |

`<slides>` accepts: single `3`, list `1,8,16`, or range `1,3-5,8`.

---

## Core Workflow

### 1 · Generate a table slide

```yaml
# slide.yaml
title: "Pain Points"
subtitle: "Key findings, Q3"
tracker: "Section 2"
slide_layout: Default

table:
  rows: 4
  cols: 3
  has_col_header: true
  col_headers: ["Category", "Finding", "Owner"]
  cells:
    - ["Process", "Manual reconciliation takes 3 days", "Ops"]
    - ["Data", "No single source of truth", "Data Eng"]
    - ["Tooling", "No alerting on SLA breaches", "Platform"]
```

```bash
pptx generate slide.yaml -o output.pptx
pptx render output.pptx 1 --out renders/    # visual verification
```

### 2 · Inspect → Edit → Verify loop

```bash
pptx show deck.pptx               # slide list
pptx show deck.pptx 3             # shapes on slide 3 (sorted top→bottom, left→right)
pptx show deck.pptx 3 5           # full detail: text runs, formatting, chart data

pptx edit deck.pptx 3 5 "New text" --out edited.pptx
pptx render edited.pptx 3 --out renders/
```

### 3 · Replace a slide in an existing deck

```bash
pptx generate new-table.yaml -t template.pptx -o /tmp/new.pptx
pptx insert deck.pptx /tmp/new.pptx --at 8 --out deck.pptx
pptx delete-slide deck.pptx 9 --confirm --out deck.pptx
pptx render deck.pptx 8 --out renders/
```

---

## YAML Quick Reference

**Top-level keys** (all optional except `title`):

```yaml
title: "Required — fills title placeholder"
subtitle: "Fills subtitle placeholder"
tracker: "On-page tracker; supports \\n"
slide_layout: Default           # template layout name, e.g. "2/3", "3/4"
content_layout: default         # default|content|body = below header; full|1/1 = near top
```

**Table keys:**

```yaml
table:
  rows: 6                       # total rows, including col header row
  cols: 4                       # total cols, including row header col
  has_col_header: true
  has_row_header: false
  col_headers: ["H1", "H2", "H3"]
  row_headers: ["R1", "R2", "R3", "R4", "R5"]
  cells:                        # (rows - header_rows) × (cols - header_cols)
    - ["A", "B", "C"]
  column_widths: equal          # omit = auto | equal | [1, 2, 1, 1]
```

**Cell content** — three equivalent forms:

```yaml
# 1. Plain string
"Some text"

# 2. List of strings (multiple paragraphs)
["Line one", "Line two"]

# 3. Paragraph object (full control)
{ text: "Bold label", bold: true, color: accent1, size: 14, lvl: 0 }
```

**Inline formatting** (works in any string):  
`**bold**` · `*italic*` · `[link](https://url)`

**Bullet levels:** `lvl: 0` = no bullet, `lvl: 1` = bullet, `lvl: 2` = nested

**Cell colors:** theme names (`tx1`, `accent1`–`accent6`, `dk1`, `dk2`) or hex (`#RRGGBB`)

---

## Inline Formatting Cheatsheet

```yaml
cells:
  - ["Revenue grew **23%** YoY"]
  - ["See *definitive* source [here](https://example.com)"]
  - [{ text: "Header", bold: true, color: accent1, size: 16, lvl: 0 },
     { text: "Bullet point", lvl: 1 },
     { text: "Nested detail", lvl: 2 }]
```

---

## Column Widths

```yaml
column_widths: equal          # equal body-column widths (best for comparison tables)
column_widths: [0, 1, 1, 1]  # 0 = row-header col stays auto; 1 = proportional body cols
column_widths: [1, 2, 1]     # manual proportions (wider middle col)
```

---

## Split Layouts & Sidebars

Layouts like `2/3`, `3/4`, `1/2` have a secondary content area on the right.

```yaml
slide_layout: "2/3"

sidebar:
  - { text: "Key takeaways", bold: true, color: accent2, size: 18 }
  - "Structure and ownership is most complex at the time of events."
  - "What events are particularly difficult to manage?"
```

Run `pptx layouts <template>` to see which layouts support a sidebar.

---

## Row Groups (Superheaders)

Group rows under bold category headers spanning full width.

```yaml
table:
  cols: 3
  has_col_header: true
  col_headers: ["Risk", "Mitigation"]
  row_groups:
    - header: "Technical"
      rows:
        - ["API breaks on upgrade", "Pin versions, integration tests"]
        - ["Data loss during migration", "Backup + dry-run procedure"]
    - header: "Commercial"
      rows:
        - ["Customer churn", "Quarterly reviews, SLA guarantees"]
```

---

## Icons (Status Indicators)

Filled circles in cells — for RAG, severity, confidence, priority.

```yaml
icons:
  preset: severity    # severity | rag | confidence | priority
# or custom:
icons:
  values:
    Critical: "#E5546C"
    High: "#FAA082"
    Medium: "#E8BDAD"
    Low: "accent5"

cells:
  - - "Risk item"
    - { icon: "Critical" }
    - { icon: "Medium" }
```

→ Full icon sets and design rationale: `references/icons.md`

---

## Edit — Text Format

`pptx show` output is directly usable as `pptx edit` input:

```json
{"paragraphs": [
  {"runs": [
    {"text": "Bold ", "bold": true},
    {"text": "normal"}
  ], "level": 0}
]}
```

Run fields: `text`, `font`, `size`, `bold`, `italic`, `underline`, `color`, `superscript`, `subscript`  
Omit a field → inherit from parent. `false` → explicitly override to not-bold/etc.

---

## Charts (alpha)

```bash
pptx charts spec.json output.pptx
```

Supported: clustered bars, stacked bars, waterfall.

```json
{
  "title": "Revenue by BU",
  "type": "clustered",
  "categories": ["Q1", "Q2", "Q3"],
  "series": [
    {"name": "BU1", "values": [1, 2, 3], "color": "#4472C4"},
    {"name": "BU2", "values": [4, 5, 6], "color": "accent2"}
  ],
  "show_data_labels": true
}
```

→ Full chart schema: `references/charts.md`

---

## Custom Templates

```bash
pptx init -t corporate.pptx           # auto-generates .clean-slides/ + starter config
pptx layouts corporate.pptx           # inspect layouts and content areas
pptx theme corporate.pptx             # inspect color scheme
pptx init-config corporate.pptx -o .clean-slides/config.yaml   # regenerate config
```

Key config sections to verify after `init-config`:
1. **`colors`** — compare with `pptx theme` output; `electric_blue`/`cyan` may need adjustment
2. **`fonts`** — inspect actual slide text (`pptx show template.pptx 1 <shape>`); theme fonts ≠ used fonts
3. **`font_sizes`** — defaults are conservative (12pt); adjust to template's type scale
4. **`placeholders`** — verify `title: 0`, `subtitle: 1`; set `tracker` index if present
5. **`bullets`** — hardest to auto-detect; check `pptx xml template.pptx 1 <ph>` for lstStyle

→ Full config schema: `references/template-config.md`

---

## Backup Policy

```bash
cp deck.pptx deck.backup.pptx
pptx edit deck.pptx 3 5 "New text" --out deck.edited.pptx
```

Always use `--out` unless explicitly asked to overwrite in-place.

---

## Tips

- **Always `pptx show` before editing** — find the right shape index
- **Always `pptx render` after generating/editing** — catches overflow and misalignment
- **Run `pptx layouts` on your template** before generating — confirms layout names and placeholder indices
- **`pptx verify`** before `pptx render` for fast overflow checks without image conversion
- **Placeholders** (`ph0`, `ph1`, etc.) are structural — edit text only, never delete or resize
- **`pptx validate`** catches schema errors before generation (faster feedback loop)

---

## Reference Files

| File | When to read |
|------|-------------|
| `references/input-schema.md` | Full YAML schema with all fields, validation rules, `col_superheaders`, `content_area` override, `row_overrides` |
| `references/charts.md` | Full chart JSON schema — waterfall options, multi-chart decks, bar orientation |
| `references/icons.md` | All icon presets with colors, design rationale, legend behavior |
| `references/template-config.md` | Complete `config.yaml` field reference for custom templates |
