import fs from "node:fs";
import path from "node:path";

export const ALLOWLIST = [
  "not yet on G-Cloud",
  "No G-Cloud presence",
  "No Cyber Essentials certificate today",
  "Cyber Essentials (IASME) is in preparation",
  "Cyber Essentials preparation",
  "Cyber Essentials Plus is not started",
  "No client testimonials",
  "We do not publish client testimonials",
];

export const RULES = [
  [
    "modern.gov/cmis",
    /(?:modern\.?gov|cmis).{0,48}(?:export|integrat|bolt|connect)|(?:export|integrat|bolt|connect).{0,48}(?:modern\.?gov|cmis)/i,
  ],
  [
    "bilingual/csv register export",
    /bilingual.{0,24}(?:welsh|english).{0,24}export|(?:welsh\/?english|english\/?welsh).{0,24}export|csv.{0,24}register.{0,24}export|register.{0,24}csv.{0,24}export/i,
  ],
  [
    "cyber essentials held/certified",
    /\bcyber essentials(?:\s+plus)?\s+(?:certified|accredited|achieved|held|awarded)\b|\b(?:certified|accredited|held)\s+(?:for\s+)?cyber essentials/i,
  ],
  [
    "g-cloud listed",
    /\b(?:listed on|available on|we are on|now on)\s+(?:g-?cloud|find a tender)\b|\bon g-?cloud\b(?!\s+or find a tender\.)/i,
  ],
  [
    "iso certified",
    /\biso\s*27001\b.{0,40}\b(?:certified|accredited|achieved)\b|\b(?:certified|accredited)\s+(?:for\s+)?iso\s*27001\b|\btier\s*iv\b.{0,20}\b(?:certified|accredited)\b/i,
  ],
  [
    "published price",
    /£\s*\d+(?:[.,]\d+)?(?:\s*\/\s*(?:mo|month|year|yr))?|\b(?:from|only)\s+£\s*\d+/i,
  ],
  [
    "testimonial/metric",
    /\btrusted by\b|\bclient testimonials\b|\bcustomer story\b|\bsaved\s+\d+\s*(?:hours?|%|percent)\b|\b\d+\s*(?:hours?|%|percent)\s+(?:saved|reduction)\b/i,
  ],
  [
    "unread minutes trust",
    /minutes?.{0,40}trusted.{0,30}unread|trust.{0,20}minutes?.{0,20}without reading|autonomous.{0,30}classif.{0,30}confidential/i,
  ],
];

const COMPETITOR_LINE =
  /^\s*-\s*\*\*(?:AnswerConnect|Phena|Fasthosts|Fixflo|Dialzara|Goodcall|Moneypenny|Rosie|Vinny|Arthur\s+Online)/i;

function scrubAllowlist(text) {
  let cleaned = text;
  for (const phrase of [...ALLOWLIST].sort((a, b) => b.length - a.length)) {
    cleaned = cleaned.replace(new RegExp(phrase.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"), "gi"), " ");
  }
  return cleaned;
}

export function stripFrontmatter(text) {
  if (!text.startsWith("---")) return text;
  const end = text.indexOf("\n---", 3);
  if (end === -1) return text;
  return text.slice(end + 4);
}

export function lineIsThirdPartyOrLegalExempt(line, filePath = "") {
  const t = line.trim();
  if (!t) return true;
  if (/\(source:/i.test(t)) return true;
  if (COMPETITOR_LINE.test(t)) return true;
  if (/^\s*-\s*\*\*(?:Fasthosts|Phena|AnswerConnect|Fixflo|Dialzara|Goodcall|Moneypenny|Rosie)\b/i.test(t))
    return true;
  if (/^\s*-\s*(?:Starter|Professional|Scale|Enterprise)(?:\s*\([^)]*\))?:/i.test(t) && /£/.test(t))
    return true;
  if (/^\|/.test(t) && /\bNot published \(pre-launch/i.test(t)) return true;
  if (/\b(?:penalt|penalty|statutory|service charge|exceed £|limited to £|capped at £|financial penalty)\b/i.test(t))
    return true;
  if (/\b(?:threshold|default)\b/i.test(t) && /£\s*\d/.test(t)) return true;
  if (/\*\*Penalties\*\*/i.test(t)) return true;
  if (filePath.includes("/compare/") && /^claims:/i.test(t)) return true;
  return false;
}

export function scanTextForClaims(text, filePath = "") {
  const scrubbed = scrubAllowlist(stripFrontmatter(text));
  const hits = [];
  const lines = scrubbed.split(/\r?\n/);
  for (const line of lines) {
    if (lineIsThirdPartyOrLegalExempt(line, filePath)) continue;
    for (const [label, pattern] of RULES) {
      const m = line.match(pattern);
      if (m) {
        hits.push({ label, snippet: m[0].slice(0, 120), line: line.trim().slice(0, 200) });
      }
    }
  }
  return hits;
}

export function walkMarketingFiles(root) {
  const dirs = [
    path.join(root, "src/content"),
    path.join(root, "src/app"),
    path.join(root, "src/config"),
  ];
  const files = [];
  function walk(dir) {
    if (!fs.existsSync(dir)) return;
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) walk(full);
      else if (/\.(mdx?|tsx?)$/.test(entry.name)) files.push(full);
    }
  }
  for (const d of dirs) walk(d);
  return files.sort();
}

export function scanFile(filePath) {
  const text = fs.readFileSync(filePath, "utf8");
  return scanTextForClaims(text, filePath).map((h) => ({ ...h, file: filePath }));
}
