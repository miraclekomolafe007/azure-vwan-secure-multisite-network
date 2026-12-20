# ADR-012: ExpressRoute built last in a short paid window

| Field | Value |
| --- | --- |
| Document ID | ADR-012 |
| Version | 0.2 |
| Status | Superseded by ADR-015 (was: Accepted (owner decision, 2026-12-12)) |
| Owner (role) | Network architect |
| Last updated | 2026-12-12 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |

| Related | FR-01; risks R-03, R-13, R-19, R-20; ADR-004 |

## Context

The Azure free account gives 200 US dollars of credit for 30 days. Azure's terms say the credit cannot be used to buy ExpressRoute, so the circuit needs a pay-as-you-go account and a card. The circuit bills from the moment its service key is created. Every other part of the design can run on credit, trials and free plans.

## Decision

Build everything else first on the free account. Then upgrade to pay-as-you-go only for Phase 8. In that phase: add the ExpressRoute gateway to the hub, create the 50 Mbps metered Standard circuit with Equinix as provider, make the Equinix connection, configure private peering, connect the circuit to the hub, run the head office tests (B4, P3, H1 to H3), capture evidence, then delete in order (hub ExpressRoute connection, Equinix connection, wait for Not provisioned, circuit, ExpressRoute gateway). Target window: one to two hours.

## Alternatives considered

- **Order the circuit first.** Rejected: the card would be charged for weeks of idle circuit.
- **Skip ExpressRoute and use a second VPN as head office.** Rejected: loses the ExpressRoute design evidence.

## Consequences

- Card exposure is limited to the circuit and the window. Planning worst case is about 60 to 65 US dollars; the likely cost is under 10.
- Head office tests run only inside the window, so the hub's other tests are done and recorded before it.
- Whether remaining credit survives the upgrade is unconfirmed (open item V-9).
- The credit expires about 30 days after sign-up, so the build must finish with a margin of at least five days (risk R-19).

## Related

FR-01; risks R-03, R-13, R-19, R-20; ADR-004

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.2 | 2026-12-12 | Recorded |
