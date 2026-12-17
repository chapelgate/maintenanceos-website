import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";
import {
  scanFile,
  scanTextForClaims,
  walkMarketingFiles,
} from "./live-banned-claims-lib.mjs";

const ROOT = path.join(path.dirname(fileURLToPath(import.meta.url)), "..");

const HIT_SOURCES = [
  "src/content/blog/uk-maintenance-regulations-what-property-teams-need-to-know.mdx",
  "src/content/blog/uk-property-maintenance-software-landscape-2026.mdx",
  "src/content/blog/why-safety-latches-matter-in-ai-receptionists.mdx",
  "src/content/compare/answerconnect.mdx",
  "src/content/compare/fasthosts.mdx",
  "src/content/compare/phena.mdx",
  "src/app/terms/page.tsx",
];

test("live acceptance HIT source files pass banned-claims scan", () => {
  const allHits = [];
  for (const rel of HIT_SOURCES) {
    const full = path.join(ROOT, rel);
    const hits = scanFile(full);
    for (const h of hits) {
      allHits.push({ rel, ...h });
    }
  }
  assert.equal(
    allHits.length,
    0,
    `unexpected banned claims: ${JSON.stringify(allHits, null, 2)}`,
  );
});

test("marketing corpus scan has no banned OUR claims", () => {
  const files = walkMarketingFiles(ROOT);
  const bad = [];
  for (const file of files) {
    if (file.includes("/fixtures/")) continue;
    for (const h of scanFile(file)) {
      bad.push({ file: path.relative(ROOT, file), ...h });
    }
  }
  assert.equal(bad.length, 0, `banned claims in corpus: ${JSON.stringify(bad.slice(0, 8), null, 2)}`);
});

test("seeded bad WorkSmartOS price claim is detected", () => {
  const seed =
    "WorkSmartOS Starter is available now at £29 per month with instant checkout.";
  const hits = scanTextForClaims(seed);
  assert.ok(
    hits.some((h) => h.label === "published price"),
    `expected published price hit, got ${JSON.stringify(hits)}`,
  );
});

test("seed file fixture fails scan when present", () => {
  const fixture = path.join(ROOT, "fixtures/live-banned-claims/bad-seed.mdx");
  assert.ok(fs.existsSync(fixture), "bad-seed fixture must exist");
  const hits = scanFile(fixture);
  assert.ok(hits.length > 0, "seed fixture must trigger at least one banned claim");
});

const WSO_HIT_FIXTURES = [
  {
    file: "fixtures/live-banned-claims/hit-01-regulations-published-price.mdx",
    label: "published price",
  },
  {
    file: "fixtures/live-banned-claims/hit-02-landscape-published-price.mdx",
    label: "published price",
  },
  {
    file: "fixtures/live-banned-claims/hit-03-safety-latches-published-price.mdx",
    label: "published price",
  },
  {
    file: "fixtures/live-banned-claims/hit-04-answerconnect-testimonial.mdx",
    label: "testimonial/metric",
  },
  {
    file: "fixtures/live-banned-claims/hit-05-fasthosts-iso.mdx",
    label: "iso certified",
  },
  {
    file: "fixtures/live-banned-claims/hit-06-fasthosts-published-price.mdx",
    label: "published price",
  },
  {
    file: "fixtures/live-banned-claims/hit-07-phena-published-price.mdx",
    label: "published price",
  },
  {
    file: "fixtures/live-banned-claims/hit-08-terms-published-price.mdx",
    label: "published price",
  },
];

for (const { file, label } of WSO_HIT_FIXTURES) {
  test(`WSO HIT fixture flags ${label}: ${path.basename(file)}`, () => {
    const full = path.join(ROOT, file);
    assert.ok(fs.existsSync(full), `missing fixture ${file}`);
    const hits = scanFile(full);
    assert.ok(
      hits.some((h) => h.label === label),
      `expected ${label} hit in ${file}, got ${JSON.stringify(hits)}`,
    );
  });
}

test("plain competitor names on their own are not flagged", () => {
  for (const name of ["Fasthosts", "Phena", "AnswerConnect", "Fixflo"]) {
    assert.equal(
      scanTextForClaims(name).length,
      0,
      `competitor name alone should not hit: ${name}`,
    );
  }
});