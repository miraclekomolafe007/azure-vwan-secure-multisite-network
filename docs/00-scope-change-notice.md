# Scope Change Notice

| Field | Value |
| --- | --- |
| Document ID | LAB3-SCN-001 |
| Version | 1.1 |
| Status | Final |
| Last updated | 2026-12-22 |
| Related | ADR-015, LAB3-AB-001 |

## What changed

The design included a head office (HQ) connected over ExpressRoute with an Equinix Fabric Cloud Router. During the build the ExpressRoute circuit did not come up. Equinix first reported a bandwidth mismatch because the circuit was sized at 50 Mbps. After the circuit and gateway were upgraded to 200 Mbps to match the Cloud Router, the connection still did not work because of an issue with the Marketplace subscription. The head office leg was removed and deleted. See ADR-015 for the full story.

## What was built and tested

| Site | Connection | Status |
| --- | --- | --- |
| Branch office | Site-to-site VPN with BGP | Built and tested |
| AWS | Site-to-site VPN with BGP | Built and tested |
| Remote user | Point-to-site VPN, OpenVPN, Microsoft Entra ID | Built and tested |
| Spoke 1 and Spoke 2 | VNet connections to the hub | Built and tested |
| Head office (HQ) | ExpressRoute | Removed, not tested |

## How to read the other documents

The design documents (charter, high-level design, low-level design, IP register, security policy and others) are the design baseline, so they still describe the head office. Every test that depends on the head office (B4, P3, H1 to H3) is marked Not run in `validation/test-results.csv`. Nothing in the results claims the head office worked.

## Other open item

The BGP dashboard for `site-aws` shows one hub gateway instance Connected and the other still Connecting. Both AWS tunnels show Up. The cause was not found. All AWS tests passed.
