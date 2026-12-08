Microsoft 365 Copilot answers with everything the signed-in user can reach, so a stolen password gives an attacker a fast way to search that content. A Conditional Access policy that requires multifactor authentication for all users is the first protection.

This pack does not check this itself. It runs Maester's own test **MT.1007** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run because a connection or a licence is missing, the result is **Investigate**, with the reason.

#### Remediation action

Create a Conditional Access policy that includes all users and all resources and requires multifactor authentication or an authentication strength, and turn it **On** (a report-only policy does not protect anyone). See the remediation steps of Maester's test MT.1007.

#### Related links

- [Require MFA for all users with Conditional Access](https://learn.microsoft.com/entra/identity/conditional-access/policy-all-users-mfa-strength)

<!--- Results --->
%TestResult%
