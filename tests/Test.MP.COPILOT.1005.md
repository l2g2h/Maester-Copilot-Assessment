Microsoft states that Microsoft 365 Copilot is not available with device-based licensing for Microsoft 365 Apps for enterprise. A user whose Office apps are licensed through the device, not through their own account, will not get Copilot in those apps even with a Copilot licence.

This test looks for the Microsoft 365 Apps for enterprise (device) subscription in the tenant. Finding it does not prove a problem, because the tenant's licence list does not show which users rely on it. The result is therefore **Investigate**, not a failure.

#### Remediation action

1. List the devices and users that use device-based licensing for Microsoft 365 Apps.
2. Give each user who will get Copilot a user-based licence that includes Microsoft 365 Apps, and move their device off device-based licensing.

#### Related links

- [Microsoft 365 Copilot requirements](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-requirements)
- [Product names and service plan identifiers for licensing](https://learn.microsoft.com/entra/identity/users/licensing-service-plan-reference)

<!--- Results --->
%TestResult%
