Microsoft Purview Insider Risk Management has a policy template for risky AI use. With a policy from it enabled, risky prompts and responses in Microsoft 365 Copilot and other AI apps raise alerts that someone can review.

This pack does not check this itself. It runs Maester's own test **MT.1174** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1174 needs a connection to Security & Compliance PowerShell; when it cannot run, the result is **Investigate**, with the reason.

#### Remediation action

Follow the remediation steps of Maester's test MT.1174: create and enable an Insider Risk Management policy from the Risky AI usage template in the [Microsoft Purview portal](https://purview.microsoft.com/insiderriskmgmt/policies).

#### Related links

- [Insider Risk Management policy templates](https://learn.microsoft.com/purview/insider-risk-management-policy-templates)

<!--- Results --->
%TestResult%
