Copilot can use any file the signed-in user can open, including files shared with people outside the organisation. The tenant-wide external sharing level sets the outer limit for every site and OneDrive. Maester's tests pass when sharing is limited to existing guests or to people in the organisation, and need a SharePoint Online connection.

This pack does not check this itself. It runs Maester's own tests **CISA.MS.SHAREPOINT.1.1** and **CISA.MS.SHAREPOINT.1.2** and shows their results here, so the Copilot readiness results are complete in one place. When none of them can run because a connection or a licence is missing, the result is **Investigate**, with the reasons; when only some can run, a pass on those is shown as **Investigate** too, because part of the check is missing.

#### Remediation action

In the SharePoint admin center, under **Policies** > **Sharing**, lower the external sharing level for SharePoint and OneDrive to **Existing guests** or **Only people in your organization**, if the organisation's way of working allows it. See the remediation steps of the two Maester tests named above.

#### Related links

- [Manage sharing settings for SharePoint and OneDrive](https://learn.microsoft.com/sharepoint/turn-external-sharing-on-or-off)
- [Microsoft 365 Copilot blueprint for oversharing](https://learn.microsoft.com/copilot/microsoft-365/microsoft-365-copilot-blueprint-oversharing)

<!--- Results --->
%TestResult%
