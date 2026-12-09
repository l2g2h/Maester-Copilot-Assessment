An agent that can send email where the recipient, subject or body comes from AI-generated content can be steered by a crafted prompt into mailing sensitive information out.

This pack does not check this itself. It runs Maester's own test **MT.1116** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1116 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1116 needs a Dataverse connection. Run the assessment with Dataverse among the services (`-Service Graph, Dataverse`), or connect yourself with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Maester finds the environment by itself; to name one, put its address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1116: review the email tools of the listed agents, fix the recipient and content where possible, and use a data policy to limit the connectors agents may use.

#### Related links

- [Configure data policies for agents](https://learn.microsoft.com/microsoft-copilot-studio/admin-data-loss-prevention)

<!--- Results --->
%TestResult%
