Copilot in the Microsoft 365 desktop apps needs an update channel that receives it. The readiness report says, for each user, whether they use an eligible channel. This test measures the share of Copilot licensed users who do. A user the report does not mark as eligible counts as not eligible. Graded in three bands: **Passed** at 95% or more (parameter `PassMinimumPercent`), **Investigate** from 80% (`InvestigateMinimumPercent`), **Failed** below that. The marks are this pack's conventions; that only Current Channel and Monthly Enterprise Channel count as eligible is Microsoft's rule.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 admin center** > **Reports** > **Usage** > **Microsoft Copilot** > **Readiness** tab > **Export**.

#### Remediation action

Move the listed users' devices to Current Channel or Monthly Enterprise Channel, with the Microsoft 365 Apps admin center, Intune or Group Policy.

#### Related links

- [Microsoft 365 reports in the admin center: Microsoft 365 Copilot readiness](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness)
- [Microsoft 365 Copilot requirements](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-requirements)
- [Change the Microsoft 365 Apps update channel for Copilot](https://learn.microsoft.com/microsoft-365-apps/updates/change-channel-for-copilot)

<!--- Results --->
%TestResult%
