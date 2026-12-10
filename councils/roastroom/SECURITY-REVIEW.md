# Roastroom Security Review

## Scope
Install: /root/jobs-work/councils/roastroom/ (PERSONAS.md prompt pack + run.sh runner)

## Findings

### 1. Outbound network calls
- The only outbound call is to the local OmniRoute proxy at http://127.0.0.1:20128/v1/chat/completions.
- No telemetry, no analytics, no crash reporting, no external model provider calls, no dependency downloads at runtime.
- Uses OmniRoute `free-only` model only (no paid keys, no new accounts).

### 2. Secrets
- API key is read from OMNIROUTE_API_KEY environment variable at runtime — NOT written to any file.
- No keys, tokens, credentials, or secrets committed or stored in the repo.

### 3. Code surface
- PERSONAS.md is a static prompt pack (text only, no executable content).
- run.sh is pure bash + python3 standard library (urllib, json). No third-party packages installed.
- No shell injection (prompt content written to a temp file, passed via Python string; no `eval`/`shell=True`).
- No file writes beyond OUTDIR/ROASTROOM-VERDICT.md.
- No network calls except the single OmniRoute endpoint per round (3 rounds max).

### 4. Supply chain
- No npm/pip install step. No downloaded binaries. No npm packages used.
- REUSE: REA/context7/obscura MCP servers are already present in opencode.json but are not invoked by this council code.

## Verdict
PASS — no telemetry, no outbound calls except OmniRoute, no secrets stored, minimal attack surface.
