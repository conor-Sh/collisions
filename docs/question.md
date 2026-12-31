# Locked question

**Status:** locked after the Phase 0 audit (30 December 2026).

## Main question

> How much of the change in recorded KSI casualties between 2013–2015 and 2023–2025 is accounted for by changes in total casualty volume versus changes in the KSI share — and, within the KSI-share effect, how much reflects a shift in road-user mix versus within-group KSI share?

## Sub-questions

1. How did total casualties, KSI casualties, and KSI share change between the two periods?
2. What are the volume and KSI-share effects, and do they reconcile exactly to the total change?
3. Within the KSI-share effect, how much reflects a shift in road-user mix versus within-group KSI-share changes — and which groups contribute most?

## Definitions

- **KSI casualty:** a casualty with `c_sever` in `{"1", "2"}` — fatal or seriously injured.
- **KSI share (`s`):** KSI casualties ÷ total casualties.
- **Total casualty volume (`T`):** all casualty rows in the period.
- **KSI casualties (`K`):** `T × s`.
- **Volume effect:** `(T1 − T0) × s0`.
- **KSI-share effect:** `T1 × (s1 − s0)`.
- **Mix effect for group g:** `T1 × (w1_g − w0_g) × s0_g`, where `w` is the group's share of all casualties.
- **Within-group effect for group g:** `T1 × w1_g × (s1_g − s0_g)`.
- **Road-user groups:** vehicle driver (`c_class = 1`), vehicle passenger (`3, 4`), motorcycle occupants (`2, 6`), pedestrian (`5`), pedal cyclist (`7`).

## Periods

- **Baseline:** 2013–2015
- **Latest:** 2023–2025
- Alternative three-year windows are robustness checks, not separate headlines.

## Scope and exclusions

- Recorded injury collisions only; damage-only collisions are out of scope.
- Descriptive arithmetic decomposition only; no causal claims.
- No exposure denominator (population, traffic, or mileage); KSI share is a severity mix, not a risk rate.
- No per-capita metric in the core question.
- Data are complete administrative counts, not a sample; report effect sizes and robustness, not statistical significance tests.

## Why the audit supports it

The decomposition reconciles exactly: total casualties fell 17.5% while recorded KSI casualties rose 31.1%; the volume effect is −411 KSI casualties and the KSI-share effect is +1,141. The direction holds across four alternative three-year windows. Within the KSI-share effect, about +3 comes from road-user mix and +1,138 from within-group KSI share, led by vehicle drivers (+581).

Critical follow-ups are tracked in `docs/critical_subquestions.md`. Full evidence is in `docs/data_audit.md` and `docs/audit_outputs/`.
