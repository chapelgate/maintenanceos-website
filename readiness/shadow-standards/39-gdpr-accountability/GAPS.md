# 39-gdpr-accountability — Gaps

Each gap maps to a control in SHADOW-TEMPLATE.md. "Free fix" means doable in code or docs with no spend, signing or legal sign-off. Anything needing DPO, legal or Andy's decision is in PARKED-ITEMS.md.

## G1 — No per-product controller ROPA (Art 30(1)) — control C3 — PARTIAL
- Evidence: no controller ROPA file in jobs-work-dell/readiness/. A processor-side Art 30(2) clause exists at jobs-work-dell/readiness/prerelease-pack/4c-dpa-template.md:84-85 (section 3.8); it is not a controller ROPA.
- Free fix: draft one controller ROPA per product from DPIA sections 1–2 (purpose, data subjects, categories, recipients, retention, transfers), each row marked DRAFT.
- Owner job: follow-up task in out/FOLLOWUPS.md (docs PR, council review).

## G2 — Lawful basis not determined — control C4 — GAP
- Evidence: 11 of 12 product drafts in compliance/dpia/ contain a lawful-basis "TODO". Repeatable check: grep -il "Lawful basis.*TODO" compliance/dpia/*.md returns 11.
- Free fix: list the candidate basis per activity (for example contract, legal obligation, public task) as a DRAFT suggestion with reasons. The final choice belongs to the controller (PARKED).
- Owner job: DPIA draft update, follow-up task.

## G3 — Special-category conditions not recorded — control C5 — GAP
- Evidence: Art 9 is "TODO" in legal-case-management.md and housing-compliance-vault.md; "N/A unless special category" in holiday-let-operator.md.
- Free fix: add a data-category check list to each DPIA draft, marking which products may hold special-category data.
- Owner job: DPIA draft update, follow-up task.

## G4 — DPIA sign-off and DPO advice missing — control C7 — GAP
- Evidence: all 13 drafts carry "DRAFT — NOT SIGNED OFF".
- Free fix: none in engineering. The sign-off block can be completed once the DPO decides (PARKED).
- Owner job: parked (see PARKED-ITEMS.md).

## G5 — No breach procedure (Art 33 / 34) — controls C10, C11 — GAP
- Evidence: no breach procedure document in jobs-work-dell/readiness/.
- Free fix: write a 72-hour ICO notification and data-subject communication procedure, linked to existing incident logging.
- Owner job: docs PR; legal review parked.

## G6 — No SAR process (Art 15) — control C12 — GAP
- Evidence: chapelgate-information-rights is a product draft, not Chapelgate's own SAR process.
- Free fix: write an internal SAR procedure (identify, collect, redact, respond within one month) with a checklist.
- Owner job: docs PR; legal review parked.

## G7 — No personal-data retention schedule (Art 5(1)(e)) — control C13 — GAP
- Evidence: jobs-work-dell/readiness/RETENTION-POLICY.md covers estate storage only. Only 3 of 13 DPIA drafts mention retention.
- Free fix: draft a per-product retention table with period and trigger per data category. Do not delete any data.
- Owner job: docs PR; any deletion job needs a separate council review.

## G8 — Transfer safeguards unconfirmed (Art 44–49) — control C14 — GAP
- Evidence: Section 8 exists in all 13 drafts. xAI (compliance/dpia/business-evidence-wallet.md:54-55) and Gemini (compliance/dpia/maintenanceos.md:41-42) need safeguards confirmed before use.
- Free fix: write a transfers map (product, provider, country, safeguard needed), marking each safeguard as unconfirmed.
- Owner job: docs PR.

## G9 — No consolidated processor / sub-processor list (Art 28) — control C15 — GAP
- Evidence: no consolidated list. Drafts exist at prerelease-pack/4d-subprocessor-list-template.md and ew/legal/SUB_PROCESSOR_LIST.md, both DRAFT pending solicitor review.
- Free fix: aggregate vendor names into one list with status "contract not verified".
- Owner job: docs PR.

## G10 — No ICO toolkit tracker — control C18 — GAP
- Evidence: framework page fetched 1 Dec 2026 (out/raw/ico-accountability-*.txt) lists nine toolkits and trackers. No tracker file exists in this folder.
- Free fix: create a tracker from the nine toolkits, marking every row not yet assessed.
- Owner job: docs task.

## G11 — Privacy notices not reviewed (Art 13 / 14) — control C16 — GAP
- Evidence: not reviewed in this run.
- Free fix: a read-only inventory of each product's privacy notice, recorded with path and date.
- Owner job: follow-up task.

## Not gaps in this run
- C8 (Art 36) is N-A until a DPIA shows residual high risk.
- C17 (DPO) and C19 (ICO fee) are PARKED, not GAP.

## EVIDENCE
- Each gap names its evidence path or raw log. Gap status tokens: GAP or PARTIAL as listed above.
- Work not done in this run is listed in out/FOLLOWUPS.md.
