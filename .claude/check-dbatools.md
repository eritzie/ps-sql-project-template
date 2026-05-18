# dbatools Version Check

Before running any script that uses dbatools, verify the installed version meets
the project minimum.

## Minimum Required Version

**2.1.0** or later

## Check Installed Version

```powershell
Import-Module dbatools
(Get-Module dbatools).Version
```

## Install / Update

```powershell
# Install for current user
Install-Module -Name dbatools -Scope CurrentUser -Force

# Update existing installation
Update-Module -Name dbatools
```

## Common Issues

| Symptom | Cause | Fix |
|---------|-------|-----|
| `Connect-DbaInstance` hangs | Named Pipes not enabled | Enable in SQL Server Configuration Manager |
| `Access denied` errors | Insufficient SQL login | Add Windows auth or check SQL login permissions |
| Old function names (e.g. `Get-SqlDatabase`) | Pre-1.0 dbatools API | Update to 2.x — API changed significantly |
| `Could not load file or assembly` | Mixed PS 5.1 / PS 7 modules | Run in one PowerShell version, clear module cache |

## Verify After Import

```powershell
# Quick sanity check
Test-DbaConnection -SqlInstance localhost
```
