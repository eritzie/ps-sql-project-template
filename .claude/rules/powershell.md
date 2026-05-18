# PowerShell Coding Standards

## Style

- 4-space indentation
- Verb-Noun naming for functions — verify with `Get-Verb`
- PascalCase for functions and parameters; camelCase for local variables
- Max line length: 120 characters
- Brace on same line as control statement

## Script Structure

```powershell
[CmdletBinding()]
param (
    [Parameter(Mandatory)]
    [string] $ServerInstance,

    [Parameter()]
    [string] $Database = 'master'
)

$ErrorActionPreference = 'Stop'
```

- Always use `[CmdletBinding()]` on non-trivial scripts
- Always declare `$ErrorActionPreference = 'Stop'` at script top
- Mark mandatory parameters with `[Parameter(Mandatory)]`
- Never use positional parameters in production code

## Error Handling

- `try/catch/finally` for operations that can fail
- `throw` (not `Write-Error`) for unrecoverable errors
- Never swallow exceptions with empty `catch` blocks
- Log context before re-throwing:

```powershell
catch {
    Write-Error "Failed to connect to $ServerInstance: $_"
    throw
}
```

## dbatools Usage

- Use dbatools for all SQL Server operations — not raw SMO, SQLCMD, or Invoke-Sqlcmd
- Prefer pipeline-friendly commands:

```powershell
Get-DbaDatabase -SqlInstance $ServerInstance | Where-Object Name -eq $Database
```

- Verify dbatools version before critical operations (see `.claude/check-dbatools.md`)
- Prefer `-EnableException` to surface errors instead of swallowing them

## Output

- Return objects, not formatted text
- Use `[PSCustomObject]` for structured output
- Never use `Write-Host` in modules or functions — use `Write-Verbose`
- Use `Write-Progress` for loops processing 10+ items

## Security

- Never hardcode credentials — use `Get-Credential` or Windows Credential Manager
- No plaintext passwords in param blocks or variable assignments
- Validate all user input at system boundaries (file paths, server names, SQL fragments)
- Avoid `Invoke-Expression` and string-based script execution
