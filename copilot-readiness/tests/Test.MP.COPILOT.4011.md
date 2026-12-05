SharePoint Advanced Management has two controls that reduce what Copilot can surface by accident. Restricted access control limits a site to the members of a chosen group, whatever sharing has happened on it. Site lifecycle policies find sites that are inactive or have no owner, so stale content can be archived or given an owner.

This is a manual check. It always gives an **Investigate** result with the places to look, because this pack cannot read these settings. It carries the tag `Manual`; run with `-ExcludeTag Manual` to leave manual checks out.

#### Remediation action

1. In the [SharePoint admin center](https://go.microsoft.com/fwlink/?linkid=2185219), open **Policies** > **Site lifecycle management** and create inactive site and ownership policies.
2. Turn on restricted access control for the sites that need it.

#### Related links

- [Restrict SharePoint site access with Microsoft 365 groups and Entra security groups](https://learn.microsoft.com/sharepoint/restricted-access-control)
- [Site lifecycle management](https://learn.microsoft.com/sharepoint/site-lifecycle-management)

<!--- Results --->
%TestResult%
