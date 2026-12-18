import assert from "node:assert/strict";
import { mkdtemp, mkdir, writeFile, rm } from "node:fs/promises";
import { tmpdir } from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";
import test from "node:test";
import { createStaticExportServer } from "./static-export-serve.mjs";

const ROOT = path.resolve(path.dirname(new URL(import.meta.url).pathname), "..");

function lin(channel) {
  const c = channel / 255;
  return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
}

function luminance(hex) {
  const h = hex.replace("#", "");
  const r = Number.parseInt(h.slice(0, 2), 16);
  const g = Number.parseInt(h.slice(2, 4), 16);
  const b = Number.parseInt(h.slice(4, 6), 16);
  return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b);
}

function contrast(a, b) {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
}

function cssVar(css, name) {
  const match = css.match(new RegExp(`${name}:\\s*(#[0-9A-Fa-f]{6})`));
  assert.ok(match, `missing ${name}`);
  return match[1];
}

test("MOSW-ZAP-CSP-01 production CSP drops script-src and style-src unsafe-inline", async () => {
  const mod = await import(
    pathToFileURL(path.join(ROOT, "src/lib/static-security-headers.ts")).href
  );
  const csp = mod.contentSecurityPolicy("production");
  assert.doesNotMatch(csp, /script-src[^;]*'unsafe-inline'/);
  assert.doesNotMatch(csp, /style-src[^;]*'unsafe-inline'/);
  assert.match(csp, /script-src 'self'/);
  assert.match(csp, /style-src 'self'/);
});

test("MOSW-ZAP-CSP-01 and XFO-01 served paths carry hashed CSP, DENY, frame-ancestors", async () => {
  const dir = await mkdtemp(path.join(tmpdir(), "mos-cso-"));
  try {
    await mkdir(path.join(dir, "_next", "static"), { recursive: true });
    await writeFile(
      path.join(dir, "index.html"),
      `<!doctype html><html><head><meta http-equiv="Content-Security-Policy" content="default-src 'self'"></head><body><script>window.__MOS__=1;</script><style>body{color:#0F172A}</style></body></html>`,
    );
    await writeFile(path.join(dir, "_next", "static", "chunk.js"), "window.chunk=1;\n");
    await writeFile(path.join(dir, "robots.txt"), "User-agent: *\n");
    const server = createStaticExportServer({ root: dir });
    await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
    const address = server.address();
    const port = typeof address === "object" && address ? address.port : 0;
    try {
      for (const urlPath of ["/", "/_next/static/chunk.js", "/robots.txt", "/release.json", "/_next/"]) {
        const res = await fetch(`http://127.0.0.1:${port}${urlPath}`);
        const csp = res.headers.get("content-security-policy") || "";
        assert.equal(res.headers.get("x-content-type-options"), "nosniff", urlPath);
        assert.equal(res.headers.get("x-frame-options"), "DENY", urlPath);
        assert.equal(res.headers.get("cross-origin-resource-policy"), "same-origin", urlPath);
        assert.match(csp, /frame-ancestors 'none'/, urlPath);
        assert.match(csp, /worker-src 'self'/, urlPath);
        assert.doesNotMatch(csp, /script-src[^;]*'unsafe-inline'/, urlPath);
        assert.doesNotMatch(csp, /style-src[^;]*'unsafe-inline'/, urlPath);
        assert.match(csp, /Content-Security-Policy|script-src 'self'/, urlPath);
        if (urlPath === "/") {
          assert.match(csp, /'sha256-[A-Za-z0-9+/=]+'/);
        }
      }
    } finally {
      await new Promise((resolve) => server.close(resolve));
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
});

test("MOSW-A11Y-CC-01 muted and decorative tokens meet WCAG 2.2 AA", async () => {
  const fs = await import("node:fs");
  const css = fs.readFileSync(path.join(ROOT, "src/app/globals.css"), "utf8");
  const muted = cssVar(css, "--color-muted");
  const paper = cssVar(css, "--color-paper");
  const surface = cssVar(css, "--color-surface");
  const warn = cssVar(css, "--color-warn");
  assert.ok(contrast(muted, paper) >= 4.5, `muted/paper ${contrast(muted, paper)}`);
  assert.ok(contrast(muted, surface) >= 4.5, `muted/surface ${contrast(muted, surface)}`);
  const preview = css.match(/\.feature-status-mark--preview\s*\{[^}]+\}/);
  assert.ok(preview, "preview mark rule");
  assert.match(preview[0], /var\(--color-warn\)|#[0-9A-Fa-f]{6}/);
  assert.ok(contrast(warn, surface) >= 3, `warn mark/surface ${contrast(warn, surface)}`);
});

test("MOSW-ZAP-SQL-01 revoke evidence is marketing copy, not SQL", async () => {
  const fs = await import("node:fs");
  const page = fs.readFileSync(path.join(ROOT, "src/app/integrations/page.tsx"), "utf8");
  const lines = page.split("\n");
  const idx = lines.findIndex((line) => line.includes("No connector access-revocation UI on this page today"));
  assert.ok(idx >= 0, "integrations copy missing");
  assert.doesNotMatch(page, /\bREVOKE\s+(SELECT|INSERT|UPDATE|DELETE|ALL)\b/i);
});
