# Bun 1.3.0 Snapshot Bug with --rerun-each

## Bug Description

When using `--rerun-each` with snapshot tests in bun 1.3.0, the second run creates NEW snapshots with a different key instead of reusing the snapshots from the first run.

## Quick Reproduction

Run the included script to see the issue:

```bash
./reproduce-bug.sh
```

This script will:
1. Install bun 1.2.22 (working version) and verify the test passes
2. Install bun 1.3.0 (broken version) and demonstrate the failure

## Expected Behavior

Both run #1 and run #2 should use the same snapshot key:
```
exports[`Minimal repro simple snapshot test 1`]
```

The `1` at the end is the test iteration index, which should stay constant across reruns.

## Actual Behavior

- Run #1 verifies: `exports[`Minimal repro simple snapshot test 1`]`
- Run #2 tries to CREATE: `exports[`Minimal repro simple snapshot test 2`]`

Since run #2 is creating a new snapshot, bun 1.3.0's stricter CI mode blocks it with:

```
error: Snapshot creation is not allowed in CI environments unless --update-snapshots is used
If this is not a CI environment, set the environment variable CI=false to force allow.

Received: {
  value: 42,
}
```

## Impact

This breaks test suites that use `--rerun-each` to detect flaky tests when snapshot tests are present.

## Manual Reproduction Steps

1. Create a simple snapshot test (see `minimal.test.ts`)
2. Run with bun 1.3.0:
   ```bash
   bun test minimal.test.ts
   ```
   This creates snapshot with key ending in ` 1`

3. Commit the snapshot file

4. Run with `--rerun-each=2` with CI environment variables:
   ```bash
   CI=true GITHUB_ACTIONS=true bun test minimal.test.ts --rerun-each=2
   ```

Expected error on run #2:
```
error: Snapshot creation is not allowed in CI environments unless --update-snapshots is used
(fail) Minimal repro > simple snapshot test

 1 pass
 1 fail
```

## Environment

- **Bun version affected**: 1.3.0 (b0a6feca)
- **Bun version working**: 1.2.22 and earlier
- **OS**: macOS/Linux (reproduced on both)
- **Required env vars to trigger strict CI mode**: `CI=true` **AND** `GITHUB_ACTIONS=true`
  - With only `CI=true`, the bug still occurs (snapshot ` 2` is created) but bun doesn't enforce strict mode
  - With both vars, bun enforces strict CI mode and blocks the erroneous snapshot creation

## Files

- `minimal.test.ts` - Minimal reproduction test
- `__snapshots__/minimal.test.ts.snap` - Snapshot file (must be committed to git)
- `reproduce-bug.sh` - Automated reproduction script
- `package.json` - Project configuration

## Root Cause

Bun 1.3.0's `--rerun-each` incorrectly appends the rerun iteration number to snapshot keys, causing run #2 to try creating `exports[`test name 2`]` instead of reusing `exports[`test name 1`]`.
