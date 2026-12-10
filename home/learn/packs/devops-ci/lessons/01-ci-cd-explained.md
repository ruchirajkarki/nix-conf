# CI/CD explained

## The pipeline is the only road to production

Without a pipeline, "deploying" means someone SSHes in, runs `git pull`, maybe runs the tests, and
restarts things. It's slow, it's different every time, and it breaks when that person is on leave.

A **pipeline** is code that runs on every change:

```
push / PR ──> lint ──> test ──> build artifact ──> deploy staging ──> (approve) ──> deploy prod
```

| Term | Means |
|---|---|
| **Continuous Integration (CI)** | every change merges to main often and is built and tested automatically |
| **Continuous Delivery** | main is always releasable; production deploy is a button press |
| **Continuous Deployment** | every green change goes to production automatically |

## The practices that make it work

- **Trunk-based development**: small PRs merged to main daily. Long-lived branches make CI pointless,
  because you only integrate at the end.
- **Branch protection**: main accepts only PRs whose required checks pass. Without it, CI is a suggestion.
- **Fast feedback**: aim for under about 10 minutes. Slow pipelines get skipped or batched.
  Caching and parallel jobs (matrices) help most.
- **Build once, deploy many**: build the artifact (image, binary) once in CI and promote *that exact
  artifact* through staging and production. Config differs per environment; the artifact doesn't.
- **Semantic versions**: `MAJOR.MINOR.PATCH`. A breaking change bumps MAJOR, a feature bumps MINOR,
  a fix bumps PATCH. Tag releases and images with them.

## Where this fits for you

Your 8848soft repo already has release PRs and a `publish-release` workflow, and your nix-conf has
`make check`. This stage teaches the workflow language underneath, so you can write and fix these
pipelines yourself.

---

**Drill:** the Concepts category.
**Next:** the anatomy of a GitHub Actions workflow.
