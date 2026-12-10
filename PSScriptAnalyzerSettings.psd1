# Rules for the PowerShell style check that runs on every pull request (.github/workflows/validate-pack.yml).
# Errors and warnings fail the check; information-level rules are not run.
@{
    Severity     = @('Error', 'Warning')
    ExcludeRules = @(
        # The run scripts are meant to be watched: their progress lines are written to the screen on purpose.
        'PSAvoidUsingWriteHost'
    )
}
