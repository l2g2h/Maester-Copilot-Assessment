Sensitivity labels protect content that Copilot can reach, but most existing files were never labelled by hand. An auto-labelling policy finds sensitive content in SharePoint, OneDrive and Exchange and labels it without waiting for users.

Auto-labelling policies start in simulation, where they only report what they would label. This test passes when at least one policy is turned on (mode **Enable**). It needs a feature of the premium Information Protection plan.

#### Remediation action

1. In the [Microsoft Purview portal](https://purview.microsoft.com), open **Information Protection** > **Policies** > **Auto-labeling policies**.
2. Create a policy, or open one that is in simulation, review the simulation results, and turn the policy on.

#### Related links

- [Automatically apply a sensitivity label](https://learn.microsoft.com/purview/apply-sensitivity-label-automatically)

<!--- Results --->
%TestResult%
