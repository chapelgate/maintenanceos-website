#!/usr/bin/env node
/**
 * Verifier for CSO 6bbe findings disposition (H1/M1/M2/S1/M3).
 * Prints pass=N fail=0 for done-gate RESULT citation.
 */
import assert from "node:assert/strict";
import { readFileSync, existsSync } from "node:fs";
import { spawnSync } from "node:child_process";
import path from "node:path";
import { STATIC_EXPORT_SECURITY_HEADERS } from "./static-export-serve.mjs";

const root = process.cwd();
let pass = 0;
let fail = 0;

function check(name, fn) {
  try {
    fn();
    pass += 1;
    console.log(`PASS ${name}`);
  } catch (err) {
    fail += 1;
    console.error(`FAIL ${name}: ${err.message}`);
  }
}

check("H1 package.json overrides.cross-spawn >= 7.1.1", () => {
  const pkg = JSON.parse(readFileSync(path.join(root, "package.json"), "utf8"));
  const v = pkg.overrides && pkg.overrides["cross-spawn"];
  assert.ok(v, "missing overrides.cross-spawn");
  const m = String(v).match(/^(\d+)\.(\d+)\.(\d+)/);
  assert.ok(m, `unparseable cross-spawn ${v}`);
  const [maj, min, pat] = m.slice(1).map(Number);
  assert.ok(
    maj > 7 || (maj === 7 && (min > 1 || (min === 1 && pat >= 1))),
    `cross-spawn ${v} still in advisory range`,
  );
});

check("H1 npm audit high=0", () => {
  const r = spawnSync("npm", ["audit", "--json"], {
    encoding: "utf8",
    cwd: root,
    maxBuffer: 10 * 1024 * 1024,
  });
  const raw = r.stdout || "";
  const start = raw.indexOf("{");
  assert.ok(start >= 0, "no json from npm audit");
  const data = JSON.parse(raw.slice(start));
  const v = data.metadata?.vulnerabilities || {};
  assert.equal(v.high ?? -1, 0, `high=${v.high}`);
  assert.equal(v.critical ?? -1, 0, `critical=${v.critical}`);
});

check("S1 nosemgrep on create-partial-scan-browser.mjs", () => {
  const src = readFileSync(
    path.join(root, "scripts/create-partial-scan-browser.mjs"),
    "utf8",
  );
  assert.match(
    src,
    /fetch\(`\$\{origin\}\/create\/`\); \/\/ nosemgrep: typescript\.react\.security\.react-insecure-request/,
  );
});

check("M1/M2 start uses static-export-serve", () => {
  const pkg = JSON.parse(readFileSync(path.join(root, "package.json"), "utf8"));
  assert.match(pkg.scripts.start, /static-export-serve\.mjs/);
  assert.ok(existsSync(path.join(root, "scripts/static-export-serve.mjs")));
  assert.match(
    STATIC_EXPORT_SECURITY_HEADERS["Content-Security-Policy"],
    /frame-ancestors 'none'/,
  );
  assert.equal(STATIC_EXPORT_SECURITY_HEADERS["X-Frame-Options"], "DENY");
});

check("M3 integrations copy is marketing FP not SQL", () => {
  const page = readFileSync(
    path.join(root, "src/app/integrations/page.tsx"),
    "utf8",
  );
  assert.match(page, /No revoke control on this page today/);
  assert.doesNotMatch(page, /\bSELECT\b|\bINSERT\b|\bDROP TABLE\b/i);
});

console.log(`pass=${pass} fail=${fail}`);
process.exit(fail === 0 ? 0 : 1);
