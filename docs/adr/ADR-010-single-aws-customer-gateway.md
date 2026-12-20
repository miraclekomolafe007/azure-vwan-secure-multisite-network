# ADR-010: One AWS customer gateway

| Field | Value |
| --- | --- |
| Document ID | ADR-010 |
| Version | 0.1 |
| Status | Proposed (accepted limitation unless changed) |
| Owner (role) | Network architect |
| Last updated | 2026-12-08 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | NFR-01; risks R-04, R-05; FM-5 |

## Context

Each hub VPN link creates tunnels to both hub gateway instances, but an AWS customer gateway points at one public IP. Microsoft's own AWS tutorial for a VPN gateway uses two customer gateways and four tunnels for redundancy.

## Decision

Use one customer gateway (cgw-hub-0) pointing at hub gateway instance 0, with one AWS VPN connection of two tunnels. Document the loss of Azure-side redundancy. Keep static routing as the fallback if BGP does not establish.

## Alternatives considered

- **Two customer gateways and two connections (four tunnels).** Better resilience, but AWS bills each VPN connection and the paid window is longer. Can be added later.
- **Static routes only.** Fallback, loses BGP.

## Consequences

- Only the tunnels that match instance 0 come up. This is recorded as an observation, not a fault.
- Maintenance on instance 0 takes the AWS path down.

## Related

NFR-01; risks R-04, R-05; FM-5

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
