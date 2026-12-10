#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > postmortem.md <<'MD'
# Incident Postmortem: Prod DB Drop

## Impact
API returned 500s for 18 minutes (42% of monthly 99.9% error budget).

## Timeline
- 10:00 UTC: Burn-rate alert fired; IC declared SEV1.
- 10:04 UTC: Ops Lead initiated snapshot restore.
- 10:18 UTC: Service verified healthy and incident mitigated.

## Root Cause
The staging reset script accepted production credentials without an environment guard, and the operator shell defaulted to the production context.

## Action Items
- Add an explicit environment allowlist and prod refusal check to the reset script (@ruchi, due 2026-12-18)
- Separate staging and production IAM roles so staging scripts cannot authenticate to prod (@platform, due 2026-12-22)
MD
