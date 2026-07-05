# Windows Temporary Admin Account Creator
# Run this script as Administrator to create a temporary account.

$ErrorActionPreference = "Stop"

# Ensure script is run as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "This script must be run as Administrator. Please open PowerShell as Administrator and run the script again."
    Exit
}

$username = "temp"
$passwordText = "123456"
$password = ConvertTo-SecureString $passwordText -AsPlainText -Force

Write-Host "=== Creating Temporary Administrator Account ===" -ForegroundColor Cyan

# Check if user already exists
$userExists = Get-LocalUser -Name $username -ErrorAction SilentlyContinue
if (-not $userExists) {
    Write-Host "Creating user '$username'..." -ForegroundColor Cyan
    New-LocalUser -Name $username -Password $password -Description "Temporary Administrator account for renaming user profiles" -PasswordNeverExpires $true
    Write-Host "User '$username' created successfully." -ForegroundColor Green
} else {
    Write-Host "User '$username' already exists. Updating password..." -ForegroundColor Yellow
    Set-LocalUser -Name $username -Password $password
    Write-Host "Password updated." -ForegroundColor Green
}

# Find local Administrators group name using well-known SID S-1-5-32-544
Write-Host "Locating local Administrators group..." -ForegroundColor Cyan
$adminGroup = Get-LocalGroup | Where-Object { $_.SID -eq "S-1-5-32-544" }
if (-not $adminGroup) {
    # Fallback to English default name if SID check fails for some reason
    $adminGroupName = "Administrators"
} else {
    $adminGroupName = $adminGroup.Name
}

# Add user to Administrators group
Write-Host "Adding '$username' to group '$adminGroupName'..." -ForegroundColor Cyan
Add-LocalGroupMember -Group $adminGroupName -Member $username -ErrorAction SilentlyContinue
Write-Host "User '$username' is now a member of '$adminGroupName'." -ForegroundColor Green

Write-Host "`nTemporary account setup complete!" -ForegroundColor Green
Write-Host "--------------------------------------------------------" -ForegroundColor White
Write-Host "Next Steps to Rename User Profile:" -ForegroundColor Yellow
Write-Host "1. Sign out of your current account." -ForegroundColor Cyan
Write-Host "2. Log into the '$username' account using password '$passwordText'." -ForegroundColor Cyan
Write-Host "3. Once logged into '$username', open PowerShell as Administrator." -ForegroundColor Cyan
Write-Host "4. Run 'rename_profile.ps1' from this directory." -ForegroundColor Cyan
Write-Host "--------------------------------------------------------" -ForegroundColor White
