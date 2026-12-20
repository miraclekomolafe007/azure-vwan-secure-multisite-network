# ADR-009: Remote user authentication

| Field | Value |
| --- | --- |
| Document ID | ADR-009 |
| Version | 0.1 |
| Status | Proposed |
| Owner (role) | Network architect |
| Last updated | 2026-12-08 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | FR-03; risk R-10 |

## Context

Remote users connect through the hub point-to-site gateway. Microsoft Entra ID sign-in on Virtual WAN requires OpenVPN and the Azure VPN Client.

## Decision

Use OpenVPN with Microsoft Entra ID authentication. Prefer the Microsoft-registered Azure VPN Client application, which Virtual WAN supports and which avoids a manual app registration. Copy tenant, audience and issuer values from the portal.

## Alternatives considered

- **Certificate authentication.** Rejected: certificate lifecycle, and the earlier project used Entra.
- **Manually registered Entra application.** Supported, but Microsoft describes the Microsoft-registered app as the more secure option.

## Consequences

- The client needs the Azure VPN Client.
- The profile must be re-downloaded after routing intent is enabled.
- No device posture check is in scope.

## Related

FR-03; risk R-10

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | Recorded |
