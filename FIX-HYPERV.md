# 🐳 Docker Desktop Fix - Hyper-V Not Enabled

## Problem
Docker Desktop shows: **"Hyper-V is disabled. Enable Hyper-V, restart your machine, and then start Docker Desktop"**

## ✅ AUTOMATED FIX (Recommended)

### Step 1: Run the Fix Script as Administrator

1. **Open PowerShell as Administrator:**
   - Press `Windows + X`
   - Click "Windows PowerShell (Admin)" or "Terminal (Admin)"

2. **Navigate to the project:**
   ```powershell
   cd C:\Users\admin\Downloads\Analytics\arc-analytics
   ```

3. **Allow script execution (one-time):**
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

4. **Run the fix script:**
   ```powershell
   .\enable-docker.ps1
   ```

5. **Restart your computer when prompted**

### Step 2: After Restart

1. **Open Docker Desktop**
2. **Go to Settings (gear icon) -> General**
3. **Enable:** ✅ "Use the WSL 2 based engine"
4. **Click "Apply & Restart"**
5. **Wait for Docker to fully start**

### Step 3: Deploy Your Application

```powershell
cd C:\Users\admin\Downloads\Analytics\arc-analytics
docker-compose up --build -d
```

---

## 🔧 MANUAL FIX (If Script Doesn't Work)

### Option A: Enable Hyper-V via Windows Features

1. Press `Windows + R`
2. Type: `optionalfeatures`
3. Press Enter
4. Check these boxes:
   - ✅ Hyper-V
   - ✅ Virtual Machine Platform
   - ✅ Windows Subsystem for Linux
5. Click OK
6. Restart computer

### Option B: Enable via PowerShell (Admin)

```powershell
# Run each command in PowerShell as Administrator

# Enable Hyper-V
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All

# Enable Virtual Machine Platform
Enable-WindowsOptionalFeature -Online -FeatureName VirtualMachinePlatform

# Enable WSL
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux

# Restart
Restart-Computer
```

### Option C: Enable via Command Prompt (Admin)

```cmd
REM Run Command Prompt as Administrator

DISM /Online /Enable-Feature /All /FeatureName:Microsoft-Hyper-V
DISM /Online /Enable-Feature /All /FeatureName:VirtualMachinePlatform
DISM /Online /Enable-Feature /All /FeatureName:Microsoft-Windows-Subsystem-Linux

shutdown /r /t 0
```

---

## 🚀 ALTERNATIVE: Use Local Deployment (No Docker Needed)

Your application is **already working** without Docker!

```powershell
cd C:\Users\admin\Downloads\Analytics\arc-analytics
node server.js
```

Then open: **http://localhost:3000/login.html**

**Login credentials:**
- CEO: `ceo` / `ceo123`
- CFO: `cfo` / `cfo123`
- VP2: `vp2` / `vp2123`
- Pravin: `pravin` / `pravin123`

---

## ❓ Troubleshooting

### "Hyper-V cannot be installed: A hypervisor is already running"
- You have another virtualization software (VMware, VirtualBox)
- Disable it or use WSL 2 backend instead

### "This host does not support Intel VT-x/AMD-V"
- Enable virtualization in BIOS:
  1. Restart computer
  2. Press F2/F10/Del during boot (depends on manufacturer)
  3. Find "Virtualization Technology" or "Intel VT-x" or "AMD-V"
  4. Enable it
  5. Save and exit

### Docker still won't start after restart
1. Open Docker Desktop
2. Settings -> Troubleshoot
3. Click "Reset to factory defaults"
4. Restart Docker Desktop

---

## 📋 Quick Reference

| Issue | Solution |
|-------|----------|
| Hyper-V disabled | Run `enable-docker.ps1` as admin |
| Need admin rights | Right-click PowerShell -> Run as Administrator |
| Script won't run | `Set-ExecutionPolicy RemoteSigned` |
| Don't want to use Docker | Use local: `node server.js` |
| Docker still broken | Use local deployment (works perfectly!) |

---

## ✅ Verification

After fixing, verify Docker works:

```powershell
docker --version
docker ps
docker-compose --version
```

All three commands should work without errors.

Then deploy:

```powershell
cd C:\Users\admin\Downloads\Analytics\arc-analytics
docker-compose up --build -d
docker-compose ps
```

You should see both `arc-analytics-app` and `arc-analytics-db` running.

---

## 🎯 Current Status

- ✅ Application code: Ready
- ✅ Database schema: Ready
- ✅ Docker files: Fixed and ready
- ✅ Local deployment: **WORKING NOW**
- ❌ Docker Desktop: Needs Hyper-V enabled
- 📝 Next step: Run `enable-docker.ps1` as admin

**The local version works perfectly - you can use it while fixing Docker!**
