Microsoft lists a mailbox hosted in Exchange Online among the requirements for Microsoft 365 Copilot. A user whose mailbox is still on an Exchange server on-premises gets a reduced experience: Copilot cannot ground on their mail and calendar in the same way.

This test compares the enabled users who hold a Copilot licence with the mailboxes in Exchange Online, by sign-in name. A user without a match gives an **Investigate** result, because the cause can be a mailbox on-premises, a missing Exchange licence, or a sign-in name that differs from the mailbox's.

#### Remediation action

1. For each user listed, check where the mailbox is in the [Exchange admin center](https://admin.exchange.microsoft.com).
2. Migrate on-premises mailboxes to Exchange Online, or assign an Exchange Online licence, before the user relies on Copilot.

#### Related links

- [Microsoft 365 Copilot requirements: mailbox](https://learn.microsoft.com/microsoft-365/copilot/microsoft-365-copilot-requirements#mailbox-requirements)

<!--- Results --->
%TestResult%
