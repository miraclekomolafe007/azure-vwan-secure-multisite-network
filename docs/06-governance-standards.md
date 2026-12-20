# Governance Standards

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-GOV-001 |
| Version | 0.3 |
| Status | Proposed |
| Owner (role) | Cloud governance lead |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-LLD-001, LAB3-SEC-001, LAB3-IAC-001 |

Everything here is a proposal for the owner to confirm. The names already used in the build are marked "in design". Names marked "proposed" are set at build.

## 1. Naming convention

Pattern: `<resource type>-<workload>-<detail>`, all lower case, hyphen separated. Workload code: `lab3` (the two resource groups use the owner's `RG-LAB3-` names).

| Resource | Name | Source |
| --- | --- | --- |
| Resource group (paid resources) | RG-LAB3-HUB | Owner decision 2026-12-12. Upper case by the owner, an exception to the lower-case pattern |
| Resource group (spokes and branch) | RG-LAB3-EDGE | Owner decision 2026-12-13 (corrects the earlier name RG-LAB3-SPOKE). Holds every spoke and branch resource |
| Virtual WAN | vwan-lab3 | In design |
| Virtual hub | hub-lab3 | In design |
| Spoke networks | vnet-spoke1, vnet-spoke2 | In design |
| Branch network | vnet-branch | In design |
| Subnets | snet-router, snet-lan (branch); snet-spoke1, snet-spoke2 (spokes) | In design |
| NSGs | nsg-spoke1, nsg-spoke2 | In design |
| IP groups | ipg-hq, ipg-branch, ipg-aws, ipg-spoke1, ipg-spoke2, ipg-p2s | In design |
| Hub connections | conn-spoke1, conn-spoke2 | In design |
| VPN sites | site-branch, site-aws | In design |
| Branch route table | rt-branch-lan | In design |
| ExpressRoute authorization | hub-lab3 | In design |
| AWS VPC, gateway, connection | vpc-lab3, vgw-lab3, cgw-hub-0, vpn-lab3-1, igw-lab3, snet-lab3, sg-lab3, ec2-lab3 | In design |
| Azure Firewall | afw-lab3 | Proposed |
| Firewall policy | afwp-lab3 | Proposed |
| Log Analytics workspace | LAW-LAB-3 | Owner decision 2026-12-13. Upper case by the owner, an exception to the lower-case pattern |
| Action group | ag-lab3-ops | Proposed |

## 2. Tagging standard (proposed)

| Tag | Value | Purpose |
| --- | --- | --- |
| workload | lab3 | Group resources in Cost Analysis |
| environment | lab | Separate from production |
| owner | role mailbox, not a person | Who to contact |
| costcentre | portfolio | Cost reporting |
| dataclass | none (no real data) | Data handling rule |
| delete-by | date set at build | Teardown reminder |

Every resource group and resource that supports tags carries all six. Cost Analysis is then filtered by `workload = lab3`.

## 3. Subscription and landing-zone alignment

A production design places the hub in a connectivity subscription and each workload spoke in its own landing-zone subscription, governed by management groups. The lab collapses this into one subscription on purpose, so a single budget and one teardown cover everything. Moving to the production layout changes scopes for RBAC and policy, not the network design.

## 4. Role-based access control (proposed)

| Role | Assigned to | Scope | Why |
| --- | --- | --- | --- |
| Owner | Break-glass account, no daily use | Subscription | Emergency only; alert on sign-in |
| Network Contributor | Network engineer role | RG-LAB3-HUB, RG-LAB3-EDGE | Builds and changes network resources |
| Contributor | Cloud engineer role | RG-LAB3-EDGE | Builds VMs and supporting resources |
| Monitoring Contributor | Operations role | RG-LAB3-HUB | Alerts and diagnostics |
| Log Analytics Reader | Security and reviewer roles | LAW-LAB-3 | Read logs, no change |
| Reader | Reviewers | Subscription | Evidence review |

- Use groups, not individuals, for assignments.
- Elevate with just-in-time access (Privileged Identity Management) where the licence allows it.
- No standing Owner for daily work.

## 5. Azure Policy (proposed)

| Policy intent | Effect | Why |
| --- | --- | --- |
| Allowed locations | Deny | Keep resources in the lab regions (East US and Spain Central) |
| Required tags on resource groups | Deny | Cost reporting |
| Inherit tags from the resource group | Modify | Keep tags consistent |
| Network interfaces should not have public IPs | Audit, or Deny on the spoke group | NFR-03 |
| Management ports should be closed on virtual machines | Audit | T-5 |

Policy assignments are exported with the Terraform code so they are reproducible.

## 6. Resource locks

- After the build and tests, apply CanNotDelete locks on the hub, firewall and firewall policy so a mistaken delete cannot remove the central control point.
- Remove the locks as the first step of [RB-08](runbooks/RB-08-decommission-and-teardown.md). Teardown fails while locks exist.

## 7. Secrets and keys

| Secret | Lab handling | Production handling |
| --- | --- | --- |
| VPN pre-shared keys | Generated randomly (at least 32 characters), kept in a private password manager, never in the repository or screenshots | Azure Key Vault with access policy by role, rotation every 90 days |
| ExpressRoute authorization key | Copied once, used, then deleted | Same, recorded in the change record |
| Service key (circuit) | Redacted in all evidence | Key Vault |
| Entra tenant and audience values | Copied from the portal, redacted in screenshots | Stored as configuration, not secrets |

Placeholders in code and documents: `<PSK>`, `<HUB_INSTANCE0_PUBLIC_IP>`, `<BRANCH_PUBLIC_IP>`. Run the repository's sanitise check before every commit.

## 8. Cost governance

Budget alerts at 10 and 15 US dollars. Alerts notify only, they do not stop spend. The hub bills from creation even with no connections. Tag filter `workload = lab3` is checked after teardown and again the next day ([LAB3-FIN-001](13-cost-and-capacity.md)).

## 9. Documentation standards

- Every document has an ID, version, status, owner role and revision history.
- Versions: 0.x for drafts, 1.0 after review, then increment on each change.
- Review cadence in an organisation: design documents yearly or on major change; runbooks after every incident that used them.
- Screenshots are redacted before they enter evidence. Originals stay outside the repository.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-12 | Resource group names RG-LAB3-HUB and RG-LAB3-SPOKE; spoke subnet names; allowed regions |
| 0.3 | 2026-12-13 | Resource group RG-LAB3-SPOKE renamed RG-LAB3-EDGE (owner correction); project renamed from Lab 3.1 to Lab 3 (document IDs and resource names updated) |
