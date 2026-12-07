A private site that a thousand people can open is private in name only, and Copilot will ground on it for all of them. This test counts the private SharePoint sites in the site permissions report that 1,000 or more users can reach (parameter `UserCount`). Graded in three bands: **Passed** at 0 or less (parameter `PassMaximum`), **Investigate** up to 10 (`InvestigateMaximum`), **Failed** above that. The marks are this pack's conventions, not Microsoft limits.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **SharePoint admin center** > **Reports** > **Data access governance** > **Site permissions across your organization** > open the report for SharePoint > **Download**. The run script switch `-RequestOversharingReports` asks SharePoint for the report and downloads it when it is ready. The report needs SharePoint Advanced Management or a Microsoft 365 Copilot licence, and the first one can take up to five days to generate.

#### Remediation action

1. Review the membership of each listed site with its owner.
2. Where the site must stay broad, consider Restricted Access Control, or Restricted Content Discovery while it is under review.

#### Related links

- [Data access governance reports for SharePoint sites](https://learn.microsoft.com/sharepoint/data-access-governance-reports)
- [Site permissions report](https://learn.microsoft.com/sharepoint/data-access-governance-site-permissions-report)
- [Address oversharing before a Copilot deployment](https://learn.microsoft.com/copilot/microsoft-365/microsoft-365-copilot-blueprint-oversharing)
- [Restricted Access Control](https://learn.microsoft.com/sharepoint/restricted-access-control)

<!--- Results --->
%TestResult%
