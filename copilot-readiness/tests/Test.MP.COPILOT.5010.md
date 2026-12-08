An agent with no authentication, or with sign-in not required, answers anyone who can reach it, whatever it has access to.

This pack does not check this itself. It runs Maester's own test **MT.1114** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1114 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1114 needs a Dataverse connection. Run the assessment with Dataverse among the services (`-Service Graph, Dataverse`), or connect yourself with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Maester finds the environment by itself; to name one, put its address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1114: in Copilot Studio, set each agent's authentication to **Authenticate with Microsoft** or **Authenticate manually**, and turn on **Require users to sign in**.

#### Related links

- [Configure user authentication in Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/configuration-end-user-authentication)

<!--- Results --->
%TestResult%
