function Test-CopilotReadinessAiAdministratorAssigned {
    <#
    .SYNOPSIS
    The AI Administrator role is assigned, so Copilot is not managed with Global Administrator.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.5001',
        Title = 'The AI Administrator role is assigned to at least one person.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Administration',
        Area = 'Copilot administration and agents',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    try {
        if (-not (Test-CopilotReadinessService -Service 'Graph')) { return $false }

        $role = @(Invoke-MtGraphRequest -RelativeUri 'roleManagement/directory/roleDefinitions' -Filter "displayName eq 'AI Administrator'") | Select-Object -First 1
        if (-not $role) {
            Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason 'The AI Administrator role was not found in this tenant.'
            return $null
        }

        $assignments = @(Invoke-MtGraphRequest -RelativeUri 'roleManagement/directory/roleAssignments' -Filter "roleDefinitionId eq '$($role.id)'")
        $count = $assignments.Count

        if ($count -ge 1) {
            Add-MtTestResultDetail -Result "Well done. The AI Administrator role has $count active assignment(s)."
            return $true
        }

        # Active assignments only. Someone may hold the role as eligible through Privileged Identity Management.
        Add-MtTestResultDetail -Investigate -Result 'No one holds an active AI Administrator role assignment. This test reads active assignments only: check Privileged Identity Management for eligible assignments before treating this as a gap.'
        return $false
    }
    catch {
        Write-CopilotReadinessCouldNotRun -ErrorRecord $_
        return $false
    }
}
