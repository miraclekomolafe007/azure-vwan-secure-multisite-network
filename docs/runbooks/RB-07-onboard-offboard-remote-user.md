# RB-07: Onboard and offboard a remote user

| Field | Value |
| --- | --- |
| Document ID | RB-07 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Give or remove point-to-site access |
| Use when | A person joins, changes role or leaves |
| Roles | Identity admin (R), Network engineer (R), Security engineer (A) |
| Change type | Standard change |

## Prerequisites

- Approved access request
- Laptop with the Azure VPN Client

## Procedure

1. **Onboard:** grant the user access through the Microsoft Entra group or application assignment used for the VPN sign-in.
2. Download the current point-to-site profile from the Virtual WAN. Always use the latest profile, because routes change after routing intent or new spokes.
3. Import the profile into the Azure VPN Client and connect with the user's Entra account.
4. Confirm the client holds an address in 172.16.100.0/24.
5. Test the allowed path (10.12.1.4) and one denied path.
6. **Offboard:** remove the user from the group or application assignment, revoke sessions in Entra, and confirm the client can no longer connect.
7. Record the change.

## Verification

- Connected client has a pool address
- P1 passes and D1 fails
- After offboarding the user cannot connect

## Rollback

Restore or remove the assignment.

## Records

Access request and change record.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
