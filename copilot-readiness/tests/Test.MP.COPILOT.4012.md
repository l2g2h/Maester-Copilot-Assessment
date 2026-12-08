Sensitivity labels travel with a file, and Copilot respects them: a response built from labelled content inherits the label, and encryption on a label limits who Copilot can use the content for. Labels only help once they are published to users.

This pack does not check this itself. It runs Maester's own tests **MT.1173** and **CIS.M365.3.3.1** and shows their results here, so the Copilot readiness results are complete in one place. When none of them can run because a connection or a licence is missing, the result is **Investigate**, with the reasons; when only some can run, a pass on those is shown as **Investigate** too, because part of the check is missing.

#### Remediation action

In the Microsoft Purview portal, create sensitivity labels and publish them with a label policy to the users who will use Copilot. See the remediation steps of the two Maester tests named above.

#### Related links

- [Learn about sensitivity labels](https://learn.microsoft.com/purview/sensitivity-labels)

<!--- Results --->
%TestResult%
