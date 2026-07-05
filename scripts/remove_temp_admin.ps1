# Windows Temporary Admin Account Remover
# Run this script as Administrator from your main (renamed) account.

$ErrorActionPreference = "Stop"

# Ensure script is run as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "This script must be run as Administrator. Please open PowerShell as Administrator and run the script again."
    Exit
}

$username = "temp"

Write-Host "=== Removing Temporary Administrator Account ===" -ForegroundColor Cyan

$userExists = Get-LocalUser -Name $username -ErrorAction SilentlyContinue
if ($userExists) {
    Write-Host "Deleting temporary user account '$username'..." -ForegroundColor Yellow
    Remove-LocalUser -Name $username
    Write-Host "User '$username' removed successfully." -ForegroundColor Green
    
    # Clean up the user profile folder if it was created
    $tempProfilePath = "C:\Users\$username"
    if (Test-Path $tempProfilePath) {
        Write-Host "Cleaning up profile directory '$tempProfilePath'..." -ForegroundColor Yellow
        try {
            # Safely remove profile via WMI to clean registry and files
            $tempProfile = Get-CimInstance -ClassName Win32_UserProfile | Where-Object { $_.LocalPath -eq $tempProfilePath }
            if ($tempProfile) {
                Remove-CimInstance -CimInstance $tempProfile
                Write-Host "Profile folder and registry entries removed cleanly." -ForegroundColor Green
            } else {
                Remove-Item -Path $tempProfilePath -Recurse -Force -ErrorAction SilentlyContinue
                Write-Host "Profile folder removed." -ForegroundColor Green
            }
        } catch {
            Write-Warning "Failed to delete profile folder automatically: $_`nYou can delete '$tempProfilePath' manually if needed."
        }
    }
} else {
    Write-Host "Temporary user account '$username' does not exist." -ForegroundColor Green
}

Write-Host "`nCleanup completed!" -ForegroundColor Green
