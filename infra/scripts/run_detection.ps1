#Requires -Modules Az.OperationalInsights

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $ResourceGroupName
)

# --- Find the Log Analytics Workspace in the Resource Group ---
Write-Host "Searching for Log Analytics Workspace in resource group '$ResourceGroupName'..."
$workspace = Get-AzOperationalInsightsWorkspace -ResourceGroupName $ResourceGroupName | Select-Object -First 1
if (-not $workspace) {
    Write-Error "Could not find a Log Analytics Workspace in '$ResourceGroupName'. Please ensure the full infrastructure is deployed."
    return
}
Write-Host "Found workspace: $($workspace.Name)" -ForegroundColor Green

# --- KQL Queries ---
$portScanQuery = @"
AzureNetworkAnalytics_CL
| where TimeGenerated > ago(30m)
| where FlowStatus_s == "Denied" and FlowType_s == "Inbound"
| summarize ScannedPortsCount = dcount(DestPort_d), DeniedFlows = count() by AttackerIP = SrcIP_s, TargetIP = DestIP_s, bin(TimeGenerated, 10m)
| where ScannedPortsCount > 15
| project TimeGenerated, AttackerIP, TargetIP, ScannedPortsCount, DeniedFlows
| order by ScannedPortsCount desc
"@

$maliciousIpQuery = @"
AzureNetworkAnalytics_CL
| where TimeGenerated > ago(30m)
| where isnotempty(MaliciousIP_s)
| project TimeGenerated, MaliciousIP_s, ThreatType_s, InternalIP = SrcIP_s, DestPort_d, FlowStatus_s, NSGList_s, NSGRule_s
"@

$dataExfilQuery = @"
AzureNetworkAnalytics_CL
| where TimeGenerated > ago(30m)
| where FlowType_s == "Outbound" and isnotempty(DestIP_s) and not(ipv4_is_private(DestIP_s))
| summarize TotalBytesSent = sum(FlowInterval_s * 8 * FlowBytes_d) by InternalHost = SrcIP_s, ExternalDestination = DestIP_s
| top 10 by TotalBytesSent
| where TotalBytesSent > 400000 
"@

# --- Run Detection and Display Results ---
Write-Host "`n--- Running Detection Queries ---" -ForegroundColor Yellow
Write-Host "NOTE: It can take 5-15 minutes for attack simulation data to appear in logs."

# Detection 1: Port Scan
Write-Host "`n[1] Checking for Port Scans..."
$portScanResults = Invoke-AzOperationalInsightsQuery -WorkspaceId $workspace.CustomerId -Query $portScanQuery
if ($portScanResults.Results.Count -gt 0) {
    Write-Host "  [!] DETECTED POTENTIAL PORT SCAN:" -ForegroundColor Red
    $portScanResults.Results | Format-Table
} else {
    Write-Host "  [-] No port scan activity detected." -ForegroundColor Green
}

# Detection 2: Malicious IP Communication
Write-Host "`n[2] Checking for Communication with Known Malicious IPs..."
$maliciousIpResults = Invoke-AzOperationalInsightsQuery -WorkspaceId $workspace.CustomerId -Query $maliciousIpQuery
if ($maliciousIpResults.Results.Count -gt 0) {
    Write-Host "  [!] DETECTED COMMUNICATION WITH MALICIOUS IP:" -ForegroundColor Red
    $maliciousIpResults.Results | Format-Table
} else {
    Write-Host "  [-] No malicious IP communication detected." -ForegroundColor Green
}

# Detection 3: Data Exfiltration
Write-Host "`n[3] Checking for Potential Data Exfiltration..."
$dataExfilResults = Invoke-AzOperationalInsightsQuery -WorkspaceId $workspace.CustomerId -Query $dataExfilQuery
if ($dataExfilResults.Results.Count -gt 0) {
    Write-Host "  [!] DETECTED POTENTIAL DATA EXFILTRATION:" -ForegroundColor Red
    $dataExfilResults.Results | Format-Table
} else {
    Write-Host "  [-] No unusual outbound data flows detected." -ForegroundColor Green
}

Write-Host "`n--- Detection Complete ---"

