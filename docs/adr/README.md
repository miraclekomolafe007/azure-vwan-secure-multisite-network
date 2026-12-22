# Architecture Decision Records: Index

| Field | Value |
| --- | --- |
| Document ID | LAB3-ADR-INDEX |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-HLD-001 |

One file per decision. A record is never deleted. When a decision changes, set the old record to Superseded and add a new one.

| ADR | Title | Status |
| --- | --- | --- |
| [ADR-001](ADR-001-secured-virtual-wan-hub.md) | Secured Virtual WAN hub with Azure Firewall | Accepted (owner decision, 2026-12-05) |
| [ADR-002](ADR-002-routing-intent-private-traffic.md) | Routing intent for private traffic | Accepted (owner decision, 2026-12-05) |
| [ADR-003](ADR-003-hub-address-space-22.md) | Hub address space 10.10.0.0/22 | Accepted (owner decision, 2026-12-06) |
| [ADR-004](ADR-004-equinix-fabric-cloud-router-as-head-office.md) | Equinix Fabric Cloud Router as the head office (supersedes the Megaport decision of 2026-12-02) | Superseded by ADR-015 |
| [ADR-005](ADR-005-aws-second-cloud.md) | AWS as the second cloud over site-to-site VPN | Accepted (owner decision, 2026-12-03) |
| [ADR-006](ADR-006-spoke-nsg-second-layer.md) | Spoke NSGs as a second control layer | Proposed (recommended, not yet confirmed by the owner) |
| [ADR-007](ADR-007-default-deny-for-unlisted-paths.md) | Default deny for paths that are not listed | Proposed (assumption, to confirm with the owner) |
| [ADR-008](ADR-008-azure-firewall-sku.md) | Azure Firewall SKU | Open (decided at build) |
| [ADR-009](ADR-009-remote-user-authentication.md) | Remote user authentication | Proposed |
| [ADR-010](ADR-010-single-aws-customer-gateway.md) | One AWS customer gateway | Proposed (accepted limitation unless changed) |
| [ADR-011](ADR-011-route-server-deferred.md) | Azure Route Server in a separate lab | Accepted (owner decision, 2026-12-05) |
| [ADR-012](ADR-012-expressroute-built-last.md) | ExpressRoute built last in a short paid window | Superseded by ADR-015 |
| [ADR-013](ADR-013-branch-in-spain-central.md) | Branch network in Spain Central | Accepted (owner decision, 2026-12-12) |
| [ADR-014](ADR-014-mixed-operating-systems-in-spokes.md) | Linux in Spoke 1, Windows Server in Spoke 2 | Accepted (owner decision, 2026-12-12) |
| [ADR-015](ADR-015-head-office-expressroute-removed.md) | Head office over ExpressRoute removed | Accepted (owner decision, December 2026) |

**Status values:** Accepted (confirmed by the owner), Proposed (recommended, awaiting confirmation), Open (decided at build), Superseded.
| 0.2 | 2026-12-12 | ADR-004 rewritten for Equinix; ADR-012 to ADR-014 added |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
| 0.4 | 2026-12-20 | ADR-015 added; ADR-004 and ADR-012 superseded |
| 0.5 | 2026-12-22 | ADR-015 updated with the full ExpressRoute story and screenshots |
