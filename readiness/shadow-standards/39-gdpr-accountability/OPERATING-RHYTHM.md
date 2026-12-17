# 39-gdpr-accountability — Operating rhythm

## Recurring checks that keep this standard true day to day
- Re-count the DPIA drafts in compliance/dpia/ on each release and confirm each is still "DRAFT — NOT SIGNED OFF" until the DPO signs.
- Re-run the lawful-basis check (grep -il "Lawful basis.*TODO" compliance/dpia/*.md) on each release; the count must fall as bases are decided.
- Re-check the controller ROPA once it exists, per product (Art 30(1)).
- Review the retention table per product once it exists; deletion stays a separate council-reviewed job.
- Test the SAR and breach procedures once they exist; record the response time.
- Review the international transfers map on each new third-party API call (xAI, Gemini and any new vendor).
- Refresh the processor and sub-processor list from the DPIA drafts and the architecture docs.
- Record ICO fee payment status, or keep the parked decision recorded in PARKED-ITEMS.md.

## Wiring
- Intended to hang off existing Dell release-standards and compliance-pack jobs.
- Not verified in this run: no timer or job was inspected or changed. Wiring is a follow-up task.

## EVIDENCE
- Each check maps to a control in SHADOW-TEMPLATE.md (Art 5(2), 24, 25, 30, 32–36).
- Status: PARTIAL — checks are defined; wiring to Dell timers is not yet verified.
