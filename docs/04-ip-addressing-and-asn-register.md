# IP Addressing and ASN Register

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-NET-001 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-LLD-001, LAB3-SEC-001 |

## 1. Registers (black and white, print-ready)

![IP addressing register](images/ip-addressing-table.jpg)

![BGP and ASN register](images/bgp-asn-register.jpg)

Regions: hub, spokes and both resource groups in East US; branch in Spain Central; AWS in us-east-1; Equinix router in Ashburn.

## 2. Addressing principles

1. No two ranges overlap, so no route is ambiguous.
2. Every range sits inside one of the three private aggregates (10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16) so routing intent covers it.
3. The hub uses a /22, the minimum when Azure Firewall is in the hub. It cannot be changed after creation.
4. Each site has its own block: 10.1x for Azure spokes, 10.20 for the branch, 10.30 for AWS, 10.40 for head office.
5. The point-to-site pool has its own range so one firewall rule covers all remote users.
6. The branch BGP address is a loopback, because Virtual WAN rejects a link whose BGP address equals the device IP.
7. AWS tunnels use link-local /30s from 169.254.21.0 to 169.254.22.255, the range Azure reserves for custom BGP addresses.
8. On-premises sites advertise specific prefixes, never the exact RFC 1918 aggregates (routing intent rule).

## 3. Address register (text form)

| Ref | Zone | Name | Prefix / address | Type | Detail |
| --- | --- | --- | --- | --- | --- |
| A-01 | Hub | hub-lab3 | 10.10.0.0/22 | Hub address space | Hub router and Azure Firewall |
| S1-01 | Spoke 1 | vnet-spoke1 | 10.11.0.0/16 | Virtual network | Operations application network |
| S1-02 | Spoke 1 | snet-spoke1 | 10.11.1.0/24 | Subnet | nsg-spoke1 |
| S1-03 | Spoke 1 | test VM (Linux) | 10.11.1.4 | Host | Ubuntu. No public IP |
| S2-01 | Spoke 2 | vnet-spoke2 | 10.12.0.0/16 | Virtual network | Partner application network |
| S2-02 | Spoke 2 | snet-spoke2 | 10.12.1.0/24 | Subnet | nsg-spoke2 |
| S2-03 | Spoke 2 | application server (Windows) | 10.12.1.4 | Host | Windows Server with IIS. No public IP. Only host the remote user may reach in Spoke 2 |
| B-01 | Branch | vnet-branch | 10.20.0.0/16 | Virtual network | Spain Central (fallback Central US) |
| B-02 | Branch | snet-router | 10.20.0.0/24 | Subnet | VPN router |
| B-03 | Branch | snet-lan | 10.20.1.0/24 | Subnet | Branch LAN |
| B-04 | Branch | branch router | 10.20.0.4 | Host | Ubuntu 24.04 LTS, strongSwan and FRR, ASN 65020 |
| B-05 | Branch | router loopback | 10.20.255.1 | BGP address | Differs from the public IP |
| B-06 | Branch | branch client | 10.20.1.4 | Host | snet-lan |
| C-01 | AWS | vpc-lab3 | 10.30.0.0/16 | VPC | |
| C-02 | AWS | snet-lab3 | 10.30.1.0/24 | Subnet | |
| C-03 | AWS | ec2-lab3 | 10.30.1.10 | Host | |
| C-04 | AWS | tunnel 1 inside CIDR | 169.254.21.0/30 | Link-local /30 | AWS .1, Azure .2 |
| C-05 | AWS | tunnel 2 inside CIDR | 169.254.22.0/30 | Link-local /30 | AWS .1, Azure .2 |
| H-01 | HQ | head office test prefix | 10.40.0.0/24 | Advertised prefix | Announced from the Equinix Fabric Cloud Router if it can originate a prefix; test address 10.40.0.1 |
| H-02 | HQ | ExpressRoute primary link | 192.168.50.0/30 | BGP /30 | Cloud Router .1, Microsoft .2. Carries the connection |
| H-03 | HQ | ExpressRoute secondary link | 192.168.50.4/30 | BGP /30 | Entered because the Azure form requires it. Not connected |
| R-01 | Remote user | P2S client pool | 172.16.100.0/24 | Address pool | |

## 4. ASN register (text form)

| Autonomous system | ASN | BGP address | Peers with |
| --- | --- | --- | --- |
| Microsoft Enterprise Edge | 12076 | 192.168.50.2 on the primary /30 | Equinix Fabric Cloud Router |
| Equinix Fabric Cloud Router (head office) | Set at build (not 65515 to 65520 or 12076) | 192.168.50.1 on the primary /30 | Microsoft Enterprise Edge |
| Azure hub router and S2S gateway | 65515 | Assigned by Azure; custom 169.254.21.2 and 169.254.22.2 for AWS | Branch router, AWS |
| Branch router | 65020 | 10.20.255.1 | Hub gateway, both instances |
| AWS virtual private gateway | 64512 | 169.254.21.1 and 169.254.22.1 | Hub gateway instance 0 |

## 5. Proposed reservations (not built, owner to confirm)

| Range | Proposed use |
| --- | --- |
| 10.13.0.0/16 to 10.19.0.0/16 | Additional Azure spokes |
| 10.21.0.0/16 to 10.29.0.0/16 | Additional branch sites |

## 6. Change control

An address change needs an entry in the [change plan](11-change-and-rollback-plan.md) and an update to the images and tables in this document. The hub address space is immutable after creation, so a wrong value means deleting and rebuilding the hub.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; subnet names, operating systems and regions added; ExpressRoute /30 address roles; images regenerated |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
