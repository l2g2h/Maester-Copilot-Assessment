# Setting up access for the Microsoft 365 Copilot readiness assessment

This guide is for the administrator of the tenant that is being assessed. It takes about 30 minutes and can be done without a meeting. All examples use the made-up company Contoso; replace the names with your own.

**What the assessment does.** It reads settings and reports: licensing, identity, SharePoint and OneDrive sharing, Microsoft Purview, and Copilot administration. It changes nothing in the tenant.

**What you set up.**

| Step | What | Who can do it | Needed? |
|---|---|---|---|
| 1 | An assessment account with read-only roles | Global Administrator or Privileged Role Administrator | Yes |
| 2 | Approval of the read permissions for Microsoft's sign-in app | Global Administrator | Yes |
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

The Microsoft Entra admin center has no screen for this. Microsoft Graph Command Line Tools is Microsoft's own application, so the portal offers no way to pick permissions for it, and its "Grant admin consent" button does not cover these 35. The approval is recorded with the command below.

### Option A: approve for the assessment account only (recommended)

This is the narrowest approval: it covers the one account you name and nobody else.

1. Open a **new** PowerShell window. Windows PowerShell 5.1 (built into Windows) and PowerShell 7 both work. Use a plain PowerShell window, not PowerShell ISE.
2. Copy the whole block below and change the account on the first line to the assessment account from step 1.
3. Paste the whole block and press Enter.
4. A sign-in window opens. Sign in as a **Global Administrator**, not as the assessment account. If your Global Administrator role is eligible through Privileged Identity Management, activate it first.
5. If a "Permissions requested" page appears, leave "Consent on behalf of your organization" **unticked** and choose **Accept**. That page is only for your own administrator sign-in.

```powershell
$assessmentAccount = 'copilot-assessment@contoso.onmicrosoft.com';
$action = 'Approve';
$keepSignedIn = $false;
$ErrorActionPreference = 'Stop';
Write-Host "Action: $action for $assessmentAccount" -ForegroundColor Cyan;
Write-Host 'Step 1 of 4: checking for the Microsoft Graph sign-in module' -ForegroundColor Cyan;
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12;
if (-not (Get-Module -ListAvailable -Name Microsoft.Graph.Authentication)) { Write-Host '  Not installed. Installing for the current user (a minute or two)...'; Install-Module -Name Microsoft.Graph.Authentication -Scope CurrentUser -Force -AllowClobber; };
Import-Module Microsoft.Graph.Authentication;
try { Set-MgGraphOption -DisableLoginByWAM $true; } catch { try { Set-MgGraphOption -EnableLoginByWAM $false; } catch { Write-Host '  (could not change the sign-in method; continuing)'; }; };
$need = @('DelegatedPermissionGrant.ReadWrite.All','Application.Read.All','User.Read.All');
$ctx = Get-MgContext;
if ($ctx -and -not ($need | Where-Object { $ctx.Scopes -notcontains $_ })) { Write-Host "Step 2 of 4: already signed in as $($ctx.Account)" -ForegroundColor Cyan; } else { Write-Host 'Step 2 of 4: a browser sign-in opens. Sign in as a Global Administrator.' -ForegroundColor Cyan; try { Connect-MgGraph -Scopes $need -NoWelcome; } catch { Write-Host "  SIGN-IN FAILED: $($_.Exception.Message)" -ForegroundColor Red; }; };
$scopeList = @(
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
);
if (-not (Get-MgContext)) { Write-Host 'NOT SIGNED IN. Nothing was changed. Close this window, open a new one and try again.' -ForegroundColor Red; } else { try {
  Write-Host "  Signed in as $((Get-MgContext).Account)";
  Write-Host 'Step 3 of 4: looking up the application and the account' -ForegroundColor Cyan;
  $tool = (Invoke-MgGraphRequest -Method GET -Uri "v1.0/servicePrincipals?`$filter=appId eq '14d82eec-204b-4c2f-b7e8-296a70dab67e'" -OutputType PSObject).value | Select-Object -First 1;
  $graph = (Invoke-MgGraphRequest -Method GET -Uri "v1.0/servicePrincipals?`$filter=appId eq '00000003-0000-0000-c000-000000000000'" -OutputType PSObject).value | Select-Object -First 1;
  $user = Invoke-MgGraphRequest -Method GET -Uri "v1.0/users/$($assessmentAccount)?`$select=id,userPrincipalName" -OutputType PSObject;
  if (-not $tool) { throw 'Microsoft Graph Command Line Tools was not found in this tenant.'; };
  Write-Host "  Account: $($user.userPrincipalName)";
  $grants = @((Invoke-MgGraphRequest -Method GET -Uri "v1.0/oauth2PermissionGrants?`$filter=clientId eq '$($tool.id)'" -OutputType PSObject).value | Where-Object { $_.resourceId -eq $graph.id });
  $existing = $grants | Where-Object { $_.principalId -eq $user.id } | Select-Object -First 1;
  $tenantWide = $grants | Where-Object { $_.consentType -eq 'AllPrincipals' } | Select-Object -First 1;
  $have = @(); if ($existing -and $existing.scope) { $have = @($existing.scope -split ' ' | Where-Object { $_ }); };
  $haveAll = @(); if ($tenantWide -and $tenantWide.scope) { $haveAll = @($tenantWide.scope -split ' ' | Where-Object { $_ }); };
  $before = @($scopeList | Where-Object { $have -contains $_ }).Count;
  $beforeAll = @($scopeList | Where-Object { $haveAll -contains $_ }).Count;
  Write-Host "  BEFORE: this account has $before of $($scopeList.Count); whole-organization approval covers $beforeAll of $($scopeList.Count)";
  Write-Host "Step 4 of 4: $action" -ForegroundColor Cyan;
  if ($action -eq 'Check') { $missing = @($scopeList | Where-Object { ($have + $haveAll) -notcontains $_ }); if ($missing.Count -eq 0) { Write-Host "CHECK: all $($scopeList.Count) read permissions are approved for $($user.userPrincipalName). Nothing was changed." -ForegroundColor Green; } else { Write-Host "CHECK: $($missing.Count) of $($scopeList.Count) are NOT approved for $($user.userPrincipalName). Nothing was changed." -ForegroundColor Yellow; }; }
  elseif ($action -eq 'Remove') { if (-not $existing) { Write-Host 'REMOVE: this account has no approval recorded. Nothing was changed.' -ForegroundColor Yellow; } else { $keep = @($have | Where-Object { $scopeList -notcontains $_ }); if ($keep.Count -eq 0) { Invoke-MgGraphRequest -Method DELETE -Uri "v1.0/oauth2PermissionGrants/$($existing.id)" | Out-Null; } else { Invoke-MgGraphRequest -Method PATCH -Uri "v1.0/oauth2PermissionGrants/$($existing.id)" -Body @{ scope = ($keep -join ' ') } | Out-Null; }; Write-Host "DONE. Removed the approval for $($user.userPrincipalName)" -ForegroundColor Green; }; if ($tenantWide) { Write-Host '  Note: a whole-organization approval also exists and was left alone.' -ForegroundColor Yellow; }; }
  elseif ($action -eq 'Approve') { if ($existing) { $all = (@($have) + $scopeList | Select-Object -Unique) -join ' '; Invoke-MgGraphRequest -Method PATCH -Uri "v1.0/oauth2PermissionGrants/$($existing.id)" -Body @{ scope = $all } | Out-Null; } else { Invoke-MgGraphRequest -Method POST -Uri 'v1.0/oauth2PermissionGrants' -Body @{ clientId = $tool.id; consentType = 'Principal'; principalId = $user.id; resourceId = $graph.id; scope = ($scopeList -join ' ') } | Out-Null; }; Write-Host "DONE. Approved $($scopeList.Count) read permissions for $($user.userPrincipalName) ($($scopeList.Count - $before) were new)" -ForegroundColor Green; }
  else { Write-Host "Unknown action '$action'. Use Approve, Check or Remove." -ForegroundColor Red; };
} catch { Write-Host "FAILED. Nothing further was changed: $($_.Exception.Message)" -ForegroundColor Red; } finally { if ($keepSignedIn) { Write-Host 'Still signed in. Run Disconnect-MgGraph when you have finished.'; } else { Disconnect-MgGraph | Out-Null; Write-Host 'Signed out.'; }; }; };
```

What you should see:

| Line on screen | Meaning |
|---|---|
| `Signed in as ...` | Your administrator sign-in worked |
| `BEFORE: this account has 0 of 35; whole-organization approval covers 0 of 35` | What was already approved before this run |
| `DONE. Approved 35 read permissions for ... (35 were new)` in green | The approval is recorded |
| `Signed out.` | Your administrator sign-in is closed again |
| Anything in red | It did not finish. Send the red text to the assessor |

The second line of the block, `$action`, chooses what the block does:

| `$action` | What it does |
|---|---|
| `'Approve'` | Records the approval. Safe to run again: permissions already there are kept |
| `'Check'` | Reports how many of the 35 are approved. Changes nothing |
| `'Remove'` | Takes the approval away again. Use it when the project ends (step 6) |

Set the third line to `$keepSignedIn = $true` to run the block several times with one sign-in; run `Disconnect-MgGraph` when you have finished.

Things to know:

- The two long IDs in the block are Microsoft's own, the same in every tenant: `14d82eec-...` is Microsoft Graph Command Line Tools and `00000003-...` is Microsoft Graph.
- The approval takes effect at once. It gives the account no right it does not already hold through its roles.
- Every command in the block ends with a semicolon on purpose. Some remote-control and chat tools drop the line breaks when you paste; the block still works then.
- When the Microsoft sign-in module is missing, the block installs it for the current user. That takes a minute or two with little on screen.
- After the sign-in, a browser tab may say it cannot reach `localhost`. Ignore it; the PowerShell window shows the real result.
- Do not add `-UseDeviceCode` to the sign-in. In the trial it failed on Windows PowerShell 5.1 with "An error occurred when writing to a listener".

Microsoft's instructions for this method: [Grant admin consent for delegated permissions using Microsoft Graph PowerShell](https://learn.microsoft.com/entra/identity/enterprise-apps/grant-admin-consent#grant-admin-consent-for-delegated-permissions-using-microsoft-graph-powershell). This guide sets `consentType` to `Principal` (one user) where Microsoft's example uses `AllPrincipals` (every user).

*Proven on 2026-12-23 in a test tenant, on Windows PowerShell 5.1, with the block exactly as shown: `Check` reported 35 of 35 for an account approved earlier; `Remove` cleared it; `Check` then reported 0 of 35; `Approve` recorded all 35 from nothing. Earlier the same day an account approved by this method completed an assessment run. Not yet verified: the block on PowerShell 7 (an earlier, shorter version of it ran there); a sign-in by a Privileged Role Administrator instead of a Global Administrator; an assessment run after the final `Approve`.*

### Option B: approve for the whole organization

In the `Approve` line near the end of the block, change `consentType = 'Principal'; principalId = $user.id;` to `consentType = 'AllPrincipals';`. Every user in the tenant can then use Microsoft Graph Command Line Tools with these read permissions, each still limited to what their own roles allow. The `Check` action counts a whole-organization approval in its BEFORE line; the `Remove` action leaves it alone.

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
| The approval from step 2 | Run the step 2 block again with `$action = 'Remove';`. To confirm, run it once more with `$action = 'Check';`: it should report 0 of 35 |
| The app from step 3 | Entra admin center > **Entra ID > App registrations**: delete "Copilot readiness assessment (SharePoint sign-in)", then delete it under **Enterprise applications** if it is still listed |
| The eligible assignment from step 4 | It ends by itself on the end date. To end it sooner: **Privileged Identity Management > Microsoft Entra roles > Assignments > Eligible assignments > Remove** |
| The assessment account | Entra admin center > **Entra ID > Users**: delete the account, which also removes its role assignments |

*Proven: the `Remove` action cleared the step 2 approval in a test tenant on 2026-12-23. The other rows are not yet verified.*

---

## If something goes wrong

| What you see | What it means | What to do |
|---|---|---|
| "Need admin approval" when the assessor signs in | Step 2 is missing, or was done for a different account | Run step 2 again with the exact sign-in name |
| "Need admin approval" at the sign-in **inside step 2** | You signed in as the assessment account, or as an account that is not an administrator | Close the window, open a new one, paste the block again and sign in as a Global Administrator |
| `FAILED ... Insufficient privileges` in step 2 | The account that signed in is not a Global Administrator, or its role is eligible and not activated | Activate the role, open a new PowerShell window, run again |
| `NOT SIGNED IN. Nothing was changed.` in step 2 | The sign-in was closed, timed out or failed | Open a new PowerShell window and paste the block again. Finish the sign-in without a long pause |
| The PowerShell window closes by itself at the sign-in in step 2 | Seen once in the trial; the cause is not known | Open a new PowerShell window and paste the block again |
| Red "Unexpected token" errors as soon as you paste in step 2 | Only part of the block was copied, or an older copy without semicolons was used | Copy the whole block from this guide again, from its first line to its last |
| `FAILED` with a "not found" or "does not exist" message in step 2 | Most likely the account on the first line is misspelled or does not exist (not seen in the trial) | Correct the first line and paste again |
| `Register-PnPEntraIDAppForInteractiveLogin` is not recognized | PnP PowerShell is missing or PowerShell is older than 7.4 | Install PowerShell 7.4 or later, then run step 3 again |
| The assessor reports that the SharePoint checks could not run | The client ID is wrong, or the account's SharePoint Administrator role is not active | Check the ID from step 3 and the role from step 1 |

---

## The 35 Microsoft Graph permissions

All are delegated and read-only.

`AccessReview.Read.All`, `AgentIdentity.Read.All`, `AgentIdentityBlueprint.Read.All`, `AgentIdentityBlueprintPrincipal.Read.All`, `Application.Read.All`, `AuditLog.Read.All`, `DeviceManagementApps.Read.All`, `DeviceManagementConfiguration.Read.All`, `DeviceManagementManagedDevices.Read.All`, `DeviceManagementRBAC.Read.All`, `DeviceManagementServiceConfig.Read.All`, `Directory.Read.All`, `DirectoryRecommendations.Read.All`, `EntitlementManagement.Read.All`, `IdentityRiskEvent.Read.All`, `IdentityRiskyAgent.Read.All`, `IdentityRiskyServicePrincipal.Read.All`, `IdentityRiskyUser.Read.All`, `NetworkAccess.Read.All`, `OnPremDirectorySynchronization.Read.All`, `OrgSettings-AppsAndServices.Read.All`, `OrgSettings-Forms.Read.All`, `Policy.Read.All`, `Policy.Read.ConditionalAccess`, `Reports.Read.All`, `ReportSettings.Read.All`, `RoleEligibilitySchedule.Read.Directory`, `RoleManagement.Read.All`, `RoleManagementAlert.Read.Directory`, `SecurityEvents.Read.All`, `SecurityIdentitiesHealth.Read.All`, `SecurityIdentitiesSensors.Read.All`, `SharePointTenantSettings.Read.All`, `ThreatHunting.Read.All`, `UserAuthenticationMethod.Read.All`

The list is the one Maester asks for with its preview checks included (`Get-MtGraphScope -IncludePreview`, read 2026-12-22). A newer Maester may ask for a slightly different list; the assessor will tell you when it does.

What each permission allows: [Microsoft Graph permissions reference](https://learn.microsoft.com/graph/permissions-reference).
