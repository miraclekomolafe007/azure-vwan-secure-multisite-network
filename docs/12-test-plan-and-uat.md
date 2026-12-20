# Test Plan and User Acceptance

> **As-built note (2026-12-20):** this document is the design baseline. The head office (HQ) path over ExpressRoute was removed during the build and was not tested. Read it with the [scope change notice](00-scope-change-notice.md) and the [as-built record](16-as-built-record.md).

| Field | Value |
| --- | --- |
| Document ID | LAB3-TST-001 |
| Version | 0.3 |
| Status | Design baseline |
| Owner (role) | Network engineer |
| Last updated | 2026-12-13 |
| Classification | Public. Fictional scenario (Harborline Health Alliance) built for a portfolio |
| Related | LAB3-HLD-001 (traceability), LAB3-SEC-001, LAB3-CHG-001 |

## 1. Purpose and approach

Prove that every allowed path works, every blocked path is blocked by the intended rule, and the second control layer holds when the first is wrong. Each test names its source, destination and expected result before it is run. Results and evidence are recorded as they happen, and failures are published, not removed.

## 2. Scope and environment

- In scope: the paths in the [access matrix](05-security-and-access-policy.md), the NSG layer, and the failure drills.
- Environment: the lab build. Test sources are the branch client, the Spoke 1 VM, the AWS server, the remote user's laptop and, for head office, the Equinix Cloud Router (ping tool if it has one, otherwise its received routes) and route evidence. The Spoke 1 VM is Ubuntu Linux and the Spoke 2 app server is Windows Server with IIS, so B2 and P1 also fetch the IIS web page.
- Out of scope: performance and load testing, application testing.

## 3. Entry and exit criteria

**Entry:** Phase 7 verified, firewall logs arriving in Log Analytics, all sources reachable for testing ([risk R-09](09-risk-register.md) fallback known). Head office tests (B4, P3, H1 to H3) are run inside the Phase 8 ExpressRoute window, because the circuit exists only then. All other tests run before it.

**Exit:** every test has a recorded result with evidence. Every unexpected result has a finding entered in the as-built record or an ADR update. Every deliberately broken setting is restored.

## 4. Test cases

Expected results are written before the run. "Not run" is replaced with Pass, Fail or Blocked.

| ID | Group | Test | From | To | Expected | Requirement | Result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B1 | Branch | Ping | Branch client 10.20.1.4 | Spoke 1 VM 10.11.1.4 | Reply, Allow in firewall log | FR-02, FR-04 | Not run |
| B2 | Branch | Ping and curl port 80 | Branch client | Spoke 2 app server 10.12.1.4 | Reply, Allow | FR-02 | Not run |
| B3 | Branch | Ping | Branch client | AWS EC2 10.30.1.10 | Reply, Allow | FR-02 | Not run |
| B4 | Branch (Phase 8) | Ping | Branch client | HQ 10.40.0.1 | Allow in log even with no reply | FR-01 | Not run |
| H1 | Head office (Phase 8) | Ping from the Cloud Router, only if it has a ping tool | Equinix Fabric Cloud Router | Spoke 1, Spoke 2, branch, AWS | Reply or route proof | FR-01, FR-04 | Not run |
| H2 | Head office (Phase 8) | Read the received routes on the Cloud Router | Equinix Fabric Cloud Router | Azure prefixes | 10.10.0.0/22, 10.11.0.0/16, 10.12.0.0/16, branch and AWS prefixes listed | FR-01, FR-04 | Not run |
| H3 | Head office (Phase 8) | Effective routes | Hub | Head office prefix | 10.40.0.0/24 present with the ExpressRoute connection as source, if announced | FR-01 | Not run |
| P1 | Remote user (allowed) | Ping and browse | Remote user laptop | Spoke 2 app server 10.12.1.4 | Reply, Allow | FR-03 | Not run |
| P2 | Remote user (allowed) | Ping | Remote user laptop | Branch client 10.20.1.4 | Reply, Allow | FR-03 | Not run |
| P3 | Remote user (allowed, Phase 8) | Ping | Remote user laptop | HQ 10.40.0.1 | Allow in log | FR-03 | Not run |
| D1 | Deny | Ping | Remote user laptop | Spoke 1 VM 10.11.1.4 | No reply, Deny by rule deny-p2s-spoke1 | FR-03, FR-05 | Not run |
| D2 | Deny | Ping | Remote user laptop | AWS EC2 10.30.1.10 | No reply, Deny by rule deny-p2s-aws | FR-03, FR-05 | Not run |
| D3 | Deny | Ping | Spoke 1 VM | Spoke 2 app server | No reply, default deny | FR-06 | Not run |
| D4 | Deny | Ping | AWS EC2 | Spoke 1 VM | No reply, default deny | FR-06 | Not run |
| D5 | Deny | Ping | AWS EC2 | Branch client | No reply, default deny | FR-06 | Not run |
| D6 | Deny | Ping | Remote user laptop | Other address in Spoke 2 | No reply, default deny | FR-03, FR-06 | Not run |
| N1 | NSG second layer | IP flow verify (Network Watcher) | 172.16.100.10 | Spoke 2 VM port 80 | Allowed, names the allow rule | NFR-05 | Not run |
| N2 | NSG second layer | IP flow verify | 10.11.1.4 | Spoke 2 VM port 80 | Denied by priority 4000 rule | NFR-05 | Not run |
| N3 | NSG second layer | Effective security rules | Spoke 2 VM | - | Allow rules above deny at 4000 | NFR-05 | Not run |
| N4 | NSG second layer | Wrong firewall allow then repeat D1 | Remote user laptop | Spoke 1 VM | Firewall allows, Spoke 1 NSG still blocks; remove wrong rule | NFR-05 | Not run |

**Notes**

- B4, H1 to H3 and P3 target head office, where nothing real answers. Accept route evidence and an Allow entry in the firewall log in place of a reply.
- D3 to D6 rely on assumption A-1. If the policy is changed, update the matrix, the rules and these expected results together.
- N4 is the defence-in-depth proof: add a wrong allow (ipg-p2s to ipg-spoke1), repeat D1, confirm the Spoke 1 NSG still blocks, then remove the wrong rule.

## 5. Failure drills

Run after all tests pass. Record what was seen and how long recovery took.

| ID | Drill | Expected | Restore |
| --- | --- | --- | --- |
| FD-1 | Bring down tunnel interface vti41 on the branch router | Traffic moves to the second tunnel after a short gap. BGP dashboard shows the change | Bring the interface up |
| FD-2 | Delete allow-branch-to-all for one minute, repeat B1 | B1 fails. Log shows a deny with no matching allow | Recreate the rule |
| FD-3 | Move the allow collection ahead of the deny collection, repeat D1 | D1 passes when it should fail | Restore priorities (deny 100, allow 200) |
| FD-4 | Disconnect and reconnect the remote user | Client receives an address from the pool. P1 passes | None |
| FD-5 | Disable one AWS tunnel, if both are up | BGP reroutes to the other tunnel | Enable the tunnel |

Do not drill removal of routing intent. It cannot be undone.

## 6. Evidence rules

- Each test result has one redacted screenshot or log excerpt, named with the test ID.
- Redact subscription IDs, tenant IDs, keys, service keys, public IPs and anything not needed to prove the result.
- Raw captures stay outside the repository.
- Results are kept in `validation/test-results.csv` in the repository, with a link to the evidence file for each row.

## 7. Defects and findings

| Severity | Definition | Action |
| --- | --- | --- |
| S1 | A blocked path is open, or a secret is exposed | Stop, fix, retest the affected group |
| S2 | An allowed path fails | Diagnose with the firewall log and effective routes, fix, retest |
| S3 | Behaviour differs from the documentation but the policy holds | Record in the as-built record and the article |

After any rule change, rerun the full D group and the affected allow tests.

## 8. User acceptance (UAT)

| Acceptance criterion | Evidence | Accepted by | Date |
| --- | --- | --- | --- |
| SC-1 Head office and branch reach their allowed destinations | B1 to B4, H1 to H3 | _record_ | |
| SC-2 Remote user reaches the allowed destinations | P1 to P3 | _record_ | |
| SC-3 Remote user is blocked from Spoke 1 and AWS with named rules | D1, D2 | _record_ | |
| SC-4 Default-deny paths confirmed | D3 to D6 | _record_ | |
| SC-5 Second layer holds | N1 to N4 | _record_ | |
| SC-6 BGP established and routes visible | Effective routes, BGP dashboards | _record_ | |
| SC-7 Decisions queryable by rule | Q1 to Q3 results | _record_ | |

## 9. Reporting

Final results are summarised in the repository README and discussed in the article. Unresolved items and their reasons are listed honestly.

## Revision history

| Version | Date | Change |
| --- | --- | --- |
| 0.1 | 2026-12-08 | First baseline. Cases taken from the project test list |
| 0.2 | 2026-12-12 | Equinix replaces Megaport; head office tests moved into the Phase 8 window; H2 and H3 added; spoke operating systems noted |
| 0.3 | 2026-12-13 | Project renamed from Lab 3.1 to Lab 3: document IDs and resource names updated |
