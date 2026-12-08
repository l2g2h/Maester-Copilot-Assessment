function Write-CopilotReadinessLicenceMissing {
    <#
    .SYNOPSIS
    Records an Investigate result for a test that had nothing to work on because a licence is not in the tenant.

    .DESCRIPTION
    This pack's rule: a licence gap is an open item for a person, with an explanation of which kind it is.

      Copilot   No Microsoft 365 Copilot licence is bought or assigned yet. Expected before a rollout;
                the test has nothing to measure until licences exist.
      Security  A licence for a protection the test reads (Microsoft Entra ID P2, for example) is
                missing. The data does not exist in this tenant; the organisation may want the
                protection for its Copilot users.

    The test then returns $false.

    .PARAMETER Kind
    Copilot or Security.

    .PARAMETER Detail
    One sentence saying what exactly is missing and what this test would have measured.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('Copilot', 'Security')]
        [string] $Kind,

        [Parameter(Mandatory)]
        [string] $Detail
    )

    if ($Kind -eq 'Copilot') {
        $text = "To verify: nothing to assess yet, no Microsoft 365 Copilot licence. $Detail`n`n"
        $text += "This is expected before Copilot is bought or assigned. Run the assessment again once licences are assigned; until then this row stays open so it is not mistaken for a pass."
    }
    else {
        $text = "To verify: this test could not run, a licence is missing. $Detail`n`n"
        $text += "The data this test reads does not exist without that licence. Decide whether the organisation wants this protection for the people who will use Copilot; if not, record that decision and treat this row as accepted."
    }
    Add-MtTestResultDetail -Investigate -Result $text
}
