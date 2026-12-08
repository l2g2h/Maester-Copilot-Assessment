An agent whose owner has left or been disabled has nobody responsible for its configuration, its security settings or an incident that involves it.

This pack does not check this itself. It runs Maester's own test **MT.1122** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1122 covers agents built in **Copilot Studio**; it reads them from Dataverse.

MT.1122 needs a Dataverse connection, which this pack's run script does not make. To run it:

1. Put the environment's address in `maester-config.json` in the folder you run from: `{ "GlobalSettings": { "DataverseEnvironmentUrl": "https://<your environment>.crm.dynamics.com" } }`.
2. Connect yourself: `Connect-Maester -Service Graph, Dataverse`.
3. Run the assessment with `-SkipConnect`.

Without that connection the result is **Investigate** (could not run), with Maester's own reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1122: assign an active user as owner of each orphaned agent in Copilot Studio, or unpublish and delete agents that are no longer needed.

#### Related links

- [Agent Registry in the Microsoft 365 admin center](https://learn.microsoft.com/microsoft-365/admin/manage/agent-registry)
- [Share agents with other users](https://learn.microsoft.com/microsoft-copilot-studio/admin-share-bots)

<!--- Results --->
%TestResult%
