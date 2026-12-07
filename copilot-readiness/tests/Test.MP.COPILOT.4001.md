Copilot answers from whatever the person asking can open. Items with permissions of their own, set apart from their site, are where access drifts unnoticed. This test measures the share of SharePoint sites in the site permissions report that hold at least one such item. Graded in three bands: **Passed** at 10% or less (parameter `PassMaximum`), **Investigate** up to 30% (`InvestigateMaximum`), **Failed** above that. The marks are this pack's conventions, not Microsoft limits.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **SharePoint admin center** > **Reports** > **Data access governance** > **Site permissions across your organization** > open the report for SharePoint > **Download**. The run script switch `-RequestOversharingReports` asks SharePoint for the report and downloads it when it is ready. The report needs SharePoint Advanced Management or a Microsoft 365 Copilot licence, and the first one can take up to five days to generate.

#### Remediation action

1. Start with the sites at the top of the list.
2. Run a site access review with each owner and reset inheritance where the separate permissions are not needed.

#### Related links

- [Data access governance reports for SharePoint sites](https://learn.microsoft.com/sharepoint/data-access-governance-reports)
- [Site permissions report](https://learn.microsoft.com/sharepoint/data-access-governance-site-permissions-report)
- [Address oversharing before a Copilot deployment](https://learn.microsoft.com/copilot/microsoft-365/microsoft-365-copilot-blueprint-oversharing)

<!--- Results --->
%TestResult%
