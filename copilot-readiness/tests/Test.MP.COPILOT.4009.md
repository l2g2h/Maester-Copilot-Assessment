When the default sharing link is "People in your organization" or "Anyone", every casual share widens who can open the file, and so what Copilot can find for them. Microsoft's oversharing blueprint recommends "Specific people" as the default.

This pack does not check this itself. It runs Maester's own test **CISA.MS.SHAREPOINT.2.1** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run because a connection or a licence is missing, the result is **Investigate**, with the reason.

#### Remediation action

In the SharePoint admin center, under **Policies** > **Sharing** > **File and folder links**, set the default link type to **Specific people**. See the remediation steps of Maester's test CISA.MS.SHAREPOINT.2.1.

#### Related links

- [Change the default sharing link type](https://learn.microsoft.com/sharepoint/change-default-sharing-link)
- [Microsoft 365 Copilot blueprint for oversharing](https://learn.microsoft.com/copilot/microsoft-365/microsoft-365-copilot-blueprint-oversharing)

<!--- Results --->
%TestResult%
