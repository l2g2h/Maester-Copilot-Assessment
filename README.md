# Maester Copilot Assessment

A [Maester Pack](https://maester.dev/docs/packs) that checks whether a Microsoft 365 tenant is ready for Microsoft 365 Copilot, and a script that runs it and saves the results.

Status: in development, and not yet run against a real tenant.

## What is here

| Path | What it is |
| --- | --- |
| `copilot-readiness/` | The pack: manifest, tests and helpers. Its [README](copilot-readiness/README.md) lists every test. |
| `Invoke-CopilotReadinessAssessment.ps1` | Runs the pack and writes the results to an `Output` folder. |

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
| plus ExchangeOnline, SecurityCompliance | Mailbox, labels, DLP, retention, audit, auto-labelling, Insider Risk |
| plus SharePointOnline | Sharing settings and the per-site checks. Needs an app registration for PnP PowerShell: see [Register an application for PnP PowerShell](https://pnp.github.io/powershell/articles/registerapplication.html) |

Tests whose service is not connected are reported as Skipped, with the reason.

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

Step 4 prints the evidence folder and how many .csv files it holds. A check whose export is missing gives **Investigate** and lists the steps to export it. These checks need no sign-in, so they also run with `-SkipConnect`.

### If Security & Compliance does not connect

On some PCs the Windows sign-in window for Security & Compliance never opens and the sign-in table shows `Security & Compliance  Failed  Unknown Status: Unexpected`. The script then tries once more through the browser by itself. If you connect by hand (`Connect-IPPSSession -DisableWAM`), run the script afterwards with `-SkipConnect`; it clears Maester's remembered session list first, so the new connection is seen.

The end of the run and the top of `summary.md` name any service that did not connect, so a run with skipped tests is not mistaken for a complete one.

### Options

| Option | What it does |
| --- | --- |
| `-Service` | Services to sign in to. Default: Graph. |
| `-OutputPath` | Where the run folders go. Default: `Output` in the current folder. |
| `-EvidencePath` | Folder with the files exported from the admin centers. Default: `Evidence` in the current folder. |
| `-MaesterPath` | Path to Maester.psd1 or to a clone of Maester. |
| `-TenantId` | Tenant to sign in to. |
| `-SharePointClientId`, `-SharePointAdminUrl` | For the SharePoint sign-in. |
| `-UseDeviceCode` | Sign in with a printed code and web address. Use it when no sign-in window appears and the sign-in times out. |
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

## Keep results out of GitHub

The `Output` folder holds data from the tenant: user names, site addresses, policy names. The `Evidence` folder holds the exported reports, which name users. Never commit either. This repository's `.gitignore` leaves out `Output/` and `Evidence/`, but run the script from a working folder outside the clone anyway.

## Licence

MIT. See [LICENSE](LICENSE).
