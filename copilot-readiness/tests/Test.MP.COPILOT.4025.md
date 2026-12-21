The audit log is where an investigation starts after an incident that involves Copilot or an agent: who asked what, and which files were touched. An investigation can only look as far back as the records are kept.

By default Microsoft keeps audit records for 180 days. For users with a licence that includes Audit (Premium), Microsoft Entra, Exchange, SharePoint and OneDrive records are kept for one year, and all other records for 180 days unless an audit log retention policy says otherwise. An organisation can create its own retention policies, for up to one year, or ten years with an add-on licence.

This check lists the organisation's own audit log retention policies.

- **Passed:** at least one policy exists. The result lists each one with its priority, how long it keeps records and what it covers.
- **Investigate:** no policy exists, so only Microsoft's defaults apply. Decide whether that is long enough.
- **It never fails outright.** Microsoft gives no target retention period, and this pack does not invent one.

Microsoft's own default policy is not listed, because the command does not return it. The check needs Security & Compliance PowerShell (`-Service SecurityCompliance`). An account that may not read the policies gives **Investigate** (could not run); in one real run of another assessment tool, an account with reader roles did not have the command.

#### Remediation action

1. Decide how far back an investigation must be able to look.
2. In the [Microsoft Purview portal](https://purview.microsoft.com/), open **Audit** > **Audit retention policies** and create a policy for the record types and period you need. Keeping records longer than 180 days needs a licence that includes Audit (Premium) for the users concerned.

#### Related links

- [Manage audit log retention policies](https://learn.microsoft.com/purview/audit-log-retention-policies)
- [Get-UnifiedAuditLogRetentionPolicy](https://learn.microsoft.com/powershell/module/exchangepowershell/get-unifiedauditlogretentionpolicy)

<!--- Results --->
%TestResult%
