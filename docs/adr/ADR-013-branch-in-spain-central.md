# ADR-013: Branch network in Spain Central

| Field | Value |
| --- | --- |
| Document ID | ADR-013 |
| Version | 0.3 |
| Status | Accepted (owner decision, 2026-12-12; fallback Central US) |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |

| Related | FR-02; LAB3-NET-001 |

## Context

The branch is a simulated distant office. The hub and spokes are in East US, so a branch in another geography makes the VPN path more realistic. A VPN is not limited by the geopolitical region that applies to an ExpressRoute Standard circuit.

## Decision

Place vnet-branch (10.20.0.0/16) in Spain Central. If the portal offers no small VM size there for the router, use Central US. The router is Ubuntu Server 24.04 LTS (22.04 as second choice) on a small B-series size with a Standard static public IP. The SSH key stays out of the repository.

## Alternatives considered

- **Same region as the hub.** Rejected: less realistic and no cost benefit.
- **A region in the same geography as the Equinix peering location.** Not needed for a VPN.

## Consequences

- Latency between branch and hub is higher than inside East US, which is useful evidence in the tests.
- Confirm on screen that a small VM size is available in Spain Central (open item). The new account has no region restriction.
- Cross-region traffic is billed as data transfer. The volume in the lab is small.

## Related

FR-02; LAB3-NET-001

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.2 | 2026-12-12 | Recorded |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
