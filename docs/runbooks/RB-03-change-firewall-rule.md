# RB-03: Change a firewall rule

| Field | Value |
| --- | --- |
| Document ID | RB-03 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Network operations |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-002, LAB3-CHG-001 |

| Field | Value |
| --- | --- |
| Purpose | Add, edit or remove a rule safely |
| Use when | Access requirements change |
| Roles | Network engineer (R), Security engineer (A), Change approver (C) |
| Change type | Normal change, standard change for pre-approved patterns |

## Prerequisites

- Change record stating source, destination, ports, reason and owner
- Peer review by the Security engineer
- Export of the current rule collection group
- Quiet window or a window agreed with the application owner

## Procedure

1. Export the current policy and keep the file in the change record.
2. Check the request against the [access matrix](../05-security-and-access-policy.md). A request that widens access needs Security approval.
3. Use IP groups, not raw prefixes, and the smallest protocol and port set that works.
4. Place the rule in the correct collection. Deny at priority 100 stays above allow at priority 200.
5. Save the rule and wait for the policy to finish updating.
6. Run the new path test and the full deny group (D1 to D6).
7. Query the firewall log (query Q2) to confirm the rule name that matched.
8. Update the access matrix, rule table and test plan. Close the change record.

## Verification

- The intended traffic is allowed and the log names the new rule
- Every deny test still fails as expected
- Policy shows no error

## Rollback

Re-import the exported policy or recreate the previous rule. Rerun D1 to D6.

## Records

Change record, before and after exports, log query results.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
