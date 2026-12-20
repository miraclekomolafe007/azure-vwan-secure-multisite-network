# RB-01: Add a new branch site (site-to-site VPN with BGP)

| Field | Value |
| --- | --- |
| Document ID | RB-01 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Connect another branch to the hub with IPsec and BGP |
| Use when | A new office needs access to the hub |
| Roles | Network engineer (R), Security engineer (C), Change approver (A) |
| Change type | Normal change |

## Prerequisites

- A free prefix from the [address register](../04-ip-addressing-and-asn-register.md) and an unused private ASN
- A branch router with a static public IP, IP forwarding on, UDP 500 and 4500 allowed
- A generated pre-shared key stored outside the repository
- Approved change record

## Procedure

1. Allocate the branch prefix and ASN in the address register.
2. Add an IP group for the branch prefix (for example ipg-branch2).
3. In the Virtual WAN, create a VPN site: device vendor Other, one link with the router's public IP, BGP on, the branch ASN and a loopback BGP address that differs from the public IP.
4. In the hub's VPN (site-to-site) page, connect the site: IKEv2, the pre-shared key, BGP on.
5. Download the VPN configuration and note both gateway instance public IPs and BGP peer addresses.
6. On the router, configure one tunnel to each gateway instance and BGP to both peer addresses. Advertise only specific prefixes, never the RFC 1918 aggregates.
7. Add firewall rules for the new site through [RB-03](RB-03-change-firewall-rule.md). Nothing is reachable until a rule allows it.
8. Run the branch tests: reach the allowed spokes, confirm denied paths stay denied.
9. Update the registers, the access matrix and the as-built record.

## Verification

- Both tunnels established and BGP peers Connected in the hub dashboard
- The hub's effective routes list the branch prefixes
- Firewall log shows the test traffic with the expected rule

## Rollback

Delete the VPN connection and the VPN site in the hub. Remove the firewall rules and the IP group. Stop the tunnels on the router.

## Records

Change record, updated register, test evidence.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
