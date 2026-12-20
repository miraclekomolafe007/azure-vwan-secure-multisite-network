# RB-04: Rotate a VPN pre-shared key

| Field | Value |
| --- | --- |
| Document ID | RB-04 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Replace the secret of a site-to-site tunnel |
| Use when | Quarterly rotation, suspected exposure, staff change |
| Roles | Network engineer (R), Security engineer (A) |
| Change type | Normal change with a short outage per tunnel |

## Prerequisites

- A new random key of at least 32 characters, stored in the password manager
- Agreed window. The tunnel drops while keys differ
- Access to both ends

## Procedure

1. Record the current tunnel state and BGP state.
2. Generate the new key and store it. Do not paste it into chat, tickets or screenshots.
3. Update the key on the Azure side: edit the VPN site connection on the hub and set the new pre-shared key.
4. Update the key on the remote device immediately afterwards. For the branch, edit the secrets file and restart the IPsec service. For AWS, edit the tunnel options for that tunnel.
5. Wait for the tunnel to establish and BGP to return. Rotate the second tunnel of the pair only after the first is stable.
6. Delete the old key from the password manager after verification.

## Verification

- Tunnel established and BGP peer Connected
- Routes are back in the hub's effective routes
- Test traffic passes

## Rollback

Set the previous key on both ends. Keep it until the new key is verified.

## Records

Change record with the date, the tunnels rotated and the verification evidence. Never record the key itself.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
