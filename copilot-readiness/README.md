# Microsoft 365 Copilot readiness

A [Maester Pack](https://maester.dev/docs/packs) that checks whether a Microsoft 365 tenant is ready for Microsoft 365 Copilot.

Status: preview. 61 checks. Twelve have run in a real tenant; the rest have run only with made-up data. [STATUS.md](../STATUS.md) says, check by check, what has been proven.

## Install

The first preview release is `v0.1.0-preview.1`. Name it when installing:

```powershell
$env:MAESTER_DISABLE_TELEMETRY = '1'   # Install-MtPack reports installs to Maester unless this is set
Install-MtPack l2g2h/Maester-Copilot-Assessment/copilot-readiness -Version v0.1.0-preview.1 -IncludeRecent
```

- `-IncludeRecent` is needed for the first 72 hours after a release: Maester holds back newer content unless you pass it.
- Without `-Version`, a try made minutes after the release installed the `main` branch, not the release. Naming the version avoids that.
- Maester shows what the pack reaches and its risk rating (Low: text files only) and asks you to approve.
- Checked on 2026-12-09 on Linux with Maester 3.0 from source: the install succeeds, and an installed check runs with `Invoke-MtTest -Id MP.COPILOT.1005`. Not yet tried on Windows or against a tenant.

Then run only this pack with `Invoke-Maester -Pack COPILOT -SkipBuiltIn -DisableTelemetry` (Maester's own report), or download the repository and use its run script, which adds the service sign-ins, the evidence folder and the flat result files: see the [repository README](../README.md).

## Run it from its folder

```powershell
Connect-Maester
Test-MtPack .
Invoke-MtTest -Path .
```

## Tests

Test IDs are grouped by area: 1xxx licensing and prerequisites, 2xxx identity and access, 3xxx device, app and network readiness, 4xxx data security and governance, 5xxx Copilot administration and agents, 6xxx adoption and operating model.

| ID | Title |
| --- | --- |
| MP.COPILOT.1001 | Purchased Microsoft 365 Copilot licences are assigned. |
| MP.COPILOT.1002 | Copilot licences are in use. (Reads the usage report export.) |
| MP.COPILOT.1003 | Users Microsoft suggests as candidates for a Copilot licence. (Information. Reads the readiness report export.) |
| MP.COPILOT.1004 | Copilot licence count in the directory and in the readiness report. (Information. Reads the readiness report export.) |
| MP.COPILOT.1005 | Microsoft 365 Apps is not licensed per device where Copilot is used. |
| MP.COPILOT.1006 | Copilot licensed users have an Exchange Online mailbox. |
| MP.COPILOT.1007 | Copilot-related features included in the tenant's subscriptions. (Information.) |
| MP.COPILOT.2001 | Multifactor authentication is required for all users. (Runs Maester's MT.1007.) |
| MP.COPILOT.2002 | Legacy authentication is blocked. (Runs Maester's CISA.MS.AAD.1.1.) |
| MP.COPILOT.2003 | The number of Global Administrators is small. (Runs Maester's CISA.MS.AAD.7.1.) |
| MP.COPILOT.2004 | Number of guest accounts in the directory. (Information.) |
| MP.COPILOT.2006 | All member users are registered for multifactor authentication. (Runs Maester's CIS.M365.5.2.3.4.) |
| MP.COPILOT.2007 | Highly privileged roles are not held permanently. (Runs Maester's CISA.MS.AAD.7.4.) |
| MP.COPILOT.2008 | Guest access, guest invitations and user consent to apps are restricted. (Runs Maester's CISA.MS.AAD.8.1, 8.2 and 5.2.) |
| MP.COPILOT.2009 | No Copilot licensed user is flagged as at risk. |
| MP.COPILOT.3001 | Copilot licensed users are on an eligible Microsoft 365 Apps update channel. (Reads the readiness report export.) |
| MP.COPILOT.3002 | Suggested Copilot candidates are on an eligible Microsoft 365 Apps update channel. (Reads the readiness report export.) |
| MP.COPILOT.3003 | Devices are on an eligible Microsoft 365 Apps update channel (inventory). (Reads the Microsoft 365 Apps inventory export.) |
| MP.COPILOT.3004 | Browsers allow the third-party cookies Copilot needs. (Manual.) |
| MP.COPILOT.3005 | The network allows Copilot traffic, including WebSockets. (Manual.) |
| MP.COPILOT.3006 | Windows devices run a version the Copilot app supports. (Intune; graded 95% / 80%.) |
| MP.COPILOT.4001 | SharePoint sites with uniquely permissioned items. (Reads the site permissions report for SharePoint.) |
| MP.COPILOT.4002 | Private SharePoint sites reachable by very many users. (Reads the site permissions report for SharePoint.) |
| MP.COPILOT.4003 | "Everyone except external users" granted edit rights or higher. (Reads the shared-items report for that group.) |
| MP.COPILOT.4004 | "Anyone" links on SharePoint sites. (Reads the site permissions report for SharePoint.) |
| MP.COPILOT.4005 | OneDrive accounts reachable by many users. (Reads the site permissions report for OneDrive.) |
| MP.COPILOT.4006 | Items shared with "Everyone". (Reads the shared-items report for that group.) |
| MP.COPILOT.4007 | "Anyone" links in OneDrive. (Reads the site permissions report for OneDrive.) |
| MP.COPILOT.4008 | External sharing of SharePoint and OneDrive is limited. (Runs Maester's CISA.MS.SHAREPOINT.1.1 and 1.2.) |
| MP.COPILOT.4009 | The default sharing link is for specific people. (Runs Maester's CISA.MS.SHAREPOINT.2.1.) |
| MP.COPILOT.4010 | Sites that use Restricted Content Discovery. (Information.) |
| MP.COPILOT.4011 | Restricted access control and site lifecycle policies are reviewed. (Manual.) |
| MP.COPILOT.4012 | Sensitivity labels are published. (Runs Maester's MT.1173 and CIS.M365.3.3.1.) |
| MP.COPILOT.4013 | SharePoint sites carry a sensitivity label. |
| MP.COPILOT.4014 | Data loss prevention policies are enabled. (Runs Maester's CIS.M365.3.2.1.) |
| MP.COPILOT.4015 | A data loss prevention policy covers Microsoft 365 Copilot. (Runs Maester's MT.1175.) |
| MP.COPILOT.4016 | Automatic sensitivity labelling is enforced. |
| MP.COPILOT.4018 | Few SharePoint sites are inactive and still hold content. |
| MP.COPILOT.4019 | A retention policy covers Copilot interactions. (Runs Maester's MT.1176.) |
| MP.COPILOT.4020 | SharePoint storage on sites with no sensitivity label. (Information.) |
| MP.COPILOT.4021 | The unified audit log is on. (Runs Maester's MT.1172.) |
| MP.COPILOT.4024 | An Insider Risk Management policy covers risky use of AI. (Runs Maester's MT.1174.) |
| MP.COPILOT.4025 | Audit log retention is set deliberately. (Lists the retention policies; never fails outright.) |
| MP.COPILOT.5001 | The AI Administrator role is assigned to at least one person. |
| MP.COPILOT.5002 | Copilot settings in the Microsoft 365 admin center are reviewed. (Manual.) |
| MP.COPILOT.5003 | Agents have an active owner. (Runs Maester's MT.1122; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5006 | Who can use and share agents is set deliberately. (Manual.) |
| MP.COPILOT.5010 | Agents require users to sign in. (Runs Maester's MT.1114; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5015 | Agents are not shared with unrestricted access. (Runs Maester's MT.1113; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5016 | Agents have no risky HTTP configurations. (Runs Maester's MT.1115; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5017 | Agents do not send email with AI-controlled inputs. (Runs Maester's MT.1116; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5018 | Published agents are not dormant. (Runs Maester's MT.1117; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5019 | Agents do not use the maker's authentication for connections. (Runs Maester's MT.1118; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5020 | Agents have no hard-coded credentials in topics. (Runs Maester's MT.1119; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5021 | Agents do not use MCP server tools without review. (Runs Maester's MT.1120; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.5022 | Agents with generative orchestration have custom instructions. (Runs Maester's MT.1121; Copilot Studio agents; needs a Dataverse connection.) |
| MP.COPILOT.6001 | Copilot licensed users are active. (Reads the usage report export.) |
| MP.COPILOT.6003 | Copilot use is spread across users. (Reads the usage report export.) |
| MP.COPILOT.6004 | Copilot is used in Word, Excel or PowerPoint. (Reads the usage report export.) |
| MP.COPILOT.6005 | Copilot Chat use. (Information. Reads the Copilot Chat usage report export.) |
| MP.COPILOT.6006 | An operating model for governing Copilot and AI use is defined. (Manual.) |

Pass marks that are not a Microsoft limit are this pack's own conventions and are stated in each test's guide.

## What the result words mean

| Result | Meaning in this pack |
| --- | --- |
| **Passed** | The check ran and the tenant meets it. Information rows (tag `Information`) always pass and only report figures. |
| **Failed** | The check ran and the tenant does not meet it. |
| **Investigate** | An open item for a person. The first words of the text say which kind: a value in the middle band of a graded check ("To look into"); something only a person can verify (tag `Manual`); an export the check needs and did not find (tag `Evidence`); a check that **could not run** because a service was not connected or the check ended in an error (the text then starts "To verify: this test could not run"); or a **licence gap**: no Microsoft 365 Copilot licence yet ("nothing to assess yet"), or a licence for a protection the check reads, such as Microsoft Entra ID P2, is missing. |
| **Skipped** | The check ran and had nothing to judge for a reason that is not a gap: an empty report, too few users to measure a spread, a setting this version of a connection does not report. |

A check that could not run, or that had no licence to work on, is never shown as Skipped, so a run cannot look cleaner than it is.

## Tests that read exported files

Some data has no interface a test can read during a run; it only exists as a file exported from a Microsoft admin center. Those tests carry the tag `Evidence` and look in one folder, the evidence folder: the pack setting `CopilotReadiness.EvidencePath`, or `Evidence` in the current folder when the setting is empty. The run script's `-EvidencePath` sets it.

- A file is recognised by the column headings in its first row. Its name does not matter. When two files are the same report, the newer one is used and the result says so.
- When the file is missing the test gives **Investigate** with the steps to export it, so the item stays open.
- The graded tests use three bands, **Passed**, **Investigate** and **Failed**, each with a pass mark and an investigate mark that are test parameters. The defaults are this pack's conventions.
- The folder is only read. The exports hold tenant data: keep them out of any repository.

| Export | Where to get it | Tests |
| --- | --- | --- |
| Microsoft 365 Copilot readiness report | Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Readiness tab > Export | 1003, 1004, 3001, 3002 |
| Microsoft 365 Copilot usage report | Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Usage tab > Export | 1002, 6001, 6003, 6004 |
| Site permissions across your organization, SharePoint sites | SharePoint admin center > Reports > Data access governance > Site permissions across your organization > Download | 4001, 4002, 4004 |
| Site permissions across your organization, OneDrive accounts | Same page, the OneDrive report | 4005, 4007 |
| Content shared with "Everyone except external users" | SharePoint admin center > Reports > Data access governance > Download | 4003 |
| Content shared with "Everyone" | Same page | 4006 |
| Active sites | SharePoint admin center > Sites > Active sites > Export | 4013, 4018, 4020, when SharePoint Online is not connected |
| Microsoft 365 Apps inventory | Microsoft 365 Apps admin center (https://config.office.com) > Inventory > Show all devices > Export | 3003 |
| Copilot Chat usage report | Microsoft 365 admin center > Reports > Usage > Copilot Chat > Export | 6005 |

The four SharePoint reports need SharePoint Advanced Management or a Microsoft 365 Copilot licence in the tenant. `Request-OversharingReports.ps1` at the top of the repository, or the run script's `-RequestOversharingReports`, asks SharePoint for them and downloads the finished ones into the evidence folder.

The live SharePoint site list is read in PnP PowerShell's detailed mode, because PnP documents that some values are otherwise not filled in. The setting `CopilotReadiness.FastSiteList` (run script: `-FastSiteList`) turns that off for a quicker read on a large tenant; the four site tests (4010, 4013, 4018, 4020) may then show missing or wrong values.

Three site tests (4013, 4018, 4020) read the live SharePoint site list first and fall back to the Active sites export when SharePoint Online is not connected. With neither, they give **Investigate** and name both ways to supply the data. The two site permissions reports have the same columns and are told apart by the site addresses in them; the two shared-items reports are told apart by the group named in them. A file of either kind with no rows cannot be told apart and is not used. The shared-items reports download as a ZIP file; unpack it and put the .csv in the evidence folder (the request script does this itself).

The column headings of the four SharePoint reports were checked against Microsoft's documentation on 2026-12-07 ([site permissions report](https://learn.microsoft.com/sharepoint/data-access-governance-site-permissions-report#download-the-site-permissions-for-your-organization-reports), [item-level report](https://learn.microsoft.com/sharepoint/data-access-governance-detailed-eeeu-everyone-permissions-report#download-the-report)); they have not yet been checked against a downloaded file.

Microsoft hides user names in the Copilot readiness and usage reports by default and shows a code in their place. The tests still count correctly; the lists of users in the results then show the codes. To show names, see [Show user details in the reports](https://learn.microsoft.com/microsoft-365/admin/activity-reports/activity-reports#show-user-group-or-site-details-in-usage-reports).

The column headings the tests look for are in `helpers/Get-CopilotReadinessEvidenceKind.ps1`. They have been checked against Microsoft's documentation and against made-up files, not yet against files exported from a tenant.

## Licence

MIT. See [LICENSE](LICENSE).
