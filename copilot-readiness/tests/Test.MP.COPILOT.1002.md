A Copilot licence that nobody uses is money spent for nothing, and a sign that the person was not ready or not told. This test counts the licensed users whose row in the usage report has no last activity date at all. Graded in three bands: **Passed** at 2% or less (parameter `PassMaximumPercent`), **Investigate** up to 10% (`InvestigateMaximumPercent`), **Failed** above that. The marks are this pack's conventions, not Microsoft limits.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 admin center** > **Reports** > **Usage** > **Microsoft Copilot** > **Usage** tab > **Export**.

#### Remediation action

1. Ask the listed users whether they know they have Copilot and what stops them using it.
2. Offer training, or move the licence to someone on the waiting list.

#### Related links

- [Microsoft 365 reports in the admin center: Microsoft 365 Copilot usage](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-usage)

<!--- Results --->
%TestResult%
