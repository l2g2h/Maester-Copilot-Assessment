Guests and third-party apps are two ways content leaves the tenant. This looks at three tenant settings: what guests can read in the directory, who may invite guests, and whether users may consent to apps on their own.

This pack does not check this itself. It runs Maester's own tests **CISA.MS.AAD.8.1** and **CISA.MS.AAD.8.2** and **CISA.MS.AAD.5.2** and shows their results here, so the Copilot readiness results are complete in one place. When none of them can run because a connection or a licence is missing, the result is **Investigate**, with the reasons; when only some can run, a pass on those is shown as **Investigate** too, because part of the check is missing.

#### Remediation action

In the Microsoft Entra admin center, restrict guest user access and guest invitations under **External Identities** > **External collaboration settings**, and set user consent to **Do not allow user consent** under **Enterprise applications** > **Consent and permissions**. See the remediation steps of the three Maester tests named above.

#### Related links

- [Configure external collaboration settings](https://learn.microsoft.com/entra/external-id/external-collaboration-settings-configure)
- [Configure how users consent to applications](https://learn.microsoft.com/entra/identity/enterprise-apps/configure-user-consent)

<!--- Results --->
%TestResult%
