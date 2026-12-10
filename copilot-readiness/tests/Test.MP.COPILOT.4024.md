Microsoft Purview Insider Risk Management has a policy template for risky AI use. With a policy from it enabled, risky prompts and responses in Microsoft 365 Copilot and other AI apps raise alerts that someone can review.

This pack does not check this itself. It runs Maester's own test **MT.1174** and shows that test's result here, so the Copilot readiness results are complete in one place. MT.1174 needs a connection to Security & Compliance PowerShell; when it cannot run, the result is **Investigate**, with the reason.

**Reading the policies needs more than a reader role.** Global Reader cannot read Insider Risk Management policies: in a real run as an account with Global Reader, Maester reported that `Get-InsiderRiskPolicy` is unavailable, and this check shows **Investigate** (could not run). To have it judged, run as an account in one of the Insider Risk Management role groups in the Microsoft Purview portal, or check the policies by hand there. The same result appears when the tenant has no licence that includes Insider Risk Management.

#### Remediation action

Follow the remediation steps of Maester's test MT.1174: create and enable an Insider Risk Management policy from the Risky AI usage template in the [Microsoft Purview portal](https://purview.microsoft.com/insiderriskmgmt/policies).

#### Related links

- [Insider Risk Management policy templates](https://learn.microsoft.com/purview/insider-risk-management-policy-templates)

<!--- Results --->
%TestResult%
