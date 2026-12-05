This test measures the share of Copilot licensed users whose last Copilot activity falls within 28 days (parameter `ActiveDays`; 28 days is the period Microsoft's Copilot Dashboard uses for an active user) of the date of the report. The report's own date is the reference, so an older export is judged as of the day it describes. Graded in three bands: **Passed** at 80% or more (parameter `PassMinimumPercent`), **Investigate** from 60% (`InvestigateMinimumPercent`), **Failed** below that. The marks are this pack's conventions; Microsoft publishes no absolute target for this figure.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 admin center** > **Reports** > **Usage** > **Microsoft Copilot** > **Usage** tab > **Export**.

#### Remediation action

1. Find out what holds the inactive users back: training, missing use cases, or content they cannot reach.
2. Share examples from the active users.

#### Related links

- [Microsoft 365 reports in the admin center: Microsoft 365 Copilot usage](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-usage)
- [Microsoft 365 Copilot adoption resources](https://learn.microsoft.com/copilot/microsoft-365/microsoft-365-copilot-enablement-resources)

<!--- Results --->
%TestResult%
