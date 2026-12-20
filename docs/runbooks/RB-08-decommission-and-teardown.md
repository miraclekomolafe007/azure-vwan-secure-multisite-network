# RB-08: Decommission and teardown

| Field | Value |
| --- | --- |
| Document ID | RB-08 |
| Version | 0.3 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Remove everything that bills, in the order Azure accepts |
| Use when | End of the build window, or an emergency back-out |
| Roles | Network engineer (R), Cost owner (A) |
| Change type | Normal change |

## Prerequisites

- Evidence captured and redacted
- Resource locks removed
- Exports and code saved first (Terraform export to `03-build/iac`), because deletion cannot be undone

## Procedure

1. Remove any CanNotDelete locks on the hub, firewall and policy.
2. ExpressRoute first (it bills the most and the longest): delete the ExpressRoute connection from the hub, then in Equinix delete the virtual connection. Wait until the circuit's provider status shows Not provisioned, then delete the circuit, then delete the ExpressRoute gateway. Check the cost page.
3. Disconnect the remote user. Delete the VPN site connections for the branch and AWS.
4. Delete the virtual network connections.
5. Delete the hub. This removes the gateways and the firewall. The clock runs until it finishes.
6. Delete the Virtual WAN, then RG-LAB3-HUB.
7. In Equinix, delete the Fabric Cloud Router. Cancel the Equinix subscription in AWS Marketplace before 2027-02-09.
8. In AWS, delete the VPN connection, detach and delete the virtual private gateway, delete the customer gateway, terminate the EC2 instance and delete the VPC. Remove the administrator rule from the security group.
9. Delete RG-LAB3-EDGE (spokes and branch).
10. Search for orphans by tag and by name: public IP addresses, network interfaces, disks, route tables, NSGs.
11. Check the Azure cost page and the AWS billing page the same day, after one day and after three days. After the next invoice, cancel the Azure subscription or keep a small alert.

## Verification

- No resource with the lab tag remains
- Cost pages show nothing still running
- Next-day check clean

## Rollback

Not applicable. To rebuild, use the code export and the change plan.

## Records

Teardown section of the [as-built record](../16-as-built-record.md) and the cost record.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-12 | ExpressRoute and Equinix deleted first; resource group names; three-day cost check; AWS Marketplace cancellation |
| 0.3 | 2026-12-13 | Resource group RG-LAB3-SPOKE renamed RG-LAB3-EDGE (owner correction); project renamed from Lab 3.1 to Lab 3 (document IDs and resource names updated) |
