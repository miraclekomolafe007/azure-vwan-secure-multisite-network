# Project Charter

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-PMO-001 |
| Version | 0.4 |
| Status | Design baseline |
| Owner (role) | Project sponsor (acting) |
| Last updated | 2026-12-16 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-HLD-001, LAB3-PMO-002, LAB3-PMO-003 |

## 1. Background

Harborline Health Alliance is a fictional non-profit moving its applications into Azure. Staff work from a head office, a branch office and home. Partners reach one application from outside. The organisation also keeps a workload in AWS. Every site must reach the Azure applications securely, and the security team wants one place where every network path is allowed or denied.

## 2. Problem statement

Today each connection type would be configured and filtered separately: ExpressRoute for the head office, site-to-site VPN for the branch and AWS, point-to-site VPN for remote users. Separate rule sets drift apart, are hard to audit, and make it hard to answer "who can reach what".

## 3. Objectives

| ID | Objective |
| --- | --- |
| O-1 | Connect head office, branch, AWS and remote users to Azure through one Virtual WAN secured hub |
| O-2 | Send every inter-site and site-to-spoke path through one Azure Firewall policy using routing intent |
| O-3 | Enforce the access policy in [LAB3-SEC-001](05-security-and-access-policy.md), including named deny rules |
| O-4 | Use dynamic routing (BGP) on ExpressRoute and both site-to-site VPNs |
| O-5 | Prove every allowed and blocked path with tests and firewall logs |
| O-6 | Keep spend within the credit and the small card exposure, and remove all billable resources the same day |
| O-7 | Produce documentation of the quality a cloud network team would hand to operations |

## 4. Scope

**In scope**

- Virtual WAN (Standard) with one secured hub, Azure Firewall and routing intent
- ExpressRoute from an Equinix Fabric Cloud Router (Ashburn) that stands in for the head office, built last in a one to two hour window
- Site-to-site VPN with BGP to a strongSwan and FRR branch router and to AWS
- Point-to-site VPN for a remote user with Microsoft Entra ID sign-in
- Two spoke virtual networks with network security groups
- Log Analytics logging for the firewall and gateways
- Test, evidence, cost record and teardown

**Out of scope**

- Azure Route Server and BGP with a network virtual appliance (a separate later lab)
- SD-WAN network virtual appliances in the hub
- Internet egress inspection and DDoS protection (secured hubs do not support DDoS protection plans)
- A backup path to head office, and a second ExpressRoute circuit
- Encryption over ExpressRoute
- Multi-region hubs
- Application deployment beyond simple test servers
- Production DNS design (tests use IP addresses; see [LAB3-LLD-001](03-low-level-design.md) section 12)

## 5. Deliverables

Design and decision records, the build, the test results with redacted evidence, the Terraform code exported from the finished build, this documentation pack, a Medium article with the step-by-step build, and a LinkedIn summary.

## 6. Success criteria

| ID | Criterion | Measured by |
| --- | --- | --- |
| SC-1 | Head office and branch reach the spokes, each other and AWS | Tests B1 to B4, H1 to H3 |
| SC-2 | The remote user reaches the Spoke 2 app server, head office and branch | Tests P1 to P3 |
| SC-3 | The remote user is blocked from Spoke 1 and AWS, and the log names the deny rule | Tests D1, D2 |
| SC-4 | Spoke-to-spoke and AWS-initiated traffic is denied by default, or the policy is changed and recorded | Tests D3 to D6 |
| SC-5 | The spoke NSG blocks a path even when the firewall wrongly allows it | Tests N1 to N4 |
| SC-6 | BGP sessions are established and the hub learns the head office, branch and AWS prefixes | Effective routes, BGP dashboards |
| SC-7 | Firewall decisions can be queried by rule in Log Analytics | Queries in [LAB3-OPS-001](08-monitoring-and-alerting.md) |
| SC-8 | All billable resources are deleted and the next-day cost check shows nothing running | Cost record |
| SC-9 | Spend stays within the credit, and card spend is limited to the ExpressRoute window | Cost record |
| SC-10 | The documentation pack is complete and screenshots are redacted | Evidence index |

## 7. Assumptions

| ID | Assumption | If wrong |
| --- | --- | --- |
| A-1 | Spoke-to-spoke and AWS-initiated traffic should be denied by default | Add rules and record the change ([ADR-007](adr/ADR-007-default-deny-for-unlisted-paths.md)) |
| A-2 | The Equinix Cloud Router can connect to Azure ExpressRoute from Ashburn on the free trial (confirmed 2026-12-12), can announce 10.40.0.0/24 and has a ping tool (both still open) | Use route evidence and firewall logs instead. See risks R-01 and R-09 |
| A-3 | Azure Firewall Basic may work with routing intent | Closed: Standard chosen ([ADR-008](adr/ADR-008-azure-firewall-sku.md)) |
| A-4 | BGP over AWS link-local addresses works with the hub gateway | Use the static route fallback ([ADR-010](adr/ADR-010-single-aws-customer-gateway.md)) |
| A-5 | The Azure Firewall does not translate private-to-private traffic handled by network rules | Match NSGs on the firewall address instead. See risk R-08 |

## 8. Constraints

- Azure free account credit of 200 US dollars, valid 30 days from sign-up. The build must finish, with a safety margin, before the expiry date.
- The credit cannot buy ExpressRoute, so the circuit window needs an upgrade to pay-as-you-go and a small card charge. Whether remaining credit survives the upgrade is unconfirmed.
- The Equinix Fabric Cloud Router runs on a free trial that ends on 2027-02-09 (20:39 UTC).
- The ExpressRoute circuit is the last thing built, runs one to two hours at 50 Mbps, then is deleted.
- The hub address space cannot change after creation.
- Removing routing intent cannot be undone.
- One short build window to limit hourly charges.

## 9. Dependencies

| Dependency | Needed for | Owner |
| --- | --- | --- |
| Equinix Fabric account and Cloud Router (trial from AWS Marketplace) | Head office stand-in | Network engineer |
| Azure ExpressRoute provider provisioning | Phase 8 | Provider (minutes to days; unknown for Equinix until tried) |
| AWS account | Second cloud | Cloud engineer |
| Microsoft Entra tenant | Remote user sign-in | Identity administrator |
| A laptop with the Azure VPN Client | Remote user tests | Network engineer |

## 10. Stakeholders

| Stakeholder | Interest |
| --- | --- |
| Project sponsor | Outcome and cost |
| Security team | One control point, auditable decisions |
| Network team | Routing correctness and operability |
| Application owners (Spoke 1 and Spoke 2) | Reachability for the right users |
| Operations | Monitoring, runbooks, handover |
| Reviewer or interviewer | Evidence of design quality and honest results |

## 11. Phases and milestones

| Phase | Content | Exit gate |
| --- | --- | --- |
| 1 | Spokes (East US), branch (Spain Central), AWS network (us-east-1), IP groups, firewall policy, Log Analytics | Neighbour pings inside each network |
| 2 | Prepare the Equinix Fabric Cloud Router (no Azure circuit yet) | Gates 1 to 4 recorded |
| 3 | Virtual WAN, hub, VPN gateways, firewall (the credit clock starts) | Hub, gateways and firewall succeeded |
| 4 | Spoke connections | Spoke prefixes in effective routes |
| 5 | Branch site-to-site VPN with BGP | Tunnels up, BGP established |
| 6 | AWS site-to-site VPN and remote user point-to-site VPN | Both tunnels or fallback up, client has pool address |
| 7 | Routing intent and firewall rules, then tests and drills | Private ranges point to the firewall; all tests except head office recorded |
| 8 | ExpressRoute window: upgrade, ER gateway, circuit, Equinix connection, head office tests, teardown of the circuit | Head office prefix in effective routes; circuit deleted |
| 9 | Cleanup and billing check | Nothing billable remains |

Detail and rollback for each phase are in [LAB3-CHG-001](11-change-and-rollback-plan.md).

## 12. Approval

| Role | Decision | Date |
| --- | --- | --- |
| Project sponsor (acting) | Approve design baseline | _record at approval_ |
| Security lead (acting) | Approve access policy | _record at approval_ |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; ExpressRoute built last; credit-based budget; phase table reordered |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
| 0.4 | 2026-12-16 | Firewall SKU decided: Standard (owner decision 2026-12-16) |
