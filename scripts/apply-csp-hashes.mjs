import fs from "node:fs";
import path from "node:path";
import { applyMetaCsp, collectInlineHashes } from "./csp-hash.mjs";

const root = path.resolve(process.argv[2] || "out");

function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full);
    else if (entry.isFile() && entry.name.endsWith(".html")) {
      const html = fs.readFileSync(full, "utf8");
      const hashes = collectInlineHashes(html);
      fs.writeFileSync(full, applyMetaCsp(html, hashes, "production"));
    }
  }
}

if (!fs.existsSync(root)) {
  throw new Error(`export missing at ${root}`);
}
walk(root);
console.log(`[apply-csp-hashes] hashed inline CSP on HTML under ${root}`);
