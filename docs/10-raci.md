# RACI Matrix

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-PMO-003 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Project manager (acting) |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-PMO-001, LAB3-CHG-001 |

**R** Responsible (does the work). **A** Accountable (one per row, signs off). **C** Consulted. **I** Informed.

In this lab one person holds every role. The matrix shows the separation of duties an organisation would apply, so the process can be reviewed as if the roles were separate.

## Roles

| Role | Description |
| --- | --- |
| Sponsor | Owns the outcome and the budget |
| Architect | Owns the design and decisions |
| Network engineer | Builds and operates network resources |
| Security engineer | Owns rules, keys, logging review |
| Identity admin | Owns Entra configuration |
| Operations lead | Owns monitoring, runbooks, handover |
| Change approver | Approves changes at gates (change advisory role) |

## Matrix

| Activity | Sponsor | Architect | Network engineer | Security engineer | Identity admin | Operations lead | Change approver |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Approve charter and budget | A | C | I | I | I | I | I |
| Produce HLD and LLD | I | A/R | C | C | I | C | I |
| Approve access policy | C | C | I | A/R | I | I | I |
| Record architecture decisions | I | A/R | C | C | I | I | I |
| Build spokes, branch, hub, gateways | I | C | A/R | C | I | I | I |
| Build ExpressRoute and Equinix side | I | C | A/R | I | I | I | I |
| Build AWS side | I | C | A/R | C | I | I | I |
| Configure point-to-site and Entra | I | C | R | C | A/R | I | I |
| Write and change firewall rules | I | C | R | A | I | I | C |
| Approve changes at each gate | I | C | C | C | I | I | A |
| Set up monitoring and alerts | I | C | C | C | I | A/R | I |
| Execute tests and drills | I | C | A/R | R | I | C | I |
| UAT sign-off | A | C | R | R | I | C | I |
| Control cost and run teardown | A | I | R | I | I | R | C |
| Maintain documentation | I | A | R | R | R | R | I |
| Accept handover | I | C | C | C | I | A | I |

## Escalation

1. Engineer to Architect for design questions.
2. Architect to Sponsor for scope, budget or risk acceptance.
3. Security engineer can stop any change that weakens the access policy.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix replaces Megaport |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
