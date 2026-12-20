# RB-06: Troubleshoot an allowed path that does not work

| Field | Value |
| --- | --- |
| Document ID | RB-06 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Work through the layers in order: routes, firewall, NSG, host, return path |
| Use when | A listed path fails |
| Roles | Network operations (R) |
| Change type | Incident |

## Prerequisites

- Source and destination addresses and ports
- Access to effective routes, firewall logs and Network Watcher

## Procedure

1. Routes: read the hub's effective routes and confirm the destination prefix is present and the private ranges point to the firewall. Read the effective routes on the source and destination network interfaces.
2. Firewall: query the firewall log (Q2) for the source and destination. If there is an Allow, go to step 3. If there is a Deny, read the rule name. A deny with no matching rule means the allow is missing or has the wrong protocol or port. If there is no entry, traffic is not reaching the firewall: go back to step 1.
3. NSG: run IP flow verify for the destination and read the effective security rules. Confirm the allow rule sits above the deny at priority 4000 and that the source address matches the original source (open item V-5).
4. Host: check the guest firewall, the service and the listening port.
5. Return path: check routes back to the source, the branch router's route table, AWS route propagation and security group, and the remote user's current profile.
6. Fix the failing layer through the proper runbook ([RB-03](RB-03-change-firewall-rule.md) for rules).

## Verification

- The path works and the log shows Allow by the expected rule
- Deny tests still fail

## Rollback

Revert any temporary change.

## Records

Incident record with the layer that failed.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
