# Bun 1.3.0 Snapshot Bug with --rerun-each

## Bug Description

When using `--rerun-each` with snapshot tests in bun 1.3.0, the second run creates NEW snapshots with a different key instead of reusing the snapshots from the first run.

## Steps to Reproduce

1. Create a simple snapshot test (see `minimal.test.ts`)
2. Run with bun 1.3.0:
   ```bash
   bun test minimal.test.ts
   ```
   This creates snapshot with key ending in ` 1`]

3. Commit the snapshot file

4. Run with `--rerun-each=2` in GitHub Actions environment:
   ```bash
   CI=true GITHUB_ACTIONS=true bun test minimal.test.ts --rerun-each=2
   ```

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

This breaks CI pipelines that use `--rerun-each` to detect flaky tests when snapshot tests are present.

## Workaround

Pin to bun 1.2.x:
```yaml
- uses: oven-sh/setup-bun@v2
  with:
    bun-version: 1.2.22
```

## Environment

- **Bun version**: 1.3.0 (b0a6feca)
- **OS**: macOS/Linux (reproduced on both)
- **Required env vars**: `CI=true` **AND** `GITHUB_ACTIONS=true`
  - With only `CI=true`, the bug still occurs (snapshot ` 2` is created) but bun doesn't enforce strict mode
  - With both vars, bun enforces strict CI mode and blocks the erroneous snapshot creation

## Files

- `minimal.test.ts` - Minimal reproduction test
- `__snapshots__/minimal.test.ts.snap` - Snapshot file (must be committed to git)
- `package.json` - Bun 1.3.0 project

## How to Verify

```bash
# Install bun 1.3.0
curl -fsSL https://bun.com/install | bash -s "bun-v1.3.0"

# Clone/download this reproduction
cd bun-1.3.0-snapshot-investigation

# Run test normally (should pass, 1 snapshot verified)
bun test minimal.test.ts

# Run with --rerun-each in GitHub Actions mode
# Expected: Both runs use same snapshot
# Actual: Run #1 passes, run #2 FAILS trying to create new snapshot with ` 2` suffix
CI=true GITHUB_ACTIONS=true bun test minimal.test.ts --rerun-each=2
```

Expected error on run #2:
```
error: Snapshot creation is not allowed in CI environments unless --update-snapshots is used
(fail) Minimal repro > simple snapshot test

 1 pass
 1 fail
```

## Root Cause

Bun 1.3.0's `--rerun-each` incorrectly appends the rerun iteration number to snapshot keys, causing run #2 to try creating `exports[`test name 2`]` instead of reusing `exports[`test name 1`]`.
