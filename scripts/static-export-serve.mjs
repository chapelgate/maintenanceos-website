#!/usr/bin/env node
/**
 * Local/RC static export server that applies DESIRED_HTTP_HEADERS +
 * Content-Security-Policy (with frame-ancestors). DigitalOcean App Platform
 * static hosting cannot emit these; use this for ZAP/RC instead of
 * `python3 -m http.server`. Binds 127.0.0.1 only.
 *
 *   npm start
 *   node scripts/static-export-serve.mjs --port 4173
 */
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { pathToFileURL } from "node:url";

export const DEFAULT_HOST = "127.0.0.1";
export const DEFAULT_PORT = 4173;
export const DEFAULT_ROOT = path.resolve("out");

/** Mirrors src/lib/static-security-headers.ts DESIRED_HTTP_HEADERS + HTTP CSP. */
export const STATIC_EXPORT_SECURITY_HEADERS = {
  "X-Content-Type-Options": "nosniff",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "X-Frame-Options": "DENY",
  "Permissions-Policy":
    "camera=(), microphone=(), geolocation=(), payment=()",
  "Content-Security-Policy": [
    "default-src 'self'",
    "script-src 'self' 'unsafe-inline'",
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' data:",
    "media-src 'self'",
    "font-src 'self'",
    "connect-src 'self' https: http://127.0.0.1:* http://localhost:*",
    "form-action 'self' https:",
    "base-uri 'self'",
    "frame-src 'none'",
    "object-src 'none'",
    "frame-ancestors 'none'",
  ].join("; "),
};

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "text/javascript; charset=utf-8",
  ".mjs": "text/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".svg": "image/svg+xml",
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".webp": "image/webp",
  ".ico": "image/x-icon",
  ".woff": "font/woff",
  ".woff2": "font/woff2",
  ".txt": "text/plain; charset=utf-8",
  ".xml": "application/xml; charset=utf-8",
  ".mp4": "video/mp4",
  ".vtt": "text/vtt; charset=utf-8",
  ".map": "application/json; charset=utf-8",
};

export function resolveExportFile(root, urlPath) {
  const clean = decodeURIComponent((urlPath || "/").split("?")[0]).replace(
    /^\/+/, "",
  );
  if (!clean) return path.join(root, "index.html");
  const direct = path.join(root, clean);
  const resolved = path.resolve(direct);
  if (!resolved.startsWith(path.resolve(root) + path.sep) && resolved !== path.resolve(root)) {
    return null;
  }
  if (fs.existsSync(resolved) && fs.statSync(resolved).isFile()) return resolved;
  const asIndex = path.join(resolved, "index.html");
  if (fs.existsSync(asIndex) && fs.statSync(asIndex).isFile()) return asIndex;
  if (!path.extname(resolved) && fs.existsSync(resolved + ".html")) {
    return resolved + ".html";
  }
  return null;
}

export function contentTypeFor(filePath) {
  return MIME[path.extname(filePath).toLowerCase()] || "application/octet-stream";
}

export function createStaticExportServer(options = {}) {
  const root = path.resolve(options.root || DEFAULT_ROOT);
  const server = http.createServer((req, res) => {
    const pathname = new URL(req.url || "/", "http://127.0.0.1").pathname;
    const file = resolveExportFile(root, pathname);
    if (!file) {
      const notFound = path.join(root, "404.html");
      const body = fs.existsSync(notFound)
        ? fs.readFileSync(notFound)
        : Buffer.from("not found");
      res.writeHead(404, {
        "content-type": "text/html; charset=utf-8",
        "cache-control": "no-store",
        ...STATIC_EXPORT_SECURITY_HEADERS,
      });
      res.end(body);
      return;
    }
    res.writeHead(200, {
      "content-type": contentTypeFor(file),
      "cache-control": "no-store",
      ...STATIC_EXPORT_SECURITY_HEADERS,
    });
    res.end(fs.readFileSync(file));
  });
  return server;
}

export function listenStaticExport(options = {}) {
  const host = options.host || DEFAULT_HOST;
  const portRaw = options.port ?? process.env.PORT ?? DEFAULT_PORT;
  const port = Number(portRaw);
  const root = path.resolve(options.root || DEFAULT_ROOT);
  if (!fs.existsSync(path.join(root, "index.html"))) {
    throw new Error(`static export missing at ${root} (run npm run build)`);
  }
  const server = createStaticExportServer({ root });
  return new Promise((resolve, reject) => {
    server.once("error", reject);
    server.listen(port, host, () => {
      const address = server.address();
      const bound =
        address && typeof address === "object" ? address.port : port;
      console.log(`[static-export-serve] http://${host}:${bound}/ (root=${root})`);
      resolve({ server, host, port: bound, root });
    });
  });
}

function parseArgs(argv) {
  const out = { port: DEFAULT_PORT, host: DEFAULT_HOST, root: DEFAULT_ROOT };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--port" || a === "-p") out.port = Number(argv[++i]);
    else if (a === "--host" || a === "-H") out.host = argv[++i];
    else if (a === "--root") out.root = argv[++i];
  }
  return out;
}

const isMain =
  process.argv[1] &&
  import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href;

if (isMain) {
  const opts = parseArgs(process.argv.slice(2));
  listenStaticExport(opts).catch((err) => {
    console.error(err);
    process.exit(1);
  });
}
