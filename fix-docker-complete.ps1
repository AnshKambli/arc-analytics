# Complete Docker Desktop Fix Script
# Run as Administrator: Right-click PowerShell -> Run as Administrator

Write-Host "=== Docker Desktop Complete Fix ===" -ForegroundColor Cyan
Write-Host ""

# Check admin rights
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "ERROR: Must run as Administrator!" -ForegroundColor Red
    Write-Host "Right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    pause
    exit 1
}

Write-Host "[OK] Running as Administrator" -ForegroundColor Green

# Step 1: Enable Containers feature
Write-Host "`n[1/4] Enabling Windows Containers..." -ForegroundColor Yellow
try {
    Enable-WindowsOptionalFeature -Online -FeatureName Containers -All -NoRestart
    Write-Host "[OK] Containers feature enabled" -ForegroundColor Green
} catch {
    Write-Host "[INFO] Containers may already be enabled: $_" -ForegroundColor Cyan
}

# Step 2: Enable Hyper-V
Write-Host "`n[2/4] Enabling Hyper-V..." -ForegroundColor Yellow
try {
    Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All -NoRestart
    Write-Host "[OK] Hyper-V enabled" -ForegroundColor Green
} catch {
    Write-Host "[INFO] Hyper-V may already be enabled: $_" -ForegroundColor Cyan
}

# Step 3: Enable Virtual Machine Platform
Write-Host "`n[3/4] Enabling Virtual Machine Platform..." -ForegroundColor Yellow
try {
    Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform -NoRestart
    Write-Host "[OK] Virtual Machine Platform enabled" -ForegroundColor Green
} catch {
    Write-Host "[INFO] Virtual Machine Platform may already be enabled: $_" -ForegroundColor Cyan
}

# Step 4: Enable WSL
Write-Host "`n[4/4] Enabling WSL..." -ForegroundColor Yellow
try {
    Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux -NoRestart
    Write-Host "[OK] WSL enabled" -ForegroundColor Green
} catch {
    Write-Host "[INFO] WSL may already be enabled: $_" -ForegroundColor Cyan
}

Write-Host "`n=== All Features Enabled ===" -ForegroundColor Green
Write-Host ""
Write-Host "IMPORTANT: Computer restart required!" -ForegroundColor Red
Write-Host ""
Write-Host "After restart:" -ForegroundColor Yellow
Write-Host "1. Open Docker Desktop" -ForegroundColor White
Write-Host "2. Wait for it to fully start (2-3 minutes)" -ForegroundColor White
Write-Host "3. Go to Settings -> General" -ForegroundColor White
Write-Host "4. Enable 'Use the WSL 2 based engine'" -ForegroundColor White
Write-Host "5. Click 'Apply & Restart'" -ForegroundColor White
Write-Host "6. Then run:" -ForegroundColor White
Write-Host "   cd C:\Users\admin\Downloads\Analytics\arc-analytics" -ForegroundColor Cyan
Write-Host "   docker-compose up --build -d" -ForegroundColor Cyan
Write-Host ""

$restart = Read-Host "Restart computer now? (Y/N)"

if ($restart -eq 'Y' -or $restart -eq 'y') {
    Write-Host "`nRestarting in 10 seconds..." -ForegroundColor Red
    Write-Host "Press Ctrl+C to cancel" -ForegroundColor Yellow
    Start-Sleep -Seconds 10
    Restart-Computer -Force
} else {
    Write-Host "`nPlease restart manually to apply changes." -ForegroundColor Yellow
    Write-Host "Run 'shutdown /r /t 0' to restart now" -ForegroundColor Cyan
}
