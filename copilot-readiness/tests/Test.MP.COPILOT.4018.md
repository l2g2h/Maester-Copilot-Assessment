Old sites still answer Copilot's questions. A project site nobody has touched for years can hold out-of-date or sensitive content, often with nobody left who remembers who has access.

This test counts sites whose content has not changed for a year and that still hold content, and lists the largest. OneDrive and system sites are left out. Both numbers, 365 days and 20% of sites, are this pack's conventions; change them with the `InactiveDays` and `MaximumInactivePercent` parameters.

The site list comes from the live SharePoint Online connection. When SharePoint Online is not connected, the test reads the Active sites export instead: **SharePoint admin center** > **Sites** > **Active sites** > **Export**, saved in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`). The export's dates are the last activity on a site, which includes viewing; the live list has the last content change. With neither source the result is **Investigate**, with both ways to supply the data.

#### Remediation action

1. In the **SharePoint admin center**, create an inactive site policy under **Policies** > **Site lifecycle management** so owners are asked to confirm that a site is still needed (needs SharePoint Advanced Management).
2. Archive or delete sites that are no longer needed, or restrict them from Copilot with Restricted Content Discovery while they are reviewed.

#### Related links

- [Site lifecycle management](https://learn.microsoft.com/sharepoint/site-lifecycle-management)

<!--- Results --->
%TestResult%
