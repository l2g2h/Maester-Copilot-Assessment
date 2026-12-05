When a few enthusiasts make nearly all the prompts, the licence count says little about adoption. This test adds up the prompts of the busiest tenth of licensed users and compares them with all prompts. Graded in three bands: **Passed** at 50% or less (parameter `PassMaximumPercent`), **Investigate** up to 70% (`InvestigateMaximumPercent`), **Failed** above that. The marks are this pack's conventions, not Microsoft limits. With fewer than 10 licensed users (parameter `MinimumUsers`) the test is skipped.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 admin center** > **Reports** > **Usage** > **Microsoft Copilot** > **Usage** tab > **Export**.

#### Remediation action

Use the busiest users as champions: have them show colleagues the prompts that work for them.

#### Related links

- [Microsoft 365 reports in the admin center: Microsoft 365 Copilot usage](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-usage)

<!--- Results --->
%TestResult%
