An agent topic that calls a web address over plain HTTP or on an unusual port may be misconfigured, or may be a channel for taking data out.

This pack does not check this itself. It runs Maester's own test **MT.1115** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1115 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1115 needs a Dataverse connection. Run the assessment with Dataverse among the services (`-Service Graph, Dataverse`), or connect yourself with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Maester finds the environment by itself; to name one, put its address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1115: review the HTTP requests in the listed agents' topics, use HTTPS on standard ports, and consider a data policy that blocks HTTP requests for agents.

#### Related links

- [Configure data policies for agents](https://learn.microsoft.com/microsoft-copilot-studio/admin-data-loss-prevention)

<!--- Results --->
%TestResult%
