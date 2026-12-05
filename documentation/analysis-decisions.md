# Aim 1 analysis decision log

Use this file for concise, non-sensitive decisions that need to remain synchronized with the code and manuscript. Detailed planning and meeting notes remain in Notion.

## Decisions to date

| Date | Decision | Rationale | Code or manuscript affected | Discussed with |
|---|---|---|---|---|
| 2026-10-02 | Develop and test code using the synthetic dataset; restricted real data remain outside GitHub. | Allows reproducible code development without committing restricted individual-level data. | All analysis files | Jeanette / project workflow |
| 2026-10-02 | Preserve original registry variables and create separate analysis variables rather than renaming raw fields. | Keeps code compatible with the real registry data and preserves the original data structure. | `Aim1_analysis.Rmd` | — |
| 2026-10-02 | Use age 15–65 years and calendar years 2005–2023 as established Aim 1 restrictions. | These are the prespecified study population and time-period restrictions. | `Aim1_Analytic_Sample.Rmd`, `Aim1_analysis.Rmd` | Dissertation plan |
| 2026-10-02 | Investigate repeated individuals on the full raw dataset before applying age/year restrictions. | Restricting first could hide earlier/later records for the same individual and obscure why an ID appears more than once. | `Duplicates_Review.Rmd` | — |
| 2026-10-02 | Do not automatically deduplicate or select the earliest record until the real repeated-record patterns are understood. | The registry meaning of repeated records has not yet been established. | `Duplicates_Review.Rmd`, `Aim1_Analytic_Sample.Rmd` | Pending real-data review |
| 2026-10-02 | Keep QC, duplicate review, analytic-sample construction, and primary analysis as separate R Markdown workflows. | Separates data understanding and cohort decisions from the final analysis while keeping each step reproducible. | Repository workflow | — |
| 2026-10-02 | The main analysis Rmd will independently reproduce the finalized analytic-sample rules from the raw data. | The primary analysis should be runnable without first executing another R Markdown document. | `Aim1_analysis.Rmd` | — |
| 2026-10-02 | Do not recode unresolved region code 0 or country-of-origin code 0 until their meanings are confirmed. | Current codebook information does not define these values sufficiently for recoding. | QC and analytic-variable coding | Pending clarification |
| 2026-10-02 | Treat knitted HTML files as temporary local outputs rather than version-controlled source files. | R Markdown files are the reproducible source and HTML can be regenerated as needed. | Repository organization | — |
| 2026-11-10 | Use Option B as the Aim 1 cohort: records with `ipd_cofirmado = SI` and `ipd_descartado = NO`; each person's earliest such record; then 2005–2023 and ages 15–65. | Confirmed cases only; dating at the confirmed record is clear and defensible. Expected counts: 22,471 people before restrictions, 20,388 after. | `03a`, `04`, manuscript | — |
| 2026-11-10 | Read case-creation dates with `parse_date(format = "%d%b%Y")` in every file. | `04` used `parse_date_time()` with several candidate formats, which swapped month and day for days 01–12 (years were unaffected). This picked a different record for one person and gave 20,389 instead of 20,388. | `04` (fixed in commit 49b8ac4) | — |
| 2026-11-20 | Treat region code 0 and country-of-origin code 0 as missing (analysis variables only; raw variables unchanged). | Katrina: 0 likely means missing. Jeanette will verify against the `DESCONOCIDO` values of `pais_origen` and `cmd_desc_regi_benef` in the full data; proceed assuming missing. Switch: `code0_as_missing` in `04`. | `04`, `03c` | Katrina, Jeanette |
| 2026-11-20 | Keep FONASA tramo X as its own category. | Chair's decision. | `04`, models | Chair |
| 2026-11-20 | Merge establishment-type labels that differ only by a trailing abbreviation (e.g., `CENTRO DE REFERENCIA DE SALUD` and `... (CRS)`). | Same establishment type recorded under two labels. Original labels kept in `establishment_type_raw`. | `04` | — |
| 2026-11-20 | Run validation checks before modeling: count vs. 14,410 (born 1992–2012, diagnosed 2005–2022, no age limits), the 2005 half year, and trend by country of origin. | Franco: a low count would suggest the filters drop cases; GES started July 1, 2005; migration grew after 2015. | `03c` | Franco Mascayano |
| 2026-11-23 | `03c` reads country names from the master codebook (Country Codes sheet) instead of hard-coded codes, and stops if Chile is not found or under half the cohort maps to Chile. | Hard-coded ISO codes would silently misclassify everyone if the registry uses its own coding. | `03c` | — |
| 2026-12-04 | Use regional latitude (midpoint, continuous) instead of five macrozones for the year × region interaction. | Matches González-Valderrama et al. 2022 (RN10); avoids an uncited macrozone grouping (Coquimbo North vs Center). Macrozones in `05` are descriptive only and need no re-run. RN10's supplement gives only a summary (median 35.0°, IQR 29.2–39.1, range 18.2–52.3), so midpoints were computed from chilemapas 0.3.1 (INE-derived boundaries; mainland only, islands west of 77°W excluded): `documentation/region_latitude.csv`, built by `documentation/make_region_latitude.R`. Ours: median 35.0, IQR 29.9–39.0, range 18.4–52.6. RN10 found latitude non-linear and ran a sensitivity analysis excluding Magallanes; consider both in `06`. | `06` (models); Methods | To raise with committee |
| 2026-12-04 | Complete-case analysis as primary; multiple imputation as sensitivity analysis for missing region (9.4%). | Matches prior registry papers (RN10, Sawada); proposal planned both MI and complete-case without naming the primary. MI matters because missing region is associated with older age (the outcome). | Methods; `06` | To mention to committee |
| 2026-12-04 | Reference categories: male, Chilean (non-migrant), FONASA bracket B (largest group), Metropolitan Region. | Proposed in `05` (2026-11-30); used in Methods. | Methods; `06` | To confirm with committee |
| 2026-12-04 | Migration status = foreign national with a country of origin other than Chile (migrant) vs Chilean (non-migrant); models use this two-category variable. Country of origin described for Peru, Venezuela, Colombia, Bolivia, Haiti + other (confirmed as the five largest in real-data 04; cited to INE/DEM, RN94). | Proposal: migration status derived from country of origin and citizenship. ~3% of cohort are migrants, too few for country-level models. Real-data 04: 565 foreign nationals vs 525 with non-Chile country of origin, so the nationality × country cross-tab must confirm the definition (the table is in `06`, not `03c`). | Methods; `06` | Pending `06` cross-tab |
| 2026-12-04 | FONASA tramo described as A = without income/resources, B–D = rising monthly taxable income (no peso thresholds, which change yearly); X = bracket not recorded, kept as a category. | Superintendencia de Salud page (RN99). | Methods | — |
| 2026-12-04 | Treat beneficiary characteristics as recorded at case creation. | RN10 reports age, sex and region recorded at first contact; Jeanette to confirm tramo and nationality are not updated at extraction. | Methods | Pending Jeanette |
| 2026-12-04 | Establishment level and type are descriptive only; unknown/not applicable shown separately. Type is provisional (may drop if the type table is not used). | Aim 2 (pathways) is a separate paper. | Methods; Table 1 | — |
| 2026-12-04 | Outcome named "age at diagnosis" (age at case creation); prior registry papers called the same measure age at first contact (RN10) or at entry (RN41). | Consistent naming across the paper; caveat stated in Methods. | Methods | — |
| 2026-12-04 | Methods restructured to follow the registry papers: Data source and study population → Measures (incl. Missing data) → Ethics → Statistical analysis. Record counts, repeat records, Options A–C, and label merging moved to supplement notes. | RN96, RN10, Sawada structure. | Manuscript | — |
| 2026-12-04 | Interaction models (year × characteristic, one at a time) are added to the adjusted trend model (Model 3), rather than the proposal's Equation 1.4 (year + one characteristic + interaction only). Unadjusted group trends are shown in Figure 2. | Protects against confounding if characteristics overlap (e.g., migrants by region/tramo; region 0 and tramo X), which is not yet known; if they don't overlap, adjusted and unadjusted results will be similar. Compare both in `06`. | Methods; `06` | To mention to committee |
| 2026-12-04 | No ages 10–65 sensitivity analysis; 14,410 comparison kept as an internal check (03c), not reported in the Methods. | Ages 15–65 are justified in the Methods (proposal rationale); the count comparison was an internal validation suggested by Franco. | Methods | — |

## Current real-data findings

- 53,611 records; 49,839 people; 3,392 people with more than one record. Repeat records are a median of ~3.1 years apart, so they look like separate GES cases rather than duplicates.
- IPD status by record: confirmed 42.9%, neither 29.5%, discarded 27.6%. No record is both confirmed and discarded. No missing or blank values.
- No missing values in age, date, sex, region, or tramo. Nationality is missing for 17 records; comuna for 67%.
- Option B cohort: 20,388 people. Mean age at case creation rises from 25.4 (2005) to 32.2 (2023).
- Region code 0 (1,914; 9.4% of Option B) and tramo X (1,869; 9.2%) are similar in size, and both groups are older than the rest. From the real-data 04 annual means (confirmed in the revised run, 2026-12-04): region 0 mean age ~34.1 vs ~28.7 in other regions; tramo X ~33.5 vs ~28.8 in A–D.
- Real-data 04: 565 foreign nationals (2.8%) vs 525 with a non-Chile country of origin; largest countries of origin Peru 145, Venezuela 100, Colombia 89, Bolivia 59, Haiti 53; country code 0 for 40. Establishment level unknown 1.9%, not applicable 1.9%.
- Real-data 05 (2026-12-04): Figure 1 counts match `manuscript/figure1_flow.R` (22,471; 636 year only; 1,403 age only [966 <15, 437 >65]; 44 both; 20,388).
  - Missing region and tramo X largely overlap: 1,291 people have both; 623 have missing region with tramo A–D; 578 have tramo X with a recorded region. Under complete cases, the tramo X category keeps only those 578.
  - Both are more common in 2005–2014 (missing region 11.7% vs 7.2%; tramo X 12.0% vs 6.5%).
  - Between periods: the share aged 15–19 fell from 28.8% to 21.5% (33.7% in 2005, 14.6% in 2023); foreign nationals rose from 0.9% to 4.5%; tramo A from 8.3% to 16.5%; cases created at secondary-level establishments from 6.9% to 18.2% (COSAM 456 to 1,591).
  - Median age: men 24 (IQR 19–32), women 30 (21–44).
  - Small groups: foreign nationals had fewer than 20 people in 12 of 19 years; Aisén and Magallanes in 19.
- Revised real-data 04 (2026-12-04, after the date fix): prints 22,471 / 20,388 as expected. Age at case creation mean 29.2 (SD 12.4), median 25 (IQR 19–37). Men 66.6%. Tramo B 60.4%. Establishment level tertiary 57.1%. Women are older than men every year (2023: 35.4 vs 30.2). Two establishment-type labels were not merged (CONSULTORIO GENERAL URBANO, 3, vs CONSULTORIO GENERAL URBANO (CGU), 14), probably a spacing difference; descriptive only.
- Real-data 03c (2026-12-04): 53,611 records, none with unreadable dates or missing age; Option B cohort 20,388 (confirmed).
  - Count check: 7,797 people born 1992–2012 and diagnosed 2005–2022 (range 7,088–7,798), 54% of the 14,410 in the urbanicity paper. Cause unknown until Franco confirms how 14,410 was defined.
  - 2005: Jan–Jun 471 people (mean age 25.5) vs Jul–Dec 499 (25.3); 2006: 963 (27.4). No jump at July 2005 and 2005 is younger, not older, than 2006. Trend 0.273 years/year (95% CI 0.243–0.304); excluding 2005, 0.250 (0.217–0.284). The registry also has 1,744 records from 2004, almost all from April onward (excluded by the 2005–2023 restriction).
  - Country of origin: Chile 19,823, other countries 525, missing 40. Trend among people born in Chile 0.284 (0.253–0.315); excluding 2005, 0.262. People born outside Chile were younger in recent years (e.g., 27.7 vs 32.5 in 2023), so migration does not explain the rise.
  - Mean age rose from 28.6 (2014) to 31.2 (2015), with cases rising from 871 to 1,060.
- The extract has no ethnicity, education, or occupation variables.

## Open questions

- What do region code 0 and tramo X mean? (Largely the same people: 1,291 have both, per real-data 05.) (Ask the data provider; needed before modeling.)
- What does country-of-origin code 0 mean?
- Are the `cmd_*_benef` variables (region, tramo) recorded at case creation or at the date of data extraction?
- Is a broader insurance variable (`cod_prevision`) available, or only FONASA tramo?

## Next steps

1. ~~Re-run `04` and `03c` on the real data~~ Done 2026-12-04: both confirm 20,388. `05` done 2026-12-04; Figure 1 counts confirmed. Next: merge PR #19 and send `06` to Jeanette.
2. Ask Franco how the 14,410 count was defined (03c found 7,797). Asking Jeanette first. Published counts: urbanicity paper 14,410 confirmed (born 1992–2012, dx 2005–2022, linked to birth registry); mortality paper (RN96, same agreement) 14,512 confirmed (aged 10–65 on 1 Jan 2005, dx 2005–15 Dec 2021, FONASA); RN10 32,358 "registered" (10–64, 2005–Aug 2018, Transparency Law extract, no confirmed filter described); RN41 33,207 suspected 2004–2017, 81% confirmed as FEP, 68% as FEP-SSD. `06` now counts both papers' windows under three case definitions (confirmed and not discarded; not discarded; any record).
3. Decide on the 2005 half year (03c: no jump at July 2005; excluding 2005 is already a sensitivity analysis) (missing region decided 2026-12-04: complete-case primary, MI sensitivity).
4. Confirm the groupings with the committee (16 regions; latitude for year × region; reference groups male, Chilean, tramo B, Metropolitana).
5. Add the four Aim 1 regression models in a new `06`, including the overall count of people missing any model characteristic, exact mean age by missing region, latitude from `documentation/region_latitude.csv`, and the MI sensitivity analysis.
