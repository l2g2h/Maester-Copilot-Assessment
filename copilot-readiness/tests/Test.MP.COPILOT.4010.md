Restricted Content Discovery keeps a site's content out of Microsoft 365 Copilot and organisation-wide search without changing who can open the site. Microsoft offers it as a way to hold back overshared or sensitive sites while their permissions are fixed. It is a SharePoint Advanced Management feature.

This is an information row. It lists the sites where the setting is on and always passes: zero sites is not a fault, and many sites is not a fault either. When the site list does not report the setting, the row is skipped and says so.

#### Remediation action

None required. To hold a site back from Copilot, turn the setting on for it with `Set-SPOSite -Identity <site> -RestrictContentOrgWideSearch $true`.

#### Related links

- [Restrict discovery of SharePoint sites and content](https://learn.microsoft.com/sharepoint/restricted-content-discovery)

<!--- Results --->
%TestResult%
