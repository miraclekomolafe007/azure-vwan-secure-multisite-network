# Low-Level Design

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-LLD-001 |
| Version | 0.4 |
| Status | Design baseline |
| Owner (role) | Cloud network engineer |
| Last updated | 2026-12-16 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-HLD-001, LAB3-NET-001, LAB3-SEC-001 |

Values marked **(set at build)** are not fixed in the design and are recorded in the [as-built record](16-as-built-record.md). Values marked **(verify)** are open items to confirm on screen.

## 1. Resource groups

| Resource group | Contents | Reason |
| --- | --- | --- |
| RG-LAB3-HUB | Virtual WAN, hub, the ExpressRoute, site-to-site and point-to-site gateways, firewall, firewall policy, VPN sites, the ExpressRoute circuit, everything that bills by the hour | One delete removes the paid resources |
| RG-LAB3-EDGE | Every spoke and branch resource: spoke virtual networks, branch virtual network, VMs, NSGs, route table, IP groups, Log Analytics workspace (LAW-LAB-3) | Cheap resources that are built first |

Regions: hub, spokes and both resource groups in **East US**. The branch virtual network is in **Spain Central** (fallback Central US if the portal offers no small VM size there) to mimic a distant site ([ADR-013](adr/ADR-013-branch-in-spain-central.md)). The Equinix router is in Ashburn, whose Azure peering location is Washington DC. AWS is in us-east-1.

## 2. Virtual WAN

| Setting | Value |
| --- | --- |
| Name | vwan-lab3 |
| Type | Standard (required for ExpressRoute, VPN between sites and routing intent) |
| Branch-to-branch traffic | Enabled (default for Standard). Verify, because ExpressRoute and VPN transit depends on it |

## 3. Virtual hub

| Setting | Value |
| --- | --- |
| Name | hub-lab3 |
| Address space | 10.10.0.0/22. Minimum with Azure Firewall in the hub. Cannot be edited after creation ([ADR-003](adr/ADR-003-hub-address-space-22.md)) |
| Hub capacity | Default (2 routing infrastructure units). Not changed in this lab |
| Hub routing preference | Default. Verify in the portal and record in [LAB3-NET-002](07-routing-and-resilience-design.md) |

## 4. Gateways in the hub

| Gateway | Scale units | Notes |
| --- | --- | --- |
| Site-to-site VPN | 1 | ASN 65515. Two instances, each with its own public IP and BGP peer address. Custom BGP addresses 169.254.21.2 and 169.254.22.2 are set for the AWS links |
| ExpressRoute | 1 | Added in Phase 8 only, so the hourly charge is short. Connects to the circuit by authorization key |
| Point-to-site VPN | 1 | OpenVPN, Microsoft Entra ID authentication, client pool 172.16.100.0/24 |

## 5. Azure Firewall and policy

| Setting | Value |
| --- | --- |
| Deployment | Managed firewall in the hub (secured hub) |
| SKU | Standard ([ADR-008](adr/ADR-008-azure-firewall-sku.md), owner decision 2026-12-16). Policy tier must match |
| Policy name | **(set at build)** |
| Default action | Deny |
| Rule collection group | One network rule collection group |
| Collections | deny at priority 100, allow at priority 200 |
| Rule construction | Network rules using IP groups |
| Diagnostics | All firewall log categories to Log Analytics, resource-specific tables |

IP groups and rules: see [LAB3-SEC-001](05-security-and-access-policy.md) sections 4 and 5. Image: [firewall-rule-table.jpg](images/firewall-rule-table.jpg).

## 6. Routing intent

| Setting | Value |
| --- | --- |
| Private traffic | Azure Firewall |
| Internet traffic | Not set |
| Result to verify | In the default route table, 10.0.0.0/8, 172.16.0.0/12 and 192.168.0.0/16 point to the firewall |

**Preconditions** (Microsoft): no custom route tables on the hub, no static routes whose next hop is a VNet connection, firewall provisioning succeeded. New or updated VNet connections must have the associated and propagated route table fields empty.

**Rules for sites that advertise to the hub:** do not advertise the exact RFC 1918 aggregates (10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16). Advertise specific subnets. The head office /24, the branch /24 prefixes and the AWS VPC prefix comply.

**Irreversible:** removing routing intent cannot be undone. Save the hub configuration before enabling it.

## 7. Virtual network connections

| Connection | Virtual network | Routing configuration |
| --- | --- | --- |
| conn-spoke1 | vnet-spoke1 | Default |
| conn-spoke2 | vnet-spoke2 | Default |

## 8. ExpressRoute

| Setting | Value |
| --- | --- |
| Circuit | Provider Equinix, bandwidth 50 Mbps, SKU Standard, metered billing. Created last, in Phase 8, after the upgrade to pay-as-you-go, and deleted the same day ([ADR-012](adr/ADR-012-expressroute-built-last.md)) |
| Peering location | Washington DC, the Azure location for the Equinix Ashburn router. Whether Global Reach is needed with one circuit is open (current reading: not needed). **(set at build, verify)** |
| Hub region | Same geopolitical region as the peering location (required for a Standard circuit) |
| Private peering | Primary 192.168.50.0/30 (Cloud Router 192.168.50.1, Microsoft 192.168.50.2), secondary 192.168.50.4/30 (required by the Azure form, not connected). VLAN and the Cloud Router ASN **(set at build)**. The ASN must not be 65515 to 65520 or 12076 |
| Hub connection | By authorization key (authorization name hub-lab3) |
| Equinix side | Fabric Cloud Router in Ashburn. Connection made with the service key (Quick Connect to ExpressRoute). It shows PENDING_BGP_PEERING until Azure private peering is configured. A single connection has no Azure SLA |
| Head office prefix | 10.40.0.0/24 announced by BGP from the Equinix Fabric Cloud Router, if it can originate a prefix **(verify)** |

## 9. Branch (site-to-site VPN with BGP)

**Azure side**

| Setting | Value |
| --- | --- |
| VPN site | site-branch, device vendor Other, private address space empty (BGP carries prefixes) |
| Link | link-branch, speed 100, public IP of the branch router (static) |
| BGP | On. Link ASN 65020. Link BGP address 10.20.255.1 (loopback, differs from the device IP) |
| Connection | IKEv2, BGP on, pre-shared key kept outside the repository |

**Branch router (10.20.0.4)**

| Setting | Value |
| --- | --- |
| Software | strongSwan (IKEv2, policy-less route-based tunnels with marks) and FRR (BGP) |
| Tunnels | vti41 to hub instance 0, vti42 to hub instance 1. One tunnel to each gateway instance |
| BGP | AS 65020, router-id 10.20.255.1, update-source loopback, eBGP multihop, peers are the two hub BGP addresses |
| Advertised | 10.20.0.0/24 and 10.20.1.0/24 |
| NIC and OS | Ubuntu Server 24.04 LTS (22.04 as second choice), small B-series size, Standard static public IP, SSH key kept out of the repository. IP forwarding on in Azure and in the guest. NSG allows UDP 500 and 4500 |
| Client subnet routing | Route table rt-branch-lan on snet-lan: 10.0.0.0/8, 172.16.100.0/24 and 192.168.0.0/16 to next hop 10.20.0.4 (virtual appliance) |
| Configuration files | Exported to `code/router-configs/` after the build, with keys and public IPs redacted |

## 10. AWS (site-to-site VPN with BGP)

| Setting | Value |
| --- | --- |
| VPC | vpc-lab3, 10.30.0.0/16, subnet snet-lab3 10.30.1.0/24, internet gateway igw-lab3 for updates and admin only |
| Virtual private gateway | vgw-lab3, ASN 64512, route propagation enabled on the route table |
| Customer gateway | cgw-hub-0: public IP of hub VPN gateway instance 0, BGP ASN 65515 ([ADR-010](adr/ADR-010-single-aws-customer-gateway.md)) |
| VPN connection | vpn-lab3-1, dynamic routing (BGP), IPv4 |
| Tunnel inside CIDRs | Tunnel 1 169.254.21.0/30, tunnel 2 169.254.22.0/30. AWS uses .1, Azure uses .2 |
| Lifetimes | IKE and IPsec lifetimes 3600 seconds or less. Apply a custom IPsec policy on the Azure link if tunnels flap. **(verify the AWS cap)** |
| Azure VPN site | site-aws with two links, BGP on, ASN 64512, BGP addresses 169.254.21.1 and 169.254.22.1 |
| Custom BGP addresses on the hub gateway | 169.254.21.2 and 169.254.22.2 on the instance that matches the customer gateway (portal only) |
| Server | ec2-lab3 at 10.30.1.10. Security group sg-lab3: ICMP and SSH from 10.0.0.0/8 and the administrator's address only |
| Fallback | Static routing: AWS static routes 10.10.0.0/22, 10.11.0.0/16, 10.12.0.0/16, 172.16.100.0/24. VPN site address space 10.30.0.0/16. BGP is lost |
| Expected behaviour **(verify)** | Each hub link creates tunnels to both gateway instances, so only the tunnels that match the customer gateway come up |

## 11. Point-to-site (remote user)

| Setting | Value |
| --- | --- |
| User VPN configuration | OpenVPN, Microsoft Entra ID authentication ([ADR-009](adr/ADR-009-remote-user-authentication.md)) |
| Client | Azure VPN Client (required for Entra authentication) |
| Address pool | 172.16.100.0/24 |
| Scale unit | 1 |
| Profile | Download and import after routing intent is enabled so the client holds current routes |
| Tenant, audience, issuer | Copied from the portal screen. Never typed from memory |

## 12. Name resolution (accepted gap)

A Virtual WAN hub does not provide name resolution. The lab tests use IP addresses, so no DNS design is built. A production design would add a DNS resolver in a shared-services network, custom DNS on the spoke networks, and DNS servers in the point-to-site profile. Recorded as risk R-15.

## 13. Tunnel MTU and MSS (to validate)

IPsec and OpenVPN reduce the usable packet size. If large transfers stall while pings succeed, clamp TCP MSS on the branch router and note the value in the as-built record. Not verified in the lab design.

## 14. Spoke network security groups

| NSG | Attached to | Inbound rules |
| --- | --- | --- |
| nsg-spoke1 | 10.11.1.0/24 | Priority 100 to 120: allow ICMP and TCP 22 from 10.40.0.0/24 and 10.20.0.0/16 to 10.11.1.4. Priority 4000: deny Any to Any, any protocol |
| nsg-spoke2 | 10.12.1.0/24 | Priority 100 to 130: allow ICMP and TCP 80, 443 from 10.40.0.0/24, 10.20.0.0/16 and 172.16.100.0/24 to 10.12.1.4. No port 22 (Windows) and no 3389: RDP is deliberately closed and the VM is prepared with Run command. Priority 4000: deny Any to Any, any protocol |

- The VM network interfaces carry no NSG, so the subnet NSG is the only one.
- Spoke 1 VM: Ubuntu Linux at 10.11.1.4 in snet-spoke1. Spoke 2 app server: Windows Server at 10.12.1.4 in snet-spoke2, with IIS installed and an ICMPv4 echo rule added in Windows Firewall through Run command (Windows blocks ping by default). Neither VM has a public IP.
- Outbound rules stay at their defaults.
- The explicit deny at 4000 is mandatory. Azure's built-in AllowVnetInBound rule would otherwise admit every prefix learned through the hub.
- Source address assumption **(verify)**: the firewall does not translate private-to-private traffic handled by network rules, so the NSG sees the original source address. If a test is blocked unexpectedly, compare the source in the firewall log with Network Watcher IP flow verify.

## 15. Logging and monitoring settings

| Source | Destination | Notes |
| --- | --- | --- |
| Azure Firewall, all log categories | Log Analytics, resource-specific tables | Enabled at hub creation |
| Site-to-site, ExpressRoute and point-to-site gateways | Log Analytics | Gateway, tunnel, route, IKE and P2S diagnostic categories. Enable at hub creation |
| NSG flow logs | Storage or Log Analytics | Optional in the lab |
| Network Watcher | On demand | IP flow verify, effective security rules, connection troubleshoot |

Queries and alert rules: [LAB3-OPS-001](08-monitoring-and-alerting.md).

## 16. Open items to verify at build

| # | Item | Fallback |
| --- | --- | --- |
| V-1 | Azure Firewall Basic accepted by the hub and by routing intent | Not tested. Standard chosen (ADR-008) |
| V-2 | Portal prices match the planning figures | Re-plan the window |
| V-3 | BGP over AWS link-local addresses works with the hub | Static routes |
| V-4 | The Equinix Cloud Router has a ping or traceroute tool and can originate 10.40.0.0/24 | Prove with BGP state, received routes and firewall logs |
| V-5 | The NSG sees the original source address | Adjust NSG sources |
| V-6 | Default deny for spoke-to-spoke and AWS-initiated traffic is the wanted policy | Add rules, update ADR-007 |
| V-7 | Global Reach at the peering location, and whether it is needed with a single circuit | Record the result; use another location only if it blocks transit |
| V-8 | Hub routing preference default | Record actual value |
| V-9 | Remaining credit survives the upgrade to pay-as-you-go | Plan for card charges |
| V-10 | The Equinix trial offers Standard (not only Metro) at Washington DC | Choose the offered option and record it |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; branch router OS; resource groups RG-LAB3-HUB and RG-LAB3-SPOKE; regions; ExpressRoute built last; VM operating systems and subnet names; open items V-9, V-10 |
| 0.3 | 2026-12-13 | Resource group RG-LAB3-SPOKE renamed RG-LAB3-EDGE (owner correction); every spoke and branch resource is in EDGE, and the gateways and firewall are in RG-LAB3-HUB; project renamed from Lab 3.1 to Lab 3 (document IDs and resource names updated) |
| 0.4 | 2026-12-16 | Firewall SKU decided: Standard (owner decision 2026-12-16) |
