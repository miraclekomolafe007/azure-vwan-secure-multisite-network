# Terraform (exported from the finished build)

This code was exported from the live lab with Azure's Terraform export on 2026-12-20, just before teardown. It documents what was built. It was **not applied** to a new subscription, so treat it as a reference, not a one-click deployment.

| Folder | What it is |
| --- | --- |
| `azure/hub-azurerm/` | Resource group `RG-LAB3-HUB` exported with the `azurerm` provider. The easiest to read. |
| `azure/hub-azapi/` | The same resource group exported with the `azapi` provider. More complete, and shows every property. |
| `azure/edge-azurerm/` | Resource group `RG-LAB3-EDGE` exported with the `azurerm` provider: spoke and branch networks, VMs, NICs, public IPs, NSGs, route association, IP groups and the Log Analytics workspace. |

Use one hub folder or the other, never both. They describe the same resources. The edge folder goes with either.

## What is covered

Virtual WAN `vwan-lab3`, hub `hub-lab3`, Azure Firewall and its policy with the rule collections, routing intent, the hub route tables, both spoke connections, the site-to-site gateway with the two VPN sites (branch and AWS) and their connections, the point-to-site gateway, the user VPN configuration, and the branch route table. The edge folder adds the three VNets and their subnets, the five VMs, the NSGs and their rules, the IP groups, and `LAW-LAB-3`.

## Not covered yet

- The AWS side (VPC, security group, virtual private gateway, customer gateway, VPN connection, EC2).
- Anything inside a VM. The router's strongSwan and FRR files are in `../router-configs`.

## What was changed before publishing

- Subscription ID, tenant ID and the two gateway GUIDs became variables (`variables.tf`).
- In the edge export: admin user names, the SSH public key, the alert email and the SSH source IP became variables. The VM admin passwords are not exported, so the code reads them from sensitive variables.
- In the edge export: I removed 702 default Log Analytics table resources and 39 default saved searches (the workspace itself is kept), the disk IDs and disk names (Azure re-creates them), and the two VNet peerings to the hub. The hub connections create those peerings, so Terraform should not manage them.
- The branch and AWS tunnel public IPs became variables. The firewall's public IP was removed because Azure assigns it.
- Pre-shared keys are not in the export. Set them when you create the connections.
- The Entra `audience` value is kept. It is Microsoft's public Azure VPN Client app ID, not a secret.
- `terraform.tfvars.example` shows the values to supply. Never commit a real `terraform.tfvars` or any state file.

## Known rough edges

- Resource names such as `res-1` come from the export tool.
- The `azapi` export lists the VPN connections twice (inside the gateway and as separate resources). Remove one set before applying.
- `ipg-hq` and the `allow-hq-to-all` rule are left over from the head office that was removed. See [ADR-015](../../docs/adr/ADR-015-head-office-expressroute-removed.md). They do nothing because no head office exists.
