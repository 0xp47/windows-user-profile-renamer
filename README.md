# Windows User Profile Renamer 🛠️

This repository provides a safe, step-by-step PowerShell-automated solution to rename a Windows user profile directory and its associated user account.

---

## The Problem
When you rename a Windows user account via the Control Panel or Settings, Windows renames the *display name* and the *login name*, but **it does not rename the user's profile folder** (e.g., `C:\Users\oldname` remains unchanged). 

Manually renaming this directory is highly risky because:
1. The folder is locked by active system processes while you are logged in.
2. Direct renaming breaks registry mappings, causing Windows to load a temporary profile instead.
3. Hardcoded paths inside applications (app data, settings) will break.

## The Solution
This toolkit automates the renaming process cleanly. It is composed of three scripts and a main control panel:
* **[control_panel.bat](file:///C:/Users/Public/windows-user-profile-renamer/control_panel.bat)**: The unified command-line control panel to manage the entire workflow.
* **[create_temp_admin.ps1](file:///C:/Users/Public/windows-user-profile-renamer/scripts/create_temp_admin.ps1)**: Provisions a temporary administrator account.
* **[rename_profile.ps1](file:///C:/Users/Public/windows-user-profile-renamer/scripts/rename_profile.ps1)**: Performs the profile directory rename, registry path update, and creates a directory junction for backward compatibility.
* **[remove_temp_admin.ps1](file:///C:/Users/Public/windows-user-profile-renamer/scripts/remove_temp_admin.ps1)**: Cleans up the temporary administrator account when finished.


---

## 📋 Prerequisites & Warnings

> [!IMPORTANT]
> **Files Shared Location**: Because you must log out of your current account and log into the `temp` account, the scripts **must** be stored in a shared directory that both accounts can access. 
> 
> Please copy/move the entire toolkit folder to:
> `C:\Users\Public\windows-user-profile-renamer`
> *(The toolkit has already been automatically prepared in this directory for you!)*

> [!WARNING]
> Renaming user profile directories modifies registry keys and system paths. **Ensure you back up any critical files before running the script.**

* **PowerShell Execution Policy**: You must allow running scripts. You can enable this temporarily by running:
  ```powershell
  Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
  ```
* **Administrator Privileges**: All scripts must be run as Administrator (the `control_panel.bat` script automatically requests admin privilege elevation).

---

## 🚀 Step-by-Step Guide

### Step 0: Clone the Repository and Copy to Public Directory (Crucial Setup)
Because Windows will sign you out of your current account to rename it, the scripts **must** be placed in a public directory that both your current account and the new temporary account can access.

1. Open PowerShell and clone the repository:
   ```powershell
   git clone https://github.com/0xp47/windows-user-profile-renamer.git
   ```
2. Copy the cloned folder into the Public folder:
   ```powershell
   Copy-Item -Path .\windows-user-profile-renamer -Destination C:\Users\Public\windows-user-profile-renamer -Recurse -Force
   ```
   *(Or manually copy the folder and paste it into `C:\Users\Public\` so that the path becomes `C:\Users\Public\windows-user-profile-renamer`)*


---

### Step 1: Create the Temporary Administrator Account
1. Open the shared folder: `C:\Users\Public\windows-user-profile-renamer`
2. Double-click **[control_panel.bat](file:///C:/Users/Public/windows-user-profile-renamer/control_panel.bat)**.
3. Select Option `1` (Create Temporary Admin).
4. This creates a temporary user named `temp` with the password `123456` and grants it administrative privileges.


---

### Step 2: Switch to the Temporary Account
1. Save your work and **Sign Out** of your current account (`0x3EF8`).
2. On the Windows sign-in screen, select the **temp** account.
3. Log in using the password: `123456`.
4. Wait for Windows to finish setting up the temporary desktop (this takes about a minute).

---

### Step 3: Run the Renamer Script
1. Once logged into the `temp` account, open File Explorer and go to:
   `C:\Users\Public\windows-user-profile-renamer`
2. Run **[control_panel.bat](file:///C:/Users/Public/windows-user-profile-renamer/control_panel.bat)**.
3. Select Option `2` (Run Profile Renamer).

#### What the script does:
* **Account Rename**: Renames the local user account from `0x3EF8` to `0xp47`.
* **Profile Folder Rename**: Renames `C:\Users\0x3EF8` to `C:\Users\0xp47`.
* **Registry Update**: Locates the Security Identifier (SID) of the account and updates the profile registry key path (`ProfileImagePath`) in `HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList`.
* **Junction Creation**: Creates a directory junction pointing `C:\Users\0x3EF8` to `C:\Users\0xp47`. This is critical: if any legacy applications have hardcoded paths to your old profile name, they will resolve seamlessly to the new location.

---

### Step 4: Log back in and Clean up
1. **Sign Out** of the `temp` account.
2. Sign in to your newly renamed account: **0xp47**.
3. Open the shared folder: `C:\Users\Public\windows-user-profile-renamer`
4. Run **[control_panel.bat](file:///C:/Users/Public/windows-user-profile-renamer/control_panel.bat)**.
5. Select Option `3` (Remove Temporary Admin).
   * This safely deletes the `temp` user account and completely removes its temporary profile directory and associated registry values.

## 🛠️ Script Customization
If you need to rename a different user account, open **[rename_profile.ps1](file:///C:/Users/Public/windows-user-profile-renamer/scripts/rename_profile.ps1)** and edit the following values at the top of the file:

```powershell
$oldName = "0x3EF8"  # The current username
$newName = "0xp47"   # The desired username
```

---

## 📁 Repository Structure
* **[control_panel.bat](file:///C:/Users/Public/windows-user-profile-renamer/control_panel.bat)**: Main interactive Control Panel CLI launcher.
* **scripts/**: Subfolder containing core PowerShell scripts.
  * **[rename_profile.ps1](file:///C:/Users/Public/windows-user-profile-renamer/scripts/rename_profile.ps1)**: Main renamer utility.
  * **[create_temp_admin.ps1](file:///C:/Users/Public/windows-user-profile-renamer/scripts/create_temp_admin.ps1)**: Tool to set up the temporary profile `temp` with password `123456`.
  * **[remove_temp_admin.ps1](file:///C:/Users/Public/windows-user-profile-renamer/scripts/remove_temp_admin.ps1)**: Script to remove the temporary admin and clean up folders.
* **[README.md](file:///C:/Users/Public/windows-user-profile-renamer/README.md)**: Documentation and step-by-step instructions.

