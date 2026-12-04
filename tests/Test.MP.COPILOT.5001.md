The AI Administrator role lets a person manage Microsoft 365 Copilot and AI-related settings without being a Global Administrator. Assigning it keeps day-to-day Copilot administration away from the most powerful role in the tenant.

This test reads active role assignments. It does not read assignments that are only eligible through Privileged Identity Management, so a tenant that uses eligible assignments gets an **Investigate** result.

#### Remediation action

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), go to **Roles and administrators** and open **AI Administrator**.
2. Assign the role, preferably as eligible through Privileged Identity Management, to the people who own Copilot and agent settings.

#### Related links

- [Microsoft Entra built-in roles: AI Administrator](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference#ai-administrator)

<!--- Results --->
%TestResult%
