# ADR-015: Head office over ExpressRoute removed

| Field | Value |
| --- | --- |
| Document ID | ADR-015 |
| Version | 1.0 |
| Status | Accepted (owner decision, December 2026) |
| Owner (role) | Network architect |
| Last updated | 2026-12-20 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | ADR-004, ADR-012, LAB3-SCN-001 |

## Context

The design planned a head office over ExpressRoute, using an Equinix Fabric Cloud Router, built last in a short paid window (ADR-004, ADR-012). The ExpressRoute circuit did not work because of a bandwidth mismatch.

## Decision

Remove the head office leg. Delete the ExpressRoute and Equinix resources. Finish and test the rest of the design: branch, AWS, remote user and the spokes.

## Consequences

- Tests that need the head office (B4, P3, H1 to H3) are marked Not run.
- ADR-004 and ADR-012 are Superseded by this record.
- The design documents stay as the design baseline, with a note pointing to the scope change notice.
- Cost: check the Azure cost analysis for any ExpressRoute line before the final cost is stated.
