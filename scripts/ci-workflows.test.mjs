import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { createServer } from "node:net";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";

function freePort() {
  return new Promise((resolve, reject) => {
    const server = createServer();
    server.listen(0, "127.0.0.1", () => {
      const address = server.address();
      const port = typeof address === "object" && address ? address.port : 0;
      server.close(() => resolve(port));
    });
    server.on("error", reject);
  });
}

const root = new URL("..", import.meta.url);

async function workflow(name) {
  return readFile(new URL(`.github/workflows/${name}`, root), "utf8");
}

test("estate-gate caller stays on the same-repo workflow", async () => {
  const caller = await workflow("estate-gate.yml");
  assert.match(caller, /uses:\s+\.\/\.github\/workflows\/estate-gate-reusable\.yml\s*$/m);
  assert.doesNotMatch(caller, /agent-skills/);
  assert.doesNotMatch(caller, /^\s*run:/m);
  assert.doesNotMatch(caller, /^\s*secrets:/m);
  const reusable = await workflow("estate-gate-reusable.yml");
  assert.match(reusable, /workflow_call:/);
  assert.match(reusable, /runs-on:\s*\[self-hosted,\s*estate\]/);
  assert.match(reusable, /PR_BODY:\s*\$\{\{\s*github\.event\.pull_request\.body\s*\}\}/);
  assert.doesNotMatch(reusable, /run:.*\$\{\{\s*github\.event\.pull_request\.body/);
});

test("webkit and lighthouse do not download serve inside the ready wait", async () => {
  const webkit = await workflow("webkit-a11y.yml");
  const lighthouse = await workflow("lighthouse.yml");
  for (const text of [webkit, lighthouse]) {
    assert.match(text, /python3 -m http\.server 3000 --directory out --bind 127\.0\.0\.1/);
    assert.doesNotMatch(text, /npx .*serve/);
    assert.match(text, /exit 1/);
  }
  assert.match(lighthouse, /--throttling-method=provided/);
  assert.match(lighthouse, /lighthouse@13\.6\.0/);
  assert.doesNotMatch(lighthouse, /lighthouse@latest/);
  const tsconfig = JSON.parse(await readFile(new URL("tsconfig.json", root), "utf8"));
  assert.ok(tsconfig.exclude.includes("playwright-webkit-a11y.config.ts"));
});

test("python static server answers a trailing-slash page", async () => {
  const dir = await mkdtemp(join(tmpdir(), "mos-serve-"));
  const port = await freePort();
  await writeFile(join(dir, "index.html"), "<!doctype html><title>ok</title>");
  const child = spawn(
    "python3",
    ["-m", "http.server", String(port), "--directory", dir, "--bind", "127.0.0.1"],
    { stdio: "ignore" },
  );
  try {
    let body = "";
    for (let i = 0; i < 20; i++) {
      try {
        const res = await fetch(`http://127.0.0.1:${port}/`);
        body = await res.text();
        if (res.ok) break;
      } catch {
        await new Promise((r) => setTimeout(r, 100));
      }
    }
    assert.match(body, /ok/);
  } finally {
    child.kill("SIGTERM");
    await rm(dir, { recursive: true, force: true });
  }
});
