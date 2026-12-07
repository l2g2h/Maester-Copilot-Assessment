A OneDrive is one person's working space. When a hundred or more people can reach it, content meant to be personal shows up in other people's Copilot answers. This test measures the share of OneDrive accounts in the site permissions report that 100 or more users can reach (parameter `UserCount`). Graded in three bands: **Passed** at 1% or less (parameter `PassMaximum`), **Investigate** up to 5% (`InvestigateMaximum`), **Failed** above that. The marks are this pack's conventions, not Microsoft limits.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **SharePoint admin center** > **Reports** > **Data access governance** > **Site permissions across your organization** > open the report for OneDrive > **Download**. The run script switch `-RequestOversharingReports` asks SharePoint for the report and downloads it when it is ready. The report needs SharePoint Advanced Management or a Microsoft 365 Copilot licence, and the first one can take up to five days to generate.

#### Remediation action

1. Ask the owners of the listed accounts to review what they share and with whom.
2. Move content that is meant for a team to a team site.

#### Related links

- [Data access governance reports for SharePoint sites](https://learn.microsoft.com/sharepoint/data-access-governance-reports)
- [Site permissions report](https://learn.microsoft.com/sharepoint/data-access-governance-site-permissions-report)
- [Address oversharing before a Copilot deployment](https://learn.microsoft.com/copilot/microsoft-365/microsoft-365-copilot-blueprint-oversharing)

<!--- Results --->
%TestResult%
