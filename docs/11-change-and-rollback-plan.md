# Change and Rollback Plan

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-CHG-001 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Change approver |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-PMO-002, LAB3-TST-001, runbooks/ |

## 1. Change summary

| Field | Value |
| --- | --- |
| Change ID | CHG-LAB3-001 |
| Title | Build the Lab 3 secured Virtual WAN hub and connect head office, branch, AWS and a remote user |
| Type | Normal change, high risk (Phase 7 cannot be undone) |
| Environment | Lab subscription and lab AWS account. No production data |
| Requested by | Network architect |
| Approver | Change approver (acting: the project owner) |
| Window | Cheap preparation first, then the hub build on credit, then a separate one to two hour ExpressRoute window at the end (Phase 8). Date set when the Phase 2 gates pass |
| Back-out authority | Change approver or Security engineer |

## 2. Impact assessment

- **Users affected:** none. The environment is isolated.
- **Cost impact:** the hub bills hourly from creation, against the 30-day credit. The ExpressRoute circuit bills from the moment its service key is created and cannot use the credit, so it is created last. See [LAB3-FIN-001](13-cost-and-capacity.md).
- **Security impact:** the firewall policy is the central control. A wrong rule can open or block paths. Mitigated by the NSG second layer and tests.
- **Irreversible step:** enabling routing intent for private traffic. Removal cannot be undone, so rollback after Phase 7 means deleting and rebuilding the hub.

## 3. Pre-change checklist

- [ ] Charter, design and access policy approved
- [ ] Assumption A-1 (default deny) confirmed or rules added
- [ ] Equinix gates 1 to 4 recorded (Azure connection offered, Cloud Router ASN and prefix announcement, ping tool) (R-01, R-09)
- [ ] Credit expiry date recorded and credit alerts created at 40, 80 and 120 US dollars
- [ ] Billing mode checked (free account credit now, pay-as-you-go only for Phase 8)
- [ ] Portal prices read and compared with [LAB3-FIN-001](13-cost-and-capacity.md)
- [ ] Redaction tooling and the sanitise scan ready
- [ ] Teardown runbook [RB-08](runbooks/RB-08-decommission-and-teardown.md) reviewed
- [ ] Router configuration for the branch prepared during the hub provisioning wait

## 4. Phased plan with gates and rollback

| Phase | Change | Go/no-go before starting | Verification | Rollback |
| --- | --- | --- | --- | --- |
| 1 | Spokes (East US), branch network (Spain Central), AWS network (us-east-1), IP groups, firewall policy, Log Analytics | Approval | Neighbour pings in each network; policy exists and is detached | Delete RG-LAB3-SPOKE and the AWS VPC. No hourly cost at stake |
| 2 | Prepare the Equinix Fabric Cloud Router: create it in Ashburn, check gates 1 to 4. No Azure circuit | Phase 1 done | Router exists; Azure connection offered; ASN, prefix announcement and ping tool answers recorded | Delete the Cloud Router. Free on the trial |
| 3 | Virtual WAN, hub (10.10.0.0/22), VPN gateways, firewall, diagnostics (no ExpressRoute gateway yet) | Phases 1 and 2 complete. Portal price within plan. Credit balance and expiry date recorded | Hub and gateways Succeeded. Firewall attached to policy. First log received | Delete the hub (removes gateways and firewall), then the Virtual WAN. Stop the clock first |
| 4 | Spoke connections | Phase 3 succeeded | Connections Succeeded. Spoke prefixes in effective routes | Delete the connections |
| 5 | Branch VPN site, connection, router configuration | Phase 3 succeeded | Both tunnels established, BGP up, branch prefixes in effective routes | Delete the VPN connection and site. Stop strongSwan and FRR on the router |
| 6 | AWS VPN, point-to-site gateway and profile | Phase 3 succeeded | Tunnels up with BGP (or static fallback), client has a pool address | Delete the AWS VPN connection and VPN site. Disconnect clients and remove the P2S configuration |
| 7 | Routing intent, deny and allow collections, then tests and drills | **Gate:** hub configuration saved, preconditions checked, no custom route tables, no static routes with VNet-connection next hop, assumption A-1 confirmed, approver sign-off | Private ranges point to the firewall. Allow and deny entries visible in the log. All tests except the head office ones recorded | **No undo.** Forward-fix by correcting rules. Full rollback is deleting the hub |
| 8 | ExpressRoute window: upgrade to pay-as-you-go, ExpressRoute gateway in the hub, circuit (Equinix, 50 Mbps, Standard, metered), Equinix connection and private peering, connect to the hub, head office tests B4, P3, H1 to H3, evidence | Phase 7 verified and tests passed. Stop time set. Circuit price read on screen (stop if above 60 US dollars a month) | Provider status Provisioned; BGP up on the primary link; 10.40.0.0/24 in the hub effective routes; tests recorded | Delete in this order: hub ExpressRoute connection, Equinix connection, wait for Not provisioned, circuit, ExpressRoute gateway. Check the cost page |
| 9 | Teardown of everything else and cost check | Evidence captured | Cost page checked now, after one day and after three days | Not applicable |

## 5. Stop conditions

Stop and review if any of these happens:

- The hourly cost shown in the portal exceeds the plan by more than the buffer ([LAB3-FIN-001](13-cost-and-capacity.md)).
- A gateway or the hub fails to provision.
- Routing intent will not save (look for custom route tables or static routes on connections).
- A required path cannot be proven and no fallback exists.

## 6. Communications

| When | Message | To |
| --- | --- | --- |
| Before the window | Change scope, window, rollback, contacts | Sponsor, Security, Operations |
| At each gate | Pass or hold, with the evidence reference | Change approver |
| On a stop condition | What happened, what is paused | Sponsor |
| After teardown | Cost result and outstanding items | Sponsor |

## 7. Emergency back-out

1. Stop building. Record the time and state.
2. If cost is the concern, run [RB-08](runbooks/RB-08-decommission-and-teardown.md) from the hub down.
3. If a rule weakened security, restore the previous rule collection from the change record and rerun D1 to D6.
4. Raise a risk or lessons-learned entry.

## 8. Post-change review

Compare plan and outcome in [LAB3-PMO-004](18-lessons-learned.md). Update the [as-built record](16-as-built-record.md), the register, the risk register and any ADR whose status changed.

## 9. Approval record

| Gate | Decision | Approver | Date |
| --- | --- | --- | --- |
| Start of change | _record_ | | |
| Phase 3 start (hub, credit clock) | _record_ | | |
| Phase 7 (routing intent) | _record_ | | |
| Phase 8 start (upgrade and ExpressRoute window) | _record_ | | |
| Teardown complete | _record_ | | |

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; ExpressRoute moved to the last phase; credit and gate checks updated |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
