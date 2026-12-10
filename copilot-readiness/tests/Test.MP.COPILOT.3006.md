Microsoft supports the Microsoft Copilot app on Windows 11, version 22H2 or later. A device on Windows 10, or on an older Windows 11 release, cannot run the app, whatever licence its user holds.

This check reads the Windows devices that Intune manages and looks at the version each one reports.

- **Which devices are graded:** the devices whose primary user holds a Microsoft 365 Copilot licence. When no licensed user has a Windows device in Intune, for example before any licence is bought, every Windows device is graded instead, and the result says so.
- **The whole fleet is always shown** as a table of device counts per Windows build, for information.
- **Marks:** passed when 95% or more of the graded devices are on a supported version, failed below 80%, Investigate in between. These are this pack's conventions, not Microsoft limits; change them for a run with the `PassMinimumPercent` and `InvestigateMinimumPercent` parameters.
- **Device names are not written to the result**, only counts.

The check needs Microsoft Graph with the `DeviceManagementManagedDevices.Read.All` permission, which Maester's own sign-in already asks for. A tenant without Intune, or an account that may not read Intune devices, gives **Investigate** (could not run). A tenant where Intune manages no Windows device gives **Skipped**. Devices that Intune does not manage are not seen.

#### Remediation action

1. In the [Intune admin center](https://intune.microsoft.com/), open **Devices** > **Windows** and filter by OS version to list the devices below Windows 11, version 22H2.
2. Upgrade the devices that can run a supported version, starting with the devices of people who hold a Copilot licence. Replace or exclude the ones that cannot.

#### Related links

- [Microsoft Copilot requirements: operating system requirements](https://learn.microsoft.com/copilot/plan/microsoft-copilot-requirements#operating-system-requirements)
- [managedDevice resource type](https://learn.microsoft.com/graph/api/resources/intune-devices-manageddevice)

<!--- Results --->
%TestResult%
