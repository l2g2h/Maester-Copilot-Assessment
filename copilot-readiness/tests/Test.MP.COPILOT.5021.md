Model Context Protocol (MCP) tools connect an agent to external servers. A compromised or untrusted server can feed the agent harmful instructions or take data out.

This pack does not check this itself. It runs Maester's own test **MT.1120** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1120 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1120 needs a Dataverse connection. Run the assessment with Dataverse among the services (`-Service Graph, Dataverse`), or connect yourself with `Connect-Maester -Service Graph, Dataverse` and run with `-SkipConnect`. Maester finds the environment by itself; to name one, put its address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1120: review each MCP server the listed agents use and remove the ones that are not trusted.

#### Related links

- [Use MCP servers in Copilot Studio](https://learn.microsoft.com/microsoft-copilot-studio/agent-extend-action-mcp)

<!--- Results --->
%TestResult%
