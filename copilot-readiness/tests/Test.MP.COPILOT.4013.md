A sensitivity label on a site (a container label) sets the site's privacy, external sharing and access from unmanaged devices in one step, and can set a default label for new files. Sites without one rely on whatever each owner configured.

This test counts the sites that carry a label. OneDrive and SharePoint's system sites are left out. The pass mark, 50% by default, is this pack's convention and not a Microsoft limit; change it with the test's `MinimumLabeledPercent` parameter.

The site list comes from the live SharePoint Online connection. When SharePoint Online is not connected, the test reads the Active sites export instead: **SharePoint admin center** > **Sites** > **Active sites** > **Export**, saved in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`). The export's dates are the last activity on a site, which includes viewing; the live list has the last content change. With neither source the result is **Investigate**, with both ways to supply the data.

#### Remediation action

1. Enable sensitivity labels for containers and publish labels with site settings.
2. Apply a label to existing sites, starting with those that hold the most sensitive content: **SharePoint admin center** > **Active sites** > select a site > **Settings** > **Sensitivity**.

#### Related links

- [Use sensitivity labels to protect content in Microsoft Teams, Microsoft 365 groups, and SharePoint sites](https://learn.microsoft.com/purview/sensitivity-labels-teams-groups-sites)
- [Configure a default sensitivity label for a SharePoint document library](https://learn.microsoft.com/purview/sensitivity-labels-sharepoint-default-label)

<!--- Results --->
%TestResult%
