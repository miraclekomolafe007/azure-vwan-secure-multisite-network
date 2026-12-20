# Monitoring and Alerting

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-OPS-001 |
| Version | 0.2 |
| Status | Proposed |
| Owner (role) | Operations lead |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-LLD-001, LAB3-SEC-001, LAB3-NET-002 |

Table and column names below follow Azure's resource-specific log tables. **Validate each query against the workspace schema at build** and record corrections in the as-built record. Metric names and thresholds are proposals, tuned after a baseline.

## 1. Log and metric sources

| Source | Signal | Destination |
| --- | --- | --- |
| Azure Firewall | Network rule, application rule, DNS, threat intelligence logs | Log Analytics, resource-specific tables |
| Site-to-site VPN gateway | Gateway, tunnel, route and IKE diagnostics; tunnel and BGP metrics | Log Analytics, Azure Monitor |
| Point-to-site VPN gateway | P2S diagnostics | Log Analytics |
| ExpressRoute circuit and gateway | BGP availability, ARP availability, throughput | Azure Monitor |
| Activity Log | Configuration changes | Log Analytics |
| Network Watcher | IP flow verify, effective security rules, connection troubleshoot | On demand |
| Azure Monitor Insights for Virtual WAN | Topology and health view | Portal |

## 2. Saved queries

**Q1. Deny decisions by rule (last hour)**

```kusto
AZFWNetworkRule
| where TimeGenerated > ago(1h) and Action == "Deny"
| summarize Hits = count() by Rule, RuleCollection, SourceIp, DestinationIp, DestinationPort, Protocol
| order by Hits desc
```

**Q2. Trace one test (example: branch client to Spoke 1)**

```kusto
AZFWNetworkRule
| where TimeGenerated > ago(30m)
| where SourceIp == "10.20.1.4" and DestinationIp == "10.11.1.4"
| project TimeGenerated, Protocol, SourceIp, DestinationIp, DestinationPort, Action, Rule, RuleCollection
| order by TimeGenerated desc
```

**Q3. Allow decisions by rule**

```kusto
AZFWNetworkRule
| where TimeGenerated > ago(1h) and Action == "Allow"
| summarize Hits = count() by Rule, RuleCollection
| order by Hits desc
```

**Q4. Log heartbeat (last firewall log received)**

```kusto
AZFWNetworkRule
| summarize LastLog = max(TimeGenerated)
```

**Q5. Gateway diagnostic activity by category**

```kusto
AzureDiagnostics
| where Category in ("GatewayDiagnosticLog", "TunnelDiagnosticLog", "RouteDiagnosticLog", "IKEDiagnosticLog", "P2SDiagnosticLog")
| where TimeGenerated > ago(24h)
| summarize Events = count() by Category, OperationName
| order by Events desc
```

**Q6. Tunnel events**

```kusto
AzureDiagnostics
| where Category == "TunnelDiagnosticLog" and TimeGenerated > ago(24h)
| project TimeGenerated, OperationName, Message
| order by TimeGenerated desc
```

Notes: default-deny decisions may show an empty or generic rule name. Read the real value in the first test and update Q1. If the workspace stores firewall logs in the legacy AzureDiagnostics table instead, rewrite Q1 to Q4 against that table.

## 3. Alert rules (proposed)

| ID | Alert | Signal | Condition | Severity | Action |
| --- | --- | --- | --- | --- | --- |
| AL-01 | VPN tunnel disconnected | Gateway tunnel log, or tunnel metric | Any disconnect event | 2 | ag-lab3-ops |
| AL-02 | BGP peer down | S2S gateway BGP peer status metric | Below 1 for 5 minutes | 2 | ag-lab3-ops |
| AL-03 | ExpressRoute BGP availability | Circuit BGP availability metric | Below 100 percent for 5 minutes | 2 | ag-lab3-ops |
| AL-04 | Firewall health | Firewall health state metric | Below 100 percent for 5 minutes | 1 | ag-lab3-ops |
| AL-05 | Deny spike from remote users | Q1 filtered to source 172.16.100.0/24 | More than a tuned threshold in 5 minutes | 3 | ag-lab3-ops |
| AL-06 | No firewall logs | Q4 | Latest log older than 15 minutes | 2 | ag-lab3-ops |
| AL-07 | Budget | Cost Management budget | 10 and 15 US dollars | 3 | ag-lab3-ops |
| AL-08 | Rule or routing change | Activity Log | Write or delete on the firewall policy, rule collection group or hub routing intent | 3 | ag-lab3-ops |

Confirm exact metric names in the portal before creating the rules. The action group sends to a role mailbox, never a personal address.

## 4. Dashboards

- Azure Monitor Insights for Virtual WAN for topology and gateway health.
- A workbook with Q1, Q3 and Q6 for the security review.

## 5. Retention and review

- Retention: workspace default in the lab. In an organisation set it from the audit requirement.
- Weekly during operation: review denies by rule, new sources, and tunnel flaps.
- After any rule change: rerun Q1 and the affected tests.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First proposal |
| 0.2 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
