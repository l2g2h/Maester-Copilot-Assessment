Copilot in Word, Excel and PowerPoint is where it drafts and analyses in the user's own documents. This test takes the users with any Copilot activity and measures the share with a last activity date in at least one of those three apps. Graded in three bands: **Passed** at 40% or more (parameter `PassMinimumPercent`), **Investigate** from 20% (`InvestigateMinimumPercent`), **Failed** below that. The marks are this pack's conventions, not Microsoft limits. If the export has no per-app columns the test is skipped.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 admin center** > **Reports** > **Usage** > **Microsoft Copilot** > **Usage** tab > **Export**.

#### Remediation action

1. Check the licensed users are on an eligible update channel (test MP.COPILOT.3001).
2. Run short sessions on Copilot in Word, Excel and PowerPoint.

#### Related links

- [Microsoft 365 reports in the admin center: Microsoft 365 Copilot usage](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-usage)

<!--- Results --->
%TestResult%
