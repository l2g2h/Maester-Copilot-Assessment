Copilot in the Microsoft 365 desktop apps needs an update channel that receives it. The Microsoft 365 Apps admin center keeps an inventory of devices with the channel each one is on. This test measures the share of devices in that inventory on Current Channel or Monthly Enterprise Channel, the two channels Microsoft's Copilot readiness report counts as eligible, and lists every channel found with its number of devices and whether Microsoft names it as eligible. Preview channels, such as Current Channel (Preview), are listed and marked as not named as eligible by Microsoft; they are not counted. Microsoft changes which channels receive Copilot from time to time, so the result links to Microsoft's page and gives the date this test was last checked against it. Graded in three bands: **Passed** at 95% or more (parameter `PassMinimumPercent`), **Investigate** from 80% (`InvestigateMinimumPercent`), **Failed** below that. The marks are this pack's conventions, not Microsoft limits.

It is a second view beside MP.COPILOT.3001, which counts licensed users from the readiness report. This one counts devices and covers only devices the inventory knows. Since July 2026 Microsoft gives devices on Semi-Annual Enterprise Channel the Monthly Enterprise Channel updates, and states that some tools may still show them as Semi-Annual Enterprise Channel; such devices are counted here as not eligible, so read the channel table before acting.

This test reads a file exported from a Microsoft admin center. Put the export in the evidence folder (`Evidence` in the folder you run from, or the folder given with `-EvidencePath`); the file is recognised by its column headings, so its name does not matter. Without the file the result is **Investigate**, with the steps to export it. It carries the tag `Evidence`.

Export: **Microsoft 365 Apps admin center** (https://config.office.com) > **Inventory** > **Show all devices** > **Export**.

#### Remediation action

Move the devices on other channels to Current Channel or Monthly Enterprise Channel, with the Microsoft 365 Apps admin center, Intune or Group Policy.

#### Related links

- [Microsoft 365 Apps inventory](https://learn.microsoft.com/microsoft-365-apps/admin-center/inventory)
- [Change the Microsoft 365 Apps update channel for Copilot](https://learn.microsoft.com/microsoft-365-apps/updates/change-channel-for-copilot)
- [Semi-Annual Enterprise Channel and Monthly Enterprise Channel unification](https://learn.microsoft.com/microsoft-365-apps/updates/unified-update-channels)
- [Microsoft 365 Copilot readiness report](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness)

<!--- Results --->
%TestResult%
