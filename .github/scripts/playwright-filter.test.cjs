const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { spawnSync } = require("node:child_process");
const { test } = require("node:test");
const YAML = require("yaml");

const workflow = YAML.parse(
  fs.readFileSync(
    path.join(__dirname, "../workflows/playwright-test.yml"),
    "utf8",
  ),
);
const script = workflow.jobs.changes.steps.find(
  (step) => step.id === "filter",
).run;

function fixture(t) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "playwright-filter-"));
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }));
  const repo = path.join(dir, "repo");
  fs.mkdirSync(repo);
  function git(...args) {
    const result = spawnSync("git", args, { cwd: repo, encoding: "utf8" });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stderr);
    return result.stdout.trim();
  }
  function write(file, content) {
    const target = path.join(repo, file);
    fs.mkdirSync(path.dirname(target), { recursive: true });
    fs.writeFileSync(target, content);
  }
  function commit() {
    git("add", ".");
    git("commit", "-qm", "fixture");
    return git("rev-parse", "HEAD");
  }
  function filter(event, base, head) {
    const output = path.join(dir, "output");
    fs.writeFileSync(output, "");
    const result = spawnSync("bash", ["-e", "-o", "pipefail", "-c", script], {
      cwd: repo,
      encoding: "utf8",
      env: {
        ...process.env,
        EVENT_NAME: event,
        BASE_SHA: base,
        HEAD_SHA: head,
        GITHUB_OUTPUT: output,
        GITHUB_STEP_SUMMARY: path.join(dir, "summary"),
      },
    });
    assert.ifError(result.error);
    return {
      status: result.status,
      output: fs.readFileSync(output, "utf8").trim(),
    };
  }
  git("init", "-q");
  git("config", "user.name", "Filter test");
  git("config", "user.email", "filter-test@example.com");
  write("src/ReconEngine/screen.res", "recon base");
  write("src/screens/customer.res", "customer base");
  const base = commit();
  return { git, write, commit, filter, base };
}

const scenarios = [
  [
    "Recon-only change",
    false,
    (f) => f.write("src/ReconEngine/screen.res", "changed"),
  ],
  [
    "outside change",
    true,
    (f) => f.write("src/screens/customer.res", "changed"),
  ],
  [
    "mixed changes",
    true,
    (f) => {
      f.write("src/ReconEngine/screen.res", "changed");
      f.write("src/screens/customer.res", "changed");
    },
  ],
  [
    "Recon-only deletion",
    false,
    (f) => f.git("rm", "src/ReconEngine/screen.res"),
  ],
  ["outside deletion", true, (f) => f.git("rm", "src/screens/customer.res")],
  [
    "move into Recon",
    true,
    (f) => f.git("mv", "src/screens/customer.res", "src/ReconEngine/moved.res"),
  ],
  [
    "move out of Recon",
    true,
    (f) => f.git("mv", "src/ReconEngine/screen.res", "src/screens/moved.res"),
  ],
  [
    "outside filename with newline",
    true,
    (f) => f.write("src/screens/odd\nname.res", "changed"),
  ],
  [
    "similar directory prefix",
    true,
    (f) => f.write("src/ReconEngineOther/screen.res", "changed"),
  ],
];
for (const event of ["pull_request", "merge_group"]) {
  for (const [name, expected, change] of scenarios) {
    test(`${event}: ${name}`, (t) => {
      const f = fixture(t);
      change(f);
      assert.deepEqual(f.filter(event, f.base, f.commit()), {
        status: 0,
        output: `run-tests=${expected}`,
      });
    });
  }
}

test("PR comparison excludes unrelated changes added to the base branch", (t) => {
  const f = fixture(t);
  f.write("src/ReconEngine/screen.res", "PR change");
  const head = f.commit();
  f.git("checkout", "--detach", f.base);
  f.write("src/screens/customer.res", "base branch change");
  const advancedBase = f.commit();
  assert.deepEqual(f.filter("pull_request", advancedBase, head), {
    status: 0,
    output: "run-tests=false",
  });
});

test("merge group includes changes from every queued PR", (t) => {
  const f = fixture(t);
  f.write("src/screens/customer.res", "first PR");
  f.commit();
  f.write("src/ReconEngine/screen.res", "second PR");
  assert.deepEqual(f.filter("merge_group", f.base, f.commit()), {
    status: 0,
    output: "run-tests=true",
  });
});

test("manual dispatch always runs tests without needing diff SHAs", (t) => {
  const f = fixture(t);
  assert.deepEqual(f.filter("workflow_dispatch", "", ""), {
    status: 0,
    output: "run-tests=true",
  });
});

test("failed diff does not emit a successful skip", (t) => {
  const f = fixture(t);
  const result = f.filter("merge_group", "invalid-sha", f.base);
  assert.notEqual(result.status, 0);
  assert.equal(result.output, "");
});
