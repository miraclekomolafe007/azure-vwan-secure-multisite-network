# As-Built Record

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-AB-001 |
| Version | 0.4 |
| Status | Draft (build and tests done; teardown and final cost pending) |
| Owner (role) | Cloud network engineer |
| Last updated | 2026-12-16 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-LLD-001, LAB3-TST-001, LAB3-FIN-001 |

Completed during and after the build. Replace every _record_ with the actual value. Redact subscription IDs, tenant IDs, keys, service keys and public IPs. Never delete a deviation to make the build look cleaner.

## 1. Build summary

| Item | Value |
| --- | --- |
| Build date | December 2026 (hub created 2026-12-16; tests 2026-12-19 and 2026-12-20) |
| Region (hub and spokes) | East US |
| Branch region | Spain Central |
| Azure Firewall SKU used | Standard |
| Build window length | _record_ |
| Cost (Azure) | Added after teardown |

## 2. Planned against built

| Item | Planned | As built | Deviation and reason |
| --- | --- | --- | --- |
| Hub address space | 10.10.0.0/22 | 10.10.0.0/22 | None |
| Firewall SKU | Standard (ADR-008) | Standard | None |
| ExpressRoute peering location | Washington DC (Equinix Ashburn), Standard circuit | Removed. No circuit in the final build | Head office leg removed (ADR-015) |
| Resource groups | RG-LAB3-HUB, RG-LAB3-EDGE | RG-LAB3-HUB, RG-LAB3-EDGE | None |
| Spoke 1 and Spoke 2 VM operating systems | Ubuntu Linux; Windows Server with IIS | Linux (Spoke 1); Windows Server with IIS (Spoke 2) | None |
| Branch router operating system | Ubuntu Server 24.04 LTS | _record_ | |
| Credit expiry date and balance before and after the upgrade | Read in the portal | _record_ | |
| Circuit private peering VLAN and Cloud Router ASN | Set at build (ASN not 65515 to 65520 or 12076) | Not applicable (removed) | Head office leg removed (ADR-015) |
| Hub routing preference | Default | _record_ | |
| Branch tunnels | Two (vti41, vti42) | Both established; both BGP peers Connected | None |
| AWS tunnels up | Instance 0 tunnels only | Both tunnels Up. BGP dashboard shows one hub instance Connected, one Connecting | Planned Instance 0 only. Cause of the Connecting instance not found |
| AWS routing | BGP, static fallback | BGP | None |
| Point-to-site app registration | Per ADR-009 | _record_ | |
| Diagnostic categories enabled | Firewall, gateways | Firewall logs to LAW-LAB-3 (setting diag-fw-lab3). Categories not recorded | Gateways not recorded |

## 3. Open items from the low-level design

| # | Item | Result | Evidence |
| --- | --- | --- | --- |
| V-1 | Firewall Basic with routing intent | Not tested, Standard chosen | |
| V-2 | Portal prices against the plan | _record_ | |
| V-3 | BGP over AWS link-local addresses | Works: peers 169.254.21.1 and 169.254.22.1 (ASN 64512) | `evidence/final/32_bgp-dashboard-site-aws.png` |
| V-4 | Equinix Cloud Router has a ping tool and can originate 10.40.0.0/24 | Not tested: head office leg removed | |
| V-5 | NSG sees the original source address | _record_ | |
| V-6 | Default-deny assumption confirmed | Confirmed: Spoke 1, AWS and unlisted addresses are denied | `evidence/final/43_firewall-log-denied.png`, `evidence/final/45_firewall-log-p2s-summary.png` |
| V-7 | Peering location supports Global Reach | Not tested: head office leg removed | |
| V-8 | Hub routing preference default | _record_ | |
| V-9 | Credit survives the upgrade to pay-as-you-go | _record_ | |
| V-10 | Standard (not only Metro) circuit offered at Washington DC | Not tested: head office leg removed | |

## 4. Configuration snapshots (redacted)

| Snapshot | File |
| --- | --- |
| Hub effective routes, default route table, before routing intent | Not captured |
| Hub effective routes after routing intent | `evidence/final/04_hub-effective-routes.png` |
| Firewall policy export | `evidence/final/06_firewall-policy-rule-collections.png`, `07a`, `07b` (screenshots; Terraform export added at the end) |
| NSG rules export | `evidence/final/10_nsg-spoke1.png`, `11`, `12`, `13` |
| Branch router configuration | `code/router-configs/` |
| BGP summaries, branch and hub | `evidence/final/18_bgp-dashboard-site-branch.png`, `21_router-bgp-summary-and-p2s-capture.png`, `32_bgp-dashboard-site-aws.png` |
| AWS VPN tunnel status | `evidence/final/29_aws-vpn-tunnels-up.png`, `30_aws-tunnel-state.png` |

## 5. Deviations log

| # | Date | Deviation | Reason | Document updated |
| --- | --- | --- | --- | --- |
| 1 | 2026-12 | Head office over ExpressRoute removed | Circuit failed: bandwidth mismatch first, then a Marketplace subscription issue after the bandwidth was matched | ADR-015, scope change notice |
| 2 | 2026-12-17 | Custom IPsec policy on the branch site (IKE AES256/SHA256/DH14, IPsec AES256/SHA256/PFS14) | Hub default offered only MODP_1024; strongSwan rejected it | Test V1 and V2 |
| 3 | 2026-12-19 | Outbound NSG rule on the router for the P2S pool to the branch LAN | Remote user pings to the branch got no reply until it was added | Test P2 |
| 4 | 2026-12-19 | ICMP allowed in the Windows firewall on the AWS EC2 server | Needed to test pings to it | Test D4 |

## 6. Teardown verification

| Check | Done | Date |
| --- | --- | --- |
| Hub, gateways and firewall deleted | _record_ | |
| Hub ExpressRoute connection and Equinix connection deleted | Done before the final build (confirm in the cost analysis) | |
| ExpressRoute circuit deleted (after Not provisioned), then ExpressRoute gateway | _record_ | |
| Virtual WAN and RG-LAB3-HUB deleted | _record_ | |
| Equinix Cloud Router deleted and AWS Marketplace subscription cancelled (before 2027-02-09) | _record_ | |
| AWS resources deleted | _record_ | |
| RG-LAB3-EDGE deleted | _record_ | |
| Cost page checked after three days | _record_ | |
| Cost page checked, day of teardown | _record_ | |
| Cost page checked, next day | _record_ | |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Template created before the build |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; resource group names; new planned values and teardown order |
| 0.3 | 2026-12-13 | Resource group RG-LAB3-SPOKE renamed RG-LAB3-EDGE (owner correction); project renamed from Lab 3.1 to Lab 3 (document IDs and resource names updated) |
| 0.4 | 2026-12-16 | Firewall SKU decided: Standard (owner decision 2026-12-16) |
| 0.5 | 2026-12-20 | Filled with the values known from the build; teardown rows and cost stay open until teardown |
