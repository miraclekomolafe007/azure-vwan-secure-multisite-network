# Compliance Control Mapping

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-CMP-001 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Security engineer |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-SEC-001, LAB3-GOV-001, LAB3-OPS-001 |

## 1. Purpose and limits

This table shows which control themes the design addresses and where the evidence lives. It is **indicative**. It is not a compliance assessment and does not claim certification.

The scenario is a healthcare non-profit, so the HIPAA Security Rule technical safeguards are listed beside ISO/IEC 27001:2022 Annex A controls and NIST Cybersecurity Framework 2.0 functions. The lab holds no real data. Whether HIPAA applies to a real organisation depends on whether it handles protected health information.

## 2. Mapping

| Control theme | ISO/IEC 27001:2022 | HIPAA Security Rule | NIST CSF 2.0 | How the design addresses it | Evidence | Gap |
| --- | --- | --- | --- | --- | --- | --- |
| Network segregation | A.8.22 | 164.312(a)(1) | PR.IR | Separate spokes, default deny, NSG second layer | Access matrix, tests D1 to D6, N1 to N4 | |
| Network security and filtering | A.8.20, A.8.21 | 164.312(e)(1) | PR.IR | One firewall policy through routing intent | Rule table, effective routes | No internet or TLS inspection |
| Access control for remote users | A.5.15, A.8.5 | 164.312(d) | PR.AA | Entra sign-in, scoped allow, named deny | P2S configuration, P1 to P3, D1, D2 | No device posture check |
| Encryption in transit | A.8.24 | 164.312(e)(2)(ii) | PR.DS | IPsec for site-to-site, OpenVPN over TLS for point-to-site | Tunnel status | ExpressRoute not encrypted |
| Logging and audit | A.8.15 | 164.312(b) | DE.CM | Firewall and gateway diagnostics, Activity Log | Queries Q1 to Q6 | Retention set to the lab default |
| Monitoring | A.8.16 | 164.312(b) | DE.CM | Alert rules AL-01 to AL-08 | [LAB3-OPS-001](08-monitoring-and-alerting.md) | Thresholds untuned |
| Configuration management | A.8.9 | | PR.PS | Code export, documented values, as-built record | Terraform, as-built record | |
| Change management | A.8.32 | | PR.PS | Phased change plan with gates and rollback | [LAB3-CHG-001](11-change-and-rollback-plan.md) | |
| Capacity and availability | A.8.6, A.8.14 | 164.308(a)(7) | PR.IR | Sizing recorded, failure modes documented | [LAB3-NET-002](07-routing-and-resilience-design.md) | Single circuit and gateway, no backup path |
| Authentication information (keys) | A.5.17 | 164.312(d) | PR.AA | Long random keys held outside the repository, rotation runbook | [LAB3-GOV-001](06-governance-standards.md), RB-04 | Key Vault is a proposal |
| Segregation of duties | A.5.3 | 164.308(a)(3) | GV.RR | RACI with separate roles | [LAB3-PMO-003](10-raci.md) | One person holds all roles in the lab |
| Documented operating procedures | A.5.37 | 164.316 | GV.PO | Runbooks and handover | `runbooks/`, [LAB3-OPS-002](17-handover-and-support-model.md) | |

## 3. Gaps carried forward

1. Encryption over ExpressRoute, if policy requires it.
2. Backup connectivity and a second control point for availability.
3. Conditional access and device posture for remote users.
4. Production log retention and security information and event management integration.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
