# Progress

## Done
- Chose PSNI collision dataset; descriptive/arithmetic analysis only, no causal/case-mix claims.
- Locked question: volume vs KSI share (2013-15 vs 2023-25); split KSI-share effect into road-user mix (+3.3) vs within-group (+1138.1).
- Scope excludes exposure rates, per-capita, ML, chatbot, case-mix adjustment, separate audit script; AI briefing optional after core.
- Downloaded 2013-2025 sources; executed audit in src/00_data_audit.ipynb -> docs/audit_outputs/ (12 tables); wrote docs/data_audit.md + docs/question.md + docs/critical_subquestions.md.
- Phase 1a: Docker Postgres (:15432) + raw schema running; src/ingest.py loaded all tables (collisions 70,652; casualties 109,562; vehicles 131,116; second run idempotent).
- Phase 1b: ingest_runs logging added (one row per file); tests/test_ingest.py (4 tests: unique source keys, counts vs audit inventory, re-ingest idempotency, a_dcu/a_district columns) all pass (~2 min).

- Phase 2 step 1: dbt project skeleton in dbt/ (profiles.yml reads .env creds via env_var; dbt debug passes; dbt-core 1.10.23 + dbt-postgres 1.10.2 pinned in environment.yml). Run dbt from dbt/ with .env exported.
- Phase 2 step 2: sources.yml + 3 staging views (stg_collisions 70,652; stg_casualties 109,562; stg_vehicles 131,116) build; dbt tests not started.

- Phase 2 step 3: int_casualties view (is_ksi, road_user_group, period; inline case mapping, no seed). 109,562 rows, 0 null groups; KSI 2,351 / 3,081 matches severity_mix.csv.

- Phase 2 step 4a: marts mart_period_metrics, mart_monthly_metrics (156 rows), mart_road_user_contributions (mix +3.3, within +1138.1) built and match audit.

- Phase 2 step 4b: mart_decomposition built by user (-411.4 / +1141.4 / +730, reconciles); 23 schema tests + 4 singular tests; dbt build PASS=31.
- Phase 2b: .github/workflows/ci.yml written (postgres:17-alpine service on 15432, setup-miniconda from environment.yml, schema -> ingest -> pytest -> dbt build); not yet verified on GitHub.

## Next step
- Commit + push; watch first GitHub Actions run and fix any CI-only issues.

## Plan
- Phase 1: Docker Postgres + idempotent ingestion + manifest + pytest. Phase 2: dbt staging/intermediate/marts + tests.
- Phase 2b: GitHub Actions CI (Postgres + pytest + dbt build). Phase 3: 2-page Power BI + screenshots/PDF. Phase 4: README, decisions, limitations.

## Gotchas
- data/raw/ read-only; raw fields as text; never join casualties+vehicles before aggregating; pillion c_class=2 = motorcycle occupants.
- Code/severity drift: year-aware STATS20 seeds; say "recorded KSI", not risk/causal; data/source is read-only input.
