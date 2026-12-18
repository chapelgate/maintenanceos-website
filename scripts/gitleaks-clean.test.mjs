import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { existsSync, readFileSync, rmSync } from "node:fs";
import path from "node:path";
import test from "node:test";

const ROOT = path.resolve(path.dirname(new URL(import.meta.url).pathname), "..");
const REPORT = path.join(ROOT, ".gitleaks-report.json");
const MOSW_STATIC_SCOPE = [
  path.join(ROOT, "packages/provisioning-gateway"),
  path.join(ROOT, "packages/onboarding-ingest"),
];

test("MOSW-STATIC-01 gitleaks reports no findings on HEAD", () => {
  const findings = [];
  for (const scope of MOSW_STATIC_SCOPE) {
    if (existsSync(REPORT)) rmSync(REPORT);
    const run = spawnSync(
      "gitleaks",
      [
        "detect",
        "--source",
        scope,
        "--no-git",
        "--redact",
        "--report-path",
        REPORT,
        "--report-format",
        "json",
      ],
      { encoding: "utf8", cwd: ROOT, maxBuffer: 20 * 1024 * 1024 },
    );
    assert.equal(run.status, 0, run.stderr || run.stdout || `gitleaks failed: ${scope}`);
    const raw = existsSync(REPORT) ? readFileSync(REPORT, "utf8").trim() : "[]";
    if (raw) findings.push(...JSON.parse(raw));
  }
  assert.equal(findings.length, 0, `gitleaks findings: ${findings.length}`);
});
