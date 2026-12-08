A key, token, connection string or password written into an agent topic can be drawn out with a crafted prompt, and often stays there after it has been changed elsewhere.

This pack does not check this itself. It runs Maester's own test **MT.1119** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1119 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1119 needs a Dataverse connection. Run the assessment with Dataverse among the services (`-Service Graph, Dataverse`), or connect yourself with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Maester finds the environment by itself; to name one, put its address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1119: remove the credentials from the listed topics, replace them (they must be treated as exposed), and keep such values in environment variables or a secret store.

#### Related links

- [Use environment variables in Power Platform](https://learn.microsoft.com/power-apps/maker/data-platform/environmentvariables)

<!--- Results --->
%TestResult%
