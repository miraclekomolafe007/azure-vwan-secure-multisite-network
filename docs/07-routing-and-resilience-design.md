# Routing and Resilience Design

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-NET-002 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-HLD-001, LAB3-LLD-001, LAB3-TST-001 |

## 1. Route exchange by site

| Site | Protocol | Advertises to the hub | Learns from the hub | Notes |
| --- | --- | --- | --- | --- |
| Head office (Equinix Fabric Cloud Router) | BGP over ExpressRoute private peering (primary /30 only) | 10.40.0.0/24 (if the router can originate it) | Azure prefixes | Specific prefix only, never the RFC 1918 aggregates. Present only during the Phase 8 window |
| Branch | BGP over two IPsec tunnels | 10.20.0.0/24 and 10.20.1.0/24 | Azure and other site prefixes | AS 65020, loopback 10.20.255.1 |
| AWS | BGP over IPsec (static fallback) | 10.30.0.0/16 (VPC CIDR) | Azure and other site prefixes | Virtual private gateway ASN 64512. Route propagation on the VPC route table |
| Spokes | Virtual network connection | VNet prefixes | Routes through the hub | No route tables on the spokes |
| Remote user | P2S client profile | Pool 172.16.100.0/24 (hub knows it) | Routes in the downloaded profile | Re-import the profile after routing intent changes |

What each site learns depends on the branch-to-branch setting and routing intent. Confirm by reading each site's learned routes at build, and record them in the [as-built record](16-as-built-record.md).

## 2. How routing intent changes the flow

Before routing intent, traffic between connected sites and spokes crosses the hub router directly. After routing intent for private traffic is enabled, the default route table sends 10.0.0.0/8, 172.16.0.0/12 and 192.168.0.0/16 to the firewall, so every private path is inspected. The test that proves this: a ping from the branch client to Spoke 1 creates a firewall log entry after routing intent and did not before.

## 3. Path selection

When the hub learns the same prefix from more than one connection type, it uses its route selection algorithm and the hub routing preference setting. Microsoft's documented default preference order is ExpressRoute, then VPN, then AS path. **Verify the live setting and record it.** This lab does not create overlapping prefixes between sites, so the order only matters during failure drills and in a production design with ExpressRoute plus VPN backup.

## 4. Failure modes and expected behaviour

| ID | Failure | Effect | Detection | Expected behaviour | Drill |
| --- | --- | --- | --- | --- | --- |
| FM-1 | One branch tunnel down | Traffic moves to the other tunnel | Tunnel alert, BGP dashboard | Short gap, then BGP reroutes | Take vti41 down, then bring it back |
| FM-2 | Branch router down | Branch unreachable | Both tunnels down | No automatic recovery (single router) | Not drilled |
| FM-3 | ExpressRoute circuit or provider outage | Head office unreachable | BGP availability alert | No backup path. Accepted for the lab | Not drilled |
| FM-4 | One AWS tunnel down | Traffic uses the other tunnel if both are up | Tunnel state in AWS and Azure | Reroute by BGP | Disable one tunnel |
| FM-5 | Hub VPN gateway instance 0 maintenance | AWS tunnels drop (single customer gateway) | Tunnel alert | AWS unreachable until the instance returns. Branch stays up on instance 1 | Not drilled |
| FM-6 | A firewall allow rule is removed | Path blocked | Deny with no matching rule in the log | Test fails, log shows default deny | Delete allow-branch-to-all, repeat B1 |
| FM-7 | Collection priorities swapped | Deny rules lose to allow | Test D1 passes when it should fail | Remote user reaches Spoke 1 | Swap priorities, repeat D1 |
| FM-8 | Remote user disconnects | Session ends | Client | Reconnect gets an address from the pool | Disconnect, reconnect, repeat P1 |
| FM-9 | A site advertises an RFC 1918 aggregate | Conflicts with routing intent | Effective routes | Advertise specific prefixes | Not drilled |
| FM-10 | Log delivery stops | Decisions not visible | No-log alert | Fix diagnostics | Not drilled |

Do not drill removal of routing intent. It cannot be undone.

## 5. Recovery targets

This is a proof of design with no business data and no service level. Recovery times are measured during the drills and recorded in the test results, not promised in advance. For reference, Microsoft documents a 99.95 percent service level for the hub routing infrastructure.

| Objective | Lab position |
| --- | --- |
| RPO | Not applicable. The network holds no data |
| RTO, tunnel failover (FM-1, FM-4) | Measured in the drill and recorded |
| RTO, other failures | No automatic recovery. Manual rebuild from code |

## 6. What production would add

| Gap in the lab | Production control |
| --- | --- |
| Single ExpressRoute circuit | Second circuit in a different peering location, or a VPN backup with BGP preference set so ExpressRoute wins and VPN takes over on failure |
| One AWS customer gateway | Two customer gateways, one per hub instance, giving four tunnels |
| Single branch router and ISP | Redundant routers and links |
| No zone design for firewall | Firewall SKU and region chosen for the availability target |
| Single hub and region | Second hub in another region with hub-to-hub connectivity |
| No DNS design | DNS resolver, custom DNS for spokes and point-to-site |
| ExpressRoute not encrypted | MACsec or IPsec over ExpressRoute where policy demands it |
| No DDoS plan on the hub | DDoS protection on spoke public IPs, and an internet edge design |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; head office path exists only in the ExpressRoute window |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
