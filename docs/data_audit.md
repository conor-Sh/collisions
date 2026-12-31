# Data audit — PSNI injury collision statistics, 2013–2025

**Date:** 30 December 2026  
**Question locked:** see `docs/question.md`  
**Reproducible audit:** `src/00_data_audit.ipynb` (executed) and `docs/audit_outputs/` (12 summary CSVs)

## Decision

The data support the locked question. The headline finding is:

> Total casualties fell **17.5%** between 2013–2015 and 2023–2025, but recorded KSI casualties rose **31.1%** because the KSI share rose from **8.3% to 13.2%**. The higher KSI share accounts for **+1,141** KSI casualties on a stable-share basis, more than offsetting **−411** from lower total casualty volume.

The result reconciles arithmetically and holds across alternative three-year windows.

## 1. Sources and scope

Thirteen annual OpenDataNI packages, 2013–2025. Each annual package contains collision, casualty, and vehicle CSVs plus a PDF data guide. Source files are in `data/source/psni_collisions/`; manifest hashes verified for all 52 files.

| Table | Rows across 2013–2025 | Grain |
|---|---:|---|
| `collisions` | 70,652 | one row per collision |
| `casualties` | 109,562 | one row per casualty |
| `vehicles` | 131,116 | one row per vehicle |

Scope is police-recorded injury collisions only; damage-only collisions are excluded. There are 39 CSVs (about 15 MB) and 13 PDF guides (about 5 MB).

## 2. Data quality findings

### Encoding and schema drift

- All CSVs are valid UTF-8. BOM handling is inconsistent: **26 files have a BOM and 13 do not**. Reading with `utf-8-sig` handles both.
- One real schema change: in `collisions`, **`a_dcu` (2013–2014) becomes `a_District` (2015–2025)**. All other columns are present in every year: collisions 24 common / 26 union; casualties 14/14; vehicles 17/17.

### Keys, relationships, and fan-out

- Collision reference `a_ref` is unique within a year. It resets to `1, 2, 3...` after 2013, so the cross-year key is `(a_year, a_ref)`.
- Composite keys `(a_year, a_ref, c_id)` and `(a_year, a_ref, v_id)` are unique. **No duplicate keys, no orphan child records, no zero-casualty collisions.**
- Minor parent/child count exceptions: **8 collisions** where `a_cas` differs from actual casualty rows and **12** where `a_veh` differs from actual vehicle rows. Metrics use casualty rows, not the reported counts.
- One blank `v_id` in 2020 belongs to a pedestrian casualty; it does not affect any metric.
- **Fan-out risk is real:** joining collisions to both casualties and vehicles multiplies rows by a factor of **3.0–3.1×** across years. The analysis therefore uses the casualty table directly or aggregates child tables to collision grain first.

### Codes, severity, and completeness

- `c_sever` codes are stable in every year: **1 = Fatal, 2 = Serious, 3 = Slight**. KSI = codes 1 or 2. No blanks or unexpected codes.
- `c_class` codes are stable in every year; all rows map to a road-user group. **`c_class = 2` is Pillion passenger**, so it is grouped with motorcycle occupants (`c_class = 6`), not with car passengers.
- Collision-level `a_type` agrees with the worst casualty severity for **every collision** across all years (0 mismatches).
- Positive core fields (`a_year`, `a_ref`, `a_type`, `a_cas`, `c_id`, `c_class`, `c_sever`) have no blanks. All years contain all 12 calendar months. The 2025 file includes January–December; no partial-year flag is present in the data.

## 3. Headline results

### Period comparison

| Measure | 2013–2015 | 2023–2025 | Change |
|---|---:|---:|---:|
| Total casualties | 28,312 | 23,358 | −4,954 (−17.5%) |
| KSI casualties | 2,351 | 3,081 | +730 (+31.1%) |
| KSI share | 8.3% | 13.2% | +4.9pp |
| KSI collisions | 1,960 | 2,585 | +625 (+31.9%) |
| KSI casualties per KSI collision | 1.20 | 1.19 | roughly unchanged |

Severity mix:

| Severity | 2013–2015 | 2023–2025 | Change |
|---|---:|---:|---:|
| Fatal | 210 | 196 | −6.7% |
| Serious | 2,141 | 2,885 | +34.8% |
| Slight | 25,961 | 20,277 | −21.9% |

The KSI rise is driven by **recorded serious injuries**; deaths fell slightly. Both more serious injuries and fewer slight injuries pushed KSI share upward. The rise is not an artefact of more casualties per collision.

### Volume versus KSI-share decomposition

| Component | KSI casualties |
|---|---:|
| Actual change | **+730** |
| Volume effect | **−411.4** |
| KSI-share effect | **+1,141.4** |
| Arithmetic gap | 0.0 |

Robustness across alternative windows:

| Baseline | Latest | Total casualty change | KSI change | Volume effect | KSI-share effect |
|---|---|---:|---:|---:|---:|
| 2013–2015 | 2023–2025 | −17.5% | +31.1% | −411.4 | +1,141.4 |
| 2013–2015 | 2022–2024 | −17.6% | +24.4% | −414.1 | +987.1 |
| 2014–2016 | 2023–2025 | −18.7% | +24.7% | −460.9 | +1,071.9 |
| 2016–2018 | 2023–2025 | −15.0% | +22.2% | −379.5 | +938.5 |

In every window the volume effect is negative and the KSI-share effect is positive and substantially larger.

### Within the KSI-share effect: mix versus within-group change

| Road-user group | KSI 2013–15 → 2023–25 | KSI share 2013–15 → 2023–25 | Mix effect | Within-group effect | Total effect |
|---|---:|---:|---:|---:|---:|
| Vehicle driver | 895 → 1,319 | 5.8% → 10.0% | +24.6 | +556.0 | **+580.6** |
| Vehicle passenger | 502 → 614 | 5.7% → 8.9% | −20.5 | +220.4 | **+199.8** |
| Motorcycle occupants | 296 → 389 | 32.1% → 44.4% | +37.3 | +107.4 | **+144.8** |
| Pedestrian | 510 → 554 | 21.8% → 31.1% | −32.2 | +165.4 | **+133.2** |
| Pedal cyclist | 148 → 205 | 17.1% → 30.1% | −6.0 | +88.9 | **+82.9** |
| **Total** |  |  | **+3.3** | **+1,138.1** | **+1,141.4** |

The change in road-user mix is negligible (+3.3). Almost all of the KSI-share effect comes from each group's own KSI share rising. Drivers contribute most in absolute KSI terms because they make up more than half of all casualties, even though their KSI share is much lower than motorcyclists' or pedestrians'.

## 4. Interpretation and limitations

- **Recorded KSI only.** Reporting or severity-assessment changes over 2013–2025 could affect the share. The data guide codes are stable, but that does not rule out operational changes in recording. Fatalities fell while recorded serious injuries rose; this should be stated plainly, not hidden.
- **No causal claim.** The decomposition is an accounting identity. It says how much sits in volume versus share, not why the share changed.
- **No exposure denominator.** Results describe recorded severity mix, not risk per resident, journey, or mile. Per-capita rates were deliberately excluded from the core question.
- **No significance tests.** These are complete administrative counts, not a survey sample. Report effect sizes and robustness; do not call changes "statistically significant."
- **Remaining checks** are recorded in `docs/critical_subquestions.md`: pre-pandemic comparison, dropping 2025 or 2021, alternative grouping by `c_vtype`, and sensitivity of the result to reporting changes.

## 5. Reproduction

Open `src/00_data_audit.ipynb` with the `collisions` kernel and run all cells. The notebook reads only `data/source/psni_collisions/` and writes the 12 summary tables under `docs/audit_outputs/`. A separate audit script was intentionally skipped for now; the executed notebook is the reproducible audit record.
