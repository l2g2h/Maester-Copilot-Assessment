# Microsoft 365 Copilot readiness

A [Maester Pack](https://maester.dev/docs/packs) that checks whether a Microsoft 365 tenant is ready for Microsoft 365 Copilot.

Status: in development, and not yet run against a real tenant. 27 tests so far. The planned checks cover licensing and prerequisites, identity and access, device, app and network readiness, data security and governance, Copilot administration and agents, and adoption.

## Install

```powershell
Install-MtPack l2g2h/Maester-Copilot-Assessment/copilot-readiness
```

Installing needs a release of this repository; until there is one, download the repository and run it from its folder.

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
| MP.COPILOT.5001 | The AI Administrator role is assigned to at least one person. |
| MP.COPILOT.6001 | Copilot licensed users are active. (Reads the usage report export.) |
| MP.COPILOT.6003 | Copilot use is spread across users. (Reads the usage report export.) |
| MP.COPILOT.6004 | Copilot is used in Word, Excel or PowerPoint. (Reads the usage report export.) |

Pass marks that are not a Microsoft limit are this pack's own conventions and are stated in each test's guide.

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

Microsoft hides user names in these reports by default and shows a code in their place. The tests still count correctly; the lists of users in the results then show the codes. To show names, see [Show user details in the reports](https://learn.microsoft.com/microsoft-365/admin/activity-reports/activity-reports#show-user-group-or-site-details-in-usage-reports).

The column headings the tests look for are in `helpers/Get-CopilotReadinessEvidenceKind.ps1`. They have been checked against Microsoft's documentation and against made-up files, not yet against files exported from a tenant.

## Licence

MIT. See [LICENSE](LICENSE).
