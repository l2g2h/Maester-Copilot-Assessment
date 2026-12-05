Legacy authentication protocols cannot do multifactor authentication, so they bypass the MFA policy that protects the content Copilot can reach.

This pack does not check this itself. It runs Maester's own test **CISA.MS.AAD.1.1** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run, for example because a licence or connection is missing, this test is skipped with the same reason.

#### Remediation action

Create a Conditional Access policy that blocks legacy authentication clients for all users and turn it **On**. See the remediation steps of Maester's test CISA.MS.AAD.1.1.

#### Related links

- [Block legacy authentication with Conditional Access](https://learn.microsoft.com/entra/identity/conditional-access/policy-block-legacy-authentication)

<!--- Results --->
%TestResult%
