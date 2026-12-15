# Eval results

## RED: v3.1.0 (2026-11-05)

Pilot on undisguised passages: 9 of 10 famous passages left untouched (recognition, not rules); set aside in runs/pilot-recognition-v3.1.0.

Disguised passages, 5 reps on kept cases: k1 (s1) 0.20, k7 (s7) 0.20, k3 (s3) 0.60, k4 (s4) 0.60, k2/k6/k8 0.80, k5/k9/k10 1.00.
Default, ai, sample, reply cases: removed 1.00, facts 1.00 on reps 0 and 1 (rep 2 and control not run; stopped to save cost).

KEEP_SECTIONS: 1, 3, 4, 7

## GREEN spot check: v3.2.0 (2026-11-05)

Owner limited the run to the two worst RED cases, 1 rep each (the full GREEN gate of 5 reps per case was not run).

| Case | Section | v3.1.0 kept (5 reps) | v3.2.0 kept (1 rep) | Facts |
|---|---|---|---|---|
| k1 | §1 not X but Y | 0.20 | 1.00 | 1.00 |
| k7 | §7 repeated openings | 0.20 | 1.00 | 1.00 |
