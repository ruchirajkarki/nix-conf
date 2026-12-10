# Writing good Dockerfiles

## A good one, annotated

```dockerfile
FROM python:3.13-alpine                 # small, pinned base

WORKDIR /app
COPY requirements.txt .                 # dependencies first...
RUN pip install --no-cache-dir -r requirements.txt   # ...so this layer stays cached
COPY . .                                # code last: edits don't reinstall deps

RUN adduser -D app
USER app                                # never run the app as root

EXPOSE 8000                             # documentation: the app listens here
CMD ["python", "app.py"]                # JSON (exec) form: signals reach python directly
```

## The rules behind it

1. **Order for the cache.** Docker reuses a layer when its instruction and inputs are unchanged.
   Put things that change rarely (base image, system packages, dependency install) before things
   that change often (your code).
2. **Small images.** `-slim`, `-alpine` or distroless bases, `--no-cache-dir` / `--no-cache`, and
   cleaning up in the **same** `RUN`. A file deleted in a later layer still ships in the earlier one.
3. **Non-root.** Add a user and switch with `USER`. If the app is compromised, the attacker isn't root.
4. **Exec-form CMD.** `CMD ["python","app.py"]` makes Python PID 1, so `docker stop` (SIGTERM)
   reaches it. The shell form `CMD python app.py` wraps it in `sh -c`, which may not pass signals on.
5. **.dockerignore.** Keep `.git`, `node_modules` and `.env` out of the build context: faster builds,
   no leaked secrets.
6. **Pin versions.** `FROM python:3.13.1-alpine3.21`, not `python:latest`. hadolint warns about
   unpinned bases and packages.

## Multi-stage builds

Compilers and build tools don't belong in the image you ship:

```dockerfile
FROM golang:1.24-alpine AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -o /out/server .

FROM alpine:3.21
COPY --from=build /out/server /usr/local/bin/server
USER nobody
CMD ["server"]
```

The final image is alpine (about 8 MB) plus one binary, instead of the 300+ MB Go toolchain.

## Lint and scan

```sh
hadolint Dockerfile          # best-practice rules: DL3007 (latest tag), DL3018 (pin apk versions)...
trivy image shop:1.4.0       # known CVEs in the packages inside
```

---

**Drill:** the Dockerfile, Images and Security categories.
**Labs:** `lint-the-dockerfile`, `containerize-the-app`, `shrink-with-multistage`.
