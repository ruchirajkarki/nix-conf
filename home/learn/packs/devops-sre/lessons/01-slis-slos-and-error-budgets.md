# SLIs, SLOs, and error budgets

100% reliability is the wrong target for almost every service: each extra "nine" multiplies cost and slows down delivery, while users rarely notice the difference between 99.99% and 100% over a mobile network.

## SLI, SLO, SLA

- **SLI (Indicator)**: the exact ratio you measure, e.g. `good_requests / total_requests` (non-5xx responses, or requests faster than 300 ms).
- **SLO (Objective)**: your internal target over a rolling window, e.g. **99.9% over 30 days**.
- **SLA (Agreement)**: the external legal promise with customer credits — always looser than your SLO (e.g. 99.5% SLA for a 99.9% SLO).

## Error budget math

`error_budget = 1 - SLO`. Over a 30-day window (43,200 minutes):

| SLO | Error budget | Allowed downtime / 30d |
|---|---|---|
| 99.0% | 1% | 432 minutes (7.2 h) |
| 99.9% | 0.1% | 43.2 minutes |
| 99.95% | 0.05% | 21.6 minutes |
| 99.99% | 0.01% | 4.32 minutes |

## Multi-window burn-rate alerts

Don't page on `error_rate > 0.1%` for 1 minute — that wakes people up for harmless blips. Page on **burn rate**:

- **Burn rate 1x**: burns 100% of the 30-day budget in 30 days (not urgent).
- **Burn rate 14.4x**: burns **2% of the 30-day budget in 1 hour** (exhausts the entire month in ~2 days).
- Requiring **both** a short window (`5m`) and a long window (`1h`) to exceed `14.4 * (1 - SLO)` catches real outages within minutes and stops firing quickly once mitigated.
