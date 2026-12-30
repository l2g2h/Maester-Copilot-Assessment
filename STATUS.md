# What has been proven, and what has not

This page says, for every check and script in this repository, how far it has been tested. It is kept current with every change. "Offline" means the check was run with made-up Contoso data on a development machine; it does not mean the check has seen a real tenant or a real exported file.

Last updated: 2026-12-09 (after the stage 2 run). Pack version 0.8.1, 61 checks. Version 0.8.1 (2026-12-24) changed spelling to American English throughout; no check logic changed.

Word documents (2026-12-24): `-WordReport` writes an executive summary, a technical action list and an implementation plan. Tested with made-up Contoso data only (schema validator, LibreOffice). Built from a real run on 2026-12-29 (one window, Graph and SharePoint only); opening them in Microsoft Word is not yet confirmed. The two-pass route has not completed a real run.

Two passes (2026-12-24): when SharePoint Online and Exchange Online are both asked for, the SharePoint checks run in a PowerShell process of their own and the rows are combined; Maester's own files are written again without the computer name, the user name and local paths. Tested with made-up data and with nothing connected. Not yet run against a tenant.

## Summary

- **`-MaesterReport`** (Maester's own HTML report from the same run): checked with made-up data and on GitHub's Windows runner with nothing connected; not run against a tenant.
- **Offline run with made-up Graph answers** (`tests/OfflineRun.ps1`, on every pull request): three made-up tenants; asserts MP.COPILOT.1001, 1005, 1007, 2004, 2009, 3006 and 5001.

- **Stage 2 run, 2026-12-09:** Graph, Exchange Online and Security & Compliance, signed in one after the other as an account without Global Administrator. All three connected (Security & Compliance through the browser retry). The five Purview checks MP.COPILOT.4012, 4014, 4015, 4016 and 4019 gave real results for the first time. SharePoint, Dataverse and every check that reads an exported file have still not run in a tenant.

- **Installing from the release:** `Install-MtPack ... -Version v0.1.0-preview.1 -IncludeRecent` worked on 2026-12-09 (Linux, Maester 3.0 from source, nothing connected), and an installed check ran. Not tried on Windows.

- **Checked automatically on every pull request:** every script parses, `Test-MtPack` accepts the pack, every check has a guide, every check returns Investigate with nothing connected, and an empty report gives Skipped. No tenant is involved.

- **Ran in a real tenant:** 12 checks, in a test tenant that has no Microsoft 365 Copilot license, signed in as Global Administrator, on 2026-12-04. Two more (MP.COPILOT.1001 and 2009) ran there and correctly found no Copilot license to measure, so their own logic is still unproven. Since then their connection handling has changed (a missing connection now gives Investigate), and that change has only been tested offline.
- **Never ran in a tenant:** every check that needs Security & Compliance or SharePoint Online, every check that needs a Copilot license to have something to measure, every check that reads an exported file, and the ten agent checks.
- **Scripts:** `Invoke-CopilotReadinessAssessment.ps1` ran end to end on a Windows PC with Graph and Exchange Online; its automatic module install worked there. `Request-OversharingReports.ps1` has never run against a tenant; its decisions were tested with a stand-in for Microsoft's module.
- **Not checked at all:** PSScriptAnalyzer; a run as a low-privilege account.

## Tenant test stages

| Stage | Adds | State |
| --- | --- | --- |
| 1 | Microsoft Graph | Done 2026-12-04 |
| 2 | Exchange Online and Security & Compliance | Exchange Online done; Security & Compliance never connected on the test PC (a sign-in fault since worked around in the run script; the workaround is untested) |
| 3 | SharePoint Online | Not started |
| 4 | Stages 1 to 3 as a low-privilege account | Not started |

## Every check

| ID | Check | How it gets its answer | Tested |
| --- | --- | --- | --- |
| MP.COPILOT.1001 | Purchased Microsoft 365 Copilot licenses are assigned. | Reads the tenant | Offline only, made-up data |
| MP.COPILOT.1002 | Copilot licenses are in use. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.1003 | Users Microsoft suggests as candidates for a Copilot license. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.1004 | Copilot license count in the directory and in the readiness report. | Reads an exported file and the tenant | Offline only, made-up data |
| MP.COPILOT.1005 | Microsoft 365 Apps is not licensed per device where Copilot is used. | Reads the tenant | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.1006 | Copilot licensed users have an Exchange Online mailbox. | Reads the tenant | Offline only, made-up data |
| MP.COPILOT.1007 | Copilot-related features included in the tenant's subscriptions. | Reads the tenant | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2001 | Multifactor authentication is required for all users. | Runs Maester's MT.1007 | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2002 | Legacy authentication is blocked. | Runs Maester's CISA.MS.AAD.1.1 | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2003 | The number of Global Administrators is small. | Runs Maester's CISA.MS.AAD.7.1 | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2004 | Number of guest accounts in the directory. | Reads the tenant | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2006 | All member users are registered for multifactor authentication. | Runs Maester's CIS.M365.5.2.3.4 | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2007 | Highly privileged roles are not held permanently. | Runs Maester's CISA.MS.AAD.7.4 | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2008 | Guest access, guest invitations and user consent to apps are restricted. | Runs Maester's CISA.MS.AAD.8.1, CISA.MS.AAD.8.2, CISA.MS.AAD.5.2 | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.2009 | No Copilot licensed user is flagged as at risk. | Reads the tenant | Offline only, made-up data |
| MP.COPILOT.3001 | Copilot licensed users are on an eligible Microsoft 365 Apps update channel. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.3002 | Suggested Copilot candidates are on an eligible Microsoft 365 Apps update channel. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.3003 | Devices are on an eligible Microsoft 365 Apps update channel (inventory). | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.3004 | Browsers allow the third-party cookies Copilot needs. | A person verifies | Offline only (the text is the same in every tenant) |
| MP.COPILOT.3005 | The network allows Copilot traffic, including WebSockets. | A person verifies | Offline only (the text is the same in every tenant) |
| MP.COPILOT.3006 | Windows devices run a version the Copilot app supports. | Reads Microsoft Graph (Intune) | Offline only, made-up data |
| MP.COPILOT.4001 | SharePoint sites with uniquely permissioned items. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.4002 | Private SharePoint sites reachable by very many users. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.4003 | "Everyone except external users" granted edit rights or higher. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.4004 | "Anyone" links on SharePoint sites. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.4005 | OneDrive accounts reachable by many users. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.4006 | Items shared with "Everyone". | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.4007 | "Anyone" links in OneDrive. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.4008 | External sharing of SharePoint and OneDrive is limited. | Runs Maester's CISA.MS.SHAREPOINT.1.1, CISA.MS.SHAREPOINT.1.2 | Offline only, made-up data |
| MP.COPILOT.4009 | The default sharing link is for specific people. | Runs Maester's CISA.MS.SHAREPOINT.2.1 | Offline only, made-up data |
| MP.COPILOT.4010 | Sites that use Restricted Content Discovery. | Reads the tenant | Offline only, made-up data |
| MP.COPILOT.4011 | Restricted access control and site lifecycle policies are reviewed. | A person verifies | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.4012 | Sensitivity labels are published. | Runs Maester's MT.1173, CIS.M365.3.3.1 | Ran in a tenant (Stage 2, 2026-12-09, as an account without Global Administrator: real result) |
| MP.COPILOT.4013 | SharePoint sites carry a sensitivity label. | Reads the tenant, or the Active sites export | Offline only, made-up data |
| MP.COPILOT.4014 | Data loss prevention policies are enabled. | Runs Maester's CIS.M365.3.2.1 | Ran in a tenant (Stage 2, 2026-12-09, as an account without Global Administrator: real result) |
| MP.COPILOT.4015 | A data loss prevention policy covers Microsoft 365 Copilot. | Runs Maester's MT.1175 | Ran in a tenant (Stage 2, 2026-12-09, as an account without Global Administrator: real result) |
| MP.COPILOT.4016 | Automatic sensitivity labeling is enforced. | Reads the tenant | Ran in a tenant (Stage 2, 2026-12-09, as an account without Global Administrator: real result) |
| MP.COPILOT.4018 | Few SharePoint sites are inactive and still hold content. | Reads the tenant, or the Active sites export | Offline only, made-up data |
| MP.COPILOT.4019 | A retention policy covers Copilot interactions. | Runs Maester's MT.1176 | Ran in a tenant (Stage 2, 2026-12-09, as an account without Global Administrator: real result) |
| MP.COPILOT.4020 | SharePoint storage on sites with no sensitivity label. | Reads the tenant, or the Active sites export | Offline only, made-up data |
| MP.COPILOT.4021 | The unified audit log is on. | Runs Maester's MT.1172 | Ran in a tenant (Stage 2, 2026-12-04) |
| MP.COPILOT.4024 | An Insider Risk Management policy covers risky use of AI. | Runs Maester's MT.1174 | Ran in a tenant (Stage 2, 2026-12-09, as an account without Global Administrator: could not read the policies as a reader account; reported as could not run from the next version) |
| MP.COPILOT.4025 | Audit log retention is set deliberately. | Reads Security & Compliance PowerShell | Offline only, made-up data |
| MP.COPILOT.5001 | The AI Administrator role is assigned to at least one person. | Reads the tenant | Ran in a tenant (Stage 1, 2026-12-04) |
| MP.COPILOT.5002 | Copilot settings in the Microsoft 365 admin center are reviewed. | A person verifies | Offline only (the text is the same in every tenant) |
| MP.COPILOT.5003 | Agents have an active owner. | Runs Maester's MT.1122 | Offline only, made-up data |
| MP.COPILOT.5006 | Who can use and share agents is set deliberately. | A person verifies | Offline only (the text is the same in every tenant) |
| MP.COPILOT.5010 | Agents require users to sign in. | Runs Maester's MT.1114 | Offline only, made-up data |
| MP.COPILOT.5015 | Agents are not shared with unrestricted access. | Runs Maester's MT.1113 | Offline only, made-up data |
| MP.COPILOT.5016 | Agents have no risky HTTP configurations. | Runs Maester's MT.1115 | Offline only, made-up data |
| MP.COPILOT.5017 | Agents do not send email with AI-controlled inputs. | Runs Maester's MT.1116 | Offline only, made-up data |
| MP.COPILOT.5018 | Published agents are not dormant. | Runs Maester's MT.1117 | Offline only, made-up data |
| MP.COPILOT.5019 | Agents do not use the maker | Runs Maester's MT.1118 | Offline only, made-up data |
| MP.COPILOT.5020 | Agents have no hard-coded credentials in topics. | Runs Maester's MT.1119 | Offline only, made-up data |
| MP.COPILOT.5021 | Agents do not use MCP server tools without review. | Runs Maester's MT.1120 | Offline only, made-up data |
| MP.COPILOT.5022 | Agents with generative orchestration have custom instructions. | Runs Maester's MT.1121 | Offline only, made-up data |
| MP.COPILOT.6001 | Copilot licensed users are active. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.6003 | Copilot use is spread across users. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.6004 | Copilot is used in Word, Excel or PowerPoint. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.6005 | Copilot Chat use. | Reads an exported file | Offline only, made-up data |
| MP.COPILOT.6006 | An operating model for governing Copilot and AI use is defined. | A person verifies | Offline only (the text is the same in every tenant) |

## Facts taken from documentation and not yet seen in real data

- Column headings of the Copilot readiness and usage report exports: Microsoft's report pages, plus headings seen in earlier exports. Microsoft words some columns differently in the two; both wordings are accepted.
- Column headings of SharePoint's data access governance reports: match Microsoft's published column lists (checked 2026-12-07).
- Column headings of the Active sites export, the Microsoft 365 Apps inventory export and the Copilot Chat usage report: from headings seen in earlier exports only.
- Property names of the live SharePoint site list (label, last content change, storage, Restricted Content Discovery): not confirmed by PnP PowerShell's documentation, which does not list them. Stage 3 will show.
- The commands and property names `Request-OversharingReports.ps1` uses: Microsoft's article on managing data access governance reports with PowerShell.

## How to help prove something

Run the assessment (see the README), then compare a check's result with what the admin center shows. For an export-based check, the first line of the exported file (the column headings, which hold no tenant data) is enough to confirm the file is recognized.
