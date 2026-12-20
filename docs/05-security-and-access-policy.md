# Security and Access Policy

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-SEC-001 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Security engineer |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-HLD-001, LAB3-LLD-001, LAB3-CMP-001 |

## 1. Security objectives

1. Every inter-site and site-to-spoke path is decided in one place.
2. Access follows least privilege: only the listed paths are open.
3. A wrong rule in one layer does not open a path by itself.
4. Every decision can be audited from logs, and deny decisions name the rule.
5. Keys and credentials never appear in code, screenshots or documents.

## 2. Trust zones

| Zone | Prefix | Trust level | Notes |
| --- | --- | --- | --- |
| Head office | 10.40.0.0/24 | Trusted site | Simulated |
| Branch | 10.20.0.0/16 | Trusted site | Simulated |
| Remote user | 172.16.100.0/24 | Limited | Individual users on unmanaged networks |
| Spoke 1 | 10.11.0.0/16 | Internal application | Operations application |
| Spoke 2 | 10.12.0.0/16 | Internal application | Partner application server |
| AWS | 10.30.0.0/16 | Separate cloud | Treated as external to Azure |

## 3. Access matrix

![Network access matrix](images/access-matrix.jpg)

| From \ To | HQ | Branch | Spoke 1 | Spoke 2 | AWS |
| --- | --- | --- | --- | --- | --- |
| HQ | - | Allow | Allow | Allow | Allow |
| Branch | Allow | - | Allow | Allow | Allow |
| Remote user | Allow | Allow | Deny (deny-p2s-spoke1) | Allow, 10.12.1.4 only | Deny (deny-p2s-aws) |
| Spoke 1 | Deny (default) | Deny (default) | - | Deny (default) | Deny (default) |
| Spoke 2 | Deny (default) | Deny (default) | Deny (default) | - | Deny (default) |
| AWS | Deny (default) | Deny (default) | Deny (default) | Deny (default) | - |

The Spoke 1, Spoke 2 and AWS rows are an assumption pending owner confirmation ([ADR-007](adr/ADR-007-default-deny-for-unlisted-paths.md)). Replies to allowed connections return because the firewall is stateful.

## 4. IP groups

| IP group | Prefix |
| --- | --- |
| ipg-hq | 10.40.0.0/24 |
| ipg-branch | 10.20.0.0/16 |
| ipg-aws | 10.30.0.0/16 |
| ipg-spoke1 | 10.11.0.0/16 |
| ipg-spoke2 | 10.12.0.0/16 |
| ipg-p2s | 172.16.100.0/24 |

## 5. Firewall policy

![Firewall rule table](images/firewall-rule-table.jpg)

| Collection | Priority | Rule | Source | Destination | Protocol and ports | Action |
| --- | --- | --- | --- | --- | --- | --- |
| deny | 100 | deny-p2s-spoke1 | ipg-p2s | ipg-spoke1 | Any | Deny |
| deny | 100 | deny-p2s-aws | ipg-p2s | ipg-aws | Any | Deny |
| allow | 200 | allow-hq-to-all | ipg-hq | ipg-branch, ipg-spoke1, ipg-spoke2, ipg-aws | ICMP, TCP 22, 80, 443 | Allow |
| allow | 200 | allow-branch-to-all | ipg-branch | ipg-hq, ipg-spoke1, ipg-spoke2, ipg-aws | ICMP, TCP 22, 80, 443 | Allow |
| allow | 200 | allow-p2s-app | ipg-p2s | 10.12.1.4 | ICMP, TCP 22, 80, 443 | Allow |
| allow | 200 | allow-p2s-sites | ipg-p2s | ipg-hq, ipg-branch | ICMP, TCP 22, 80, 443 | Allow |
| (implicit) | - | default | Any | Any | Any | Deny |

**Design notes**

- A lower priority number is processed first, so the deny collection wins over any allow.
- Ports are limited to those tested. Add a port only with a change record.
- Network rules, not application rules, because the traffic is private and not HTTP-aware.

## 6. Spoke NSGs (second layer)

Specified in [LAB3-LLD-001](03-low-level-design.md) section 14. The explicit inbound deny at priority 4000 closes the gap left by Azure's AllowVnetInBound rule. Test N4 proves the layer works: a deliberately wrong firewall allow is still blocked by the Spoke 1 NSG.

## 7. Threats and controls

| ID | Threat | Control | Residual |
| --- | --- | --- | --- |
| T-1 | A firewall rule is too broad or wrongly ordered | Explicit deny collection first, IP groups, spoke NSG second layer, test N4, change record for every rule | Low |
| T-2 | Remote user reaches an application they should not | Named deny rules, scoped allow to 10.12.1.4 only, Entra sign-in | Low |
| T-3 | A site advertises a route that diverts traffic | Specific prefixes only, review of effective routes, BGP dashboards | Medium. No route filtering beyond Azure defaults |
| T-4 | Pre-shared key leaks | Long random keys, held outside the repository, redacted screenshots, rotation ([RB-04](runbooks/RB-04-rotate-vpn-pre-shared-key.md)) | Medium |
| T-5 | Management access exposed to the internet | No public IP on spoke VMs, SSH only from private ranges, admin rule on AWS removed at cleanup | Low |
| T-6 | Routing intent removed or bypassed | Change control, irreversible-action warning, roles ([LAB3-GOV-001](06-governance-standards.md)) | Low |
| T-7 | Traffic between sites is not encrypted | VPN paths are encrypted. ExpressRoute is private but not encrypted in this design | Accepted |
| T-8 | Attack on the hub from the internet | Gateways expose only IKE and OpenVPN endpoints. No DDoS plan on a secured hub | Accepted |
| T-9 | Logs unavailable when needed | Diagnostics enabled at creation, alert on log gaps ([LAB3-OPS-001](08-monitoring-and-alerting.md)) | Low |

## 8. Logging and audit

- Firewall decisions in resource-specific tables, with the rule collection group, collection and rule name for each decision.
- Gateway diagnostics for tunnel, route, IKE and point-to-site events.
- Azure Activity Log records configuration changes.
- Retention is the workspace default in the lab. A production value would follow the organisation's audit requirement ([LAB3-CMP-001](14-compliance-control-mapping.md)).

## 9. Known security limitations

- Azure Firewall Basic, if used, has alert-only threat intelligence, no network-level FQDN filtering and no DNS proxy. None of these affect the IP-group rules in this lab. Standard or Premium would add them.
- No internet inspection and no TLS inspection.
- Secured hubs do not support DDoS protection plans.
- ExpressRoute traffic is not encrypted.
- Remote-user device posture is not checked (no conditional access in scope).

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Version aligned with the pack; no policy change. Spoke 2 is Windows Server with RDP deliberately closed (see LLD section 14) |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
