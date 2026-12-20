# ADR-011: Azure Route Server in a separate lab

| Field | Value |
| --- | --- |
| Document ID | ADR-011 |
| Version | 0.2 |
| Status | Accepted (owner decision, 2026-12-05) |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-PMO-001 scope |

## Context

Azure Route Server and BGP with a network virtual appliance are not needed in a secured hub and would lengthen the paid window.

## Decision

Move Route Server to a separate later lab.

## Alternatives considered

- **Include it in Lab 3.** Rejected for scope and cost.

## Consequences

- Lab 3 focuses on routing intent, hybrid connectivity and firewall policy.
- The later lab builds on the same address plan.

## Related

LAB3-PMO-001 scope

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
