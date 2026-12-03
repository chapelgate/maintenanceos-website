# Evidence Wallet Evidence Engine Reuse Scope for Council Minutes Buyer Due-Diligence Packs

**Date:** 2026-12-02  
**Target Product:** Chapelgate Council Minutes (Repository: `chapelgate/chapelgate-council-minutes` at main `c1e859fd`)  
**Source Engine:** Business Evidence Wallet (Repository: `business-evidence-wallet`; read-only review, no pinned commit — earlier candidate-head claims were unverified and are withdrawn)  
**Purpose:** Scoping the reuse of the Evidence Wallet evidence engine for Council Minutes buyer due-diligence packs.

---

## 1. Executive Summary

The Evidence Wallet (EW) provides a robust, multi-tenant evidence management, provenance tracking, human review, fact extraction, and compliance status engine (`GREEN`/`AMBER`/`RED`/`EXPIRED`/`CONFLICT`). Meanwhile, Council Minutes (CM) is a specialized, single-process Python application designed for meeting audio transcription ingestion via an external Multilingual Transcriber (MT) API, deterministic quote-backed drafting, officer review, confidentiality classification, and secure backup/retention.

This scope note evaluates what parts of the Evidence Wallet evidence engine can be reused as-is, what needs modification, the data and security boundaries, and the rough effort in job-cycles.

---

## 2. What Reuses As-Is

1. **Provenance & Evidence-to-Assertion Link Model:**
   - EW's core concept that every assertion or fact must be backed by a exact byte-range / segment reference from a source document maps directly to CM's strict requirement that every decision, resolution, and action must carry segment ids, start/end timestamps, and an exact substring quote from the transcript or agenda.
2. **Audit Trail Mechanics:**
   - EW's immutable, append-only JSONL audit event model (recording actor, timestamp, action hash, and byte counts without logging raw customer text or sensitive snippets) aligns directly with CM's security and privacy design in `docs/SECURITY.md`.
3. **Conflict & Status Evaluation Engine:**
   - EW's strict multi-value conflict detection logic (e.g. conflicting liability certificates resulting in a `CONFLICT` state rather than silent upgrades) can be reused when council minutes record competing motions or conflicting amendments.
4. **Export & Reopen Verification Pattern:**
   - EW's pattern of generating JSON/XLSX/DOCX exports and programmatically reopening/verifying them matches CM's export integrity checks for officer-approved minutes and registers.

---

## 3. What Needs Changing

1. **Language Stack / Runtime Impedance Mismatch:**
   - **EW** is a TypeScript / TanStack Start / Node.js application backed by PostgreSQL (using Kysely / Better Auth / PGLite / native Postgres `bytea`).
   - **CM** is a pure Python 3 application (`flask`, `PyJWT`, `python-docx`, `reportlab`, `pypdf`, file-based JSON storage under `COUNCIL_MINUTES_DATA_DIR`).
   - *Implication:* Direct code import is impossible. Reuse must be architectural and algorithmic (porting concepts/rules into Python or exposing a micro-service API, though CM's architecture explicitly forbids extra side services without approval).
2. **Transcript vs. Static Document Focus:**
   - EW is built around static supplier qualification files (PDF, DOCX, XLSX, TXT) processed into claims and facts.
   - CM processes continuous temporal audio streams transcribed into timestamped transcript segments with strict null-speaker/diarization boundaries. The extraction engine must be adapted to consume temporal segment arrays rather than general document blobs.
3. **Statutory Local Government Rules:**
   - CM enforces strict statutory constraints (Local Government Act 1972 Schedule 12 para 41/44, Localism Act 2011 s.31, Welsh Language Standards) where gaps must remain `REQUIRES REVIEW` and cannot be auto-filled by AI. EW's heuristic extraction is more permissive and requires strict tightening for statutory council minutes.

---

## 4. Data and Security Boundaries

*Note: CSO owns security. Reference readiness/security/ by path only.*

- **Tenancy Isolation:** Both systems enforce strict tenant separation (`org_id` scoping in EW, directory isolation under `COUNCIL_MINUTES_DATA_DIR` in CM). Cross-tenant access results in an immediate 404/403.
- **Data Minimization & Confidentiality:** CM's item-level classification (`public` vs. `confidential` / Schedule 12A exempt info) and hash-verified audit trails must govern any due-diligence pack generation. Unconfirmed items or exempt text must never leak into public buyer packs.
 - **Security References (by path only):**
   - CSO-owned security posture and audit material: `/home/andy/chapelgate/jobs-work-dell/readiness/security/` (path reference only; security conclusions belong to the CSO, not to this scope note).
   - EW Security Posture: `src/security/` and EW `SECURITY.md`.
   - CM Security Posture: `docs/SECURITY.md`, `tests/test_security.py`, and `tests/test_confidentiality.py`.

---

## 5. Rough Effort in Job-Cycles

| Phase / Module | Description | Effort (Job-Cycles) |
|---|---|---|
| **Phase 1: Algorithmic Porting** | Port EW provenance/quote-link verification algorithms into Python equivalent for CM | 3–5 cycles |
| **Phase 2: Due-Diligence Pack Schema** | Define JSON schema for buyer due-diligence compliance packs bridging CM decisions/actions with EW evidence items | 2–3 cycles |
| **Phase 3: Integration & Testing** | Implement integration tests (`pytest`) verifying that due-diligence export generation maintains zero leak of confidential items | 3–4 cycles |
| **Phase 4: Security & Compliance Audit** | CSO security review of cross-domain evidence pointers and redaction controls | 2 cycles |
| **Total Estimated Effort** | | **10–14 job-cycles** |

---

## 6. Conclusion
Reusing the Evidence Wallet evidence engine for Council Minutes due-diligence packs is highly feasible at the architectural and provenance level, but requires a clean Python-native port of its verification and status-evaluation logic to respect Chapelgate Council Minutes' single-process Python constraint and statutory local government rules.
