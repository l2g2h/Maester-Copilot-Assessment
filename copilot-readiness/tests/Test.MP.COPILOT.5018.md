A published agent nobody has changed for a long time keeps answering users while its configuration and permissions drift away from current policy.

This pack does not check this itself. It runs Maester's own test **MT.1117** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1117 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1117 needs a Dataverse connection. Run the assessment with Dataverse among the services (`-Service Graph, Dataverse`), or connect yourself with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Maester finds the environment by itself; to name one, put its address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1117: review each listed agent with its owner; update it, or unpublish and delete it.

#### Related links

- [Delete an agent in Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/authoring-first-bot#delete-an-agent)

<!--- Results --->
%TestResult%
