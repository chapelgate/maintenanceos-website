/**
 * Claims-safe static security baseline for DigitalOcean App Platform export.
 *
 * App Platform static (`out/` from `npm run build`) has no custom response-header
 * field in the app spec (CORS / inbound `secure_header` only). `next.config`
 * `headers()` is incompatible with `output: "export"`. `public/_headers` is a
 * Netlify/Cloudflare Pages file and would be published as a download, not applied.
 *
 * Browsers honor CSP (`<meta http-equiv>`) and Referrer-Policy (`<meta name="referrer">`)
 * from the exported HTML. X-Frame-Options, frame-ancestors, X-Content-Type-Options,
 * and Permissions-Policy require HTTP response headers this host cannot set.
 *
 * Operator note: docs/security/static-security-baseline.md
 */

export const REFERRER_POLICY = "strict-origin-when-cross-origin" as const;

/** Desired HTTP response headers. App Platform static cannot emit them; local/RC `npm start` (`scripts/static-export-serve.mjs`) does. */
export const DESIRED_HTTP_HEADERS = {
  "X-Content-Type-Options": "nosniff",
  "Referrer-Policy": REFERRER_POLICY,
  "X-Frame-Options": "DENY",
  "Permissions-Policy":
    "camera=(), microphone=(), geolocation=(), payment=()",
  "Cross-Origin-Resource-Policy": "same-origin",
} as const;

type CspEnv = string | undefined;

export type CspHashes = {
  scriptHashes?: readonly string[];
  styleHashes?: readonly string[];
};

function isDevelopment(nodeEnv: CspEnv): boolean {
  return nodeEnv === "development";
}

function quotedHashes(hashes: readonly string[] | undefined): string {
  return (hashes ?? []).filter(Boolean).join(" ");
}

/**
 * Enforcing CSP for the static funnel.
 * Production uses `'self'` plus SHA-256 hashes of inline scripts/styles
 * (applied after export by scripts/apply-csp-hashes.mjs). Development keeps
 * `'unsafe-inline'` / `'unsafe-eval'` for next dev. `https:` connect/form
 * covers hosted companions and NEXT_PUBLIC_FORM_ENDPOINT without pinning hosts.
 * Loopback is for local e2e only. `frame-ancestors` is omitted here — it is
 * ignored in meta CSP and belongs on DESIRED_HTTP_HEADERS / HTTP_CSP.
 */
export function contentSecurityPolicy(
  nodeEnv: CspEnv = process.env.NODE_ENV,
  hashes: CspHashes = {},
): string {
  const scriptHashes = quotedHashes(hashes.scriptHashes);
  const styleHashes = quotedHashes(hashes.styleHashes);
  const scriptSrc = isDevelopment(nodeEnv)
    ? "'self' 'unsafe-inline' 'unsafe-eval'"
    : ["'self'", scriptHashes].filter(Boolean).join(" ");
  const styleSrc = isDevelopment(nodeEnv)
    ? "'self' 'unsafe-inline'"
    : ["'self'", styleHashes].filter(Boolean).join(" ");
  const connectSrc = isDevelopment(nodeEnv)
    ? "'self' https: http://127.0.0.1:* http://localhost:* ws: wss:"
    : "'self' https: http://127.0.0.1:* http://localhost:*";

  return [
    "default-src 'self'",
    `script-src ${scriptSrc}`,
    `style-src ${styleSrc}`,
    "img-src 'self' data:",
    "media-src 'self'",
    "font-src 'self'",
    `connect-src ${connectSrc}`,
    "form-action 'self' https:",
    "base-uri 'self'",
    "frame-src 'none'",
    "object-src 'none'",
    "worker-src 'self'",
    "manifest-src 'self'",
  ].join("; ");
}

/** Production policy used in the static export and operator docs. */
export const CONTENT_SECURITY_POLICY = contentSecurityPolicy("production");

/**
 * HTTP-header CSP if a future host can set response headers.
 * Adds frame-ancestors (ignored in HTML meta).
 */
export const CONTENT_SECURITY_POLICY_HTTP = `${CONTENT_SECURITY_POLICY}; frame-ancestors 'none'`;
