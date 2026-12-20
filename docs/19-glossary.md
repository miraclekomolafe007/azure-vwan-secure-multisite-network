# Glossary

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-DOC-001 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Documentation owner |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | All documents |

| Term | Meaning |
| --- | --- |
| ADR | Architecture decision record: one short document per design decision |
| APIPA / link-local | Addresses 169.254.0.0/16. Azure reserves 169.254.21.0 to 169.254.22.255 for custom BGP addresses on VPN gateways |
| ASN | Autonomous system number, the identity of a BGP network |
| BGP | Border Gateway Protocol, the dynamic routing protocol used on all three site links |
| CGW | Customer gateway, the AWS object that describes the remote VPN device (here the hub gateway) |
| DPD | Dead peer detection, how IPsec notices a failed peer |
| Equinix Fabric | Equinix's interconnection platform. Its Fabric Cloud Router is a virtual router used here as the head office |
| ExpressRoute | Private connection from a provider to Azure. In this lab it is built last, for one to two hours |
| FCR | Fabric Cloud Router, the Equinix virtual router used here as the head office. The architecture diagram labels it "ECR - HQ Test Prefix" |
| FRR | Free Range Routing, the routing software on the branch router |
| Global Reach | ExpressRoute feature linking circuits. Its location support affects Virtual WAN transit |
| Hub (virtual hub) | The Microsoft-managed router and gateway container at the centre of Virtual WAN |
| IKE / IPsec | Protocols that set up and protect VPN tunnels |
| IP group | A named set of prefixes reused across firewall rules |
| KQL | Kusto Query Language, used in Log Analytics |
| Landing zone | A governed subscription prepared for a workload |
| MSS / MTU | Maximum segment size and maximum transmission unit, the packet size limits |
| NSG | Network security group, a basic allow and deny filter on a subnet or network interface |
| OpenVPN | The VPN protocol used for point-to-site with Entra sign-in |
| P2S | Point-to-site VPN, for individual remote users |
| PIM | Privileged Identity Management, just-in-time role elevation |
| PSK | Pre-shared key, the secret that authenticates an IPsec tunnel |
| RACI | Responsible, accountable, consulted, informed |
| RBAC | Role-based access control |
| Routing intent | Virtual WAN feature that sends private (and optionally internet) traffic through a firewall in the hub |
| S2S | Site-to-site VPN |
| Scale unit | A capacity step for a hub gateway |
| Secured hub | A Virtual WAN hub that contains a firewall |
| Service key | The value Azure creates with an ExpressRoute circuit. The provider uses it to build the connection. Billing starts when it is created |
| SNAT | Source network address translation |
| Spoke | A virtual network connected to the hub |
| VGW | Virtual private gateway, the AWS end of a site-to-site VPN |
| VPN site | The Virtual WAN object that describes a remote VPN device |
| VTI | Virtual tunnel interface, used by the branch router for route-based tunnels |
| Virtual WAN | The Azure service that combines hub, gateways, routing and security |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix terms replace Megaport terms (MCR, VXC removed; FCR, Equinix Fabric and service key added) |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
