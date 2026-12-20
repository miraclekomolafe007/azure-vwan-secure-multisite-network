# Terraform (exported from the finished build)

This code was exported from the live lab with Azure's Terraform export on 2026-12-20, just before teardown. It documents what was built. It was **not applied** to a new subscription, so treat it as a reference, not a one-click deployment.

| Folder | What it is |
| --- | --- |
| `azure/hub-azurerm/` | Resource group `RG-LAB3-HUB` exported with the `azurerm` provider. The easiest to read. |
| `azure/hub-azapi/` | The same resource group exported with the `azapi` provider. More complete, and shows every property. |

Use one folder or the other, never both. They describe the same resources.

## What is covered

Virtual WAN `vwan-lab3`, hub `hub-lab3`, Azure Firewall and its policy with the rule collections, routing intent, the hub route tables, both spoke connections, the site-to-site gateway with the two VPN sites (branch and AWS) and their connections, the point-to-site gateway, the user VPN configuration, and the branch route table.

## Not covered yet

- `RG-LAB3-EDGE` (spoke and branch networks, VMs, NSGs, IP groups, Log Analytics workspace).
- The AWS side (VPC, security group, virtual private gateway, customer gateway, VPN connection, EC2).
- Anything inside a VM. The router's strongSwan and FRR files are in `../router-configs`.

## What was changed before publishing

- Subscription ID, tenant ID and the two gateway GUIDs became variables (`variables.tf`).
- The branch and AWS tunnel public IPs became variables. The firewall's public IP was removed because Azure assigns it.
- Pre-shared keys are not in the export. Set them when you create the connections.
- The Entra `audience` value is kept. It is Microsoft's public Azure VPN Client app ID, not a secret.
- `terraform.tfvars.example` shows the values to supply. Never commit a real `terraform.tfvars` or any state file.

## Known rough edges

- Resource names such as `res-1` come from the export tool.
- The `azapi` export lists the VPN connections twice (inside the gateway and as separate resources). Remove one set before applying.
- `ipg-hq` and the `allow-hq-to-all` rule are left over from the head office that was removed. See [ADR-015](../../docs/adr/ADR-015-head-office-expressroute-removed.md). They do nothing because no head office exists.
