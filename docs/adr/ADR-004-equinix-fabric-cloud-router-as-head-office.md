# ADR-004: Equinix Fabric Cloud Router as the head office

| Field | Value |
| --- | --- |
| Document ID | ADR-004 |
| Version | 0.2 |
| Status | Superseded by ADR-015 (was: Accepted (owner decision, December 2026; supersedes the Megaport decision of 2026-12-02)) |
| Owner (role) | Network architect |
| Last updated | 2026-12-12 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |

| Related | FR-01; risks R-01, R-09, R-13, R-14, R-21; ADR-012 |

## Context

The design needs a real ExpressRoute path to Azure without owning a data centre or a colocation cage. The first choice was a Megaport Cloud Router. The amounts shown on its service page were too high for a one to two hour test and the service was having issues, so it was dropped before anything was ordered.

## Decision

Use an Equinix Fabric Cloud Router (FCR) in Ashburn, obtained on a 60-day free trial through AWS Marketplace, with one virtual connection (Quick Connect to Azure ExpressRoute using the circuit's service key) to a 50 Mbps metered Standard ExpressRoute circuit. The FCR announces 10.40.0.0/24 as the head office prefix if it can originate a prefix (open). The Ashburn location was created on the trial and the Azure ExpressRoute connection option was confirmed on 2026-12-12.

## Alternatives considered

- **Megaport Cloud Router.** Rejected: the amounts shown were too high for a one to two hour test.
- **A second VPN as the head office.** Rejected: does not exercise ExpressRoute.
- **A full provider circuit to a physical site.** Rejected: cost and delivery time.

## Consequences

- Nothing real sits behind the Cloud Router, so some tests are proven by routes and firewall logs instead of a reply.
- No backup path to head office, to keep the cost down. A single connection has no Azure SLA.
- Open items: the Cloud Router's ASN (it must not be 65515 to 65520 or 12076), whether it can originate 10.40.0.0/24, whether it has a ping tool, and whether Standard (not only Metro) is offered at Washington DC.
- The trial ends on 2027-02-09, and the Marketplace subscription must be cancelled before then.
- The circuit is billed from the moment its service key is created, so it is built last ([ADR-012](ADR-012-expressroute-built-last.md)).
- The diagram label reads "ECR - HQ Test Prefix". Equinix's term is Fabric Cloud Router (FCR). The label is the owner's drawing and is left unchanged.

## Related

FR-01; risks R-01, R-09, R-13, R-14, R-21; ADR-012

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded (Megaport Cloud Router) |
| 0.2 | 2026-12-12 | Rewritten for Equinix Fabric Cloud Router; Megaport decision superseded; file renamed |
