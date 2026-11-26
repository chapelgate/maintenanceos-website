# Legal Case Management Product

## Service Definition

Legal Case Management (LCM) is a deploy-ready SaaS application for managing legal case tracking, PII redaction, and court bundle generation. The application is built to be deployed on container platforms (Dockerfile provided), utilizing a Gunicorn entry point (`gunicorn lcm_pilot.app:create_app`) [readiness/gtm/lcm/DEMO-SCRIPT.md:23].

- **Lot**: Cloud Software (SaaS)
- **Status**: conditional: release NO-GO, deployable code exists but no running instance proven [readiness/gtm/lcm/SECURITY-PACK.md:5]
- **Features**: Matter lifecycle management, conflict checking, PII redaction, court bundle generation, chronology, time recording [readiness/gtm/lcm/DEMO-SCRIPT.md:29-32].

## Security and data protection

Source: Legal Case Management repo @ 9f58a310a17ae5c6e5a5ed17f08d8b44d60dfdbe. Canonical copy: readiness/gtm/lcm/SECURITY-PACK.md. Do not turn any TBC into a claim without new evidence and CSO sign-off.

- Cyber Essentials is not held. It's a target and no assessment is booked [TO CONFIRM] [readiness/gtm/lcm/SECURITY-PACK.md:5].
- Hosting provider and data location are TBC because the service isn't deployed yet. UK is the intended target (DigitalOcean lon1) [readiness/gtm/lcm/dpia.md:56-59].
- Encryption in transit: HTTPS enforced; TLS is TBC until the service has a host [readiness/gtm/lcm/SECURITY-PACK.md:7].
- Encryption at rest: passwords are scrypt-hashed. File encryption depends on host volume encryption, which is TBC [readiness/gtm/lcm/SECURITY-PACK.md:8].
- Access control: role-based, per-organisation isolation, no open registration, CSRF protection and rate limits [readiness/gtm/lcm/SECURITY-PACK.md:9].
- MFA works through the council's identity provider over OIDC with LCM_REQUIRE_MFA, but it's TBC until it's proven against a live identity provider. Local password sign-in has no MFA [readiness/gtm/lcm/SECURITY-PACK.md:10].
- Testing: we run our own automated scanning (gitleaks, grype, ZAP, nuclei, nikto, sqlmap, axe, pa11y) and patch findings straight away. An independent CREST/CHECK pen test is TBC and needs Andy's approval because it costs money [readiness/gtm/lcm/SECURITY-PACK.md:11].
- Incident response: the draft data processing agreement covers breach notification. A full incident response plan is TBC [readiness/gtm/lcm/SECURITY-PACK.md:12].
- Backups: per-organisation backup and restore, run manually or on a schedule. RPO/RTO are TBC [readiness/gtm/lcm/SECURITY-PACK.md:13].
- Sub-processors: the host (TBC) and Chapelgate's own Multilingual Transcriber. The assurance process and signed agreements are TBC, and the legal docs still need a solicitor's review [readiness/gtm/lcm/SECURITY-PACK.md:14].
- Secure development: threat model, CI security tests, council review before merge, no secrets in the image, an SBOM, and findings block a release [readiness/gtm/lcm/SECURITY-PACK.md:15].
- NCSC principles: only partial today (3, 7, 9, 10). The rest are TBC [readiness/gtm/lcm/SECURITY-PACK.md:16].

## Evidence paths

- Source: /home/andy/chapelgate/repos/legal-case-management/
- Contract Terms: readiness/gtm/lcm/contract-terms.md
- DPIA: readiness/gtm/lcm/dpia.md (Draft)
- Data Protection Pack: readiness/gtm/lcm/data-protection-pack.md
- Security Pack: readiness/gtm/lcm/SECURITY-PACK.md
- Demo Script: readiness/gtm/lcm/DEMO-SCRIPT.md
- Sales Page: readiness/gtm/lcm/SALES-PAGE.md
- Pricing: readiness/g-cloud/pricing/PRICING.md
- SBOM: readiness/sbom/legal-case-management/

## Known gaps

- Pilot runtime (single tenant) — not multi-tenant SaaS as-is [readiness/gtm/lcm/contract-terms.md:9] [TO CONFIRM]
- Smoke tests fail on missing docs/PILOT_BRIEF.md (infrastructure issue) [readiness/gtm/lcm/DEMO-SCRIPT.md:210] [TO CONFIRM]
- No live production deployment [readiness/gtm/lcm/SECURITY-PACK.md:5] [TO CONFIRM]
- Contract type: Single-tenant pilot workspace [readiness/gtm/lcm/contract-terms.md:9] [TO CONFIRM]
- Retention: 30 days after pilot end proposed, not codified in code [readiness/gtm/lcm/dpia.md:52] [TO CONFIRM]
- Uptime SLA: not applicable (product is NO-GO) [readiness/gtm/lcm/contract-terms.md:11] [TO CONFIRM]
- Support schedule: ad-hoc, no formal SLA [readiness/gtm/lcm/contract-terms.md:21] [TO CONFIRM]
- DPIA approval status: draft only - pending Partner DPO sign-off (Art. 35 GDPR) [readiness/gtm/lcm/dpia.md:98] [TO CONFIRM]
- Hosting residency verification: DigitalOcean lon1 claimed but not evidenced [readiness/gtm/lcm/dpia.md:59-60] [TO CONFIRM]
- Backup location confirmation: age-encrypted backups claimed but location not documented [readiness/gtm/lcm/data-protection-pack.md:39] [TO CONFIRM]

## Version

slice2-recheck snapshot (commit 9f58a310a17ae5c6e5a5ed17f08d8b44d60dfdbe)

## Pricing (DRAFT, council-decided, not a quote)

- Standard: £18,000 per annum [readiness/g-cloud/pricing/PRICING.md:18]
- Enterprise: £45,000 per annum [readiness/g-cloud/pricing/PRICING.md:19]

## Framework fit

- G-Cloud 15: closed to new suppliers until ~Feb 2028 [readiness/frameworks/FRAMEWORK-FIT.md:9]
- Below-threshold direct award: open (requires Cyber Essentials and insurance) [readiness/frameworks/FRAMEWORK-FIT.md:13]
- YPO/ESPO: open frameworks with product-dependent fit [readiness/frameworks/FRAMEWORK-FIT.md:11]
- CCS AI DPS: requires Cyber Essentials, employers' liability £5m, public liability £1m, professional indemnity £1m [readiness/frameworks/FRAMEWORK-FIT.md:12]
