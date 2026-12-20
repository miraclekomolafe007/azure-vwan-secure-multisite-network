# Lab 3 Documentation Pack: Document Register

> **Read first:** [scope change notice](00-scope-change-notice.md). The head office over ExpressRoute was removed during the build and is not tested.

| Field | Value |
| --- | --- |
| Document ID | LAB3-DOC-000 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | All documents below |

This pack documents Lab 3 the way a cloud and network team documents a delivery: charter, design, security, governance, operations, change, test, cost, compliance and handover. The **build steps** (clicks, commands, configuration snippets) are in the Medium article. This pack holds everything else a reviewer would ask for.

The scenario, Harborline Health Alliance, is fictional. The build is real, so every document records the design baseline first and is updated with as-built facts after the build.

## Status legend

| Status | Meaning |
| --- | --- |
| Design baseline | Written before the build from the approved design. Values are planned, not yet proven |
| Template | Structure and fields are ready. Content is filled in during or after the build |
| Proposed | A recommendation that the owner has not yet confirmed |

## Document register

| ID | Document | Purpose | Status |
| --- | --- | --- | --- |
| LAB3-PMO-001 | [Project charter](01-project-charter.md) | Objectives, scope, success criteria, assumptions, stakeholders | Design baseline |
| LAB3-HLD-001 | [High-level design](02-high-level-design.md) | Requirements, architecture, traffic flows, traceability | Design baseline |
| LAB3-LLD-001 | [Low-level design](03-low-level-design.md) | Resource-by-resource configuration values | Design baseline |
| LAB3-NET-001 | [IP addressing and ASN register](04-ip-addressing-and-asn-register.md) | Every prefix, host, ASN and BGP address | Design baseline |
| LAB3-SEC-001 | [Security and access policy](05-security-and-access-policy.md) | Access matrix, firewall rules, NSGs, threats, logging | Design baseline |
| LAB3-GOV-001 | [Governance standards](06-governance-standards.md) | Naming, tags, RBAC, policy, locks, secrets | Proposed |
| LAB3-NET-002 | [Routing and resilience design](07-routing-and-resilience-design.md) | Route flow, failure modes, targets, production gaps | Design baseline |
| LAB3-OPS-001 | [Monitoring and alerting](08-monitoring-and-alerting.md) | Log sources, queries, alert rules | Proposed |
| LAB3-PMO-002 | [Risk register](09-risk-register.md) | Risks, scores, mitigations | Design baseline |
| LAB3-PMO-003 | [RACI](10-raci.md) | Who is responsible, accountable, consulted, informed | Design baseline |
| LAB3-CHG-001 | [Change and rollback plan](11-change-and-rollback-plan.md) | Phased change with go/no-go and rollback | Design baseline |
| LAB3-TST-001 | [Test plan and UAT](12-test-plan-and-uat.md) | Test cases, entry and exit criteria, sign-off | Design baseline |
| LAB3-FIN-001 | [Cost and capacity](13-cost-and-capacity.md) | Budget, planning figures, sizing | Design baseline |
| LAB3-CMP-001 | [Compliance control mapping](14-compliance-control-mapping.md) | Indicative mapping to common control frameworks | Proposed |
| LAB3-IAC-001 | [Infrastructure-as-code standards](15-iac-standards.md) | Terraform layout, pipeline, state, secrets | Proposed |
| LAB3-AB-001 | [As-built record](16-as-built-record.md) | What was actually deployed | Template |
| LAB3-OPS-002 | [Handover and support model](17-handover-and-support-model.md) | Service description, support tiers, acceptance | Proposed |
| LAB3-PMO-004 | [Lessons learned and post-implementation review](18-lessons-learned.md) | Review of plan against outcome | Template |
| LAB3-DOC-001 | [Glossary](19-glossary.md) | Terms and abbreviations | Design baseline |
| ADR-001 to ADR-014 | [Architecture decision records](adr/) | One file per design decision | Mixed (see each) |
| RB-01 to RB-08 | [Runbooks](runbooks/) | Repeatable operating procedures | Proposed |

## Images

| File | Content |
| --- | --- |
| [images/ip-addressing-table.jpg](images/ip-addressing-table.jpg) | IP addressing register (black and white) |
| [images/bgp-asn-register.jpg](images/bgp-asn-register.jpg) | BGP and ASN register (black and white) |
| [images/access-matrix.jpg](images/access-matrix.jpg) | Network access matrix (black and white) |
| [images/firewall-rule-table.jpg](images/firewall-rule-table.jpg) | Firewall policy rule table (black and white) |
| [images/architecture-diagram.png](images/architecture-diagram.png) | Logical architecture diagram |
| [images/architecture-traffic-flow.gif](images/architecture-traffic-flow.gif) | Animated traffic flows |

## Conventions

- Every document carries an ID, version, status and owner role. Change a document, raise its version, and record why at the bottom of the document.
- No secrets appear anywhere in this pack. Placeholders such as `<PSK>` stand for values kept outside the repository.
- Subscription IDs, tenant IDs, keys and public IPs are redacted or shown as documentation addresses.
- Owner roles are roles, not people. In this lab one person holds all of them, and [the RACI](10-raci.md) says so.
- Open items that must be verified on screen at build time are listed in the low-level design and the risk register. Nothing is presented as proven until it is tested.
- Version 0.2 (2026-12-12) records the design changes made after the first baseline: Equinix Fabric Cloud Router instead of Megaport, ExpressRoute built last, credit-based budget, resource groups RG-LAB3-HUB and RG-LAB3-SPOKE, regions, spoke operating systems and subnet names.
| 0.2 | 2026-12-12 | Pack updated to 0.2: register shows ADR-001 to ADR-014; see the revision history of each document |
| 0.3 | 2026-12-13 | Resource group RG-LAB3-SPOKE renamed RG-LAB3-EDGE in the pack (owner correction); versions of the affected documents bumped to 0.3; project renamed from Lab 3.1 to Lab 3 (document IDs and resource names updated) |
