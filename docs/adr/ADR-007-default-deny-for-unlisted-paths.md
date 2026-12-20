# ADR-007: Default deny for paths that are not listed

| Field | Value |
| --- | --- |
| Document ID | ADR-007 |
| Version | 0.1 |
| Status | Proposed (assumption, to confirm with the owner) |
| Owner (role) | Network architect |
| Last updated | 2026-12-08 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | FR-06; tests D3 to D6; risk R-18; assumption A-1 |

## Context

The access policy names only the allowed paths. It does not say whether spoke-to-spoke traffic, AWS-initiated traffic or remote user access to other Spoke 2 addresses should be allowed.

## Decision

Deny everything that is not listed: Spoke 1 and Spoke 2 reach nothing unless a rule is added, AWS can only reply to allowed connections, and the remote user reaches only 10.12.1.4 in Spoke 2.

## Alternatives considered

- **Allow spoke-to-spoke.** Rejected for least privilege unless the owner wants it.
- **Allow AWS-initiated traffic.** Same.

## Consequences

- Tests D3 to D6 depend on this decision.
- If the owner chooses differently, add rules and update the access matrix, the rule table and the expected results together.

## Related

FR-06; tests D3 to D6; risk R-18; assumption A-1

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
