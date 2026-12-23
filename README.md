# Multi-Networks - One Firewall: Hybrid Connectivity with a Secured Azure VWAN, S2S + P2S VPN, BGP and Routing Intent

*One Azure Virtual WAN secured hub connects an Head Quarter, branch office, Azure, AWS cloud infrastructure and a remote user, and one Azure Firewall policy decides who can reach what.*

**Read the step-by-step walkthrough on Medium:** [BGP, Site-to-Site and Point-to-Site VPN and routing intent: connect a branch office, AWS and a remote user](https://medium.com/@miraclekomolafe007/bgp-site-to-site-and-point-to-site-vpn-and-routing-intent-connect-a-branch-office-aws-and-a-f145bd667030)

**Watch the demo on YouTube:** [Multi-Networks, One Firewall: Azure Virtual WAN with S2S + P2S VPN, BGP and AWS](https://youtu.be/RUVVmOdXdyk)

How do you let a branch office, a cloud network and a remote worker reach the apps they need, and nothing more, without running a separate firewall at every site?

This lab answers with one Azure Virtual WAN hub and Azure Firewall at its centre. A branch router (strongSwan and FRR), an AWS network (Site-to-Site VPN with BGP) and a remote user (Microsoft Entra ID) all connect to the hub. Routing intent sends every private flow through the firewall, and one policy decides who can reach what. Tests and firewall logs prove it: the branch reaches both spokes and AWS, the remote user reaches only one web server and the branch, and everything else is denied by default.

![Architecture](diagrams/architecture.png)

![Traffic flow](diagrams/architecture-traffic-flow.gif)

*Design diagram. The on-prem HQ and ExpressRoute leg in the top right was part of the design. It was removed during the build and is not tested. See [Known issues and scope](#known-issues-and-scope).*

![Virtual WAN topology](evidence/final/01a_topology.png)

## What is in the lab

| Part | Detail |
| --- | --- |
| Hub | `hub-lab3`, `10.10.0.0/22`, East US, Azure Firewall Standard, routing intent for private traffic |
| Spokes | Spoke 1 `10.11.0.0/16` (Linux), Spoke 2 `10.12.0.0/16` (Windows Server with IIS) |
| Branch | strongSwan and FRR router in an Azure VM, `10.20.0.0/16`, ASN 65020, Spain Central |
| AWS | VPC `10.30.0.0/16`, Site-to-Site VPN with BGP, ASN 64512, eu-north-1 |
| Remote user | Point-to-site VPN, OpenVPN, Microsoft Entra ID, pool `172.16.100.0/24` |

## Access policy

| Source | Allowed | Blocked |
| --- | --- | --- |
| Branch | Spoke 1, Spoke 2, AWS | None |
| Remote user | Spoke 2 web server `10.12.1.4`, Branch | Spoke 1, AWS |
| Anything else | None | Default deny |

## Test results

Times in the firewall logs are UTC. Full list: [`validation/test-results.csv`](validation/test-results.csv).

| Test | From | To | Expected | Result |
| --- | --- | --- | --- | --- |
| B1 | Branch | Spoke 1 (10.11.1.4) | Allow | PASS |
| B2 | Branch | Spoke 2 web server (10.12.1.4), ping and HTTP | Allow | PASS (HTTP 200 from IIS) |
| B3 | Branch | AWS EC2 (10.30.1.10) | Allow | PASS |
| P1 | Remote user | Spoke 2 web server (10.12.1.4) | Allow | PASS (ping and browser) |
| P2 | Remote user | Branch (10.20.1.4) | Allow | PASS after the router NSG outbound fix |
| D1 | Remote user | Spoke 1 (10.11.1.4) | Deny | PASS: `deny-p2s-spoke1` |
| D2 | Remote user | AWS EC2 (10.30.1.10) | Deny | PASS: `deny-p2s-aws` |
| D6 | Remote user | Other address in Spoke 2 (10.12.1.5) | Deny | PASS: default deny |
| D3 | Spoke 1 | Spoke 2 (10.12.1.4) | Deny | PASS: default deny |
| D4 | AWS EC2 | Spoke 1 (10.11.1.4) | Deny | PASS: default deny |
| D5 | AWS EC2 | Branch (10.20.1.4) | Deny | PASS: default deny |
| B4, P3, H1 to H3 | Head office | All | - | Not run: the head office leg was removed |

## Evidence

Every screenshot is redacted (subscription, tenant and AWS account IDs, public IPs, emails, gateway IDs). All 50 files are in [`evidence/final/`](evidence/final/) with an [index](evidence/final/EVIDENCE-INDEX.csv).

### Hub, firewall and rules

![Routing intent](evidence/final/03_routing-intent.png)
![Hub effective routes](evidence/final/04_hub-effective-routes.png)
![Firewall policy rule collections](evidence/final/06_firewall-policy-rule-collections.png)
![Deny rules](evidence/final/07a_firewall-rules-deny.png)
![Allow rules](evidence/final/07b_firewall-rules-allow.png)
![IP groups](evidence/final/08_ip-groups.png)

### NSGs and route tables

![Router NSG inbound](evidence/final/12_nsg-router-inbound.png)
![Router NSG outbound](evidence/final/13_nsg-router-outbound.png)
![Branch LAN route table](evidence/final/14_route-table-branch-lan.png)
![Spoke 1 NSG](evidence/final/10_nsg-spoke1.png)
![Spoke 2 NSG](evidence/final/11_nsg-spoke2.png)

### Branch: tunnels and BGP

![BGP dashboard, branch](evidence/final/18_bgp-dashboard-site-branch.png)
![BGP advertised routes, branch (earlier state)](evidence/final/19_bgp-advertised-routes-branch.png)
![Router BGP summary and P2S capture](evidence/final/21_router-bgp-summary-and-p2s-capture.png)

### AWS

![AWS security group](evidence/final/25_aws-security-group.png)
![AWS route table with propagated routes](evidence/final/28_aws-route-table-propagated.png)
![AWS VPN tunnels up](evidence/final/29_aws-vpn-tunnels-up.png)
![AWS tunnel state](evidence/final/30_aws-tunnel-state.png)
![BGP dashboard, AWS](evidence/final/32_bgp-dashboard-site-aws.png)
![Hub site-to-site gateway](evidence/final/33_hub-site-to-site-gateway.png)

### Tests

![Tests from the branch](evidence/final/34_tests-branch.png)
![Tests from AWS and Spoke 1](evidence/final/35_tests-aws-and-spoke.png)
![Tests from the remote user](evidence/final/36_tests-remote-user.png)

### Remote user

![User VPN configuration](evidence/final/37_p2s-user-vpn-configuration.png)
![P2S gateway](evidence/final/38_p2s-gateway.png)
![Azure VPN Client connected](evidence/final/39_p2s-client-connected.png)
![IIS page from the P2S client](evidence/final/41_p2s-iis-browser-test.png)

### Firewall logs

![Firewall log, P2S rows](evidence/final/44_firewall-log-p2s-rows.png)
![Firewall log, P2S summary by rule](evidence/final/45_firewall-log-p2s-summary.png)

Rows from `172.16.100.2` to `172.16.100.1` are the client's own traffic to the gateway, not a test target.

## Commands and queries

```bash
sudo swanctl --list-sas
sudo vtysh -c "show ip bgp summary"
sudo vtysh -c "show ip route 172.16.100.0/24"
ip route get 172.16.100.2
sudo tcpdump -ni any icmp and host 172.16.100.2
curl -sv --max-time 5 http://10.12.1.4 -o /dev/null
```

```bat
netsh advfirewall firewall add rule name="Allow ICMPv4 Echo" protocol=icmpv4:8,any dir=in action=allow
```

```kusto
AZFWNetworkRule
| where TimeGenerated > ago(3h)
| where SourceIp startswith "172.16.100."
| project TimeGenerated, SourceIp, DestinationIp, Protocol, Action, Rule
| order by TimeGenerated desc

AZFWNetworkRule
| where TimeGenerated > ago(3h)
| where SourceIp startswith "172.16.100."
| summarize Count = count(), First = min(TimeGenerated), Last = max(TimeGenerated) by DestinationIp, Action, Rule
| order by DestinationIp asc
```

Router NSG: inbound `allow-branch-lan-forward-to-lab` (source `10.20.1.0/24`, destination `10.0.0.0/8` and `172.16.100.0/24`) and `allow-ipsec-udp-500-4500`; outbound `allow-p2s-forward-to-branch-lan` (source `172.16.100.0/24`, destination `10.20.1.0/24`).

IPsec policy on both sites: IKE AES256, SHA256, DH group 14; IPsec AES256, SHA256, PFS group 14 (the hub default offered only MODP_1024, which strongSwan rejects).

## Known issues and scope

- **Head office not included.** The design had a head office over ExpressRoute with an Equinix Cloud Router. The circuit first failed on a bandwidth mismatch. After the bandwidth was matched, it still did not work because of a Marketplace subscription issue, so the leg was removed. It is not tested. See [scope change notice](docs/00-scope-change-notice.md) and [ADR-015](docs/adr/ADR-015-head-office-expressroute-removed.md). The design documents keep it as the design baseline.
- **AWS BGP dashboard.** One hub gateway instance shows Connected and the other still shows Connecting. Both AWS tunnels show Up. The cause was not found. All AWS tests passed.
- The branch is a router in an Azure VM, and the remote user is one test account.

## Documentation

Start at the [document register](docs/README.md). It holds the charter, high-level and low-level design, IP and ASN register, security policy, risk register, test plan, runbooks, decision records and the as-built record.

## Repo layout

- `diagrams/` architecture and traffic-flow GIF
- `docs/` enterprise-style documentation
- `code/` router configs and Terraform (Azure hub and edge exports, and the AWS side)
- `validation/` test results
- `evidence/` redacted screenshots

## Cost

The hub, gateways and firewall bill by the hour, so I tore the lab down after testing.

| Cloud | Figure on 2026-12-20 | What it covers |
| --- | --- | --- |
| Azure | GBP 71.59 charged so far this month, GBP 80.91 of credit left | The whole December billing period, not only Lab 3 |
| AWS | USD 9.36 month to date | The whole month, mostly EC2 compute |

The biggest Azure lines were the Virtual WAN site-to-site VPN scale units (GBP 22.63), the Virtual WAN hub (GBP 14.14) and Azure Firewall (GBP 12.69). The figure for Lab 3 alone will be added after the final cost check, because billing data lags by up to a day.

Pre-shared keys, tenant IDs and public IPs are not in this repo.

Article: [step-by-step walkthrough on Medium](https://medium.com/@miraclekomolafe007/bgp-site-to-site-and-point-to-site-vpn-and-routing-intent-connect-a-branch-office-aws-and-a-f145bd667030)

Video: [demo on YouTube](https://youtu.be/RUVVmOdXdyk)
