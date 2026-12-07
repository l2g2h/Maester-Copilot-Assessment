The users licensed next should be able to use Copilot in the desktop apps on the first day. This test takes the users without a licence that the readiness report suggests as candidates and measures the share on an eligible update channel. Graded in three bands: **Passed** at 80% or more (parameter `PassMinimumPercent`), **Investigate** from 50% (`InvestigateMinimumPercent`), **Failed** below that. The marks are this pack's conventions, not Microsoft limits. With no suggested candidates the test is skipped.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 admin center** > **Reports** > **Usage** > **Microsoft Copilot** > **Readiness** tab > **Export**.

#### Remediation action

Move the candidates' devices to Current Channel or Monthly Enterprise Channel before assigning their licences.

#### Related links

- [Microsoft 365 reports in the admin center: Microsoft 365 Copilot readiness](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness)
- [Microsoft 365 Copilot requirements](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-requirements)

<!--- Results --->
%TestResult%
