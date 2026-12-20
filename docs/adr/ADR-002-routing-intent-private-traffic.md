# ADR-002: Routing intent for private traffic

| Field | Value |
| --- | --- |
| Document ID | ADR-002 |
| Version | 0.2 |
| Status | Accepted (owner decision, 2026-12-05) |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | FR-04; LAB3-CHG-001 Phase 7; risks R-06, R-07 |

## Context

A secured hub does not inspect inter-site traffic by default. Every site-to-site and site-to-spoke path must pass the firewall.

## Decision

Enable routing intent with **private traffic** sent to Azure Firewall. Leave internet traffic unset because there is no internet inspection requirement.

## Alternatives considered

- **Custom route tables and static routes** to steer traffic through the firewall. Rejected: manual, error-prone, and not allowed when routing intent is used.
- **Private and internet policies together.** Rejected for scope: no egress requirement.

## Consequences

- The default route table sends 10.0.0.0/8, 172.16.0.0/12 and 192.168.0.0/16 to the firewall.
- Preconditions: no custom route tables, no static routes with a VNet-connection next hop, firewall provisioning succeeded.
- On-premises sites must not advertise the exact RFC 1918 aggregates. They advertise specific prefixes.
- New or updated VNet connections must leave the associated and propagated route table fields empty.
- **Removal cannot be undone.** Phase 7 carries an approval gate and the hub configuration is saved first.

## Related

FR-04; LAB3-CHG-001 Phase 7; risks R-06, R-07

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
