# Public Sector Citizen Agent Product

## Service Definition

Public Sector Citizen Agent is a deploy-ready SaaS application for resident enquiry handling on council websites. The application is built to be deployed on container platforms (Dockerfile provided), utilizing a FastAPI entry point (`fastapi citizen_service.app:create_app`) [readiness/gtm/ca/DEMO-SCRIPT.md:23].

- **Lot**: Cloud Software (SaaS)
- **Status**: conditional: release NO-GO, deployable code exists but no running instance proven [readiness/gtm/ca/SECURITY-PACK.md:5]
- **Features**: Resident-facing enquiry page, approved knowledge base lookup, handoff form, CSRF + origin validation [readiness/gtm/ca/DEMO-SCRIPT.md:38-40].

## Security and data protection

Source: Public Sector Citizen Agent repo @ 897cec32. Canonical copy: readiness/gtm/ca/SECURITY-PACK.md. Do not turn any TBC into a claim without new evidence and CSO sign-off.

- Cyber Essentials is not held. It's a target and no assessment is booked [TO CONFIRM] [readiness/gtm/ca/SECURITY-PACK.md:5].
- Hosting provider and data location are TBC because the service isn't deployed yet. UK is the intended target [readiness/gtm/ca/dpia.md:41-44].
- Encryption in transit: HTTPS enforced; TLS is TBC until the service has a host [readiness/gtm/ca/SECURITY-PACK.md:7].
- Encryption at rest: passwords are scrypt-hashed. File encryption depends on host volume encryption, which is TBC [readiness/gtm/ca/SECURITY-PACK.md:8].
- Access control: role-based, no open registration, CSRF protection and rate limits [readiness/gtm/ca/SECURITY-PACK.md:9].
- MFA works through the identity provider over OIDC, but it's TBC until it's proven against a live identity provider. Local password sign-in has no MFA [readiness/gtm/ca/SECURITY-PACK.md:10].
- Testing: automated scanning (gitleaks, grype, ZAP, nuclei, nikto, sqlmap, axe, pa11y) run. An independent CREST/CHECK pen test is TBC and needs Andy's approval because it costs money [readiness/gtm/ca/SECURITY-PACK.md:11].
- Incident response: a draft data processing agreement covers breach notification. A full incident response plan is TBC [readiness/gtm/ca/SECURITY-PACK.md:12].
- Backups: per-organisation backup/restore, manual/scheduled. RPO/RTO are TBC [readiness/gtm/ca/SECURITY-PACK.md:13].
- Sub-processors: third-party processors documented. Agreements are TBC, and legal docs still need a solicitor's review [readiness/gtm/ca/SECURITY-PACK.md:14].
- Secure development: threat model, CI security tests, council review before merge, SBOM, findings block a release [readiness/gtm/ca/SECURITY-PACK.md:15].
- NCSC principles: only partial today (3, 7, 9, 10). The rest are TBC [readiness/gtm/ca/SECURITY-PACK.md:16].

## Evidence paths

- Source: /home/andy/chapelgate/repos/public-sector-citizen-agent/
- Contract Terms: readiness/gtm/ca/contract-terms.md
- DPIA: readiness/gtm/ca/dpia.md (Draft)
- Data Protection Pack: readiness/gtm/ca/data-protection-pack.md
- Security Pack: readiness/gtm/ca/SECURITY-PACK.md
- Demo Script: readiness/gtm/ca/DEMO-SCRIPT.md
- Sales Page: readiness/gtm/ca/SALES-PAGE.md
- Pricing: readiness/g-cloud/pricing/PRICING.md
- SBOM: readiness/sbom/public-sector-citizen-agent/
- Model card: readiness/compliance/model-cards/public-sector-citizen-agent.md

## Known gaps

- Voice out of this release [readiness/gtm/ca/DEMO-SCRIPT.md:222] [TO CONFIRM]
- Approved knowledge is PILOT SAMPLE ONLY — must be replaced with buyer-approved info [readiness/gtm/ca/DEMO-SCRIPT.md:227] [TO CONFIRM]
- No live production deployment [readiness/gtm/ca/SECURITY-PACK.md:5] [TO CONFIRM]
- AUTHZ/TENANT isolation NOT PROVED — single config/approved_knowledge.json, no tenant key [readiness/gtm/ca/SALES-PAGE.md:60] [TO CONFIRM]
- WCAG 2.2 AA claim status [readiness/gtm/ca/DEMO-SCRIPT.md:226] [TO CONFIRM]
- DPIA sign-off status [readiness/gtm/ca/dpia.md:85] [TO CONFIRM]
- G-Cloud listing status [readiness/gtm/ca/DEMO-SCRIPT.md:224] [TO CONFIRM]

## Version

v0.1.0 [readiness/gtm/ca/contract-terms.md:7]

## Pricing (DRAFT, council-decided, not a quote)

- Standard: £18,000 per annum [readiness/g-cloud/pricing/PRICING.md:20]
- Enterprise: £42,000 per annum [readiness/g-cloud/pricing/PRICING.md:21]

## Framework fit

- G-Cloud 15: closed to new suppliers until ~Feb 2028 [readiness/frameworks/FRAMEWORK-FIT.md:9]
- Below-threshold direct award: open (requires Cyber Essentials and insurance) [readiness/frameworks/FRAMEWORK-FIT.md:13]
- YPO/ESPO: open frameworks with product-dependent fit [readiness/frameworks/FRAMEWORK-FIT.md:11]
- CCS AI DPS: requires Cyber Essentials, employers' liability £5m, public liability £1m, professional indemnity £1m [readiness/frameworks/FRAMEWORK-FIT.md:12]
