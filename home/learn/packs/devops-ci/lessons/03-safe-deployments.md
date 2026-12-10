# Deploying safely

## Lock the pipeline down

Your pipeline can deploy to production, so attackers want it. Three defaults:

1. **Least-privilege token.** Set `permissions: contents: read` at the top and widen it per job only
   where needed.
2. **No long-lived cloud keys.** Use **OIDC**: give the job `permissions: id-token: write`, and the
   cloud (an AWS IAM role trust policy) swaps GitHub's short-lived token for temporary credentials.
   Nothing to leak, nothing to rotate.
3. **Pin third-party actions to a full commit SHA.** A tag like `@v6` can be moved to malicious code
   (this has happened in real supply-chain attacks). A 40-character SHA can't be moved:

   ```yaml
   - uses: aws-actions/configure-aws-credentials@dc15517bef6b1d2dbba9c6871a971c61ecfbc08e # v6.3.2
   ```

   Keep the version in a comment. Dependabot and Renovate can update pinned SHAs for you.

Gate production with an **environment** (`environment: production`): required reviewers, its own
secrets, and an optional wait timer.

## Deployment strategies

| Strategy | How | Rollback | Cost |
|---|---|---|---|
| **Recreate** | stop old, start new | redeploy old | downtime |
| **Rolling** | replace instances a few at a time | roll again (or `kubectl rollout undo`) | none extra |
| **Blue-green** | full new stack beside the old, switch all traffic at once | flip back instantly | double, briefly |
| **Canary** | small % of real traffic to new, grow while metrics stay healthy | send the % back to 0 | a little |
| **Feature flags** | code ships dark, features turn on at runtime | turn the flag off | flag system |

How to choose:

- Need an **instant rollback** and can afford two copies? **Blue-green.**
- Lots of traffic, and want real users to find problems at small scale? **Canary.**
- Default with nothing extra? **Rolling.**
- Want to merge unfinished work or launch to 10% of users? **Feature flags** (combine with any of the above).

## Rollback beats roll-forward

When production breaks, going back to the last known-good version is almost always faster than
debugging a fix under pressure. That's why "build once, deploy many" matters: the previous artifact
still exists, and redeploying it is one command.

---

**Drill:** the Security, Deploying and Deployment strategies categories.
**Labs:** `least-privilege-deploy`, `choose-the-strategy`.
