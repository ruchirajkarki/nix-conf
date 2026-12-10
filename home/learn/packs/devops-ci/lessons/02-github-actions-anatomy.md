# Anatomy of a GitHub Actions workflow

```yaml
# .github/workflows/ci.yml
name: ci

on:                                   # WHEN it runs
  push:
    branches: [main]
  pull_request:
  workflow_dispatch:                  # a manual "Run workflow" button

permissions:                          # least privilege for GITHUB_TOKEN
  contents: read

concurrency:                          # cancel older runs of the same PR
  group: ci-${{ github.ref }}
  cancel-in-progress: true

jobs:                                 # WHAT runs; jobs run in parallel by default
  test:
    runs-on: ubuntu-latest            # a fresh VM for every job
    strategy:
      matrix:
        node: [20, 22]                # two copies of this job
    steps:
      - uses: actions/checkout@v7     # jobs start empty: fetch the code
      - uses: actions/setup-node@v7
        with:
          node-version: ${{ matrix.node }}
          cache: npm                  # restore ~/.npm keyed by package-lock.json
      - run: npm ci
      - run: npm test

  build:
    needs: test                       # waits for every test job to pass
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - run: npm ci && npm run build
      - uses: actions/upload-artifact@v7
        with:
          name: dist
          path: dist/
```

## Key ideas

- **Events** (`on:`): `push`, `pull_request`, `workflow_dispatch` (manual), `schedule` (cron),
  `workflow_call` (a reusable workflow).
- **Jobs** run on separate runners, so files don't carry over between them. Pass outputs with
  **artifacts**, and order jobs with `needs:`.
- **Steps** either `uses:` an action (someone's packaged step) or `run:` shell commands.
- **Expressions** `${{ ... }}` read contexts: `github.ref`, `matrix.node`, `secrets.TOKEN`,
  `needs.build.outputs.x`.
- **Caching** reuses downloads across runs. The key usually includes a hash of the lockfile.

## Check before you push

`actionlint` catches YAML mistakes, bad expressions, unknown runner labels, wrong `needs` names,
and (through shellcheck) bugs inside `run:` blocks. It's much faster than pushing and waiting for a
red X.

---

**Drill:** the Workflow syntax and Speed categories.
**Labs:** `first-workflow`, `matrix-and-cache`, `fix-the-broken-workflow`.
