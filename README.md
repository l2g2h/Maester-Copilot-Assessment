# Maester Copilot Assessment

A [Maester Pack](https://maester.dev/docs/packs) that checks whether a Microsoft 365 tenant is ready for Microsoft 365 Copilot, and a script that runs it and saves the results.

Status: in development, and not yet run against a real tenant.

## What is here

| Path | What it is |
| --- | --- |
| `copilot-readiness/` | The pack: manifest, tests and helpers. Its [README](copilot-readiness/README.md) lists every test. |
| `Invoke-CopilotReadinessAssessment.ps1` | Runs the pack and writes the results to an `Output` folder. |
| `Export-CopilotReadinessWord.ps1` | Writes the three Word documents from a run's `results.json`. The run script calls it with `-WordReport`. |
| `report/` | What the Word documents are built with: the layouts (`CopilotWord.ps1`) and a copy of the Word writer (`word-writer/`, never edited here). |

The script sits outside the pack folder because a Maester pack may contain only function definitions.

## Run it

### What you need

- PowerShell 7.4 or later.
- A copy of Maester 3.0 or later. The script looks for a folder named `maester-secure-score` or `maester` in the working folder, then for the installed Maester module; `-MaesterPath` points it anywhere else.
- Nothing else by hand. The script checks for the PowerShell modules it needs and installs any that are missing, for the current user, from the PowerShell Gallery:

| Module | Needed for |
| --- | --- |
| Microsoft.Graph.Authentication | Always |
| ExchangeOnlineManagement | `-Service ExchangeOnline` or `SecurityCompliance` |
| PnP.PowerShell | `-Service SharePointOnline` |
| Az.Accounts | `-Service Dataverse` |

To be told what is missing without installing anything, add `-SkipInstall`.

### First run

Put this repository and Maester side by side in a working folder and run the script from that folder:

```powershell
cd C:\Work\Assessment
git clone https://github.com/l2g2h/Maester-Copilot-Assessment
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1
```

The script works through five numbered steps and shows the seconds since it started at each one:

1. Checks the modules, installing any that are missing.
2. Loads Maester. From source files this can take a minute or more on Windows.
3. Signs in to Microsoft Graph. A browser window opens; look on the taskbar if you do not see it. If none appears and the sign-in times out after two minutes, run again with `-UseDeviceCode`.
4. Runs the pack.
5. Writes the results:

```
C:\Work\Assessment\Output\<yyyyMMdd-HHmmss>\results.json
                                              results.csv
                                              summary.md
```

By default it also shows Maester's own detailed progress messages, so a slow step can be seen to be working. Add `-Quiet` to see only the five steps and the result table.

### More services, more tests

```powershell
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Service Graph, ExchangeOnline, SecurityCompliance
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Service Graph, ExchangeOnline, SecurityCompliance, SharePointOnline -SharePointClientId '<client ID>'
```

| Services | Tests that can run |
| --- | --- |
| Graph | Licensing and identity |
| plus ExchangeOnline, SecurityCompliance | Mailbox, labels, DLP, retention, audit, auto-labeling, Insider Risk |
| plus SharePointOnline | Sharing settings and the per-site checks. Needs an app registration for PnP PowerShell: see [Register an application for PnP PowerShell](https://pnp.github.io/powershell/articles/registerapplication.html) |
| plus Dataverse | The Copilot Studio agent checks (MP.COPILOT.5003, 5010, 5015 to 5022). Signs in to Azure as well; Maester finds the Dataverse environment by itself, or takes it from `DataverseEnvironmentUrl` in `maester-config.json`. You can also connect by hand with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Not yet run against a tenant. |

Tests whose service is not connected are reported as **Investigate**, with the service to connect.

How far each check and script has been tested is listed in [STATUS.md](STATUS.md).

### What the results files hold

`results.json` and `results.csv` hold one row per check with the same fields; `summary.md` is a short page for people.

| Field | Holds |
| --- | --- |
| `Id`, `Title` | The check's ID (MP.COPILOT.n) and its title. |
| `Area` | One of six headings: Licensing and prerequisites; Identity and access; Device, app, and network readiness; Data security and governance; Copilot administration and agents; Adoption and operating model. |
| `Severity` | Critical, High, Medium, Low or Info. |
| `Result` | Passed, Failed, Investigate or Skipped (see the next table). |
| `ReasonCode`, `ReasonDetail` | Maester's short reason for a result that is not a plain pass or fail. |
| `Detail` | What the check found, as markdown. |
| `Tag` | `Evidence` (reads an exported file), `Manual` (a person verifies), `Information` (figures only). |
| `Recommendation` | What to do about it: the "Remediation action" section of the check's guide, as markdown. |
| `Links` | The "Related links" section of the check's guide, as markdown. |

Other tools read these files (the Word export in the Secure Score repository, for example), so fields are added, not renamed. The run folder is named `yyyyMMdd-HHmmss`.

### What the result words mean

| Result | Meaning in this assessment |
| --- | --- |
| **Passed** | The check ran and the tenant meets it. Information rows (tag `Information`) always pass and only report figures. |
| **Failed** | The check ran and the tenant does not meet it. |
| **Investigate** | An open item for a person. The first words of the text say which kind: a value in the middle band of a graded check ("To look into"); something only a person can verify (tag `Manual`); an export the check needs and did not find (tag `Evidence`); a check that **could not run** because a service was not connected or the check ended in an error (the text then starts "To verify: this test could not run"); or a **license gap**: no Microsoft 365 Copilot license yet ("nothing to assess yet"), or a license for a protection the check reads, such as Microsoft Entra ID P2, is missing. |
| **Skipped** | The check ran and had nothing to judge for a reason that is not a gap: an empty report, too few users to measure a spread, a setting this version of a connection does not report. |

A check that could not run, or that had no license to work on, is never shown as Skipped, so a run cannot look cleaner than it is.

### Tests that read exported reports

Some checks read a file you export from a Microsoft admin center, because the data cannot be read during a run. Make a folder named `Evidence` in the folder you run from and save the exports there; any file name works.

```powershell
New-Item -ItemType Directory -Path .\Evidence -Force
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -EvidencePath 'D:\Exports\Fabrikam'
```

| Export | Where to get it |
| --- | --- |
| Microsoft 365 Copilot readiness report | Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Readiness tab > Export |
| Microsoft 365 Copilot usage report | Microsoft 365 admin center > Reports > Usage > Microsoft Copilot > Usage tab > Export |
| Site permissions across your organization (one report for SharePoint, one for OneDrive) | SharePoint admin center > Reports > Data access governance > Site permissions across your organization > Download |
| Content shared with "Everyone except external users", and with "Everyone" | SharePoint admin center > Reports > Data access governance > Download |
| Active sites (only needed when SharePoint Online is not connected) | SharePoint admin center > Sites > Active sites > Export |
| Microsoft 365 Apps inventory | Microsoft 365 Apps admin center (https://config.office.com) > Inventory > Show all devices > Export |
| Copilot Chat usage report | Microsoft 365 admin center > Reports > Usage > Copilot Chat > Export |

Step 4 prints the evidence folder and how many .csv files it holds. A check whose export is missing gives **Investigate** and lists the steps to export it. These checks need no sign-in, so they also run with `-SkipConnect`.

### The SharePoint oversharing reports

Seven checks (MP.COPILOT.4001 to 4007) read SharePoint's data access governance reports from the evidence folder. The reports need SharePoint Advanced Management or a Microsoft 365 Copilot license in the tenant. There are two ways to get them.

**By hand.** Download the four reports from the SharePoint admin center (table above) into the evidence folder. The two shared-items reports download as a ZIP file: unpack it and put the .csv file in the evidence folder.

**With the script.** `Request-OversharingReports.ps1` uses Microsoft's SharePoint Online module. For each report it downloads the newest finished one and shows its age, asks for a new one when that is older than 30 days, leaves one that is still being generated alone, and asks SharePoint to generate one when none exists. It never waits: Microsoft states that the first site permissions report takes up to five days and later ones up to 24 hours. Run it, come back later, run it again.

```powershell
.\Maester-Copilot-Assessment\Request-OversharingReports.ps1 -SharePointAdminUrl https://contoso-admin.sharepoint.com
```

Or as part of an assessment run:

```powershell
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -RequestOversharingReports -SharePointAdminUrl https://contoso-admin.sharepoint.com
```

Before you use the script:

- **It has not been run against a tenant yet.** The commands are from [Microsoft's article](https://learn.microsoft.com/sharepoint/powershell-for-data-access-governance); only the syntax has been checked.
- **Asking for a report changes the tenant**: a report appears under Reports > Data access governance. Nothing else is changed. That is why it only happens when you ask for it.
- You need the SharePoint Administrator role; the two shared-items reports also need the SharePoint Advanced Management Administrator role.
- The module `Microsoft.Online.SharePoint.PowerShell` is installed for the current user when missing. It is written for Windows PowerShell; in PowerShell 7 the script loads it through Windows PowerShell compatibility. If that fails on your PC, run `Request-OversharingReports.ps1` in Windows PowerShell 5.1.
- The newest finished report is always downloaded and its age is shown. When it is older than 30 days (`-MaximumReportAgeDays`, the interval at which Microsoft allows a new site permissions report) a new one is requested as well; if SharePoint refuses, the script says so and carries on.

**While a report is being generated** there is no command that gives the same tenant-wide permission counts at once; computing them is what the report does. What you can use straight away:

- the newest finished report, even an old one: the tests read it and the script shows its age;
- a run with SharePoint Online among the services: tenant sharing settings (MP.COPILOT.4008, 4009) and per-site facts (4010, 4013, 4018, 4020) are read live;
- the Active sites export (SharePoint admin center > Sites > Active sites > Export) for the three site tests when SharePoint Online is not connected;
- Microsoft's recent-activity reports, which cover the last 28 days of sharing links and "Everyone except external users" grants ([Microsoft's article](https://learn.microsoft.com/sharepoint/powershell-for-data-access-governance)). The pack's tests do not read those.

### How the script signs in

- **A new PowerShell 7 window for every run.** The sign-in libraries of the Graph, PnP, Azure, Exchange and Teams modules clash when they are loaded in the wrong order, and a window that has already loaded one of them stays that way.
- **A fixed order:** Microsoft Graph first and alone, SharePoint Online second, then the other services. Each one opens its own sign-in.
- **Two passes when SharePoint and Exchange are both asked for.** In a real run on 2026-12-23 (PnP.PowerShell 3.5.0, ExchangeOnlineManagement 3.11.1) SharePoint Online connected and Exchange Online then failed with "Method not found ... WithBroker": the two modules carry different copies of the same sign-in library and cannot both load in one window. So when `-Service` holds SharePointOnline together with ExchangeOnline, SecurityCompliance, Teams, Azure or Dataverse, the script:
  1. runs the SharePoint checks first, in a PowerShell process of its own (**pass 1**: you sign in to Microsoft Graph and SharePoint);
  2. runs everything else in the window you started (**pass 2**: you sign in to Microsoft Graph again, then the other services);
  3. combines the rows: a check that could not run in pass 2 and did run in pass 1 is taken from pass 1.

  You type one command and get one `results.json`, one set of Word documents and, with `-MaesterReport`, one combined report from Maester. Pass 1's own files stay in the subfolder `sharepoint-pass` of the run folder. `-SinglePass` turns this off and signs in to everything in one window. The combining is tested with made-up data; the two passes have **not yet been run against a tenant**.
- **One account.** Sign in with the same account each time; the script warns when Graph, Azure and Exchange Online ended up with different accounts.
- **"Method not found ..." during sign-in** means a module was loaded in the wrong order: close the window, open a new one, run again.
- **"Need admin approval"** for an account that is not an administrator: see [Roles and consent](#roles-and-consent-for-a-read-only-run). With your own app registration for Microsoft Graph, pass `-GraphClientId` and `-TenantId`.
- **SharePoint Online** is left out, with a warning, when `-SharePointClientId` is not given. The admin address is worked out from the tenant; pass `-SharePointAdminUrl` when that fails.

### Maester's own report (optional)

Add `-MaesterReport` to also get Maester's own report for the run: an HTML page, a Markdown file and Maester's results file, in a folder named `maester` inside the run's output folder. It is off unless you give the switch.

```powershell
& "<path to>\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1" -MaesterReport
```

- The checks still run once. `results.json`, `results.csv` and `summary.md` are written from the same results and are the same as without the switch.
- To make Maester write its report, the script installs the pack from this copy into the folder you run from. That leaves two small files there, `maester-config.json` and `maester-packs.lock.json`, and a copy of the pack under `.maester` in your user profile. They hold the path of your copy and nothing about the tenant. A `maester-config.json` that is already there gets the pack added to it.
- Nothing is sent to Maester: telemetry is turned off for the install and the run.
- Maester's report and results file hold tenant data, like every other file of a run.
- Maester records the name of the computer, the Windows user and full folder paths in its results, and packs the same data into the HTML page. The script removes them and writes Maester's files again, so the report can be handed on. If that step fails the script says so; do not hand the files on then.
- With two passes (see "How the script signs in") the report is written once more with the rows of both passes, so it shows the whole assessment. Maester's short `-summary.md` file is removed in that case, because it would count one pass only; `summary.md` in the run folder has the combined counts.
- Checked with made-up data and on GitHub's Windows runner with nothing connected. Not yet run against a tenant.

### Word documents (optional)

Add `-WordReport` to also get three Word documents in the run's output folder. It is off unless you give the switch.

```powershell
& "<path to>\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1" -WordReport -PreparedFor 'Contoso'
```

| Document | For | What it holds |
| --- | --- | --- |
| `Copilot readiness - Executive summary.docx` | Decision makers | Counts per area, the top risks, what a person has to review, what the assessment could not see, next steps. No fix steps. |
| `Copilot readiness - Technical action list.docx` | The IT team | Every check, area by area: ID, status, severity, what was found, links to Microsoft's documentation. Landscape. |
| `Copilot readiness - Implementation plan.docx` | Whoever does the work | Each point that needs action or review: what was found, what to do, links, and empty fields for owner, effort, target date and notes. Then what is still needed to complete the assessment. |

- The documents are built from the run's `results.json`. Nothing more is read from the tenant, and Microsoft Word is not needed to write them.
- To make them again from an earlier run, for example with other branding, run the export by itself:

  ```powershell
  & "<path to>\Maester-Copilot-Assessment\Export-CopilotReadinessWord.ps1" -ResultsPath .\Output\<run folder>\results.json -PreparedFor 'Contoso'
  ```

  `-Audience Executive` (or `Technical`, `Implementation`) writes only the ones you name.
- Cover and colors: `-BrandingFile` takes a JSON file with `PreparedBy`, `CoverImage` (a PNG or JPEG; a path beside the file is fine), `CoverImageWidthInches` and `AccentColor` (six hexadecimal digits). It is the same file the Secure Score documents use. `-PreparedBy` and `-PreparedFor` set the cover line.

  ```json
  { "PreparedBy": "Fabrikam Consulting", "CoverImage": "cover.png", "CoverImageWidthInches": 6.5, "AccentColor": "1F3864" }
  ```
- All three documents are written to hand to a client. They give the finding itself ("No Conditional Access policy requires multifactor authentication for all users") and leave out which of Maester's tests produced it, test IDs and results of those tests, and any sentence about commands, switches or connecting a service. `results.json`, `results.csv` and Maester's own report keep the full text.
- A cell shows the opening of a long result and ends with "..." when it is shortened; a table inside a result is left out. The documents do not name the run's files (`results.csv` and the others), because they are handed to a client. The complete text of every result is in `results.csv`.
- For a check that runs one of Maester's own tests, the implementation plan also prints that test's remediation steps when Maester's test folder is found beside the Maester module in use.
- The documents hold tenant data, like every other file of a run.
- The Word writer under `report/word-writer` is a copy from the Maester fork at https://github.com/l2g2h/maester-secure-score (MIT, Copyright (c) 2024 Maester Team). `report/word-writer/README.md` says how to update it; a test fails when the copy differs from its recorded source.
- Checked with made-up Contoso data: the files pass an Office schema validator and render in LibreOffice. Not yet opened in Microsoft Word, and not yet built from a real run.

### If Security & Compliance does not connect

On some PCs the Windows sign-in window for Security & Compliance never opens and the sign-in table shows `Security & Compliance  Failed  Unknown Status: Unexpected`. The script then tries once more through the browser by itself. If you connect by hand (`Connect-IPPSSession -DisableWAM`), run the script afterward with `-SkipConnect`; it clears Maester's remembered session list first, so the new connection is seen.

The end of the run and the top of `summary.md` name any service that did not connect, so a run with tests that could not run is not mistaken for a complete one.

### Options

| Option | What it does |
| --- | --- |
| `-Service` | Services to sign in to. Default: Graph. |
| `-OutputPath` | Where the run folders go. Default: `Output` in the current folder. |
| `-EvidencePath` | Folder with the files exported from the admin centers. Default: `Evidence` in the current folder. |
| `-FastSiteList` | Read the SharePoint site list without its detailed attributes. Quicker on a large tenant; label, activity and storage values may then be missing or wrong. Default: detailed. |
| `-MaesterReport` | Also write Maester's own report (HTML, Markdown, results file) into `maester` inside the run folder. Off by default. |
| `-WordReport` | Also write the three Word documents into the run folder. Off by default. |
| `-BrandingFile`, `-PreparedBy`, `-PreparedFor` | For `-WordReport`: the branding file and the cover line. |
| `-RequestOversharingReports` | Ask SharePoint for the oversharing reports and download the finished ones before the tests run. Needs `-SharePointAdminUrl`. Off by default. |
| `-MaesterPath` | Path to Maester.psd1 or to a clone of Maester. |
| `-TenantId` | Tenant to sign in to. |
| `-GraphClientId` | Your own app registration for the Microsoft Graph sign-in. Optional; give `-TenantId` with it. |
| `-SharePointClientId`, `-SharePointAdminUrl` | For the SharePoint sign-in. |
| `-UseDeviceCode` | Sign in with a printed code and web address. Use it when no sign-in window appears and the sign-in times out. |
| `-SinglePass` | Sign in to every service in one window, without the separate SharePoint pass. |
| `-SkipConnect` | Use the connections the session already has. |
| `-SkipInstall` | Report missing modules, install nothing. |
| `-ExcludeManual` | Leave out the manual checks. |
| `-Quiet` | Only the five steps and the result table. |

`Get-Help .\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Full` shows the same with examples.

### To update later

```powershell
cd .\Maester-Copilot-Assessment
git pull
cd ..
```

## Roles and consent for a read-only run

**For the tenant's own administrator:** [docs/client-setup-guide.md](docs/client-setup-guide.md) is a step-by-step guide you can send to a client. It covers the assessment account, the approval of the sign-in permissions, the SharePoint app registration, an optional eligible Global Administrator assignment, and the clean-up afterward.

The assessment only reads. It can run as an account that holds reader roles instead of Global Administrator. This table says which Microsoft Entra role each part needs. "Per Microsoft" means the role's access is documented on the linked Microsoft page. On 2026-12-09 the Graph, Exchange Online and Purview parts ran in a test tenant as an account without Global Administrator and worked, except the Insider Risk check; the SharePoint and agent parts have not been run that way ([STATUS.md](STATUS.md)).

| Part of the run | Role for the account that runs it | Basis |
|---|---|---|
| Microsoft Graph checks (licensing, identity) | Global Reader | Per Microsoft: [Global Reader](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference#global-reader). The five Graph permissions (`Organization.Read.All`, `RoleManagement.Read.Directory`, `User.Read.All`, `IdentityRiskyUser.Read.All`, `DeviceManagementManagedDevices.Read.All`) must also be consented, see below. |
| Windows versions check (MP.COPILOT.3006, reads Intune devices) | Global Reader | Per Microsoft, Global Reader works with the device management admin center. Not tried. A tenant without Intune gives Investigate. |
| Exchange Online checks | Global Reader | Per Microsoft: Global Reader maps to the View-Only Organization Management role group ([Permissions in Exchange Online](https://learn.microsoft.com/exchange/permissions-exo/permissions-exo)). |
| Purview checks: labels, DLP, retention, audit | Global Reader | Per Microsoft: the Global Reader role group holds Sensitivity Label Reader and the View-Only DLP, Retention Management and Audit Logs roles ([Roles and role groups](https://learn.microsoft.com/defender-office-365/scc-permissions)). |
| Purview check: Insider Risk policies (MP.COPILOT.4024) | An Insider Risk Management role group in Microsoft Purview | Seen in a real run on 2026-12-09: as an account with Global Reader the policies could not be read, and the check shows Investigate (could not run). |
| Purview check: audit log retention policies (MP.COPILOT.4025) | Not known | The check shows Investigate (could not run) when the account does not have the command. In a real run of another tool, an account with reader roles did not have it. |
| SharePoint checks (sharing settings, site list) | SharePoint Administrator, or Global Reader | Per Microsoft, Global Reader has read access to SharePoint Online PowerShell cmdlets and read APIs. Not tried with PnP PowerShell; SharePoint Administrator is the safe choice. |
| `Request-OversharingReports.ps1` | SharePoint Administrator; for the two shared-items reports also SharePoint Advanced Management Administrator | Per Microsoft: [PowerShell for data access governance](https://learn.microsoft.com/sharepoint/powershell-for-data-access-governance). It asks SharePoint to create reports, so a reader role is not enough. |
| Copilot Studio agent checks (`-Service Dataverse`) | Power Platform Administrator | Not verified. The account must be able to read the agents in the Dataverse environment. |
| Usage and readiness exports for the `Evidence` folder | Reports Reader or Global Reader | Downloaded by hand in the Microsoft 365 admin center. Reports show hidden user names unless that setting is changed. |

**Consent, once per tenant, by someone else.** A reader account cannot approve the sign-in's permission request itself. Per Microsoft ([Grant tenant-wide admin consent](https://learn.microsoft.com/entra/identity/enterprise-apps/grant-admin-consent)), tenant-wide consent for delegated permissions needs Privileged Role Administrator, Cloud Application Administrator or Application Administrator (or Global Administrator). The simplest way: a Global Administrator runs the assessment's sign-in once and selects "Consent on behalf of your organization". The same applies to the PnP PowerShell app registration used for SharePoint.

**Roles assigned as eligible in Privileged Identity Management** must be activated before the run, and the sign-in must happen after the activation: a session opened earlier does not carry the role.

## Automatic validation

Every pull request and every change on main runs `.github/workflows/validate-pack.yml` on GitHub (Windows, Maester from its source). It contacts no tenant and uses no secret. It fails when:

- a script does not parse;
- Maester's validator `Test-MtPack` does not accept the pack;
- a check has no guide (`Test.<ID>.md`);
- a check ends as Error or returns no row when nothing is connected (the expected result is Investigate for every check);
- a report with headings and no rows is not reported as Skipped;
- the offline run `tests/OfflineRun.ps1` misses one of its expectations: it plays three made-up Contoso tenants (Copilot licensed, no Copilot license, every read refused) through stand-ins for the Microsoft Graph commands and checks the results of the seven checks that read Graph themselves;
- the run script with `-MaesterReport` and nothing connected does not write one result row per check and one HTML report;
- a result file carries a full folder path under a user profile;
- `tests/WordReport.ps1` fails: a file of the Word writer copy differs from its recorded hash, or the three Word documents built from made-up Contoso results are not well-formed, miss expected text, lose the ">" of a click path, or name a folder under a user profile;
- `tests/RunMerge.ps1` fails: the rows of two passes are not combined by the rule above;
- the run script in two passes with `-MaesterReport` and `-WordReport` and nothing connected does not leave the SharePoint pass's results, one row per check and three Word documents, or Maester's files (the data packed inside the HTML page included) still name the computer, its user or a folder under a user profile;
- the PowerShell style check (PSScriptAnalyzer, errors and warnings, settings in `PSScriptAnalyzerSettings.psd1`) reports a finding.

It does not prove that a check reads a real tenant correctly; [STATUS.md](STATUS.md) says what has been proven.

This repository stores its history with SHA-256 object IDs, which `actions/checkout` cannot fetch, so the workflow clones with `git` itself. Keep that step when editing the workflow.

## Keep results out of GitHub

The `Output` folder holds data from the tenant: user names, site addresses, policy names. The `Evidence` folder holds the exported reports, which name users. Never commit either. This repository's `.gitignore` leaves out `Output/` and `Evidence/`, but run the script from a working folder outside the clone anyway.

**Folder paths in results are shortened.** Result text never shows a full path under a user profile, so a document made from a run does not show the Windows user name or folder layout of the PC it was run on. The evidence folder is written relative to the folder you ran from (`.\Evidence`), any other folder as its last part (`...\Evidence`), and paths quoted in error messages are cut the same way. The console still shows full paths, because that output stays on your PC.

## License

MIT. See [LICENSE](LICENSE).
