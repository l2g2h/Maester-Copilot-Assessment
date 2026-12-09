Copilot prompts and responses are stored in the user's mailbox. Without a retention policy for them they are kept or deleted by default behaviour, which may not match the organisation's records or privacy rules.

This pack does not check this itself. It runs Maester's own test **MT.1176** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run because a connection or a licence is missing, the result is **Investigate**, with the reason.

#### Remediation action

In the Microsoft Purview portal, create a retention policy that includes Microsoft Copilot interactions and set how long to keep them. See the remediation steps of Maester's test MT.1176.

#### Related links

- [Learn about retention for Copilot and AI apps](https://learn.microsoft.com/purview/retention-policies-copilot)

<!--- Results --->
%TestResult%
