# High-Level Design

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-HLD-001 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-PMO-001, LAB3-LLD-001, LAB3-SEC-001, ADR-001 to ADR-014 |

## 1. Purpose

This document explains what is built and why. Exact values are in the [low-level design](03-low-level-design.md).

## 2. Requirements

**Functional**

| ID | Requirement |
| --- | --- |
| FR-01 | Head office can reach the branch, Spoke 1, Spoke 2 and AWS |
| FR-02 | The branch can reach head office, Spoke 1, Spoke 2 and AWS |
| FR-03 | The remote user can reach only the Spoke 2 app server (10.12.1.4), head office and the branch, and is blocked from Spoke 1 and AWS |
| FR-04 | One firewall policy decides every inter-site path |
| FR-05 | Each deny decision is logged and names the rule that caused it |
| FR-06 | Spoke-to-spoke and AWS-initiated traffic is denied unless a rule allows it (assumption A-1) |

**Non-functional**

| ID | Requirement |
| --- | --- |
| NFR-01 | Dynamic routing (BGP) on ExpressRoute and both site-to-site VPNs, with a static fallback for AWS |
| NFR-02 | VPN paths are encrypted in transit (IPsec for site-to-site, OpenVPN over TLS for point-to-site) |
| NFR-03 | Spoke workloads have no public IP addresses |
| NFR-04 | Firewall and gateway logs go to a central workspace |
| NFR-05 | A second control layer (spoke NSGs) limits the damage of a wrong firewall rule |
| NFR-06 | Azure spend stays within the cap; all resources are removed after testing |
| NFR-07 | The build is reproducible from code exported after the build |

## 3. Architecture

![Logical architecture](images/architecture-diagram.png)

Animated traffic flows: [images/architecture-traffic-flow.gif](images/architecture-traffic-flow.gif)

**Design in one paragraph.** One Virtual WAN (Standard) holds one hub. The hub contains a site-to-site VPN gateway, an ExpressRoute gateway, a point-to-site VPN gateway and an Azure Firewall. Two spokes attach by virtual network connections. Head office arrives over ExpressRoute, the branch and AWS over IPsec VPN with BGP, and the remote user over OpenVPN. Routing intent forces all private traffic through the firewall, and the firewall policy is the single place where paths are allowed or denied. Spoke NSGs are a second layer.

## 4. Components

| Component | Role | Real or simulated |
| --- | --- | --- |
| Virtual WAN hub (secured) | Central routing and inspection | Real |
| Azure Firewall and policy | Decides every path | Real |
| ExpressRoute circuit and hub gateway | Private link to head office (50 Mbps, created last, deleted the same day) | Real |
| Equinix Fabric Cloud Router (Ashburn) | Head office stand-in; announces 10.40.0.0/24 if it can originate a prefix | Simulated |
| Branch router (strongSwan, FRR) | Branch office over site-to-site VPN | Simulated |
| AWS VPC, virtual private gateway, EC2 | Second cloud over site-to-site VPN | Real |
| Point-to-site gateway and Azure VPN Client | Remote user | Real |
| Spoke 1 (Ubuntu Linux VM) and Spoke 2 (Windows Server with IIS) with NSGs | Application networks in East US | Real |
| Log Analytics workspace | Central logs | Real |

## 5. Traffic flows

| Flow | Path | Control point |
| --- | --- | --- |
| F-1 Head office to a spoke | Equinix Cloud Router, ExpressRoute circuit, hub ER gateway, hub router, firewall, spoke connection, spoke | Firewall policy, then spoke NSG |
| F-2 Branch to a spoke or AWS | Branch router, IPsec tunnel, hub VPN gateway, hub router, firewall, destination | Firewall policy, then spoke NSG |
| F-3 AWS to Azure (replies only) | AWS VPC, virtual private gateway, IPsec tunnel, hub VPN gateway, firewall | Firewall policy (stateful replies) |
| F-4 Remote user to Spoke 2 | Azure VPN Client, hub P2S gateway, hub router, firewall, Spoke 2 | Firewall policy, then Spoke 2 NSG |
| F-5 Remote user to Spoke 1 or AWS | Same path as F-4 | Denied by named firewall rule |
| F-6 Spoke to spoke | Spoke, hub router, firewall | Denied by default |

## 6. Routing model

- The hub router is the single routing brain. It learns prefixes by BGP from ExpressRoute, the branch and AWS, and from the virtual network connections.
- Routing intent for private traffic programs 10.0.0.0/8, 172.16.0.0/12 and 192.168.0.0/16 to the firewall in the default route table. Every private path therefore passes the firewall.
- Internet traffic is not sent through the firewall (no internet inspection requirement).
- Spokes have no route tables of their own. The hub supplies the routes.
- Details and failure behaviour: [LAB3-NET-002](07-routing-and-resilience-design.md).

## 7. Security model

- **Layer 1, firewall policy.** Network rules built on IP groups. Explicit deny collection at priority 100 above an allow collection at priority 200. Default deny.
- **Layer 2, spoke NSGs.** Allow rules for the intended sources and an explicit deny at priority 4000. The explicit deny is needed because Azure's built-in AllowVnetInBound rule treats prefixes learned through the hub as part of the virtual network.
- **Identity.** Remote users sign in with Microsoft Entra ID.
- **Logging.** All firewall rule decisions and gateway diagnostics go to Log Analytics.
- Full detail: [LAB3-SEC-001](05-security-and-access-policy.md).

## 8. Key design decisions

| ADR | Decision | Status |
| --- | --- | --- |
| [001](adr/ADR-001-secured-virtual-wan-hub.md) | Secured Virtual WAN hub with Azure Firewall | Accepted |
| [002](adr/ADR-002-routing-intent-private-traffic.md) | Routing intent for private traffic | Accepted |
| [003](adr/ADR-003-hub-address-space-22.md) | Hub address space 10.10.0.0/22 | Accepted |
| [004](adr/ADR-004-equinix-fabric-cloud-router-as-head-office.md) | Equinix Fabric Cloud Router as head office | Accepted |
| [005](adr/ADR-005-aws-second-cloud.md) | AWS as the second cloud over site-to-site VPN | Accepted |
| [006](adr/ADR-006-spoke-nsg-second-layer.md) | Spoke NSGs as a second layer | Proposed |
| [007](adr/ADR-007-default-deny-for-unlisted-paths.md) | Default deny for unlisted paths | Proposed |
| [008](adr/ADR-008-azure-firewall-sku.md) | Azure Firewall SKU | Open |
| [009](adr/ADR-009-remote-user-authentication.md) | Remote user authentication | Proposed |
| [010](adr/ADR-010-single-aws-customer-gateway.md) | One AWS customer gateway | Proposed |
| [011](adr/ADR-011-route-server-deferred.md) | Route Server in a separate lab | Accepted |
| [012](adr/ADR-012-expressroute-built-last.md) | ExpressRoute built last in a short paid window | Accepted |
| [013](adr/ADR-013-branch-in-spain-central.md) | Branch network in Spain Central | Accepted |
| [014](adr/ADR-014-mixed-operating-systems-in-spokes.md) | Linux in Spoke 1, Windows Server in Spoke 2 | Accepted |

## 9. Availability and resilience (summary)

The lab is a proof of design, not a production service. It has one ExpressRoute circuit with no backup path, and one AWS customer gateway. The branch uses two tunnels, one to each hub gateway instance. [LAB3-NET-002](07-routing-and-resilience-design.md) lists failure modes, expected behaviour and what production would add.

## 10. Observability (summary)

Firewall logs (resource-specific tables), VPN, ExpressRoute and point-to-site diagnostics, and Network Watcher tools feed a single workspace. Alert rules and queries are in [LAB3-OPS-001](08-monitoring-and-alerting.md).

## 11. Limitations and open items

1. Head office is a router, not an office. Nothing real sits behind it, so tests may be proven with routes and firewall logs when no reply is possible.
2. No backup path to head office.
3. Open verification items: Azure Firewall Basic with routing intent, current prices, BGP over AWS link-local addresses, source address seen by the spoke NSGs, and the default-deny assumption. Each is tracked in the [risk register](09-risk-register.md).

## 12. Requirements traceability

| Requirement | Design element | Test |
| --- | --- | --- |
| FR-01 | ER connection, allow-hq-to-all | B4, H1 |
| FR-02 | Branch VPN, allow-branch-to-all | B1, B2, B3 |
| FR-03 | P2S gateway, allow-p2s-app, allow-p2s-sites, deny-p2s-spoke1, deny-p2s-aws | P1, P2, P3, D1, D2, D6 |
| FR-04 | Routing intent, one policy | Effective routes check, B1 firewall log entry |
| FR-05 | Deny collection at priority 100, diagnostics | D1, D2 |
| FR-06 | Default deny | D3, D4, D5, D6 |
| NFR-01 | BGP on all three links | Effective routes, BGP dashboards |
| NFR-02 | IPsec, OpenVPN | Tunnel status |
| NFR-03 | No public IP on spoke VMs | Review of NIC settings |
| NFR-04 | Diagnostic settings | Log query returns entries |
| NFR-05 | Spoke NSGs | N1 to N4 |
| NFR-06 | Budget alerts, same-day teardown | Cost record |
| NFR-07 | Terraform export | Code in the repository |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix Fabric Cloud Router replaces Megaport; ADR-004 renamed; spoke operating systems recorded |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
