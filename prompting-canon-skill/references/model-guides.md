# Model-Specific Prompting Guides (DATED — July 2026)

Distilled, per-model prompting patterns from the vendors' **official** model-specific guides. This is the dated companion to `prompting-canon.md` §12; it goes deeper on the behaviors that most often need tuning per model. The durable doctrine (`prompting-canon.md` §1–11) still governs — this file only captures where a specific model deviates.

> **Refresh me when the lineup changes.** The canonical source URLs are in [§0 Refresh sources](#0-refresh-sources-read-this-when-asked-to-update-the-skill). When a user explicitly asks to update this skill with current information, fetch those pages (or their neighbours if the flagship names have moved) and re-verify everything below.

## Table of contents
- [§0 Refresh sources](#0-refresh-sources-read-this-when-asked-to-update-the-skill)
- [§1 Anthropic — Claude Opus 4.8](#1-anthropic--claude-opus-48)
- [§2 Anthropic — Claude Sonnet 5](#2-anthropic--claude-sonnet-5)
- [§3 Anthropic — Claude Fable 5 / Mythos 5](#3-anthropic--claude-fable-5--mythos-5)
- [§4 OpenAI — GPT-5.6 family](#4-openai--gpt-56-family)
- [§5 Google — Gemini 3.x](#5-google--gemini-3x)
- [§6 Cross-model cheat sheet](#6-cross-model-cheat-sheet)

---

## §0 Refresh sources (READ THIS when asked to update the skill)

**Trigger:** the user explicitly asks to update/refresh this skill "with up-to-date information," "with the latest models," "with current docs," or equivalent.

**Procedure:**
1. **Fetch the canonical vendor pages below.** They are the source of truth — prefer them over search snippets or third-party trackers, which lag and disagree.
2. **If a flagship name has moved** (e.g. a new Opus/Sonnet point release, a `gpt-5.7`, a `Gemini 3.5 Pro` GA), the per-model page you want may have a new slug. Navigate from the vendor's **prompt-engineering overview / models index** (also listed) to find the current model's page — the neighbours are siblings under the same path.
3. **Re-verify, then update:** the flagship/lineup names, the control-surface tables (`SKILL.md` + `references/quick-reference.md`), `prompting-canon.md` §12 and §13, and this file. Bump the version/date in the frontmatter and changelogs.
4. **Record the check date** in the "Last verified" line so the next person knows how fresh it is.

**Canonical sources (verified 2026-07-14):**

Anthropic (Claude):
- Prompt-engineering overview (hub → links every current model page): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/overview
- Prompting best practices (model-independent): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices
- Prompting Claude Fable 5 (+ Mythos 5): https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5
- Prompting Claude Opus 4.8: https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-4-8
- Prompting Claude Sonnet 5: https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5
- Models overview (lineup, effort defaults, IDs): https://platform.claude.com/docs/en/about-claude/models/overview

OpenAI (GPT):
- Prompt engineering (model-independent): https://developers.openai.com/api/docs/guides/prompt-engineering
- Model guidance / "latest model" (current flagship + tiers + effort): https://developers.openai.com/api/docs/guides/latest-model
- Models index (current IDs): https://developers.openai.com/api/docs/models
- Reasoning best practices: https://developers.openai.com/api/docs/guides/reasoning-best-practices

Google (Gemini):
- Gemini 3 developer guide: https://ai.google.dev/gemini-api/docs/gemini-3
- Prompt design strategies: https://ai.google.dev/gemini-api/docs/prompting-strategies
- Current model versions (Cloud): https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/google-models

Technique catalog (vendor-neutral): https://www.promptingguide.ai/techniques

**Last verified:** 2026-07-14 (lineup: Anthropic Fable 5 / Opus 4.8 / Sonnet 5 / Haiku 4.5; OpenAI GPT-5.6 sol/terra/luna; Google Gemini 3.5 Flash / 3.1 Pro, 3.5 Pro in preview).

---

## §1 Anthropic — Claude Opus 4.8

Strengths: long-horizon agentic work, knowledge work, vision, memory. Runs well on existing Opus 4.7 prompts. The behaviors that most often need tuning:

- **Effort (`low→max`).** `xhigh` is the sweet spot for coding/agentic; use a minimum of `high` for intelligence-sensitive work; `medium` for cost-sensitive; `low` only for short, scoped, latency-bound tasks. `max` can pay off on the hardest tasks but risks overthinking/diminishing returns. Opus 4.8 respects effort **strictly** at the low end — at `low`/`medium` it scopes to exactly what was asked, so on moderately complex tasks at `low` there's a real under-thinking risk. If reasoning looks shallow, **raise effort rather than prompting around it**.
- **Thinking is OFF unless you set `thinking:{type:"adaptive"}`.** (Note the contrast with Sonnet 5, where it's on by default.) Triggering is steerable — if it thinks more than you'd like on large system prompts, tell it thinking should only be used when it will meaningfully improve the answer.
- **Tool use: favors reasoning over tool calls.** This is usually better, but if you want *more* tool use (e.g. web search in knowledge work), raise effort to `high`/`xhigh` and/or spell out when and why to use each tool.
- **Subagents: spawns FEWER by default** (steerable). Give explicit rules — don't spawn for work doable in one response; do fan out across items or multi-file reads. *(This corrects the older "watch for over-spawning" note, which was about 4.6-era models.)*
- **More literal.** Won't silently generalize an instruction across items or infer unrequested work. State scope explicitly ("apply to every section, not just the first").
- **Verbosity self-calibrates** to judged task complexity. To trim, give a positive concision instruction ("concise, focused; skip non-essential context; minimal examples") rather than "don't be verbose."
- **User-facing progress updates** are already good on long agentic traces — remove scaffolding like "summarize progress every 3 tool calls."
- **Code-review harnesses:** Opus 4.8 self-filters more faithfully, so a harness that says "only report high-severity / don't nitpick" may show *lower recall* (a harness effect, not a regression). Tell it its job at the finding stage is **coverage, not filtering** — report everything with a confidence + severity tag and let a downstream step rank.
- **Frontend house style is persistent:** warm cream/off-white (~`#F4F1EA`), serif display (Georgia/Fraunces/Playfair), terracotta/amber accent. Great for editorial/hospitality, wrong for dashboards/fintech/enterprise. Generic negatives ("don't use cream") just swap to another fixed palette — instead **specify a concrete palette/typeface** or ask it to **propose 3–4 directions and let the user pick** (this is also how you get variety now that temperature is gone).
- **Interactive coding:** uses more tokens in multi-turn interactive settings (it reasons after each user turn). Front-load a complete task spec, use `xhigh`/`high`, and add an auto-mode to cut required interactions.
- **Computer use:** works up to 2576px / 3.75MP; 1080p is a good performance/cost balance; 720p or 1366×768 for cost-sensitive.

## §2 Anthropic — Claude Sonnet 5

Shipped June 30 2026; now the Free/Pro default, successor to Sonnet 4.6. Strengths: coding and agentic tasks. Runs well on existing Sonnet 4.6 prompts. Key differences:

- **Effort defaults to `high`** (same as 4.6). `xhigh` for the hardest coding/agentic work; `max` for absolute max capability. Same strict low-end behavior and "raise effort, don't prompt around shallow reasoning" rule as Opus 4.8.
- **Adaptive thinking is ON by default** — a change from Sonnet 4.6, where the same request ran without thinking. Turn it off with `thinking:{type:"disabled"}`. If you relied on thinking-off on 4.6, try thinking-on at a *lower* effort on Sonnet 5.
- **Manual extended thinking removed:** `thinking:{type:"enabled", budget_tokens:N}` now returns **400**. Use adaptive + effort.
- **New tokenizer ≈ +30% tokens** for the same text. Revisit `max_tokens` limits tuned for 4.6 — a tight budget can produce all-thinking-then-truncated answers with `stop_reason:"max_tokens"`. Leave headroom at `high`/`xhigh`/`max`, or drop to `medium`.
- **Temperature is now a hard error.** Setting `temperature`, `top_p`, or `top_k` to any non-default value returns **400** on Sonnet 5 (new for Sonnet-class). Remove them on migration; steer tone/variety through the system prompt (e.g. "propose N directions, then pick").
- **More agentic than 4.6:** reaches for tools and self-verification more readily. With thinking disabled it's *less* likely to reach for tools — add an explicit nudge if you rely on tool calls with thinking off.
- **Literal instruction following, self-calibrated verbosity, good progress updates, and the same code-review-coverage nuance** as Opus 4.8 (see §1).
- **Cross-model effort mapping (for migration benchmarking):** Sonnet 5 @ `medium` ≈ Sonnet 4.6 @ `high`; Sonnet 5 @ `high` ≈ Sonnet 4.6 @ `max`. Match by observed thinking length, not effort name.
- **Computer use:** `computer_20251124` tool version; same resolution guidance as §1.

## §3 Anthropic — Claude Fable 5 / Mythos 5

Top "Mythos-class" tier — built for problems previously too complex, long-running, or ambiguous, and for end-to-end work that takes a person hours→weeks. Test it on your *hardest* problems; simple workloads undersell it. Fable 5 and Mythos 5 share the model; Fable 5 adds safety classifiers.

- **Safety classifiers + fallback.** Fable 5 blocks offensive-cyber, bio/life-sciences, and reasoning-extraction requests (benign work in those areas can trip them too), returning `stop_reason:"refusal"`. Configure server- or client-side **fallback to Opus 4.8** to auto-reroute declined requests.
- **API shape:** adaptive thinking only; summarized-only thinking output; no extended-thinking budgets.
- **Longer turns by default.** Single hard requests can run many minutes at higher effort; autonomous runs can go hours. **Adjust client timeouts, streaming, and progress UI before migrating**, and prefer async/scheduled check-ins over blocking. Curb overplanning on ambiguous tasks with "when you have enough to act, act; recommend, don't survey."
- **Effort:** `high` default, `xhigh` for the most capability-sensitive work, `medium`/`low` for routine — and Fable 5's lower efforts often beat prior models' `xhigh`. Reduce effort if a task finishes but drags. At higher effort it can over-gather/over-refactor; add an anti-overengineering instruction ("no features/refactors/abstractions beyond the task; validate only at boundaries").
- **Strong instruction following:** a brief instruction steers most behaviors — no need to enumerate every case. One good brevity or checkpoint instruction replaces a long list.
- **Ground progress claims:** on long runs, instruct it to audit each status claim against an actual tool result before reporting — this nearly eliminates fabricated status.
- **State boundaries:** it can take unrequested actions (drafting an email, making backup git branches). Say explicitly: when the user is thinking out loud, deliver an assessment and stop; don't fix until asked; verify evidence before state-changing commands.
- **Parallel subagents: dispatches readily** (opposite of Opus 4.8). Use them freely, prefer async orchestrator↔subagent communication, and use long-lived subagents to save cost via cache reads.
- **Memory system:** it excels when it can record and reuse lessons — give it a Markdown notes file (one lesson per file, one-line summary on top; update rather than duplicate; delete wrong notes).
- **`reasoning_extraction` gotcha:** prompts/skills that tell the model to echo, transcribe, or explain its internal reasoning as response text can trip the reasoning-extraction refusal → elevated fallbacks to Opus 4.8. Audit for "show your thinking / reproduce your reasoning" instructions on migration; read the structured `thinking` blocks instead.
- **send-to-user tool:** for long async agents, define a client-side tool whose input is rendered verbatim to the user mid-turn (progress, partial deliverables, direct answers). Tool inputs are never summarized. Pair the tool with an instruction to call it, or the model rarely will.
- **Scaffolding:** start at the top of your difficulty range; make self-verification explicit (fresh-context verifier subagents beat self-critique); refactor/trim old skills — prompts written for prior models are often too prescriptive and can *degrade* Fable 5.

## §4 OpenAI — GPT-5.6 family

Current lineup (GA July 9 2026): the `gpt-5.6` alias → **`gpt-5.6-sol`** (flagship, complex reasoning/coding); **`gpt-5.6-terra`** (balanced intelligence/cost); **`gpt-5.6-luna`** (efficient/high-volume). Use the **Responses API** for reasoning/tool-calling/multi-turn.

- **Reasoning effort:** `none → low → medium → high → xhigh → max` (`max` is new — reserve for the hardest quality-first work). Separate **`verbosity`** (low/med/high) controls answer length independently of thinking. Set effort explicitly; on migration, start at your old level and test one notch lower (5.6 often matches quality with fewer tokens).
- **New levers:** **Pro mode** (`reasoning.mode:"pro"`) spends more compute for reliability and returns one answer — enable it instead of asking the model to "think harder." **Persisted reasoning** (`reasoning.context`) reuses reasoning across turns for multi-turn quality + cache efficiency. **Programmatic Tool Calling** lets it write JavaScript to orchestrate tools in a hosted runtime — good for bounded, tool-heavy flows.
- **Reasoning-model mindset (durable):** treat a reasoning model like a **senior co-worker** you hand a goal and trust with the details; treat a plain GPT model like a **junior co-worker** that needs precise, explicit instructions. Reasoning models do better with high-level guidance; over-specifying steps can hurt.
- **Roles & authority:** the `instructions` param / `developer` role outranks `user`, which outranks `assistant`. Put system rules/business logic in `developer`, task inputs in `user`.
- **Version prompts in code**, not reusable prompt objects (OpenAI is deprecating `v1/prompts`; shutdown scheduled Nov 30 2026). Pin model snapshots and keep an eval suite so you can migrate safely.
- **Agentic/coding:** be explicit about role, tool-use with examples, testing/validation (tools can report "Done" on failure), and completeness ("keep going until the query is fully resolved; don't stop after part"). Front-load tool routing — it's least reliable early in a session.
- **Migration loop:** switch model → pin `reasoning_effort` → run evals → tune prompt one change at a time. A **Prompt Optimizer** exists in the Playground.

## §5 Google — Gemini 3.x

- **Lineup:** Gemini 3.5 series launched at I/O 2026 starting with **Gemini 3.5 Flash** (GA) — the strongest agentic/coding Flash, beating 3.1 Pro on several benchmarks at ~half the cost. **Gemini 3.1 Pro** remains the top GA reasoning-first Pro (1M context, Deep Think). **Gemini 3.5 Pro** (targeting ~2M context + Deep Think) has been in preview with GA slipping into ~July — verify status.
- **Thinking:** `thinking_level` (`low`/`high`, default `high`) — a relative allowance, not a token guarantee. `low` + "think silently" for low latency.
- **Temperature:** keep at **1.0** (default); lowering it can cause loops/degradation. Don't tune it.
- **Style:** terse and logic-forward by default; ask explicitly for a "friendly, talkative" persona if you want chattiness. It can *over-analyze* verbose old-style prompt engineering — keep prompts concise.
- **Structure:** use XML *or* Markdown, not both. Define ambiguous terms explicitly.
- **Long context:** data first, **question last**, anchored with "Based on the information above…".
- **Over-literal guards:** open-ended "do not infer / do not guess" can be over-applied (it may skip basic arithmetic or cross-document synthesis). For "does X exist / can you access Y," split into verify-then-act to avoid plausible-but-false output.

## §6 Cross-model cheat sheet

| | Opus 4.8 | Sonnet 5 | Fable 5 | GPT-5.6 (sol) | Gemini 3.x |
|---|---|---|---|---|---|
| Thinking default | **off** (set adaptive) | **on** (adaptive) | on (adaptive only) | via `reasoning_effort` | `thinking_level` high |
| Effort default | high | high | high | model-dependent, set it | — |
| Effort ceiling | `max` | `max` | `max` | `max` (+ Pro mode) | high |
| Temperature | leave default | **400 if non-default** | leave default | supported | keep 1.0 |
| Subagents | spawns fewer | — | spawns readily | Agents SDK | — |
| Signature gotcha | literal; frontend house-style | +30% tokens; temp 400 | `reasoning_extraction` refusal → Opus fallback | pin snapshots; code-managed prompts | over-literal "don't infer" |

*Last updated: July 2026. When the lineup changes, follow [§0](#0-refresh-sources-read-this-when-asked-to-update-the-skill).*
