# Containers from first principles

"It works on my machine" happens because the app depends on things around it: a Python version,
system libraries, config files. A **container image** packages the app *with* those things, so it
runs the same on your laptop, in CI, and on gorkha.

## A container is just a process

No magic, no VM. A container is an ordinary Linux process that the kernel restricts:

- **Namespaces** limit what it can *see*: its own process list (it's PID 1), its own filesystem
  (the image), network interfaces, hostname and users.
- **cgroups** limit what it can *use*: memory, CPU, I/O.

```sh
docker run --rm alpine ps      # PID 1 is `ps` itself. Inside, it's alone.
```

So containers start in milliseconds and share the host's kernel. To run Linux containers on macOS,
**colima** runs a small Linux VM, and `docker` talks to the daemon inside it.

| | VM | Container |
|---|---|---|
| Boots | a full OS | one process |
| Kernel | its own | the host's |
| Size | GBs | MBs |
| Isolation | strong (hypervisor) | good (kernel features) |

## Images and layers

An image is a stack of read-only **layers**, one per Dockerfile instruction, plus metadata (the
command, env, user, ports). A running container adds a thin writable layer on top. When it's
removed, that layer and anything written to it are gone (that's why databases need volumes).

Images are named `registry/repo:tag`, e.g. `docker.io/library/python:3.13-alpine`. A **tag** can be
moved to new content. A **digest** (`@sha256:...`) never changes, so pin versions in production.

## The everyday commands

```sh
docker run -d --name web -p 127.0.0.1:8080:80 nginx:1.27   # start, detached
docker ps                  # running containers (add -a for stopped ones too)
docker logs -f web         # its stdout and stderr
docker exec -it web sh     # a shell inside it
docker inspect web         # everything: state, exit code, IP, mounts
docker stop web && docker rm web
```

On Linux, `-p 8080:80` publishes on **all** interfaces and Docker's iptables rules bypass ufw. Bind
to `127.0.0.1:` unless the port really must be public. Your ktm notes record that rule, and floci on
ktm follows it.

---

**Drill:** the Concepts and CLI categories.
**Next:** writing good Dockerfiles.
