"Everyone" includes guests as well as employees. This test counts the grants to that group in the report. Graded in three bands: **Passed** at 0 or less (parameter `PassMaximum`), **Investigate** up to 10 (`InvestigateMaximum`), **Failed** above that. The marks are this pack's conventions, not Microsoft limits.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **SharePoint admin center** > **Reports** > **Data access governance** > **Content shared with "Everyone"** > **Download**. The run script switch `-RequestOversharingReports` asks SharePoint for the report and downloads it when it is ready. The download is a ZIP file: unpack it and put the .csv file in the evidence folder. An export with no rows cannot be told apart from the report for the other group and is not used.

#### Remediation action

1. Remove the grants and share with named groups instead.

#### Related links

- [Item-level permission details for "Everyone except external users" and "Everyone"](https://learn.microsoft.com/sharepoint/data-access-governance-detailed-eeeu-everyone-permissions-report)
- [Address oversharing before a Copilot deployment](https://learn.microsoft.com/copilot/microsoft-365/microsoft-365-copilot-blueprint-oversharing)

<!--- Results --->
%TestResult%
