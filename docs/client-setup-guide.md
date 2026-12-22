# Setting up access for the Microsoft 365 Copilot readiness assessment

This guide is for the administrator of the tenant that is being assessed. It takes about 30 minutes and can be done without a meeting. All examples use the made-up company Contoso; replace the names with your own.

**What the assessment does.** It reads settings and reports: licensing, identity, SharePoint and OneDrive sharing, Microsoft Purview, and Copilot administration. It changes nothing in the tenant.

**What you set up.**

| Step | What | Who can do it | Needed? |
|---|---|---|---|
| 1 | An assessment account with read-only roles | Global Administrator or Privileged Role Administrator | Yes |
| 2 | Approval of the read permissions for Microsoft's sign-in app | Global Administrator, Privileged Role Administrator or Cloud Application Administrator | Yes |
| 3 | An app registration for the SharePoint sign-in | Global Administrator | Yes, for the SharePoint checks |
| 4 | An eligible Global Administrator assignment for the assessor | Global Administrator or Privileged Role Administrator | Only if agreed |
| 5 | Send three values back | You | Yes |
| 6 | Remove everything afterwards | You | When the project ends |

**How far each step is proven.** Each step ends with a line that says whether it has been run in a real tenant. Steps marked "not yet verified" follow the linked Microsoft or PnP documentation and have not been tried by the authors of this guide.

---

## Step 1: Create the assessment account and assign its roles

1. Open the [Microsoft Entra admin center](https://entra.microsoft.com) and go to **Entra ID > Users > New user > Create new user**.
2. Create a cloud-only account, for example `copilot-assessment@contoso.onmicrosoft.com`. Require multifactor authentication for it as you do for your own administrators.
3. Go to **Entra ID > Roles and admins** and assign these roles to the account:

| Role | Why the assessment needs it |
|---|---|
| Global Reader | Reads licensing, identity, Exchange Online and Microsoft Purview settings |
| SharePoint Administrator | Reads sharing settings and the site list, and requests the oversharing reports |
| Reports Reader | Downloads the Copilot usage and readiness reports |

Only if these are in scope for your project:

| Role | Why |
|---|---|
| Power Platform Administrator | Reads Copilot Studio agents |
| An Insider Risk Management role group in Microsoft Purview | Reads Insider Risk policies. Global Reader cannot read them. Assigned in the [Microsoft Purview portal](https://purview.microsoft.com) under **Settings > Roles and scopes > Role groups** |

If you use Privileged Identity Management, eligible assignments are fine. The assessor activates them before each run.

Microsoft's instructions: [Assign Microsoft Entra roles](https://learn.microsoft.com/entra/identity/role-based-access-control/manage-roles-portal), [Global Reader](https://learn.microsoft.com/entra/identity/role-based-access-control/permissions-reference#global-reader).

*Proven: Global Reader ran the Graph, Exchange Online and Purview checks in a test tenant. SharePoint Administrator, Power Platform Administrator and the Insider Risk role group: not yet verified. Which Insider Risk role group is the narrowest that can read policies is not known.*

---

## Step 2: Approve the read permissions for Microsoft's sign-in app

The assessment signs in to Microsoft Graph through Microsoft's own application, **Microsoft Graph Command Line Tools**. It asks for 35 delegated read permissions, listed at the end of this guide. "Delegated" means the app can never read more than the signed-in account can.

An account that is not an administrator cannot approve these itself. Without this step the assessor sees a page titled "Need admin approval".

Choose one of two ways.

### Option A: approve for the assessment account only (recommended)

This is the narrowest approval. Run it once in PowerShell 7, signed in as a Global Administrator.

```powershell
# 1. Set the assessment account from step 1.
$assessmentAccount = 'copilot-assessment@contoso.onmicrosoft.com'

# 2. Install Microsoft's sign-in module when it is missing.
if (-not (Get-Module -ListAvailable Microsoft.Graph.Authentication)) {
    Install-Module Microsoft.Graph.Authentication -Scope CurrentUser
}

# 3. Sign in as a Global Administrator.
Connect-MgGraph -Scopes 'DelegatedPermissionGrant.ReadWrite.All', 'Application.Read.All', 'User.Read.All' -NoWelcome

# 4. The 35 read permissions.
$scopes = @(
    'AccessReview.Read.All', 'AgentIdentity.Read.All', 'AgentIdentityBlueprint.Read.All',
    'AgentIdentityBlueprintPrincipal.Read.All', 'Application.Read.All', 'AuditLog.Read.All',
    'DeviceManagementApps.Read.All', 'DeviceManagementConfiguration.Read.All',
    'DeviceManagementManagedDevices.Read.All', 'DeviceManagementRBAC.Read.All',
    'DeviceManagementServiceConfig.Read.All', 'Directory.Read.All', 'DirectoryRecommendations.Read.All',
    'EntitlementManagement.Read.All', 'IdentityRiskEvent.Read.All', 'IdentityRiskyAgent.Read.All',
    'IdentityRiskyServicePrincipal.Read.All', 'IdentityRiskyUser.Read.All', 'NetworkAccess.Read.All',
    'OnPremDirectorySynchronization.Read.All', 'OrgSettings-AppsAndServices.Read.All',
    'OrgSettings-Forms.Read.All', 'Policy.Read.All', 'Policy.Read.ConditionalAccess', 'Reports.Read.All',
    'ReportSettings.Read.All', 'RoleEligibilitySchedule.Read.Directory', 'RoleManagement.Read.All',
    'RoleManagementAlert.Read.Directory', 'SecurityEvents.Read.All', 'SecurityIdentitiesHealth.Read.All',
    'SecurityIdentitiesSensors.Read.All', 'SharePointTenantSettings.Read.All', 'ThreatHunting.Read.All',
    'UserAuthenticationMethod.Read.All'
) -join ' '

# 5. Approve them for that one account.
$tool  = (Invoke-MgGraphRequest -Uri "v1.0/servicePrincipals?`$filter=appId eq '14d82eec-204b-4c2f-b7e8-296a70dab67e'" -OutputType PSObject).value[0]
$graph = (Invoke-MgGraphRequest -Uri "v1.0/servicePrincipals?`$filter=appId eq '00000003-0000-0000-c000-000000000000'" -OutputType PSObject).value[0]
$user  = Invoke-MgGraphRequest -Uri "v1.0/users/$assessmentAccount" -OutputType PSObject
$current = (Invoke-MgGraphRequest -Uri "v1.0/oauth2PermissionGrants?`$filter=clientId eq '$($tool.id)' and principalId eq '$($user.id)'" -OutputType PSObject).value |
    Where-Object { $_.resourceId -eq $graph.id } | Select-Object -First 1

if ($current) {
    $all = @(($current.scope -split ' ') + ($scopes -split ' ') | Where-Object { $_ } | Select-Object -Unique) -join ' '
    Invoke-MgGraphRequest -Method PATCH -Uri "v1.0/oauth2PermissionGrants/$($current.id)" -Body @{ scope = $all }
} else {
    Invoke-MgGraphRequest -Method POST -Uri 'v1.0/oauth2PermissionGrants' -Body @{
        clientId = $tool.id; consentType = 'Principal'; principalId = $user.id; resourceId = $graph.id; scope = $scopes
    }
}
Disconnect-MgGraph | Out-Null
"Approved $(($scopes -split ' ').Count) read permissions for $assessmentAccount."
```

Things to know:

- The two long IDs in the command are Microsoft's own, the same in every tenant: `14d82eec-...` is Microsoft Graph Command Line Tools and `00000003-...` is Microsoft Graph.
- The approval takes effect at once, with no confirmation screen. It gives the account no right it does not already hold through its roles.
- If step 5 stops because the first lookup returns nothing, the sign-in app has not been used in your tenant yet. Sign in once with `Connect-MgGraph` as any user, then run the command again.

Microsoft's instructions for this method: [Grant admin consent for delegated permissions using Microsoft Graph PowerShell](https://learn.microsoft.com/entra/identity/enterprise-apps/grant-admin-consent#grant-admin-consent-for-delegated-permissions-using-microsoft-graph-powershell). This guide sets `consentType` to `Principal` (one user) where Microsoft's example uses `AllPrincipals` (every user).

*Proven: this method approved the 35 permissions for an assessment account in a test tenant, and that account then completed a run. In that run the list of permissions came from the assessment tool; the copy of the list written out above has not been run as shown.*

### Option B: approve for the whole organization

In the command above, change `consentType = 'Principal'` to `consentType = 'AllPrincipals'` and remove `principalId = $user.id;`. Every user in the tenant can then use Microsoft Graph Command Line Tools with these read permissions, each still limited to what their own roles allow.

*Not yet verified.*

---

## Step 3: Register the app for the SharePoint sign-in

SharePoint Online does not accept the sign-in app from step 2. The SharePoint checks sign in with PnP PowerShell, which needs an app registration in your own tenant.

Run this once in PowerShell 7.4 or later, and sign in as a Global Administrator when the window opens.

```powershell
if (-not (Get-Module -ListAvailable PnP.PowerShell)) {
    Install-Module PnP.PowerShell -Scope CurrentUser
}
Register-PnPEntraIDAppForInteractiveLogin -ApplicationName 'Copilot readiness assessment (SharePoint sign-in)' -Tenant contoso.onmicrosoft.com -SharePointDelegatePermissions 'AllSites.FullControl'
```

1. A sign-in window opens. Sign in as a Global Administrator.
2. The command waits about a minute, then a consent window opens. Read the permissions it lists and accept.
3. The command prints the **Application (client) ID**. Copy it; you send it back in step 5.

About the permission: `AllSites.FullControl` is delegated. The app can do only what the signed-in assessment account can do in SharePoint, and the assessment only reads.

PnP's instructions: [Register an Entra ID application to use with PnP PowerShell](https://pnp.github.io/powershell/articles/registerapplication.html).

*Proven: an app made this way worked for a different assessment tool in a test tenant, with an account that held SharePoint Administrator. It has not yet been run with this assessment. Not verified: whether the command adds permissions beyond the one named; check the consent window in point 2.*

---

## Step 4 (only if agreed): eligible Global Administrator for the assessor

Some projects agree that the assessor may hold an **eligible** Global Administrator assignment for a short, fixed time, so that a problem with steps 2 or 3 can be fixed when your administrators are away. Eligible means the role is not active: the assessor must activate it each time, with multifactor authentication and a written reason.

This step needs Microsoft Entra ID P2 or Microsoft Entra ID Governance licences, which Privileged Identity Management requires.

1. In the [Microsoft Entra admin center](https://entra.microsoft.com) go to **ID Governance > Privileged Identity Management > Microsoft Entra roles > Roles**.
2. Open **Global Administrator** and choose **Add assignments**.
3. Select the assessment account. On the **Setting** tab choose assignment type **Eligible**, clear "Permanently eligible", and set the start and end dates you agreed.
4. Choose **Assign**.

Check that you are told when the role is used:

1. On the same **Roles** page open **Global Administrator > Role settings > Edit**.
2. On the **Activation** tab, confirm that multifactor authentication and a justification are required on activation.
3. On the **Notification** tab, under the activation rows, confirm that the role activation alert is sent to the default recipients. Add any other address that should receive it.

Microsoft's instructions: [Assign Microsoft Entra roles in Privileged Identity Management](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-add-role-to-user), [Configure role settings](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-how-to-change-default-settings), [Email notifications in Privileged Identity Management](https://learn.microsoft.com/entra/id-governance/privileged-identity-management/pim-email-notifications).

*Not yet verified in a tenant by the authors of this guide; the click paths follow Microsoft's pages.*

---

## Step 5: Send these three values back

1. The sign-in name of the assessment account, for example `copilot-assessment@contoso.onmicrosoft.com`. Send the first password by a separate, secure route.
2. The **Application (client) ID** that step 3 printed.
3. Your SharePoint admin address, for example `https://contoso-admin.sharepoint.com`.

None of these is a secret by itself, but send the password separately and never by the same message.

---

## Step 6: Remove everything when the project ends

| What | Where |
|---|---|
| The approval from step 2 | Entra admin center > **Entra ID > Enterprise applications > Microsoft Graph Command Line Tools > Permissions > User consent**: revoke the entry for the assessment account |
| The app from step 3 | Entra admin center > **Entra ID > App registrations**: delete "Copilot readiness assessment (SharePoint sign-in)", then delete it under **Enterprise applications** if it is still listed |
| The eligible assignment from step 4 | It ends by itself on the end date. To end it sooner: **Privileged Identity Management > Microsoft Entra roles > Assignments > Eligible assignments > Remove** |
| The assessment account | Entra admin center > **Entra ID > Users**: delete the account, which also removes its role assignments |

*The click path for revoking the step 2 approval is not yet verified.*

---

## If something goes wrong

| What you see | What it means | What to do |
|---|---|---|
| "Need admin approval" when the assessor signs in | Step 2 is missing, or was done for a different account | Run step 2 again with the exact sign-in name |
| "Insufficient privileges" on the POST or PATCH line in step 2 | The account that ran it is not a Global Administrator, or its role is eligible and not activated | Activate the role, open a new PowerShell window, run again |
| `Register-PnPEntraIDAppForInteractiveLogin` is not recognized | PnP PowerShell is missing or PowerShell is older than 7.4 | Install PowerShell 7.4 or later, then run step 3 again |
| The assessor reports that the SharePoint checks could not run | The client ID is wrong, or the account's SharePoint Administrator role is not active | Check the ID from step 3 and the role from step 1 |

---

## The 35 Microsoft Graph permissions

All are delegated and read-only.

`AccessReview.Read.All`, `AgentIdentity.Read.All`, `AgentIdentityBlueprint.Read.All`, `AgentIdentityBlueprintPrincipal.Read.All`, `Application.Read.All`, `AuditLog.Read.All`, `DeviceManagementApps.Read.All`, `DeviceManagementConfiguration.Read.All`, `DeviceManagementManagedDevices.Read.All`, `DeviceManagementRBAC.Read.All`, `DeviceManagementServiceConfig.Read.All`, `Directory.Read.All`, `DirectoryRecommendations.Read.All`, `EntitlementManagement.Read.All`, `IdentityRiskEvent.Read.All`, `IdentityRiskyAgent.Read.All`, `IdentityRiskyServicePrincipal.Read.All`, `IdentityRiskyUser.Read.All`, `NetworkAccess.Read.All`, `OnPremDirectorySynchronization.Read.All`, `OrgSettings-AppsAndServices.Read.All`, `OrgSettings-Forms.Read.All`, `Policy.Read.All`, `Policy.Read.ConditionalAccess`, `Reports.Read.All`, `ReportSettings.Read.All`, `RoleEligibilitySchedule.Read.Directory`, `RoleManagement.Read.All`, `RoleManagementAlert.Read.Directory`, `SecurityEvents.Read.All`, `SecurityIdentitiesHealth.Read.All`, `SecurityIdentitiesSensors.Read.All`, `SharePointTenantSettings.Read.All`, `ThreatHunting.Read.All`, `UserAuthenticationMethod.Read.All`

The list is the one Maester asks for with its preview checks included (`Get-MtGraphScope -IncludePreview`, read 2026-12-22). A newer Maester may ask for a slightly different list; the assessor will tell you when it does.

What each permission allows: [Microsoft Graph permissions reference](https://learn.microsoft.com/graph/permissions-reference).
