# ADR-008: Azure Firewall SKU

| Field | Value |
| --- | --- |
| Document ID | ADR-008 |
| Version | 0.3 |
| Status | Accepted (owner decision 2026-12-16) |
| Owner (role) | Network architect |
| Last updated | 2026-12-16 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-FIN-001; risks R-02, R-03 |

## Context

Azure Firewall Basic is offered in a secured hub and is cheaper. Its documented limits are 250 Mbps throughput, alert-only threat intelligence, no network-level FQDN filtering and no DNS proxy. None of these affect the IP-group network rules in this lab. Microsoft's routing-intent documentation does not state whether Basic is supported, and the hourly price in a hub is unconfirmed.

## Decision

Use **Standard**, decided by the owner on 2026-12-16. The budget, the window and the build all use Standard, with a policy of the same tier. Basic is not tried, because Basic cannot be upgraded to Standard in place and a refusal would force a rebuild.

## Alternatives considered

- **Basic.** Cheaper, may work. Not chosen: an in-place upgrade to Standard is not supported, so a refusal later would mean deleting and rebuilding the firewall.
- **Standard.** Known to work, more cost.
- **Premium.** Adds TLS inspection and intrusion detection, not needed.

## Consequences

- Budget does not depend on Basic working.
- The firewall can be stopped (deallocated) between sessions with PowerShell and started again, which stops and restarts its hourly billing. The hub and gateways keep billing.
- The result is recorded as open item V-1 in the as-built record.

## Related

LAB3-FIN-001; risks R-02, R-03

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
| 0.3 | 2026-12-16 | Firewall SKU decided: Standard (owner decision 2026-12-16) |
