Copilot talks to Microsoft's service over WebSocket connections. A proxy, firewall or secure web gateway that blocks or breaks those connections stops Copilot for the people behind it, whatever their licence. Microsoft publishes a connectivity test that checks HTTP connectivity, the WebSocket connection and latency for Copilot.

This is a manual check. It always gives an **Investigate** result with the places to look, because this pack cannot read these settings. It carries the tag `Manual`; run with `-ExcludeTag Manual` to leave manual checks out.

#### Remediation action

1. Run Microsoft's [connectivity test for Copilot](https://connectivity.m365.cloud.microsoft/copilot) from each network.
2. Where it reports a blocked WebSocket connection, allow WebSocket (WSS) traffic to `*.cloud.microsoft` and `*.office.com`, with the wildcards, on the proxy or firewall.

#### Related links

- [Microsoft Copilot requirements: network requirements](https://learn.microsoft.com/copilot/plan/microsoft-copilot-requirements#network-requirements)
- [Microsoft 365 network connectivity test tool](https://learn.microsoft.com/microsoft-365/enterprise/office-365-network-mac-perf-onboarding-tool)

<!--- Results --->
%TestResult%
