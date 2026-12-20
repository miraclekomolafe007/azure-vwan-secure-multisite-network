# Risk Register

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-PMO-002 |
| Version | 0.4 |
| Status | Design baseline |
| Owner (role) | Project manager (acting) |
| Last updated | 2026-12-16 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-PMO-001, LAB3-CHG-001, LAB3-LLD-001 |

**Scoring.** Likelihood (L) and impact (I) are 1 to 5. Score = L x I. Rating: 1 to 6 Low, 8 to 12 Medium, 15 to 25 High. Review at each go/no-go gate in the [change plan](11-change-and-rollback-plan.md).

| ID | Risk | L | I | Score | Rating | Mitigation | Owner (role) | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R-01 | The Washington DC peering location does not support what Virtual WAN transit needs (Global Reach is the open question), or the circuit option offered is not the one planned | 3 | 4 | 12 | Medium | Hub, spokes and peering location are in the same geopolitical region. Check the location list and the Standard-or-Metro choice on screen before ordering. Gates 1 to 4 in Phase 2 | Network engineer | Open |
| R-02 | Azure Firewall Basic is rejected in the hub or by routing intent | 3 | 2 | 6 | Low | Closed by ADR-008: Standard chosen on 2026-12-16, so the risk no longer applies | Network engineer | Closed |
| R-03 | Budget overrun: the hub bills from creation, the circuit from the moment the service key is created | 3 | 4 | 12 | Medium | Circuit created last and deleted first, one to two hour window, credit alerts, hub deleted when idle, teardown the same day | Cost owner | Open |
| R-04 | BGP over AWS link-local addresses does not establish | 3 | 2 | 6 | Low | Static route fallback ([ADR-010](adr/ADR-010-single-aws-customer-gateway.md)) | Network engineer | Open |
| R-05 | One AWS customer gateway means no Azure-side redundancy for AWS | 4 | 2 | 8 | Medium | Document as a known limit. Optional second customer gateway | Network architect | Accepted |
| R-06 | Routing intent is enabled with a mistake and cannot be removed | 2 | 4 | 8 | Medium | Save the hub configuration, verify preconditions, approval at the Phase 7 gate, forward-fix by correcting rules, rollback is rebuild | Network architect | Open |
| R-07 | A site advertises an exact RFC 1918 aggregate and conflicts with routing intent | 2 | 3 | 6 | Low | Advertise specific prefixes. Review learned routes | Network engineer | Open |
| R-08 | The firewall translates source addresses so spoke NSGs do not match | 2 | 2 | 4 | Low | Test early. Compare firewall log and IP flow verify. Adjust NSG sources | Security engineer | Open |
| R-09 | The Equinix Cloud Router has no ping or traceroute tool, or cannot originate 10.40.0.0/24, so head office tests are inconclusive | 4 | 2 | 8 | Medium | Prove with BGP state, effective routes and firewall log entries | Network engineer | Open |
| R-10 | The remote user's client holds stale routes after routing intent | 3 | 2 | 6 | Low | Re-download and re-import the profile | Network engineer | Open |
| R-11 | A key, subscription ID or public IP leaks in a screenshot or the repository | 2 | 5 | 10 | Medium | Redaction step, sanitise scan before every commit, review before publishing | Security engineer | Open |
| R-12 | IKE or IPsec lifetime mismatch makes AWS tunnels flap | 3 | 2 | 6 | Low | Lifetimes 3600 seconds or less, custom IPsec policy | Network engineer | Open |
| R-13 | ExpressRoute provisioning with Equinix takes longer than the planned one to two hour window | 3 | 3 | 9 | Medium | The circuit is created last, so a delay costs only the circuit and ER gateway. Set a stop time. If not Provisioned by then, delete everything and record it | Network engineer | Open |
| R-14 | No backup path to head office | 2 | 3 | 6 | Low | Accepted for the lab. Production controls in [LAB3-NET-002](07-routing-and-resilience-design.md) | Network architect | Accepted |
| R-15 | No DNS design, so name resolution fails for users | 3 | 2 | 6 | Low | Tests use IP addresses. Production DNS noted | Network architect | Accepted |
| R-16 | Documents drift from the as-built state | 3 | 2 | 6 | Low | Update the pack and the register after the build, raise versions | Documentation owner | Open |
| R-17 | The hub address space is wrong and cannot be edited | 1 | 4 | 4 | Low | /22 chosen against Microsoft's minimum ([ADR-003](adr/ADR-003-hub-address-space-22.md)). Checked before creation | Network architect | Mitigated |
| R-18 | The default-deny assumption is not the wanted policy | 2 | 2 | 4 | Low | Owner confirms before Phase 7 ([ADR-007](adr/ADR-007-default-deny-for-unlisted-paths.md)) | Project sponsor | Open |
| R-19 | The 30-day Azure credit expires before the build and tests finish | 3 | 4 | 12 | Medium | Record the expiry date. Build in the order of the guide and keep a margin of at least five days. Do not leave the hub running when idle | Cost owner | Open |
| R-20 | The upgrade to pay-as-you-go ends the remaining credit, so later hourly costs fall on the card | 3 | 3 | 9 | Medium | Read the upgrade screen. Record the balance before and after. Keep the window short. Planning figure for the whole hub over two hours is about 5.60 dollars | Cost owner | Open |
| R-21 | The Equinix trial limits (one connection, expiry 2027-02-09) block or end the test | 2 | 3 | 6 | Low | Use one connection only. Complete the window well before expiry. Cancel the AWS Marketplace subscription before 2027-02-09 | Network engineer | Open |

## Risk review log

| Date | Gate | Changes |
| --- | --- | --- |
| 2026-12-08 | Baseline | Register created |
| 2026-12-12 | Documentation update | Equinix replaces Megaport (R-01, R-09, R-13 reworded). ExpressRoute built last (R-03). Added R-19, R-20, R-21 |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; risks R-01, R-03, R-09, R-13 reworded; R-19 to R-21 added |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
| 0.4 | 2026-12-16 | Firewall SKU decided: Standard (owner decision 2026-12-16) |
