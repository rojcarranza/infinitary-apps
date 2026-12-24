// Reads the run's own files: the two timed phases and every native update row.
import { readFileSync } from "node:fs";
import { join } from "node:path";
// Minutes the new way spends outside packaging and signing beyond the old way:
// all five uploads now start after the last signing, where the old way uploaded
// a copy while it built the next. Estimated from a release run's log, rounded
// up; this run submits nothing to Apple, so it cannot measure them.
const LONGER_TAIL = 20;
const read = (folder, name) => readFileSync(join(process.env.RUNNER_TEMP, folder, name), "utf8");
const minutes = (name) => Number(read("installer-build-evidence", name)) / 60;
const [before, after] = [minutes("old-seconds"), minutes("new-seconds")];
const saved = before - after - LONGER_TAIL;
console.log(
  `Packaging and signing: old way ${before.toFixed(1)} min, new way ${after.toFixed(1)} min, ${(before - after).toFixed(1)} min less\n` +
    `Whole step: ${saved.toFixed(1)} min saved, after ${LONGER_TAIL} min for the later uploads; it needs 15`,
);
const rows = read("installer-evidence", "observed.jsonl").trim().split("\n").map((line) => JSON.parse(line).check);
// The checks run in order and stop at the first failure, so the last native row needs every one before it.
const last = rows.indexOf("Read-only disk image");
const failed = rows.indexOf("Verification failure");
const native = last >= 0 && (failed < 0 || failed > last);
console.log(`Native rows:\n${rows.slice(0, last + 1).join("\n")}\nNative update checks ${native ? "passed" : "did not all pass"}; after them: ${rows.slice(last + 1).join(", ")}`);
if (!native || !(saved >= 15)) process.exit(1);
