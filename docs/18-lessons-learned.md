# Lessons Learned and Post-Implementation Review

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-PMO-004 |
| Version | 0.4 |
| Status | Draft (SC-8 to SC-10 and sections 2 to 4 are completed after teardown) |
| Owner (role) | Project manager (acting) |
| Last updated | 2026-12-21 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-PMO-001, LAB3-AB-001, LAB3-TST-001 |

Completed after teardown. Be specific, and keep the findings that were unexpected.

## 1. Outcome against success criteria

| Criterion | Result | Evidence |
| --- | --- | --- |
| SC-1 Head office and branch reach their allowed destinations | Branch: pass. Head office: not tested (removed) | `evidence/final/34_tests-branch.png` |
| SC-2 Remote user reaches allowed destinations | Pass: Spoke 2 app server and branch | `evidence/final/36_tests-remote-user.png`, `evidence/final/41_p2s-iis-browser-test.png` |
| SC-3 Remote user blocked with named rules | Pass: deny-p2s-spoke1 and deny-p2s-aws in the log | `evidence/final/45_firewall-log-p2s-summary.png` |
| SC-4 Default-deny paths confirmed | Pass: Spoke 1, AWS and unlisted addresses denied | `evidence/final/35_tests-aws-and-spoke.png`, `evidence/final/43_firewall-log-denied.png` |
| SC-5 Second layer holds | Not tested in this evidence set | |
| SC-6 BGP established and routes visible | Branch: both peers Connected. AWS: one instance Connected, one Connecting (cause not found) | `evidence/final/18_bgp-dashboard-site-branch.png`, `evidence/final/32_bgp-dashboard-site-aws.png` |
| SC-7 Decisions queryable by rule | Pass: two KQL queries by rule | `evidence/final/44_firewall-log-p2s-rows.png`, `evidence/final/45_firewall-log-p2s-summary.png` |
| SC-8 Teardown complete, next-day cost check clean | _record_ | |
| SC-9 Spend within the credit, card spend limited to the ExpressRoute window | _record_ | |
| SC-10 Documentation complete, screenshots redacted | _record_ | |

## 2. Plan against actual

| Item | Planned | Actual | Comment |
| --- | --- | --- | --- |
| Build window length | | | |
| Azure cost (credit) | | | |
| Card cost (ExpressRoute window) | | | |
| Phases that needed a fallback | | | |

## 3. What went well

_record_

## 4. What did not go well, and why

_record_

## 5. Risks that materialised

| Risk | What happened | Was the mitigation enough? |
| --- | --- | --- |
| _record_ | | |

## 6. Findings that differ from the documentation

Draft entries from the Phase 6 build (2026-12-19). The full list is completed after teardown.

| Area | What the documentation led me to expect | What happened |
| --- | --- | --- |
| AWS account plan | A virtual private gateway can be created in any account | A service control policy on the Free plan account denied the action until the account was upgraded to the paid plan |
| Remote-user Entra settings | A tenant ID in the tenant field | The tenant field rejected a bare ID and needed the `login.microsoftonline.com` URL form; the issuer needs `sts.windows.net` and a trailing slash |
| Hub VPN gateway BGP addresses | Custom BGP addresses only for the instance that talks to AWS | The portal required addresses on both gateway instances |
| Hub gateway edit | The edit may disrupt the gateway and its sites | The update ran up to 1.5 hours and the branch BGP sessions never reset |
| Pre-shared keys | One key per tunnel | The Connect sites pane takes one key per site, so both AWS tunnels share it |
| IPsec policy | GCM encryption with SHA256 integrity | Rejected: GCM encryption needs GCM integrity. The policy used AES256 with SHA256, PFS14 and a 3600 s lifetime to fit AWS |
| AWS tunnel use | Two tunnels share the traffic | A virtual private gateway has no ECMP and uses one tunnel at a time; the second is a standby |
| Hub gateway instances | Both instances connect to AWS | Only Instance 0 connects, because the customer gateway holds one IP |
| Remote-user pool | The /24 pool appears as one route | It appears as two /25 routes, one per gateway instance |

## 7. Decisions revisited

| ADR | New status | Reason |
| --- | --- | --- |
| _record_ | | |

## 8. What I would change in production

_record_ (start from the list in [LAB3-NET-002](07-routing-and-resilience-design.md) section 6)

### 8.1 Firewall choice: Azure Firewall is not the only option

I used Azure Firewall in the hub. In a real project the firewall may be set by what the company already runs, so I checked what Virtual WAN supports (Microsoft documentation, December 2026). Routing intent can send traffic to a firewall other than Azure Firewall.

| Option | How it fits the hub | Replaces Azure Firewall? |
| --- | --- | --- |
| Fortinet FortiGate | Firewall NVA inside the hub, next hop for routing intent | Yes |
| Check Point CloudGuard | Firewall NVA inside the hub, next hop for routing intent | Yes |
| Palo Alto Cloud NGFW | Palo Alto's managed (SaaS) firewall, next hop for routing intent | Yes |
| Zscaler, iboss | Security partner provider through Azure Firewall Manager | No. Internet-bound traffic only, so branch-to-spoke traffic still needs another firewall |

Notes:

- A self-managed Palo Alto VM-Series is not an integrated hub option in the sources I found. It would sit in a spoke network and use user-defined routes.
- When routing intent points at a firewall NVA or SaaS firewall, put any SD-WAN appliance in a different hub.
- One Microsoft page lists Cisco FTDv as an integrated firewall, but the routing intent page names only Check Point and Fortinet. Check the current documentation before relying on Cisco.
- I did not build or test any of these. The rules in this lab are Azure Firewall policy and would need to be rebuilt in the other vendor's policy format.

Sources: [Third-party integrations with Virtual WAN Hub](https://learn.microsoft.com/en-us/azure/virtual-wan/third-party-integrations), [Routing intent and routing policies](https://learn.microsoft.com/azure/virtual-wan/how-to-routing-policies), [Security partner providers](https://learn.microsoft.com/azure/firewall-manager/trusted-security-partners).

## 9. Follow-up work

| Item | Notes |
| --- | --- |
| Azure Route Server lab | Deferred by [ADR-011](adr/ADR-011-route-server-deferred.md) |
| _record_ | |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Template created before the build |
| 0.2 | 2026-12-12 | Success criterion SC-9 reworded for the credit-based budget |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
| 0.4 | 2026-12-21 | Added section 8.1, firewall choice |
