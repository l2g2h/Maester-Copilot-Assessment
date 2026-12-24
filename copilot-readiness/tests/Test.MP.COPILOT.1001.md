Microsoft 365 Copilot is licensed per user. Licenses that are bought and not assigned cost money without giving anyone Copilot. This test compares the Copilot licenses the tenant has purchased with the number assigned.

The pass mark (90% assigned by default) is this pack's own convention, not a Microsoft limit. Change it with the test's `MinimumAssignedPercent` parameter.

When the tenant has no subscription that includes Microsoft 365 Copilot the result is **Investigate** ("nothing to assess yet"), so the row stays open until licenses exist.

#### Remediation action

1. In the [Microsoft 365 admin center](https://admin.microsoft.com), go to **Billing > Licenses** and open the Microsoft 365 Copilot subscription.
2. Assign the unassigned licenses to the users chosen for Copilot, or reduce the number of licenses at renewal.

#### Related links

- [Microsoft 365 Copilot licensing](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-licensing)
- [Product names and service plan identifiers for licensing](https://learn.microsoft.com/entra/identity/users/licensing-service-plan-reference)

<!--- Results --->
%TestResult%
