# Handover and Support Model

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-OPS-002 |
| Version | 0.3 |
| Status | Proposed |
| Owner (role) | Operations lead |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-OPS-001, LAB3-NET-002, runbooks/ |

## 1. Service description

**Service:** Harborline secured hybrid network hub. It connects head office, a branch, an AWS environment and remote users to two Azure application networks, with every path decided by one firewall policy.

**Out of scope for support:** applications on the spoke servers, the branch and head office local networks, the AWS workload.

## 2. Support model (proposed)

| Tier | Role | Handles |
| --- | --- | --- |
| Level 1 | Service desk | Remote user connection problems, known-issue lookup, ticket triage |
| Level 2 | Network operations | Tunnel and BGP issues, alert response, runbook execution, firewall log review |
| Level 3 | Network engineering and architect | Design changes, rule changes, escalation to vendors |
| Vendors | Microsoft, Equinix, AWS | Platform and circuit faults |

## 3. Incident priorities

| Priority | Definition | Response target |
| --- | --- | --- |
| P1 | All sites or all paths down, or a blocked path found open | Set by the organisation |
| P2 | One site or one path down | Set by the organisation |
| P3 | Degraded service or a single user affected | Set by the organisation |
| P4 | Request or question | Set by the organisation |

The lab sets no service level. A real organisation fills in the response and resolution targets.

## 4. Operational calendar (proposed)

| Frequency | Task |
| --- | --- |
| Daily | Review alerts and the firewall deny summary |
| Weekly | Review denies by rule and new sources; check tunnel flaps |
| Monthly | Patch the branch router; review RBAC assignments |
| Quarterly | Rotate VPN pre-shared keys ([RB-04](runbooks/RB-04-rotate-vpn-pre-shared-key.md)); review firewall rules for stale entries; review risk register; check capacity |
| Yearly | Review design documents, runbooks and the compliance mapping |

## 5. Runbooks

| ID | Runbook |
| --- | --- |
| RB-01 | [Add a new branch site](runbooks/RB-01-add-branch-site.md) |
| RB-02 | [Add a new spoke network](runbooks/RB-02-add-spoke-network.md) |
| RB-03 | [Change a firewall rule](runbooks/RB-03-change-firewall-rule.md) |
| RB-04 | [Rotate a VPN pre-shared key](runbooks/RB-04-rotate-vpn-pre-shared-key.md) |
| RB-05 | [Troubleshoot a tunnel or BGP session down](runbooks/RB-05-troubleshoot-tunnel-or-bgp-down.md) |
| RB-06 | [Troubleshoot an allowed path that does not work](runbooks/RB-06-troubleshoot-blocked-path.md) |
| RB-07 | [Onboard and offboard a remote user](runbooks/RB-07-onboard-offboard-remote-user.md) |
| RB-08 | [Decommission and teardown](runbooks/RB-08-decommission-and-teardown.md) |

## 6. Known limitations at handover

See [LAB3-NET-002](07-routing-and-resilience-design.md) section 6, [LAB3-SEC-001](05-security-and-access-policy.md) section 9 and the [risk register](09-risk-register.md).

## 7. Handover acceptance checklist

- [ ] As-built record complete and approved
- [ ] All tests recorded, with evidence
- [ ] Monitoring and alerts live and tested
- [ ] Runbooks reviewed by Operations
- [ ] Access and roles reviewed
- [ ] Keys stored and rotation scheduled
- [ ] Known limitations accepted by the sponsor
- [ ] Documentation pack at version 1.0

## 8. Sign-off

| Role | Name | Decision | Date |
| --- | --- | --- | --- |
| Operations lead | _record_ | | |
| Security engineer | _record_ | | |
| Sponsor | _record_ | | |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-12 | Equinix replaces Megaport as a vendor |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
