# Exporting the reports the assessment reads

Seventeen checks of the Microsoft 365 Copilot readiness assessment read a file that a person exports from a Microsoft admin center, because the data cannot be read during a run. This page lists each export: where to click, the role it needs, how long it takes, and which checks use it.

Who does this: the assessor, signed in with the assessment account, or an administrator of the organization who sends the files to the assessor.

## Before you start

- **Make one folder** for the exports, for example `C:\CopilotAssessment\Evidence`. Save every file there. File names do not matter; the assessment recognizes each file by its columns.
- **Keep the folder out of any Git repository.** The exports hold user names, site names and addresses.
- **Start with export 1.** It is the only one that can take days.
- A missing export does not stop a run. The checks that need it are shown as needing review, and you can run again when the file is there.

## The exports at a glance

| # | Export | Role | Wait | Checks |
| --- | --- | --- | --- | --- |
| 1 | Site permissions across your organization: SharePoint, and OneDrive (two files) | SharePoint Administrator | First report: hours, up to five days | 4001, 4002, 4004 (SharePoint); 4005, 4007 (OneDrive) |
| 2 | Sites and files shared via special SharePoint groups ("Everyone" and "Everyone except external users") | SharePoint Administrator and SharePoint Advanced Management Administrator | Needs export 1 to be finished first | 4003, 4006 |
| 3 | Microsoft Copilot readiness report | Reports Reader or Global Reader | None; data is up to 72 hours old | 1003, 1004, 3001, 3002 |
| 4 | Microsoft Copilot usage report | Reports Reader or Global Reader | None; data is up to 48 hours old | 1002, 6001, 6003, 6004 |
| 5 | Copilot Chat usage report | Reports Reader or Global Reader | None | 6005 |
| 6 | Microsoft 365 Apps inventory | Office Apps Administrator (Global Reader can open the admin center) | None if inventory is already set up | 3003 |

The check numbers are the last part of the ID, so 4001 is `MP.COPILOT.4001`.

## 1. Site permissions across your organization

Needs a license in the tenant: SharePoint Advanced Management, or Microsoft 365 Copilot. Microsoft states that a tenant with Microsoft 365 E5 only can open Data access governance but gets no snapshot reports, so this export is not available there.

1. Open the SharePoint admin center and go to **Reports** > **Data access governance**.
2. Select **Site permissions across your organization**.
3. If no report is listed, select **Create report**. The page says the report covers SharePoint sites and OneDrive accounts, holds data from up to 48 hours before it was generated, and can be run once every 30 days. This adds a report to the tenant's SharePoint admin center and changes nothing else.
4. Wait until the report shows as ready. Microsoft states that the first report can take up to five days.
5. Open each report and select **Download**. Save both .csv files in the folder.

A report can be created again every 30 days. An older finished report can still be downloaded and used; the assessment shows the report's date.

## 2. Sites and files shared via special SharePoint groups

This is a **snapshot report**, on the same page as export 1 and marked "New" there. Do not confuse it with the activity report named **Shared with 'Everyone except external users'** lower on the page: that one covers only the last 28 days, asks you to enable data collection, and is not read by the assessment.

Needs the same license as export 1, the SharePoint Advanced Management Administrator role (a Global Administrator assigns it; the SharePoint Administrator role alone is not enough), and export 1 finished at least once.

1. SharePoint admin center > **Reports** > **Data access governance**.
2. Under **Snapshot reports**, at **Sites and files shared via special SharePoint groups**, select **View reports**.
3. Create the report and select **Download** when it is ready.
4. A download that arrives as a ZIP file: unpack it and save the .csv files in the folder.

## The activity reports are not needed

The two **Activity reports** on that page (**Sharing links**, and **Shared with 'Everyone except external users'**) show what was shared in the last 28 days. Opening one offers **Enable data collection**. The assessment reads neither, so leave them off unless the organization wants them for its own monitoring; enabling collection is a change to the tenant.

## 3. Microsoft Copilot readiness report

1. Microsoft 365 admin center > **Reports** > **Usage**.
2. Under **Reports**, select **Microsoft Copilot**, then **Copilot**.
3. On the **Readiness** tab, select **Export**. Save the .csv file in the folder.

## 4. Microsoft Copilot usage report

1. On the same page, select the **Usage** tab.
2. Select **Export**. Save the .csv file in the folder.

## 5. Copilot Chat usage report

1. Microsoft 365 admin center > **Reports** > **Usage** > **Copilot Chat**.
2. Select **Export**. Save the .csv file in the folder.

## 6. Microsoft 365 Apps inventory

1. Open the Microsoft 365 Apps admin center at https://config.office.com and go to **Inventory**.
2. If inventory has never been set up, the page offers a one-step setup. **That turns a feature on in the tenant, so agree it with the organization first.** Devices then register over the following hours and days; an export made straight after setup is nearly empty.
3. Select **Show all devices**, then **Export**. Save the .csv file in the folder.

## Check this before exports 3 to 5: concealed names

Microsoft 365 can hide user, group and site names in its usage reports. With names hidden, the readiness and usage exports hold no real user names, and the checks that work per user cannot match users to licenses.

- Where: Microsoft 365 admin center > **Settings** > **Org settings** > **Services** > **Reports**, the option "Display concealed user, group, and site names in all reports".
- Showing names is a change to the organization's tenant and needs a Global Administrator. Ask the organization before changing it, and set it back afterward if they want.
- Not tested: how each per-user check behaves with concealed names.

## Run the assessment with the folder

```powershell
.\Maester-Copilot-Assessment\Invoke-CopilotReadinessAssessment.ps1 -EvidencePath 'C:\CopilotAssessment\Evidence'
```

Step 4 of the run prints the folder and how many .csv files it holds. Without `-EvidencePath`, the run looks for a folder named `Evidence` in the folder you run from.

## What has and has not been verified

- The click paths for exports 3 and 4, the roles for export 6, and the license, role and timing rules for exports 1 and 2 were checked against Microsoft Learn on 2026-12-31 (links below).
- Reports Reader and Global Reader for exports 3 to 5 are from Microsoft's "Before you begin" list for usage reports. One Microsoft article names the AI Administrator role for the Copilot reports.
- The names on the Data access governance page (Snapshot reports, Activity reports, View reports, Create report, Enable data collection) are from screenshots of a live tenant on 2026-12-31. The steps inside export 2 after View reports were not seen.
- No export from a tenant with Copilot licenses has been run through the assessment yet; the checks were tested with made-up sample files.

## Microsoft's documentation

- [Microsoft 365 admin center usage reports: before you begin (roles)](https://learn.microsoft.com/microsoft-365/admin/activity-reports/activity-reports#before-you-begin)
- [Microsoft Copilot readiness report](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-readiness)
- [Microsoft Copilot usage report](https://learn.microsoft.com/microsoft-365/admin/activity-reports/microsoft-365-copilot-usage)
- [Data access governance reports for SharePoint and OneDrive sites](https://learn.microsoft.com/sharepoint/data-access-governance-reports)
- [Site permissions for your organization report](https://learn.microsoft.com/sharepoint/data-access-governance-site-permissions-report)
- [Item-level permission details for "Everyone except external users" and "Everyone"](https://learn.microsoft.com/sharepoint/data-access-governance-detailed-eeeu-everyone-permissions-report)
- [Prerequisites for SharePoint Advanced Management](https://learn.microsoft.com/sharepoint/sharepoint-advanced-management-prerequisites)
- [Inventory in the Microsoft 365 Apps admin center](https://learn.microsoft.com/microsoft-365-apps/admin-center/inventory)
