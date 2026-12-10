Copilot in Word, Excel and PowerPoint for the web needs third-party cookies, and so does the Safe Links check that Copilot Chat makes before it opens a link. Organisations that block third-party cookies by browser policy find that Copilot does not work in the web apps, or that links in answers do not open.

This is a manual check. It always gives an **Investigate** result with the places to look, because this pack cannot read these settings. It carries the tag `Manual`; run with `-ExcludeTag Manual` to leave manual checks out.

#### Remediation action

1. In the browser policy for managed devices, allow third-party cookies for the Microsoft 365 web apps.
2. Add `[*.]safelinks.protection.outlook.com` to the `CookiesAllowedForUrls` policy in Microsoft Edge and Google Chrome.

#### Related links

- [Microsoft Copilot requirements: browser and cookie requirements](https://learn.microsoft.com/copilot/plan/microsoft-copilot-requirements#browser-and-cookie-requirements)

<!--- Results --->
%TestResult%
