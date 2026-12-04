Data loss prevention policies detect sensitive information and stop it leaving through mail, sharing and chat. A tenant with no enforced policy has no automatic guard on the content Copilot can surface.

This pack does not check this itself. It runs Maester's own test **CIS.M365.3.2.1** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run, for example because a licence or connection is missing, this test is skipped with the same reason.

#### Remediation action

In the Microsoft Purview portal, create a data loss prevention policy for the sensitive information types that matter to the organisation and turn it on. See the remediation steps of Maester's test CIS.M365.3.2.1.

#### Related links

- [Learn about data loss prevention](https://learn.microsoft.com/purview/dlp-learn-about-dlp)

<!--- Results --->
%TestResult%
