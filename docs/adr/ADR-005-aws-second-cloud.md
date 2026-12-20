# ADR-005: AWS as the second cloud over site-to-site VPN

| Field | Value |
| --- | --- |
| Document ID | ADR-005 |
| Version | 0.1 |
| Status | Accepted (owner decision, 2026-12-03) |
| Owner (role) | Network architect |
| Last updated | 2026-12-08 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | FR-01, FR-02, NFR-01; risks R-04, R-12 |

## Context

The scenario includes a second cloud connected to Azure through the hub.

## Decision

Use AWS with a virtual private gateway (ASN 64512) and a site-to-site VPN connection using BGP, terminating on the hub VPN gateway.

## Alternatives considered

- **Google Cloud.** Ruled out: a deposit is required.
- **Static routes only.** Kept as the fallback if BGP over link-local addresses does not establish.

## Consequences

- AWS inside tunnel CIDRs 169.254.21.0/30 and 169.254.22.0/30 provide the BGP addresses.
- AWS caps IKE and IPsec lifetimes at 3600 seconds. A custom IPsec policy may be needed on the Azure link.
- Open item V-3: BGP between the hub gateway and AWS over link-local addresses is the least documented part of the build.

## Related

FR-01, FR-02, NFR-01; risks R-04, R-12

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
