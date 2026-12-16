import { createHash } from "node:crypto";
import { readFileSync, readdirSync, statSync } from "node:fs";
import { join, extname } from "node:path";

export interface CspHashes {
  scriptHashes: string[];
  styleHashes: string[];
}

function sha256Base64(content: string): string {
  return "'sha256-" + createHash("sha256").update(content, "utf8").digest("base64") + "'";
}

function extractInlineScripts(html: string): string[] {
  const scripts: string[] = [];
  const scriptRegex = /<script\b[^>]*>([\s\S]*?)<\/script>/gi;
  let match;
  while ((match = scriptRegex.exec(html)) !== null) {
    const attrs = match[0].slice(0, match[0].indexOf(">") + 1).toLowerCase();
    if (!attrs.includes("src=")) {
      scripts.push(match[1].trim());
    }
  }
  return scripts;
}

function extractInlineStyles(html: string): string[] {
  const styles: string[] = [];
  const styleRegex = /<style\b[^>]*>([\s\S]*?)<\/style>/gi;
  let match;
  while ((match = styleRegex.exec(html)) !== null) {
    styles.push(match[1].trim());
  }
  return styles;
}

function walk(dir: string, exts: string[], out: string[]): void {
  for (const entry of readdirSync(dir)) {
    const full = join(dir, entry);
    if (statSync(full).isDirectory()) {
      walk(full, exts, out);
    } else if (exts.includes(extname(full))) {
      out.push(full);
    }
  }
}

export function computeCspHashes(exportDir: string): CspHashes {
  const htmlFiles: string[] = [];
  walk(exportDir, [".html"], htmlFiles);
  const scriptHashes = new Set<string>();
  const styleHashes = new Set<string>();
  for (const file of htmlFiles) {
    const html = readFileSync(file, "utf8");
    for (const script of extractInlineScripts(html)) {
      if (script.length > 0) {
        scriptHashes.add(sha256Base64(script));
      }
    }
    for (const style of extractInlineStyles(html)) {
      if (style.length > 0) {
        styleHashes.add(sha256Base64(style));
      }
    }
  }
  return {
    scriptHashes: Array.from(scriptHashes).sort(),
    styleHashes: Array.from(styleHashes).sort(),
  };
}

export function formatCspWithHashes(
  baseCsp: string,
  scriptHashes: string[],
  styleHashes: string[]
): string {
  const directives = baseCsp.split("; ").map((d) => d.trim());
  const out: string[] = [];
  for (const directive of directives) {
    if (directive.startsWith("script-src")) {
      const parts = directive.split(/\s+/);
      const filtered = parts.filter((p) => p !== "'unsafe-inline'" && p !== "'unsafe-eval'");
      out.push([...filtered, ...scriptHashes].join(" "));
    } else if (directive.startsWith("style-src")) {
      const parts = directive.split(/\s+/);
      const filtered = parts.filter((p) => p !== "'unsafe-inline'");
      out.push([...filtered, ...styleHashes].join(" "));
    } else {
      out.push(directive);
    }
  }
  return out.join("; ");
}