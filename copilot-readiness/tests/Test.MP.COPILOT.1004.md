Several tests in this pack take their figures from the readiness report. The report is refreshed some days behind the directory, so this test compares the number of Copilot licensed users in each. A difference above the pass mark (5% of the directory count by default, parameter `MaximumDifferencePercent`, this pack's convention) gives **Investigate**: the report then describes a different set of users from the one in the directory. Needs Microsoft Graph as well as the file.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 admin center** > **Reports** > **Usage** > **Microsoft Copilot** > **Readiness** tab > **Export**.

#### Remediation action

1. Export the readiness report again and re-run.
2. If the difference stays, check for licences assigned or removed in the last few days.

#### Related links

- [Microsoft 365 reports in the admin center: Microsoft 365 Copilot readiness](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness)
- [Microsoft 365 Copilot licensing](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-licensing)

<!--- Results --->
%TestResult%
