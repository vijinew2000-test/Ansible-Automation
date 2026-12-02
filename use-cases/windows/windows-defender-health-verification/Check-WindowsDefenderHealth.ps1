$ErrorActionPreference = "Stop"

try {
    $service = Get-Service -Name "WinDefend" -ErrorAction SilentlyContinue

    if (-not $service) {
        Write-Output "NOT_INSTALLED: WinDefend service was not found."
        exit 0
    }

    Write-Output "Defender service: $($service.Status)"

    $status = Get-MpComputerStatus -ErrorAction Stop
    $result = "NEEDS_ATTENTION"

    if (
        $service.Status -eq "Running" -and
        $status.AntivirusEnabled -eq $true -and
        $status.RealTimeProtectionEnabled -eq $true
    ) {
        $result = "HEALTHY"
    }

    [PSCustomObject]@{
        ComputerName              = $env:COMPUTERNAME
        Result                    = $result
        ServiceStatus             = $service.Status.ToString()
        RunningMode               = $status.AMRunningMode
        AntivirusEnabled          = $status.AntivirusEnabled
        RealTimeProtectionEnabled = $status.RealTimeProtectionEnabled
        SignatureVersion          = $status.AntivirusSignatureVersion
        SignatureLastUpdated      = $status.AntivirusSignatureLastUpdated
    } | Format-List

    exit 0
}
catch {
    Write-Error "CHECK_FAILED: $($_.Exception.Message)"
    exit 1
}
