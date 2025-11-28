# Run this script as Administrator
# Right-click PowerShell -> Run as Administrator
# Then run: .\enable-docker.ps1

Write-Host "=== Enabling Hyper-V for Docker Desktop ===" -ForegroundColor Cyan

# Check if running as administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "Running as Administrator - OK" -ForegroundColor Green

# Enable Hyper-V
Write-Host "`nEnabling Hyper-V..." -ForegroundColor Yellow
try {
    Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All -NoRestart
    Write-Host "Hyper-V enabled successfully!" -ForegroundColor Green
} catch {
    Write-Host "Hyper-V may already be enabled or there was an error: $_" -ForegroundColor Yellow
}

# Enable Virtual Machine Platform (for WSL2)
Write-Host "`nEnabling Virtual Machine Platform..." -ForegroundColor Yellow
try {
    Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart
    Write-Host "Virtual Machine Platform enabled!" -ForegroundColor Green
} catch {
    Write-Host "Virtual Machine Platform may already be enabled: $_" -ForegroundColor Yellow
}

# Enable WSL
Write-Host "`nEnabling WSL..." -ForegroundColor Yellow
try {
    Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart
    Write-Host "WSL enabled!" -ForegroundColor Green
} catch {
    Write-Host "WSL may already be enabled: $_" -ForegroundColor Yellow
}

Write-Host "`n=== Setup Complete ===" -ForegroundColor Cyan
Write-Host "`nIMPORTANT: You must restart your computer for changes to take effect!" -ForegroundColor Red
Write-Host "`nAfter restart:" -ForegroundColor Yellow
Write-Host "1. Open Docker Desktop" -ForegroundColor White
Write-Host "2. Go to Settings -> General" -ForegroundColor White
Write-Host "3. Enable 'Use the WSL 2 based engine'" -ForegroundColor White
Write-Host "4. Click 'Apply & Restart'" -ForegroundColor White
Write-Host "5. Then run: docker-compose up --build" -ForegroundColor White

Write-Host "`nRestart now? (Y/N): " -ForegroundColor Yellow -NoNewline
$restart = Read-Host

if ($restart -eq 'Y' -or $restart -eq 'y') {
    Write-Host "Restarting in 10 seconds..." -ForegroundColor Red
    Start-Sleep -Seconds 10
    Restart-Computer -Force
} else {
    Write-Host "Please restart manually when ready." -ForegroundColor Yellow
}
