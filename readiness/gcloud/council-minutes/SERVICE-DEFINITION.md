# Service Definition

**G-Cloud Service Definition for Chapelgate Council Minutes AI System**

## 1. Service Description

Chapelgate Council Minutes provides an AI-assisted meeting minutes drafting service for local councils. The service processes audio recordings of council meetings and generates draft minutes with evidence links to spoken content.

## 2. Service Model

- **Service Type:** Software as a Service (SaaS)
- **Deployment:** Cloud-hosted on UK-based infrastructure
- **Multi-tenancy:** Yes - each council is logically isolated

## 3. Core Features

- Audio recording upload and secure storage
- Speech-to-text transcription (multilingual transcriber HTTP sub-processor)
- Draft minute generation with AI assistance
- Officer review and classification interface
- Audit logging of all system access and modifications
- Export of approved minutes in DOCX/PDF formats

## 4. Technical Specifications

- **Language Support:** English primary, multilingual transcription available
- **Input Formats:** Audio (WAV, MP3, M4A), Agenda (optional text)
- **Output Formats:** Draft minutes (editable), approved minutes (DOCX/PDF)
- **Storage:** Encrypted at rest; host-controlled encryption keys
- **Processing:** Real-time transcription, batch processing for large recordings

## 5. G-Cloud Constraints

- UK-only data hosting required
- No US or third-country data transfers without explicit council consent
- Standard contractual clauses for any sub-processor engagement
- Encryption at rest is host-controlled; application-code verification pending

## 6. Supported Standards

- UK GDPR compliance
- Public sector procurement requirements
- Accessibility standards (WCAG 2.2 AA target)

**GAP:** Detailed technical architecture diagram and data flow mapping not documented.