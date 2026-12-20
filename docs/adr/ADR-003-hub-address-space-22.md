# ADR-003: Hub address space 10.10.0.0/22

| Field | Value |
| --- | --- |
| Document ID | ADR-003 |
| Version | 0.2 |
| Status | Accepted (owner decision, 2026-12-06) |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-NET-001; risk R-17 |

## Context

The hub address space cannot be changed after creation. Microsoft's guidance is a /24 minimum for a hub, with a larger block recommended, and a /22 minimum when Azure Firewall is in the hub.

## Decision

Use 10.10.0.0/22 for the hub.

## Alternatives considered

- **/23.** An earlier draft used a /23. It was corrected on 2026-12-06 after the owner raised the /22 requirement and it was confirmed in Microsoft's hub documentation.
- **/24.** Too small for a hub with a firewall.

## Consequences

- No overlap with other ranges ([LAB3-NET-001](../04-ip-addressing-and-asn-register.md)).
- A wrong value would mean deleting and rebuilding the hub, so the value was checked before creation.

## Related

LAB3-NET-001; risk R-17

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
