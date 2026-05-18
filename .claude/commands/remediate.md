# /remediate

Generate remediation artifacts for security or compliance findings.
Run after `/security-auditor` or after receiving findings from an external review.
Paste the findings table when prompted.

## PowerShell Remediation Scripts

For each PowerShell finding:

1. Identify the affected file and line number
2. Generate a corrected code snippet
3. Produce a patch script that backs up the original before applying the fix:

```powershell
$backup = "$file.$(Get-Date -Format 'yyyyMMddHHmmss').bak"
Copy-Item $file $backup
(Get-Content $file) -replace '<old-pattern>', '<new-pattern>' | Set-Content $file
Write-Output "Fixed $file (backup: $backup)"
```

Output path: `docs/remediations/<finding-id>.ps1`

## CAP Document Generation

For findings that require a formal Corrective Action Plan (CAP), generate a
structured markdown document:

Output path: `docs/cap/CAP-<YYYY-MM-DD>-<finding-id>.md`

Template:

```markdown
# Corrective Action Plan

**Finding ID:** <id>
**Date:** <YYYY-MM-DD>
**Severity:** <Critical|High|Medium|Low>
**System:** <system name or component>

## Finding Description

<describe the vulnerability or compliance gap>

## Root Cause

<root cause analysis — what allowed this to exist>

## Corrective Action

1. <step>
2. <step>

## Verification Steps

- [ ] <how to confirm the fix is effective>
- [ ] <regression test or re-scan>

## Target Completion Date

<date>

## Owner

<name or team>
```

## Output Summary

List all generated files with a one-line description of each fix applied.
