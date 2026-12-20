# ADR-006: Spoke NSGs as a second control layer

| Field | Value |
| --- | --- |
| Document ID | ADR-006 |
| Version | 0.1 |
| Status | Proposed (recommended, not yet confirmed by the owner) |
| Owner (role) | Network architect |
| Last updated | 2026-12-08 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | NFR-05; tests N1 to N4; risk R-08 |

## Context

If a firewall rule is wrong, nothing else stops the path. Defence in depth needs a second layer. Azure's built-in AllowVnetInBound rule treats prefixes learned through the hub as part of the virtual network, so a subnet NSG without an explicit deny would allow everything the firewall passes.

## Decision

Attach an NSG to each spoke workload subnet with allow rules for the intended sources and an explicit inbound deny (any source, any destination, any protocol) at priority 4000. No NSG on the network interfaces.

## Alternatives considered

- **Firewall only.** Rejected: single point of failure in the rules.
- **NSG on the NIC and the subnet.** Rejected: harder to read.

## Consequences

- NSGs cost nothing per hour.
- Depends on the NSG seeing the original source address (open item V-5).
- Test N4 demonstrates the layer: a deliberately wrong firewall allow is still blocked.

## Related

NFR-05; tests N1 to N4; risk R-08

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
