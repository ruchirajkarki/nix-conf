# Compose, volumes and networks

Real apps are several containers: app, database, cache, worker. **Docker Compose** describes them in
one `compose.yaml` and starts them together.

```yaml
services:
  web:
    build: ./app                       # build from ./app/Dockerfile
    ports:
      - "127.0.0.1:8080:8000"          # loopback only
    environment:
      REDIS_HOST: cache                # the service name is the hostname
    depends_on:
      cache:
        condition: service_healthy     # wait until the healthcheck passes
    restart: unless-stopped

  cache:
    image: redis:7-alpine
    volumes:
      - cache-data:/data               # named volume: survives container removal
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s

volumes:
  cache-data:
```

```sh
docker compose up -d --build     # build and start everything
docker compose ps                # state and health
docker compose logs -f web       # one service's logs
docker compose down              # stop and remove (add -v to delete volumes too: data loss!)
```

## Networks: how `web` finds `cache`

Compose creates a network for the project. On a user-defined network, Docker runs a DNS server, so
each container reaches the others **by service name**: `cache:6379`. Never hardcode container IPs,
because they change on every restart.

## Volumes: where data lives

| Kind | Syntax | Use |
|---|---|---|
| Named volume | `cache-data:/data` | databases, anything Docker should manage |
| Bind mount | `./config:/etc/app:ro` | config files or code from the host (`:ro` = read-only) |
| Nothing | | the writable layer, which is deleted with the container |

## Debugging a crashing container

1. `docker ps -a`: is it `Exited (1)`? Restarting in a loop?
2. `docker logs <name>`: the app usually says exactly what's missing.
3. `docker inspect -f '{{.State.ExitCode}} {{.State.OOMKilled}}' <name>`: exit code 137 plus
   `OOMKilled=true` means it ran out of memory.
4. Fix the cause (an env var, a file, the command), then recreate the container. Restarting the
   same broken container doesn't help.

---

**Drill:** the Compose, Storage, Networking and Debugging categories.
**Labs:** `debug-the-crash`, `compose-a-stack`.
