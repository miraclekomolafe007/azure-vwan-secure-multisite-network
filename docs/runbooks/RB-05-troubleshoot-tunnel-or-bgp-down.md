# RB-05: Troubleshoot a tunnel or BGP session that is down

| Field | Value |
| --- | --- |
| Document ID | RB-05 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Find the cause of a down tunnel or BGP session in a fixed order |
| Use when | Alert AL-01 or AL-02, or a site loses connectivity |
| Roles | Network operations (R) |
| Change type | Incident |

## Prerequisites

- Access to the hub's gateway diagnostics and to the remote device
- Log Analytics queries Q5 and Q6

## Procedure

1. Tunnel layer: in the hub, read the connection status. On the device read the IPsec status. If no tunnel is established, continue at step 2. If the tunnel is up, go to step 5.
2. Check the device's public IP and that UDP 500 and 4500 are open on the device and its NSG or security group.
3. Compare the pre-shared key, IKE version and proposals on both ends. For AWS, make sure lifetimes are 3600 seconds or less. A tunnel that drops about once an hour suggests a lifetime mismatch.
4. Read the IKE and tunnel diagnostics (Q5, Q6) for the failure reason, for example a proposal mismatch.
5. BGP layer: confirm the BGP address is correct on both ends and differs from the device public IP. For AWS, confirm the custom BGP addresses on the hub gateway match the AWS inside addresses.
6. On the branch router confirm the host routes to the hub BGP peer addresses point at the correct tunnel interface, and that multihop and update-source loopback are set.
7. Check the received-prefix count on both ends. A session that is up with zero prefixes points to a missing advertisement.
8. Read the hub's effective routes. If the prefix is missing, check for an exact RFC 1918 aggregate being advertised.
9. If unresolved after these checks, escalate to Level 3 with the evidence collected.

## Verification

- Tunnel established
- BGP peer Connected with a prefix count above zero
- The site's prefixes appear in the effective routes
- Alert clears

## Rollback

Not applicable. Revert any change made while troubleshooting.

## Records

Incident record: symptom, cause, fix, time to restore. Update this runbook if a new cause was found.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
