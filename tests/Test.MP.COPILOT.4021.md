Copilot interactions are recorded in the unified audit log. If auditing is off there is no record of who asked Copilot what, and the Purview features that depend on those records have nothing to work with.

This pack does not check this itself. It runs Maester's own test **MT.1172** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run, for example because a licence or connection is missing, this test is skipped with the same reason.

#### Remediation action

Turn on auditing in the Microsoft Purview portal or with `Set-AdminAuditLogConfig -UnifiedAuditLogIngestionEnabled $true` in Exchange Online PowerShell. See the remediation steps of Maester's test MT.1172.

#### Related links

- [Turn auditing on or off](https://learn.microsoft.com/purview/audit-log-enable-disable)
- [Audit logs for Copilot and AI applications](https://learn.microsoft.com/purview/audit-copilot)

<!--- Results --->
%TestResult%
