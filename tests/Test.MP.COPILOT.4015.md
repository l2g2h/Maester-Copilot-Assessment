A data loss prevention policy for the Microsoft 365 Copilot location can stop Copilot from summarising items that carry chosen sensitivity labels. It is a separate policy location; a policy for Exchange or SharePoint does not cover it.

This pack does not check this itself. It runs Maester's own test **MT.1175** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run, for example because a licence or connection is missing, this test is skipped with the same reason.

#### Remediation action

In the Microsoft Purview portal, create a data loss prevention policy with the **Microsoft 365 Copilot** location and choose the sensitivity labels to exclude from Copilot processing. See the remediation steps of Maester's test MT.1175.

#### Related links

- [Learn about the Microsoft 365 Copilot policy location](https://learn.microsoft.com/purview/dlp-microsoft365-copilot-location-learn-about)

<!--- Results --->
%TestResult%
