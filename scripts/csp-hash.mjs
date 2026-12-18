import crypto from "node:crypto";

export function cspSha256(source) {
  return `'sha256-${crypto.createHash("sha256").update(source, "utf8").digest("base64")}'`;
}

export function collectInlineHashes(html) {
  const scriptHashes = [];
  const styleHashes = [];
  for (const match of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)) {
    if (/\bsrc\s*=/.test(match[1])) continue;
    scriptHashes.push(cspSha256(match[2]));
  }
  for (const match of html.matchAll(/<style\b([^>]*)>([\s\S]*?)<\/style>/gi)) {
    styleHashes.push(cspSha256(match[2]));
  }
  return {
    scriptHashes: [...new Set(scriptHashes)],
    styleHashes: [...new Set(styleHashes)],
  };
}

export function contentSecurityPolicyHttp(hashes = { scriptHashes: [], styleHashes: [] }, nodeEnv = "production") {
  const isDev = nodeEnv === "development";
  const scriptSrc = [
    "'self'",
    ...(isDev ? ["'unsafe-inline'", "'unsafe-eval'"] : hashes.scriptHashes),
  ].join(" ");
  const styleSrc = ["'self'", ...(isDev ? ["'unsafe-inline'"] : hashes.styleHashes)].join(" ");
  const connectSrc = isDev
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
    "frame-ancestors 'none'",
  ].join("; ");
}

export function contentSecurityPolicyMeta(hashes = { scriptHashes: [], styleHashes: [] }, nodeEnv = "production") {
  return contentSecurityPolicyHttp(hashes, nodeEnv).replace(/; frame-ancestors 'none'$/, "");
}

export function applyMetaCsp(html, hashes, nodeEnv = "production") {
  const meta = contentSecurityPolicyMeta(hashes, nodeEnv);
  const tag = `<meta http-equiv="Content-Security-Policy" content="${meta}">`;
  if (/<meta[^>]*http-equiv=["']Content-Security-Policy["'][^>]*>/i.test(html)) {
    return html.replace(/<meta[^>]*http-equiv=["']Content-Security-Policy["'][^>]*>/i, tag);
  }
  return html.replace(/<head([^>]*)>/i, `<head$1>${tag}`);
}
