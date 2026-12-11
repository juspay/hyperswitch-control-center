const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { spawnSync } = require("node:child_process");
const { test } = require("node:test");
const { runInNewContext } = require("node:vm");
const YAML = require("yaml");

const workflow = YAML.parse(
  fs.readFileSync(
    path.join(__dirname, "../workflows/playwright-test.yml"),
    "utf8",
  ),
);
const gate = workflow.jobs["playwright-gate"];

test("gate always runs and depends on all required jobs", () => {
  assert.equal(gate.if, "always()");
  assert.deepEqual(gate.needs, ["changes", "setup", "playwright-tests"]);
});

test("flaky visual suite does not block the gate", () => {
  assert.ok(!gate.needs.includes("visual-tests"));
});

test("build runs independently of the Recon filter; browser suites remain conditional", () => {
  assert.equal(workflow.jobs.setup.if, "${{ !cancelled() }}");
  assert.ok(
    workflow.jobs.setup.steps.some(
      (step) => step.run === "npm run build:test" && !step.if,
    ),
  );
  for (const job of ["playwright-tests", "visual-tests"]) {
    assert.ok(workflow.jobs[job].needs.includes("setup"));
    assert.ok(workflow.jobs[job].needs.includes("changes"));
    assert.ok(
      workflow.jobs[job].if.includes(
        "needs.changes.outputs.run-tests == 'true'",
      ),
    );
  }
});

test("partial manual runs cannot publish the required full-suite gate name", () => {
  const expression = gate.name.slice(3, -2).trim();
  for (const event of ["pull_request", "merge_group", "workflow_dispatch"]) {
    for (const shard of ["all", "1", "2", "3", "4"]) {
      const actual = runInNewContext(expression, {
        github: { event_name: event },
        inputs: { shard },
      });
      const partial = event === "workflow_dispatch" && shard !== "all";
      assert.equal(
        actual,
        partial ? "Playwright partial-run gate" : "Playwright gate",
      );
    }
  }
});

const cases = [
  ["normal success", "true", ["success", "success", "success"], true],
  ["Recon-only skip", "false", ["success", "success", "skipped"], true],
  ["unexpected shard skip", "true", ["success", "success", "skipped"], false],
  [
    "missing filter output",
    undefined,
    ["success", "skipped", "skipped"],
    false,
  ],
  [
    "invalid filter output",
    "invalid",
    ["success", "skipped", "skipped"],
    false,
  ],
  ["skipped filter", "false", ["skipped", "skipped", "skipped"], false],
  [
    "unexpected execution on Recon-only skip",
    "false",
    ["success", "success", "success"],
    false,
  ],
];
for (const result of ["skipped", "failure", "cancelled"]) {
  cases.push([
    `Recon-only build ${result}`,
    "false",
    ["success", result, "skipped"],
    false,
  ]);
}
for (const result of ["failure", "cancelled"]) {
  for (let index = 0; index < gate.needs.length; index++) {
    const results = ["success", "success", "success"];
    results[index] = result;
    cases.push([`${gate.needs[index]} ${result}`, "true", results, false]);
  }
}

for (const [name, runTests, results, passes] of cases) {
  test(name, () => {
    const needs = Object.fromEntries(
      gate.needs.map((job, index) => [
        job,
        { result: results[index], outputs: {} },
      ]),
    );
    needs.changes.outputs["run-tests"] = runTests;
    const child = spawnSync("python3", ["-c", gate.steps[0].run], {
      env: {
        ...process.env,
        NEEDS_JSON: JSON.stringify(needs),
      },
      encoding: "utf8",
    });
    assert.ifError(child.error);
    assert.equal(child.status === 0, passes, child.stdout + child.stderr);
  });
}
