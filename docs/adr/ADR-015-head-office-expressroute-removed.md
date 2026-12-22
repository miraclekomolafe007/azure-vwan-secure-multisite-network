# ADR-015: Head office over ExpressRoute removed

| Field | Value |
| --- | --- |
| Document ID | ADR-015 |
| Version | 1.2 |
| Status | Accepted (owner decision, December 2026) |
| Owner (role) | Network architect |
| Last updated | 2026-12-22 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | ADR-004, ADR-012, LAB3-SCN-001 |

## Context

The design planned a head office over ExpressRoute, using an Equinix Fabric Cloud Router, built last in a short paid window (ADR-004, ADR-012). The circuit was planned at 50 Mbps (see the first screenshot below).

## What happened

**Attempt 1: bandwidth mismatch.** The Equinix Cloud Router came with a 200 Mbps local connection (Marketplace order). I had chosen a 50 Mbps ExpressRoute circuit and gateway to save cost, without checking the bandwidth I actually needed. Equinix rejected the service key because its bandwidth did not match.

**Attempt 2: bandwidth matched, still not working.** I upgraded the circuit and gateway to 200 Mbps to match the Cloud Router. The connection still failed. The Equinix screen again showed Bandwidth Mismatch, this time with an empty Cloud Router subscription bandwidth (the brackets after "Cloud Router subscription" are blank). That showed the problem was more than bandwidth: it was an issue with the **Marketplace subscription** for the Cloud Router. The hub ExpressRoute gateway provisioned successfully, but the hub never showed a connected circuit (0 connected circuits).

The bandwidth mismatch was only the first problem. Fixing it did not bring the head office up.

## Decision

Remove the head office leg. Delete the ExpressRoute and Equinix resources. Finish and test the rest of the design: branch, AWS, remote user and the spokes.

## Consequences

- Tests that need the head office (B4, P3, H1 to H3) are marked Not run.
- ADR-004 and ADR-012 are Superseded by this record.
- The design documents stay as the design baseline, with a note pointing to the scope change notice.
- Cost: check the Azure cost analysis for any ExpressRoute line before the final cost is stated.
- Lesson: size the Azure circuit to the Equinix Cloud Router bandwidth before ordering, not to the cheapest option. Also confirm the Marketplace subscription is active and shows its bandwidth before the paid window starts.

## Evidence

Screenshots are redacted (subscription ID removed).

| Step | Screenshot |
| --- | --- |
| Attempt 1: Azure circuit as I first set it up (Equinix, Washington DC, 50 Mbps) | ![Azure circuit review](../images/adr015-1-azure-circuit-50mbps.png) |
| Marketplace order: Cloud Router Standard plan with a 200 Mbps local connection | ![Equinix order](../images/adr015-2-equinix-order-200mbps.png) |
| Attempt 2: Equinix connection step, Bandwidth Mismatch with a 200 Mbps key and a blank Cloud Router subscription | ![Equinix bandwidth mismatch](../images/adr015-3-equinix-bandwidth-mismatch.png) |
| Hub: ExpressRoute gateway succeeded, 0 connected circuits | ![Hub ExpressRoute gateway](../images/adr015-4-hub-er-gateway-no-circuit.png) |
