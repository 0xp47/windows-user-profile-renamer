# Windows User Profile Rename Script
# Run this script as Administrator from a temporary administrator account.

# Stop on error
$ErrorActionPreference = "Stop"

# Ensure script is run as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "This script must be run as Administrator. Please open PowerShell as Administrator and run the script again."
    Exit
}

$oldName = "0x3EF8"
$newName = "0xp47"
$oldPath = "C:\Users\$oldName"
$newPath = "C:\Users\$newName"

Write-Host "=== Windows User Profile Rename Tool ===" -ForegroundColor Cyan

# 1. Rename the Local User Account (if not already renamed)
Write-Host "Step 1: Checking user account name..." -ForegroundColor Yellow
$userExists = Get-LocalUser -Name $oldName -ErrorAction SilentlyContinue
if ($userExists) {
    Write-Host "Renaming local account '$oldName' to '$newName'..." -ForegroundColor Cyan
    Rename-LocalUser -Name $oldName -NewName $newName
    Write-Host "Local account renamed successfully." -ForegroundColor Green
} else {
    $renamedUserExists = Get-LocalUser -Name $newName -ErrorAction SilentlyContinue
    if ($renamedUserExists) {
        Write-Host "Account is already named '$newName'." -ForegroundColor Green
    } else {
        Write-Error "Neither account '$oldName' nor '$newName' could be found."
        Exit
    }
}

# Find the SID for the renamed user account
$objUser = New-Object System.Security.Principal.NTAccount($newName)
$sid = $objUser.Translate([System.Security.Principal.SecurityIdentifier]).Value
Write-Host "User SID identified: $sid" -ForegroundColor Cyan

# 2. Rename the Profile Directory
Write-Host "Step 2: Renaming user profile directory..." -ForegroundColor Yellow
if (Test-Path $oldPath) {
    Write-Host "Renaming directory '$oldPath' to '$newPath'..." -ForegroundColor Cyan
    # Check if there are locked files (meaning the user is still logged in)
    try {
        Rename-Item -Path $oldPath -NewName $newName -ErrorAction Stop
        Write-Host "Profile folder renamed successfully." -ForegroundColor Green
    } catch {
        Write-Error "Failed to rename folder. The user '$oldName' / '$newName' is likely still logged in or files are in use. Please sign out of that account completely before running this script."
        Exit
    }
} else {
    if (Test-Path $newPath) {
        Write-Host "Profile folder is already named '$newName'." -ForegroundColor Green
    } else {
        Write-Error "Profile directory '$oldPath' does not exist."
        Exit
    }
}

# 3. Update the Registry ProfileImagePath
Write-Host "Step 3: Updating Registry ProfileImagePath..." -ForegroundColor Yellow
$registryPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\$sid"
if (Test-Path $registryPath) {
    $currentVal = (Get-ItemProperty -Path $registryPath -Name "ProfileImagePath").ProfileImagePath
    if ($currentVal -eq $oldPath) {
        Set-ItemProperty -Path $registryPath -Name "ProfileImagePath" -Value $newPath
        Write-Host "Registry updated: ProfileImagePath set to '$newPath'." -ForegroundColor Green
    } elseif ($currentVal -eq $newPath) {
        Write-Host "Registry is already pointing to '$newPath'." -ForegroundColor Green
    } else {
        Write-Warning "Registry ProfileImagePath is currently '$currentVal'. Updating to '$newPath'..."
        Set-ItemProperty -Path $registryPath -Name "ProfileImagePath" -Value $newPath
        Write-Host "Registry updated successfully." -ForegroundColor Green
    }
} else {
    Write-Error "Registry key for SID $sid not found at $registryPath."
    Exit
}

# 4. Create Directory Junction to prevent breaking app paths
Write-Host "Step 4: Creating a directory junction for backward compatibility..." -ForegroundColor Yellow
if (-not (Test-Path $oldPath)) {
    # Create junction C:\Users\0x3EF8 -> C:\Users\0xp47
    New-Item -ItemType Junction -Path $oldPath -Target $newPath | Out-Null
    Write-Host "Directory junction created: '$oldPath' -> '$newPath'" -ForegroundColor Green
} else {
    Write-Host "Junction or folder at '$oldPath' already exists." -ForegroundColor Cyan
}

Write-Host "`nProfile renaming completed successfully! You can now log back into '$newName'." -ForegroundColor Green
