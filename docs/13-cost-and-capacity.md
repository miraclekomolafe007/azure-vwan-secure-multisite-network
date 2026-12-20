# Cost and Capacity

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-FIN-001 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Cost owner |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-PMO-001, LAB3-CHG-001, LAB3-LLD-001 |

## 1. Budget

| Item | Value |
| --- | --- |
| Azure free account credit | 200 US dollars, valid 30 days from sign-up. Expiry date recorded at build |
| Recommended margin | Finish at least five days before the credit expires |
| Billed outside the Azure credit | ExpressRoute circuit (50 Mbps metered). Azure terms say the credit cannot buy ExpressRoute, so the account is upgraded to pay-as-you-go only for Phase 8 |
| Whether remaining credit survives the upgrade | Not confirmed. Read the upgrade screen and record the balance before and after (open item V-9) |
| Equinix | Fabric Cloud Router on a free trial from AWS Marketplace, ends 2027-02-09 20:39 UTC. The Marketplace subscription is cancelled before then |
| AWS | Free plan and credit. The VPN connection (planning figure about 0.05 US dollars an hour, check the AWS pricing page) and EC2 are deleted after each session |

## 2. Planning figures

These are planning figures taken from Microsoft pricing examples. They are **not** read from the portal. Replace them with the on-screen prices when the resources are created, and record the difference.

| Item | Where billed | Approx. per hour | Notes |
| --- | --- | --- | --- |
| Virtual hub | Azure credit | 0.25 | Bills from creation |
| Site-to-site gateway (1 unit) plus connections | Azure credit | 0.261 plus 0.10 | |
| Point-to-site gateway (1 unit) plus connection unit | Azure credit | 0.261 to 0.361 plus 0.0125 | |
| Hub and VPN gateways together | Azure credit | about 0.90 | Before the ExpressRoute gateway |
| ExpressRoute gateway (1 unit) plus connection | Azure (credit if it survives the upgrade) | 0.42 plus 0.05 | Added in Phase 8 only |
| Azure Firewall Standard | Azure credit | about 1.25 | |
| Azure Firewall Basic in a hub | Azure credit | Unconfirmed (planning assumption 0.40) | Check the portal |
| VMs, public IPs, Log Analytics | Azure credit | about 0.15 allowance | The Windows Server VM costs more than a Linux VM |
| ExpressRoute 50 Mbps metered | Card | about 55 per month | Older article. Read the price on screen and stop if above 60. Prorate if cancelled early |
| Equinix Fabric Cloud Router and one connection | Free trial | 0 | Shown at order |
| AWS VPN and EC2 | AWS credit | A few dollars | |

| Scenario | Planning cost per hour before ExpressRoute | With the ExpressRoute gateway |
| --- | --- | --- |
| Basic firewall | about 1.45 | about 1.90 |
| Standard firewall | about 2.30 | about 2.80 |

A ten-hour build on the Standard firewall uses about 23 US dollars of the credit. The two-hour ExpressRoute window on top of a running hub is about 5.60 US dollars for the hub and gateways. Worst-case card exposure is about 60 to 65 US dollars (the circuit if billed for a month, plus the window if credit does not survive the upgrade). The likely card cost is under 10 US dollars.

**Decision:** plan the window on Standard ([ADR-008](adr/ADR-008-azure-firewall-sku.md)). If Basic works, the saving is a bonus.

## 3. Cost controls

1. Build the cheap and free parts first. Create the hub after them, and the ExpressRoute circuit last ([ADR-012](adr/ADR-012-expressroute-built-last.md)).
2. The hub is deleted when nobody is working on it. The ExpressRoute window is one to two hours, then everything is deleted.
3. Credit alerts at 40, 80 and 120 US dollars. After the upgrade add alerts at 10 and 60 US dollars. Alerts only notify.
4. Record the credit expiry date and the balance at each phase.
5. Delete the circuit before the ExpressRoute gateway. Billing starts when the service key is created.
6. Tag everything `workload = lab3` and review Cost Analysis by tag.
7. Stop VMs when not testing.
8. Check the cost page after teardown, after one day, after three days and after the next invoice. Cancel the subscription or keep a small alert.

## 4. Cost record (completed during the build)

| Time | Event | Hourly rate now | Running total | Note |
| --- | --- | --- | --- | --- |
| _record_ | Hub created | | | |
| _record_ | Gateways ready | | | |
| _record_ | Firewall ready | | | |
| _record_ | Tests finished | | | |
| _record_ | Teardown finished | | | |
| _record_ | Next-day check | | | |

## 5. Capacity and sizing

| Component | Sizing | Basis |
| --- | --- | --- |
| Hub | Default of 2 routing infrastructure units (3 Gbps aggregate, 2,000 VMs) | Microsoft default. Far above lab need |
| Site-to-site gateway | 1 scale unit | Two tunnels from the branch, two from AWS, light traffic |
| ExpressRoute gateway | 1 scale unit (2 Gbps) | Circuit is 50 Mbps, so the gateway is not the limit |
| ExpressRoute circuit | 50 Mbps, metered | Smallest practical size for tests |
| Point-to-site gateway | 1 scale unit (500 connections, 0.5 Gbps) | One test user |
| Firewall | Basic is rated for 250 Mbps. Standard is chosen for planning | Throughput is not a lab constraint |
| Virtual network address space | Well under the hub limit of 600 prefixes | Two spokes |

Capacity is not a lab risk. In production, size from measured traffic, review quarterly, and use the hub's scale-unit and firewall throughput limits as the trigger for change.

## 6. Actual cost (completed after the build)

| Item | Planned | Actual |
| --- | --- | --- |
| Azure window hours | | |
| Azure spend (credit) | | |
| ExpressRoute circuit (card) | | |
| Credit remaining at the end | | |
| AWS | | |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Credit-based budget replaces the 18 dollar cap; ExpressRoute and the upgrade plan; Equinix trial replaces Megaport |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
