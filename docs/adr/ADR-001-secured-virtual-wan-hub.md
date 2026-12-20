# ADR-001: Secured Virtual WAN hub with Azure Firewall

| Field | Value |
| --- | --- |
| Document ID | ADR-001 |
| Version | 0.1 |
| Status | Accepted (owner decision, 2026-12-05) |
| Owner (role) | Network architect |
| Last updated | 2026-12-08 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | FR-04, NFR-05; ADR-002, ADR-003, ADR-008 |

## Context

Harborline needs head office, branch, AWS and remote users to reach Azure, with one control point that decides every path. The design needs three connection types (ExpressRoute, site-to-site VPN, point-to-site VPN), transit between them, and low running cost for a short build.

## Decision

Use one Azure Virtual WAN (Standard) with one hub that contains Azure Firewall (a secured hub). The firewall policy is the single place where paths are allowed or denied.

## Alternatives considered

- **Classic hub-and-spoke with virtual network gateways and an OPNsense network virtual appliance.** Rejected at design time for the limits noted in the decisions log, and because it keeps routing and filtering in separate places.
- **Virtual WAN without a firewall.** Rejected: no central inspection point, which was the main requirement.

## Consequences

- Routing is managed by the hub router. Spokes need no route tables.
- One firewall policy to audit.
- The hub bills hourly from creation, so the build is done in one short window.
- Secured hubs do not support DDoS protection plans.

## Related

FR-04, NFR-05; ADR-002, ADR-003, ADR-008

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
