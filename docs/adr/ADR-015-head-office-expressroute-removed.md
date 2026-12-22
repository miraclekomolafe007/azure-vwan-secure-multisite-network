# ADR-015: Head office over ExpressRoute removed

| Field | Value |
| --- | --- |
| Document ID | ADR-015 |
| Version | 1.1 |
| Status | Accepted (owner decision, December 2026) |
| Owner (role) | Network architect |
| Last updated | 2026-12-22 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | ADR-004, ADR-012, LAB3-SCN-001 |

## Context

The design planned a head office over ExpressRoute, using an Equinix Fabric Cloud Router, built last in a short paid window (ADR-004, ADR-012). The circuit was planned at 50 Mbps (see the first screenshot below).

## What happened

**Attempt 1: bandwidth mismatch.** The Equinix Cloud Router order came with a 200 Mbps local connection. When the connection to Azure was configured, Equinix stopped it with a **Bandwidth Mismatch** error. It said the Azure service key (200 Mbps) did not match the bandwidth of the Cloud Router subscription.

**Attempt 2: bandwidth matched, still not working.** I then deployed an ExpressRoute gateway that matched the 200 Mbps Cloud Router bandwidth. The hub ExpressRoute gateway provisioned successfully, but the connection still did not work because of complications with my account. The hub never showed a connected circuit (0 connected circuits).

The bandwidth mismatch was therefore only the first problem. Fixing it did not bring the head office up.

## Decision

Remove the head office leg. Delete the ExpressRoute and Equinix resources. Finish and test the rest of the design: branch, AWS, remote user and the spokes.

## Consequences

- Tests that need the head office (B4, P3, H1 to H3) are marked Not run.
- ADR-004 and ADR-012 are Superseded by this record.
- The design documents stay as the design baseline, with a note pointing to the scope change notice.
- Cost: check the Azure cost analysis for any ExpressRoute line before the final cost is stated.
- Lesson: the ExpressRoute provider side (Equinix) and the Azure side must agree on bandwidth before the order, and both accounts must be ready for it. Check this before the paid window starts, not during it.

## Evidence

Screenshots are redacted (subscription ID removed).

| Step | Screenshot |
| --- | --- |
| Azure circuit as planned: Equinix, Washington DC, 50 Mbps | ![Azure circuit review](../images/adr015-1-azure-circuit-50mbps.png) |
| Equinix order: Cloud Router Standard plan with a 200 Mbps local connection | ![Equinix order](../images/adr015-2-equinix-order-200mbps.png) |
| Equinix connection step: Bandwidth Mismatch error | ![Equinix bandwidth mismatch](../images/adr015-3-equinix-bandwidth-mismatch.png) |
| Hub after the matched gateway: ExpressRoute gateway succeeded, 0 connected circuits | ![Hub ExpressRoute gateway](../images/adr015-4-hub-er-gateway-no-circuit.png) |
