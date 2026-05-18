# /security-auditor

Perform a security audit of the current project. Review all PowerShell scripts
and T-SQL files for security vulnerabilities and report findings.

## PowerShell Checks

- Hardcoded credentials: `password =`, `$pwd =`, `$pass =`, etc.
- `Invoke-Expression` or `iex` usage
- `ConvertTo-SecureString -AsPlainText -Force` with inline string literals
- Unvalidated user input passed to SQL queries or OS commands (injection risk)
- `Write-Host` output that could expose sensitive data
- Missing `[CmdletBinding()]` on scripts accepting pipeline input
- `$Global:` variable mutations in modules
- Unparameterized string concatenation passed to `Invoke-Sqlcmd`

## T-SQL Checks

- Dynamic SQL built by string concatenation (SQL injection risk)
- `EXECUTE` or `sp_executesql` with unparameterized `@statement`
- `OPENROWSET` or `OPENDATASOURCE` calls (potential data exfiltration)
- `xp_cmdshell` usage
- `SELECT *` in stored procedures or views
- Missing `WITH ENCRYPTION` on procedures that contain sensitive business logic
- Linked server queries referencing production systems
- References to `sa` or built-in admin accounts in application code

## Output Format

Report findings as a markdown table:

| File | Line | Severity | Finding | Recommendation |
|------|------|----------|---------|----------------|

Severity: **Critical** · **High** · **Medium** · **Low**

After the table:
1. Summary count by severity
2. Top 3 highest-priority items to fix first, with specific remediation steps
