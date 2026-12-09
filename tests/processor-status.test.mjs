import assert from "node:assert/strict";
import { test } from "node:test";
import {
  combineFlows,
  flowProcessorStatusItemToObjMapper,
} from "../src/ReconEngine/ReconEngineUtils.res.js";

const status = (processor_status, pending_entries = 0) => ({
  processor_status,
  pending_entries,
});

for (const linking of ["Running", "Stopped"]) {
  for (const flow of ["Running", "Stopped"]) {
    test(`Flows combines ${linking} linking and ${flow} flow processing`, () => {
      assert.deepEqual(combineFlows(status(linking, 10), status(flow, 5)), {
        processor_status:
          linking === "Running" && flow === "Running" ? "Running" : "Stopped",
        pending_entries: 15,
      });
    });
  }
}

for (const unavailable of [
  undefined,
  status("UnknownReconProcessorStatus", 5),
]) {
  test(`Flows is unavailable for ${JSON.stringify(unavailable)}`, () => {
    assert.equal(combineFlows(unavailable, status("Running", 10)), undefined);
    assert.equal(combineFlows(status("Running", 10), unavailable), undefined);
    assert.equal(combineFlows(unavailable, unavailable), undefined);
  });
}

test("Flows handles empty queues", () => {
  assert.deepEqual(combineFlows(status("Running"), status("Running")), {
    processor_status: "Running",
    pending_entries: 0,
  });
});

test("flow status maps the dedicated pending entry-link count", () => {
  assert.deepEqual(
    flowProcessorStatusItemToObjMapper({
      processor_status: "running",
      pending_entry_links: 7,
      pending_entries: 99,
    }),
    status("Running", 7),
  );
});
