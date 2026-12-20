# Infrastructure-as-Code Standards

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-IAC-001 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Cloud engineer |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-GOV-001, LAB3-CHG-001 |

## 1. Position

The lab is built in the portal first. The Terraform code is **exported from the finished, tested build** and cleaned, so every line in the repository reflects something that really ran. No Terraform has been written yet. `code/iac/` receives the code at the end of the project.

## 2. Tooling

| Item | Standard |
| --- | --- |
| Tool | Terraform for Azure resources and, in a separate folder, for AWS |
| Export | An export tool such as Azure Export for Terraform to capture the build, then review and refactor by hand |
| Gaps | If the provider lacks a feature used in the build, use the provider's generic resource mechanism and say so in a comment |
| Formatting | `terraform fmt` is mandatory |

## 3. Proposed repository layout

```
code/
  iac/
    README.md
    versions.tf
    providers.tf
    variables.tf
    terraform.tfvars.example
    main.tf
    outputs.tf
    modules/
      network/        spokes, branch network, NSGs
      vwan-hub/       Virtual WAN, hub, gateways, connections
      firewall/       firewall, policy, IP groups, rule collections
      monitoring/     workspace, diagnostics, alerts
  router-configs/     strongSwan and FRR files, keys and IPs redacted
  cloud-other/        AWS code (VPC, gateway, customer gateway, VPN)
```

## 4. Rules

1. **No secrets in code.** Keys come from environment variables or a secret store and are marked sensitive. `terraform.tfvars` is ignored by git. Only `terraform.tfvars.example` is committed, with placeholders.
2. **Names follow** [LAB3-GOV-001](06-governance-standards.md). Tags are applied through one shared variable.
3. **Protect the central control point.** Use lifecycle protection on the hub, firewall and firewall policy. Routing intent cannot be undone, so a plan that would replace the hub needs explicit approval.
4. **One change, one commit.** Commit messages reference the change ID.
5. **Pin versions** for Terraform and providers.
6. **Document each module** with inputs, outputs and the ADRs it implements.

## 5. State

| Environment | State |
| --- | --- |
| Lab export | Local state, not committed (listed in .gitignore) |
| Organisation | Remote state in a storage account with locking, access by role, encryption on, versioning on |

## 6. Pipeline (organisation standard)

| Stage | Check |
| --- | --- |
| 1 | Format and validate |
| 2 | Static analysis for misconfiguration |
| 3 | Plan, saved as an artefact |
| 4 | Plan review and approval by the change approver |
| 5 | Apply |
| 6 | Post-apply tests (the D group and the affected allow tests) |
| 7 | Scheduled plan to detect drift |

## 7. Definition of done for the code

- A fresh plan against an empty resource group shows the expected resources and no errors.
- No secret, subscription ID or public IP appears in the repository (sanitise scan passes).
- The README lists variables, prerequisites, run order and teardown.
- Documented differences between the code and the as-built record, if any.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
