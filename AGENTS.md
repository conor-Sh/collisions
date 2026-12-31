# PSNI Road Traffic Collisions Pipeline

## Hard Rules
- Never modify, overwrite, or delete anything inside `data/raw/`.
- Keep raw ingestion idempotent (re-running should not duplicate rows).
- Never hardcode database passwords; always read from `.env` via environment variables.
- For the LLM briefing script, read only aggregated `mart` SQL tables—never raw rows.
- After changing Python or SQL models, run `pytest` and/or `dbt test` to verify.

## Session Continuity
- Always read `PROGRESS.md` at the start of a new session before proposing plans or editing files.
- Keep `PROGRESS.md` short (under 20 lines): finished items, the single next step, overall next plan, and any gotchas worth remembering.
- Update `PROGRESS.md` automatically whenever you finish a task or milestone and tests pass.
EOF