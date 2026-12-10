# Designing for failure

In distributed systems, dependencies will stall, return 500s, and drop packets. Resilient services assume failure by default:

1. **Bounded timeouts everywhere**: never leave an HTTP or DB client with an infinite timeout. Set explicit connect and total request timeouts shorter than your caller's deadline.
2. **Exponential backoff with jitter**: fixed-interval retries synchronize callers into a thundering herd that kills a recovering service. Back off exponentially (`base * 2^attempt`), cap the max delay and attempt count, and add randomness (**jitter**).
3. **Idempotency keys**: retries are only safe if repeating a request doesn't double-charge a customer. Accept an `Idempotency-Key` header on mutations and deduplicate server-side.
4. **Circuit breakers**: once a dependency's failure rate crosses a threshold, **open** the circuit and fail fast locally instead of piling up slow requests; periodically **half-open** to probe recovery.
5. **Bulkheads**: cap concurrent calls and separate connection pools per downstream so one slow dependency cannot exhaust threads for healthy endpoints.
6. **Graceful degradation & shutdown**: return cached/partial data or shed load (`429`/`503`) under pressure; on `SIGTERM`, fail readiness first, drain in-flight requests, and then exit cleanly.
