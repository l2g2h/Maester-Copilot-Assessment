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

You need PowerShell 7.4 or later, the Microsoft.Graph.Authentication module, and Maester 3.0 or later.

Put this repository and a copy of Maester side by side in a working folder, then run the script from that folder:

```powershell
cd C:\Work\Assessment
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1
```

The script loads Maester (a folder named `maester-secure-score` or `maester` in the working folder, or the installed module, or the path given with `-MaesterPath`), signs in to Microsoft Graph, runs the pack and writes:

```
C:\Work\Assessment\Output\<yyyyMMdd-HHmmss>\results.json
                                              results.csv
                                              summary.md
```

More services, more tests:

```powershell
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Service Graph, ExchangeOnline, SecurityCompliance
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Service Graph, ExchangeOnline, SecurityCompliance, SharePointOnline -SharePointClientId '<client ID>'
```

Tests whose service is not connected are reported as Skipped. `Get-Help .\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -Full` lists every option.

## Keep results out of GitHub

The `Output` folder holds data from the tenant: user names, site addresses, policy names. Never commit it. This repository's `.gitignore` leaves out `Output/`, but run the script from a working folder outside the clone anyway.

## Licence

MIT. See [LICENSE](LICENSE).
