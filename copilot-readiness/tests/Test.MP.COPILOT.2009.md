Microsoft Entra ID Protection flags a user as at risk when it sees signs that the account may be compromised, such as leaked credentials. A compromised account with a Microsoft 365 Copilot licence gives an attacker a quick way to search and summarise everything that user can reach.

This test compares the users who hold a Copilot licence with the users whose risk state is **at risk**. It needs Microsoft Entra ID P2 and the Graph permission `IdentityRiskyUser.Read.All`; without them it is skipped.

Without Microsoft Graph connected the result is **Investigate** (could not run). Without a Microsoft Entra ID P2 licence in the tenant, or with no Copilot licence holder yet, the result is also **Investigate**, with the kind of licence gap explained, so the row stays open.

#### Remediation action

1. In the [Microsoft Entra admin center](https://entra.microsoft.com), open **ID Protection** > **Risky users** and investigate each user listed.
2. Remediate the risk (for example a secure password change) or dismiss it when it is a false positive.
3. Consider a risk-based Conditional Access policy so that a risky user must remediate before signing in.

#### Related links

- [Investigate risk with Microsoft Entra ID Protection](https://learn.microsoft.com/entra/id-protection/howto-identity-protection-investigate-risk)
- [riskyUser resource type](https://learn.microsoft.com/graph/api/resources/riskyuser)

<!--- Results --->
%TestResult%
