# ADR-014: Linux in Spoke 1, Windows Server in Spoke 2

| Field | Value |
| --- | --- |
| Document ID | ADR-014 |
| Version | 0.3 |
| Status | Accepted (owner decision, 2026-12-12) |
| Owner (role) | Network architect |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |

| Related | FR-02, FR-03; LAB3-SEC-001 |

## Context

The spokes represent two different application teams. Real estates mix operating systems, and the second spoke hosts the web application the remote user may reach.

## Decision

Spoke 1 test VM: Ubuntu Linux at 10.11.1.4 in snet-spoke1. Spoke 2 application server: Windows Server at 10.12.1.4 in snet-spoke2 running IIS on port 80. Neither has a public IP. The Windows VM is prepared with Run command, not RDP: one command installs IIS, another adds an ICMPv4 echo allow rule because Windows Firewall blocks ping by default. Port 3389 is deliberately not opened in nsg-spoke2.

## Alternatives considered

- **Both Linux.** Simpler and cheaper. Rejected for realism.
- **Both Windows.** More cost for no extra evidence.

## Consequences

- A Windows VM costs more per hour than a Linux VM. This is inside the budget allowance.
- Tests B2 and P1 also fetch the IIS page, which proves TCP 80 through the firewall and the NSG.
- Management is by Azure Run command, so no management port is exposed.
- Linux and Windows firewalls behave differently for ping, so a failed ping is checked against the guest firewall before the Azure policy.

## Related

FR-02, FR-03; LAB3-SEC-001

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.2 | 2026-12-12 | Recorded |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
