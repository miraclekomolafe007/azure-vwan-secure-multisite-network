# RB-02: Add a new spoke virtual network

| Field | Value |
| --- | --- |
| Document ID | RB-02 |
| Version | 0.3 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Attach a new application network to the hub |
| Use when | A new workload needs a network |
| Roles | Cloud engineer (R), Network engineer (R), Security engineer (C) |
| Change type | Normal change |

## Prerequisites

- A free prefix from the address register that overlaps nothing
- Application owner and the required access list approved
- Routing intent is on, so the connection must leave route table fields empty

## Procedure

1. Allocate the prefix in the address register.
2. Create the virtual network and workload subnet (named `snet-<spoke>`, for example snet-spoke1). Give VMs no public IP.
3. Create an NSG for the subnet with allow rules for the approved sources and an explicit inbound deny at priority 4000. Attach it to the subnet.
4. Create an IP group for the new prefix.
5. In the hub, add a virtual network connection. Leave the associated and propagated route table fields empty.
6. Add the firewall rules through [RB-03](RB-03-change-firewall-rule.md).
7. Test an allowed path and a path that must be denied. Run IP flow verify on the NSG.
8. Update the registers, the access matrix, the rule table and the as-built record.

## Verification

- Connection shows Succeeded
- The spoke prefix is in the hub's effective routes
- Allowed test passes and the deny test fails with the expected rule

## Rollback

Delete the hub connection, then the firewall rules, IP group and NSG, then the virtual network.

## Records

Change record, updated register and matrix, test evidence.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-12 | Subnet naming aligned with the governance standard |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
