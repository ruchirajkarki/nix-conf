#!/usr/bin/env bash
. "$LAB_LIB/_lib.sh"
cat > "$LAB_WORKDIR/postmortem.md" <<'MD'
# Incident Postmortem: Prod DB Drop

## Impact
API down for 18 minutes.

## Timeline
- 10:00 UTC: Alert fired.
- 10:18 UTC: Restored from snapshot.

## Root Cause
Human error: a careless engineer ran the staging reset script against prod by fault.

## Action Items
- Tell engineers to be more careful next time.
MD
