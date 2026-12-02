
# RustDesk automatic server key updater

$RustDeskExe = Join-Path $PSScriptRoot "rustdesk.exe"
$ConfigDir = "$env:APPDATA\RustDesk\config"
$ConfigFile = Join-Path $ConfigDir "RustDesk2.toml"

# PUT YOUR NEW SERVER PUBLIC KEY HERE
$NewKey = "bmWkIBTz91XiG8HtcLR8dNCEDT1M8HHY7m0RLQpQ0wI="

# Check executable
if (!(Test-Path $RustDeskExe)) {
    Write-Host "RustDesk executable not found!"
    exit 1
}

# Stop RustDesk before changing configuration
Get-Process rustdesk -ErrorAction SilentlyContinue |
    Stop-Process -Force

# Wait for process to close
Start-Sleep -Seconds 2

# Check configuration
if (Test-Path $ConfigFile) {

    # Backup configuration
    Copy-Item $ConfigFile "$ConfigFile.backup" -Force

    $Content = Get-Content $ConfigFile -Raw

    # Replace existing key
    if ($Content -match "(?m)^key\s*=") {
        $Content = [regex]::Replace(
            $Content,
            "(?m)^key\s*=.*$",
            "key = '$NewKey'"
        )
    }
    else {
        $Content += "`r`n[options]`r`nkey = '$NewKey'`r`n"
    }

    Set-Content -Path $ConfigFile -Value $Content -Encoding UTF8

    Write-Host "RustDesk server key updated."
}
else {
    Write-Host "RustDesk configuration not found."
    exit 1
}

# Start RustDesk
Start-Process -FilePath $RustDeskExe
