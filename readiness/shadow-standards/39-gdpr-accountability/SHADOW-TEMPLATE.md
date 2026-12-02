# 39-gdpr-accountability — UK GDPR accountability shadow template

SHADOW / UNCERTIFIED — no certification or ICO accreditation is claimed.

Standard: UK GDPR accountability (Art 5(2), 24, 25, 30, 32–36) and ICO data protection audit framework.
Scope: 12 product drafts (business-evidence-wallet, business-os, chapelgate-information-rights, chapelgate-multilingual-transcribe, council-minutes, holiday-let-operator, housing-compliance-vault, information-rights-complaints, legal-case-management, maintenanceos, maintenanceos-website, public-sector-citizen-agent) plus TEMPLATE-council-ai.
Public source (fetched 1 Dec 2026 by curl, HTTP 200 after redirect): https://ico.org.uk/for-organisations/advice-and-services/audits/data-protection-audit-framework/ (requested as https://ico.org.uk/for-organisations/accountability-framework/, which redirects there). Raw: factory-tasks/shadow-gdpr-accountability-20261116/out/raw/ico-accountability-*.html and *.txt. The page says the guidance is under review because of the Data (Use and Access) Act, names nine audit toolkits, and offers downloadable framework trackers.
Article wording: legislation.gov.uk text was NOT fetched in this run. Article references come from the BRIEF; verify wording before any external reliance.

Status tokens: MET / PARTIAL / GAP / N-A. Never invent evidence: no evidence = GAP.

| # | Control (requirement in plain words) | How Chapelgate meets it in practice | EVIDENCE (real path on disk) | Status |
|---|---|---|---|---|
| C1 | Art 5(2) / Art 24: controller can demonstrate compliance; documented governance | Per-product DPIA drafts exist as a documented risk register. No governance policy or accountability owner is recorded. | jobs-work-dell/readiness/compliance/dpia/ (13 files, all marked "DRAFT — NOT SIGNED OFF") | PARTIAL |
| C2 | Art 25: data protection by design and by default | Three drafts use design/default wording; no per-product design review record. | grep hits in compliance/dpia/business-evidence-wallet.md, holiday-let-operator.md, maintenanceos.md | PARTIAL |
| C3 | Art 30(1): controller record of processing activities (ROPA) per product | DRAFT controller ROPA rows exist, derived from DPIA sections 1–2. Not signed or live. | readiness/shadow-standards/39-gdpr-accountability/drafts/ROPA-CONTROLLER-DRAFT.md | PARTIAL |
| C4 | Art 5(1)(a), Art 6: lawful basis identified and recorded per processing activity | Candidate bases drafted; DPIA lines still TODO until the controller chooses (PARKED). | readiness/shadow-standards/39-gdpr-accountability/drafts/LAWFUL-BASIS-CANDIDATES-DRAFT.md; compliance/dpia/*.md | PARTIAL |
| C5 | Art 9 / Art 10: special-category and criminal-offence data identified, conditions recorded | Checklist draft exists; Art 9 conditions still not chosen (PARKED). | readiness/shadow-standards/39-gdpr-accountability/drafts/SPECIAL-CATEGORY-CHECKLIST-DRAFT.md | PARTIAL |
| C6 | Art 35: DPIA for high-risk processing, completed before processing starts | 12 product drafts plus the council template exist. None is signed off. Sign-off is PARKED. | compliance/dpia/ (13 files) | PARTIAL |
| C7 | Art 35(2) / Art 35(9): DPO advice and views of data subjects recorded in the DPIA | No DPO advice or data-subject view is recorded in any draft. | compliance/dpia/*.md (sign-off blocks not completed) | GAP |
| C8 | Art 36: prior consultation with ICO where residual risk stays high | Not triggered on current evidence. Residual risk is not yet scored as final. | N/A until DPIA sign-off | N-A |
| C9 | Art 32: security of processing (technical and organisational measures) | Cyber Essentials self-assessment readiness exists. Not a GDPR-specific control map and not a certification. | factory-tasks/cyber-essentials-self-assessment-readiness-20261120/ | PARTIAL |
| C10 | Art 33: breach notification to ICO within 72 hours | DRAFT 72-hour ICO notification procedure exists. Legal review PARKED. | readiness/shadow-standards/39-gdpr-accountability/drafts/BREACH-PROCEDURE-DRAFT.md | PARTIAL |
| C11 | Art 34: communication of high-risk breach to data subjects | Covered in the same DRAFT breach procedure. Legal review PARKED. | readiness/shadow-standards/39-gdpr-accountability/drafts/BREACH-PROCEDURE-DRAFT.md | PARTIAL |
| C12 | Art 15: subject access request (SAR) process, one-month response | DRAFT internal SAR procedure exists (distinct from the information-rights product). Legal review PARKED. | readiness/shadow-standards/39-gdpr-accountability/drafts/SAR-PROCEDURE-DRAFT.md | PARTIAL |
| C13 | Art 5(1)(e): storage limitation, documented retention schedule | DRAFT personal-data retention table added. No deletions authorised. Estate storage policy remains separate. | readiness/shadow-standards/39-gdpr-accountability/drafts/RETENTION-SCHEDULE-DRAFT.md; jobs-work-dell/readiness/RETENTION-POLICY.md | PARTIAL |
| C14 | Art 44–49: international transfers mapped with safeguards (IDTA / SCCs / adequacy) | Transfers map exists; every safeguard marked UNCONFIRMED. | readiness/shadow-standards/39-gdpr-accountability/drafts/TRANSFERS-MAP-DRAFT.md | PARTIAL |
| C15 | Art 28: processor contracts; sub-processor list | Consolidated DRAFT list; contracts not verified. | readiness/shadow-standards/39-gdpr-accountability/drafts/PROCESSOR-LIST-DRAFT.md | PARTIAL |
| C16 | Art 13 / Art 14: privacy information provided to data subjects | Read-only inventory of notice paths exists. Legal review PARKED. | readiness/shadow-standards/39-gdpr-accountability/drafts/PRIVACY-NOTICE-INVENTORY.md | PARTIAL |
| C17 | Art 37–39: DPO designation and tasks | Not designated on record. Designation is an Andy decision. | PARKED-ITEMS.md | PARKED |
| C18 | ICO data protection audit framework: toolkits used to self-assess and track actions | Tracker draft from the nine toolkits; rows not yet assessed. | readiness/shadow-standards/39-gdpr-accountability/drafts/ICO-TOOLKIT-TRACKER-DRAFT.md | PARTIAL |
| C19 | ICO data protection fee (Data Protection (Charges and Information) Regulations 2018) | Payment status not recorded. Spend is an Andy decision. | PARKED-ITEMS.md | PARKED |

## Summary (this run)
- Total controls: 19
- MET: 0
- PARTIAL: 15 (C1, C2, C3, C4, C5, C6, C9, C10, C11, C12, C13, C14, C15, C16, C18)
- GAP: 1 (C7)
- N-A: 1 (C8)
- PARKED: 2 (C17, C19)

## Pointers
- GAPS.md: each gap, free fix, owner job.
- OPERATING-RHYTHM.md: recurring checks that keep this true day to day.
- PARKED-ITEMS.md: Andy-only decisions, not engineering blockers.
- drafts/: free-gap DRAFT artefacts closed this build.

## EVIDENCE
- Each control row names a real path on disk or a raw log in factory-tasks/shadow-gdpr-accountability-20261116/out/raw/.
- Counts checked by out/verify-gdpr-pack.py run through rt (see out/RESULT.md).
