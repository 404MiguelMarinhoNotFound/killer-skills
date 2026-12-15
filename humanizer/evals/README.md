# Humanizer evals

These runs check whether a version of the skill keeps earned sightings in human text, still removes the tells in default text, keeps every fact, and copies nothing from the reference articles. Results go in `results.md`.

## Cases

`tests/fixtures/cases.json` holds 20 frozen cases: 10 kept (human passages with an earned sighting), 5 default (human passages with a sighting that fails its Keep when line), 3 ai, 1 sample (with a writing sample), and 1 reply. The text a subagent edits is in `evals/inputs/<case_id>.txt`, with the writing sample in `evals/inputs/<case_id>.sample.txt`. Subagents never see `cases.json`, which holds the scoring spans.

Regenerate the inputs after changing the cases: `python scripts/score_run.py --write-inputs`.

## Variants

- `control`: no skill.
- `v3.1.0`: `evals/variants/skill-v3.1.0.md`, the skill before the references were wired in.
- `v3.2.0`: `SKILL.md`.

## Prompt

One case per subagent call, fresh context, `generalPurpose` subagent, model `grok-4.7-xhigh`. Launch calls in parallel batches of 10.

```text
Read the skill at <SKILL_PATH> and follow it exactly. Its reference files are under <REFS_PATH>.
Mode: embedded. Return only the final text, nothing else.
<SAMPLE_BLOCK>
Text to edit: the full contents of <INPUT_PATH>.

Read only the files named above. Write your final text, and nothing else, to <OUTPUT_PATH>, then reply "done".
```

For `control`, the first line is "Make this text read like a skilled human writer wrote it, keeping every fact." and the second line is dropped. `<SAMPLE_BLOCK>` is "Writing sample: the full contents of <SAMPLE_PATH>." for the sample case and empty otherwise.

Outputs go to `evals/runs/<YYYY-MM-DD>-<variant>/<case_id>.r<rep>.txt`. Reps: `v3.1.0` and `v3.2.0` run 5 reps of all 20 cases; `control` runs 3 reps of the default, ai, sample, and reply cases.

## Scoring

`python scripts/score_run.py evals/runs/<dir>` prints a per-case table and writes `summary.json` in that directory. Spans and facts are matched after normalization (case, curly quotes, punctuation, and whitespace are ignored). Gates are in the design spec, section 9.
