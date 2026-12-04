A policy that requires multifactor authentication only helps when users have registered a method. This looks at the users themselves: who is capable of MFA and who is not.

This pack does not check this itself. It runs Maester's own test **CIS.M365.5.2.3.4** and shows that test's result here, so the Copilot readiness results are complete in one place. When it cannot run, for example because a licence or connection is missing, this test is skipped with the same reason.

#### Remediation action

Ask the users listed to register an authentication method, or run a registration campaign. See the remediation steps of Maester's test CIS.M365.5.2.3.4.

#### Related links

- [Authentication methods activity: user registration details](https://learn.microsoft.com/entra/identity/authentication/howto-authentication-methods-activity)

<!--- Results --->
%TestResult%
