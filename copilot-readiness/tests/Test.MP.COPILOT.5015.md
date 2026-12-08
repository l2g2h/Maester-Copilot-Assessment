An agent whose access is open to anyone, including people outside the organisation, exposes whatever data and systems it is connected to.

This pack does not check this itself. It runs Maester's own test **MT.1113** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1113 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1113 needs a Dataverse connection. Run the assessment with Dataverse among the services (`-Service Graph, Dataverse`), or connect yourself with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Maester finds the environment by itself; to name one, put its address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1113: in Copilot Studio, limit each listed agent to the people or groups who need it.

#### Related links

- [Control how agents are shared](https://learn.microsoft.com/microsoft-copilot-studio/admin-sharing-controls-limits)
- [Share agents with other users](https://learn.microsoft.com/microsoft-copilot-studio/admin-share-bots)

<!--- Results --->
%TestResult%
