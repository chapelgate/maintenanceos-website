# 39-gdpr-accountability — UK GDPR accountability shadow template

SHADOW / UNCERTIFIED — no certification or ICO accreditation is claimed.

Standard: UK GDPR accountability (Art 5(2), 24, 25, 30, 32–36) and ICO data protection audit framework.
Scope: 12 product drafts (business-evidence-wallet, business-os, chapelgate-information-rights, chapelgate-multilingual-transcribe, council-minutes, holiday-let-operator, housing-compliance-vault, information-rights-complaints, legal-case-management, maintenanceos, maintenanceos-website, public-sector-citizen-agent) plus TEMPLATE-council-ai.
Public source (fetched 1 Dec 2026 by curl, HTTP 200 after redirect): https://ico.org.uk/for-organisations/advice-and-services/audits/data-protection-audit-framework/ (requested as https://ico.org.uk/for-organisations/accountability-framework/, which redirects there). Raw: out/raw/ico-accountability-*.html and out/raw/ico-accountability-*.txt. The page says the guidance is under review because of the Data (Use and Access) Act, names nine audit toolkits, and offers downloadable framework trackers.
Article wording: legislation.gov.uk text was NOT fetched in this run. Article references come from the BRIEF; verify wording before any external reliance.

Status tokens: MET / PARTIAL / GAP / N-A. Never invent evidence: no evidence = GAP.

| # | Control (requirement in plain words) | How Chapelgate meets it in practice | EVIDENCE (real path on disk) | Status |
|---|---|---|---|---|
| C1 | Art 5(2) / Art 24: controller can demonstrate compliance; documented governance | Per-product DPIA drafts exist as a documented risk register. No governance policy or accountability owner is recorded. | jobs-work-dell/readiness/compliance/dpia/ (13 files, all marked "DRAFT — NOT SIGNED OFF") | PARTIAL |
| C2 | Art 25: data protection by design and by default | Three drafts use design/default wording; no per-product design review record. | grep "by design\|by default" hits: compliance/dpia/business-evidence-wallet.md, holiday-let-operator.md, maintenanceos.md | PARTIAL |
| C3 | Art 30(1): controller record of processing activities (ROPA) per product | No controller ROPA exists. Processing descriptions sit in DPIA drafts sections 1–2. A processor-side Art 30(2) clause exists in the pre-release DPA template; it is not a ROPA. | Processor clause: jobs-work-dell/readiness/prerelease-pack/4c-dpa-template.md:84-85 (section 3.8). No controller ROPA file in jobs-work-dell/readiness/ | PARTIAL |
| C4 | Art 5(1)(a), Art 6: lawful basis identified and recorded per processing activity | Not determined. 11 of 12 product drafts state a lawful basis of "TODO" (grep "Lawful basis.*TODO" returns 11). information-rights-complaints is N/A for synthetic data only and still needs a basis before live use. | compliance/dpia/*.md "Lawful basis" lines; raw: out/raw/gdpr-source-verify-20261201-230833-output.log | GAP |
| C5 | Art 9 / Art 10: special-category and criminal-offence data identified, conditions recorded | Drafts mark Art 9 as "TODO" or "N/A unless special category". Legal-case and housing drafts can hold special-category data. | compliance/dpia/legal-case-management.md, compliance/dpia/housing-compliance-vault.md | GAP |
| C6 | Art 35: DPIA for high-risk processing, completed before processing starts | 12 product drafts plus the council template exist. None is signed off. Sign-off is PARKED (Andy/DPO decision). | compliance/dpia/ (13 files); out/raw/count-draft-dpia-20261201-212721-output.log | PARTIAL |
| C7 | Art 35(2) / Art 35(9): DPO advice and views of data subjects recorded in the DPIA | No DPO advice or data-subject view is recorded in any draft. | compliance/dpia/*.md (sign-off blocks not completed) | GAP |
| C8 | Art 36: prior consultation with ICO where residual risk stays high | Not triggered on current evidence. Residual risk is not yet scored as final. | N/A until DPIA sign-off | N-A |
| C9 | Art 32: security of processing (technical and organisational measures) | Cyber Essentials self-assessment readiness exists. It is not a GDPR-specific control map and is not a certification. | factory-tasks/cyber-essentials-self-assessment-readiness-20261120/ (BRIEF.md, readiness/, out/) | PARTIAL |
| C10 | Art 33: breach notification to ICO within 72 hours | No verified breach procedure document. | No breach procedure in jobs-work-dell/readiness/. jobs-work-dell/readiness/FAILURE-LOG.md is a build failure log, not a breach register | GAP |
| C11 | Art 34: communication of high-risk breach to data subjects | No procedure. | None | GAP |
| C12 | Art 15: subject access request (SAR) process, one-month response | No internal SAR process document. chapelgate-information-rights is a product, not Chapelgate's own SAR process. | compliance/dpia/chapelgate-information-rights.md (product only) | GAP |
| C13 | Art 5(1)(e): storage limitation, documented retention schedule | RETENTION-POLICY.md covers estate storage (5 types: finished factory-tasks, idle staging, build caches, download caches, reel audio/video), not personal data. Only 3 of 13 DPIA drafts mention retention. | jobs-work-dell/readiness/RETENTION-POLICY.md ("Types" 1–5); compliance/dpia/*.md retention mentions (3 files) | GAP |
| C14 | Art 44–49: international transfers mapped with safeguards (IDTA / SCCs / adequacy) | Section 8 "International transfers" exists in all 13 drafts. xAI (business-evidence-wallet) and Gemini (maintenanceos) are named as needing safeguards confirmed. None is confirmed. | compliance/dpia/business-evidence-wallet.md:54-55, compliance/dpia/maintenanceos.md:41-42 | GAP |
| C15 | Art 28: processor contracts; sub-processor list | No consolidated processor or sub-processor list. Vendor names appear only inside DPIA drafts. | None consolidated. Draft lists: prerelease-pack/4d-subprocessor-list-template.md (DRAFT, solicitor review) and ew/legal/SUB_PROCESSOR_LIST.md (DRAFT) | GAP |
| C16 | Art 13 / Art 14: privacy information provided to data subjects | Privacy notices were not reviewed in this run. | None verified | GAP |
| C17 | Art 37–39: DPO designation and tasks | Not designated on record. Designation is an Andy decision. | None | PARKED |
| C18 | ICO data protection audit framework: toolkits used to self-assess and track actions | Framework page fetched 1 Dec 2026 (see Source above): nine toolkits and downloadable framework trackers. No toolkit tracker has been completed for Chapelgate. | out/raw/ico-accountability-*.txt; no tracker file in this folder | GAP |
| C19 | ICO data protection fee (Data Protection (Charges and Information) Regulations 2018) | Payment status not recorded. Spend is an Andy decision. | PARKED-ITEMS.md | PARKED |

## Summary (this run)
- Total controls: 19
- MET: 0
- PARTIAL: 5 (C1, C2, C3, C6, C9)
- GAP: 11 (C4, C5, C7, C10, C11, C12, C13, C14, C15, C16, C18)
- N-A: 1 (C8)
- PARKED: 2 (C17, C19)

## Pointers
- GAPS.md: each gap, free fix, owner job.
- OPERATING-RHYTHM.md: recurring checks that keep this true day to day.
- PARKED-ITEMS.md: Andy-only decisions, not engineering blockers.

## EVIDENCE
- Each control row names a real path on disk or a raw log in out/raw/ of factory-tasks/shadow-gdpr-accountability-20261116/.
- Counts above are checked by out/verify-gdpr-pack.py run through rt (see out/RESULT.md).
