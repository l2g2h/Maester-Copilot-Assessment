Counting sites can mislead: a few large unlabelled sites matter more than many small ones. This row shows how much of the tenant's SharePoint storage sits on sites that carry no sensitivity label, as a second view of the label coverage test (MP.COPILOT.4013).

This is an information row. It always passes. OneDrive and system sites are left out.

The site list comes from the live SharePoint Online connection. When SharePoint Online is not connected, the test reads the Active sites export instead: **SharePoint admin center** > **Sites** > **Active sites** > **Export**, saved in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`). The export's dates are the last activity on a site, which includes viewing; the live list has the last content change. With neither source the result is **Investigate**, with both ways to supply the data.

#### Remediation action

None required. Use the figure to decide where to label first.

#### Related links

- [Use sensitivity labels to protect content in Microsoft Teams, Microsoft 365 groups, and SharePoint sites](https://learn.microsoft.com/purview/sensitivity-labels-teams-groups-sites)

<!--- Results --->
%TestResult%
