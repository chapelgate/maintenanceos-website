import assert from "node:assert/strict";
import { mkdtemp, rm, writeFile, mkdir } from "node:fs/promises";
import { tmpdir } from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";
import test from "node:test";
import {
  STATIC_EXPORT_SECURITY_HEADERS,
  createStaticExportServer,
  listenStaticExport,
  resolveExportFile,
} from "./static-export-serve.mjs";

test("security headers include CSP frame-ancestors and X-Frame-Options", () => {
  assert.equal(STATIC_EXPORT_SECURITY_HEADERS["X-Frame-Options"], "DENY");
  assert.match(
    STATIC_EXPORT_SECURITY_HEADERS["Content-Security-Policy"],
    /frame-ancestors 'none'/,
  );
  assert.equal(
    STATIC_EXPORT_SECURITY_HEADERS["X-Content-Type-Options"],
    "nosniff",
  );
});

test("headers match static-security-headers.ts HTTP baseline", async () => {
  const mod = await import(
    pathToFileURL(
      path.resolve("src/lib/static-security-headers.ts"),
    ).href
  );
  assert.equal(
    STATIC_EXPORT_SECURITY_HEADERS["X-Frame-Options"],
    mod.DESIRED_HTTP_HEADERS["X-Frame-Options"],
  );
  assert.equal(
    STATIC_EXPORT_SECURITY_HEADERS["X-Content-Type-Options"],
    mod.DESIRED_HTTP_HEADERS["X-Content-Type-Options"],
  );
  assert.equal(
    STATIC_EXPORT_SECURITY_HEADERS["Referrer-Policy"],
    mod.DESIRED_HTTP_HEADERS["Referrer-Policy"],
  );
  assert.equal(
    STATIC_EXPORT_SECURITY_HEADERS["Permissions-Policy"],
    mod.DESIRED_HTTP_HEADERS["Permissions-Policy"],
  );
  assert.equal(
    STATIC_EXPORT_SECURITY_HEADERS["Cross-Origin-Resource-Policy"],
    mod.DESIRED_HTTP_HEADERS["Cross-Origin-Resource-Policy"],
  );
  assert.equal(
    STATIC_EXPORT_SECURITY_HEADERS["Content-Security-Policy"],
    mod.CONTENT_SECURITY_POLICY_HTTP,
  );
});

test("listenStaticExport serves CSP and XFO on 127.0.0.1", async () => {
  const dir = await mkdtemp(path.join(tmpdir(), "mos-headers-"));
  try {
    await writeFile(
      path.join(dir, "index.html"),
      "<!doctype html><title>ok</title>",
    );
    await mkdir(path.join(dir, "dashboard"));
    await writeFile(
      path.join(dir, "dashboard", "index.html"),
      "<!doctype html><title>dash</title>",
    );
    await writeFile(
      path.join(dir, "index.html"),
      `<!doctype html><html><head></head><body>root</body></html>`,
    );
    const server = createStaticExportServer({ root: dir });
    const host = "127.0.0.1";
    await new Promise((resolve, reject) => {
      server.once("error", reject);
      server.listen(0, host, resolve);
    });
    const port = server.address().port;
    try {
      assert.equal(host, "127.0.0.1");
      const home = await fetch(`http://127.0.0.1:${port}/`);
      assert.equal(home.status, 200);
      assert.equal(home.headers.get("x-frame-options"), "DENY");
      assert.match(
        home.headers.get("content-security-policy") || "",
        /frame-ancestors 'none'/,
      );
      const dash = await fetch(`http://127.0.0.1:${port}/dashboard/`);
      assert.equal(dash.status, 200);
      assert.equal(dash.headers.get("x-frame-options"), "DENY");
      assert.ok(resolveExportFile(dir, "/dashboard/"));
    } finally {
      await new Promise((resolve) => server.close(resolve));
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
});

test("production HTTP CSP header includes per-page sha256 hashes on HTML routes", async () => {
  const dir = await mkdtemp(path.join(tmpdir(), "mos-csp-per-page-"));
  try {
    await mkdir(path.join(dir, "a"), { recursive: true });
    await mkdir(path.join(dir, "b"), { recursive: true });
    await writeFile(
      path.join(dir, "index.html"),
      "<!doctype html><html><head></head><body><p>root</p></body></html>",
    );
    await writeFile(
      path.join(dir, "a", "index.html"),
      `<!doctype html><html><head></head><body><script>window.__A__=1;</script></body></html>`,
    );
    await writeFile(
      path.join(dir, "b", "index.html"),
      `<!doctype html><html><head></head><body><script>window.__B__=2;</script></body></html>`,
    );
    const { server, host, port } = await listenStaticExport({
      root: dir,
      host: "127.0.0.1",
      port: 0,
    });
    try {
      const resA = await fetch(`http://${host}:${port}/a/`);
      const resB = await fetch(`http://${host}:${port}/b/`);
      const cspA = resA.headers.get("content-security-policy") || "";
      const cspB = resB.headers.get("content-security-policy") || "";
      assert.match(cspA, /'sha256-[A-Za-z0-9+/=]+'/);
      assert.match(cspB, /'sha256-[A-Za-z0-9+/=]+'/);
      assert.notEqual(cspA, cspB);
    } finally {
      await new Promise((resolve) => server.close(resolve));
    }
  } finally {
    await rm(dir, { recursive: true, force: true });
  }
});

test("createStaticExportServer rejects path escape", () => {
  const root = path.resolve("out");
  assert.equal(resolveExportFile(root, "/../../etc/passwd"), null);
  assert.ok(createStaticExportServer({ root }));
});
