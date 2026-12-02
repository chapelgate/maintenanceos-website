# Personal data breach procedure (Art 33 / 34) — DRAFT

**Status: DRAFT — legal review PARKED. Not approved procedure.**
**Date: 2026-12-02.** Shadow standard 39-gdpr-accountability.

## 1. Detect and triage (hour 0)
1. Anyone who suspects a personal data breach opens an incident note under jobs-work-dell/readiness/ (do not use FAILURE-LOG.md — that is build failures only).
2. Capture: what data, whose data, systems touched, discovery time, containment already done.
3. Severity: Low (no likely risk to rights) / High (likely risk) / Critical (high risk to rights/freedoms).

## 2. Contain (hour 0–4)
- Revoke keys/sessions, isolate hosts, disable ingress if needed.
- Preserve logs for investigation. Do not destroy evidence.
- Notify the accountability owner (Andy / designated DPO when appointed).

## 3. ICO notification (Art 33) — within 72 hours of awareness
- If risk to individuals is likely: notify ICO within 72 hours.
- Content: nature, categories and approximate numbers, DPO contact, likely consequences, measures taken.
- If full facts unknown: notify with what is known; update later.
- If no likely risk: document decision not to notify; keep on file.

## 4. Data subjects (Art 34)
- If high risk to rights/freedoms: communicate without undue delay (nature, DPO contact, likely consequences, measures).
- Exceptions only as in Art 34(3); document any exception relied on.

## 5. After-action
- Root cause, corrective actions, update DPIA/ROPA if needed.
- Legal sign-off of this procedure: PARKED.

## EVIDENCE
- Path: repo/readiness/shadow-standards/39-gdpr-accountability/drafts/BREACH-PROCEDURE-DRAFT.md
- Status: DRAFT only; SHADOW / UNCERTIFIED.
