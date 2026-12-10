function Test-CopilotReadinessInsiderRiskForAi {
    <#
    .SYNOPSIS
    An Insider Risk Management policy for risky AI use is enabled. Runs Maester's test MT.1174.
    #>
    [MaesterTest(
        Id = 'MP.COPILOT.4024',
        Title = 'An Insider Risk Management policy covers risky use of AI.',
        Product = 'Microsoft 365 Copilot',
        Feature = 'Insider Risk Management',
        Area = 'Data security and governance',
        ResourceType = 'Tenant',
        Severity = 'Medium',
        Service = 'None'
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    # Maester already checks this. MT.1174 skips only when it could not read the policies: the
    # Get-InsiderRiskPolicy command is missing (no licence, or the account holds no Insider Risk Management
    # role), the account is not authorised, or the read failed. Each of those is "could not run".
    return Invoke-CopilotReadinessBuiltInTest -Id 'MT.1174' -SkipMeansCouldNotRun
}
