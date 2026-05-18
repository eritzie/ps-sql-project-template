# PS/SQL Project

Mixed PowerShell and SQL Server Data Tools (SSDT) project.

## Environment

- **Shell:** PowerShell 7+ (pwsh) required
- **SQL Tools:** dbatools 2.x, SSMS, sqlpackage
- **SQL Targets:** See CLAUDE.local.md for instance list
- **Build:** SSDT (.sqlproj) — `dotnet build` or MSBuild

## PowerShell Standards

See `.claude/rules/powershell.md` for full rules.

- Approved verbs only (`Get-Verb` to verify)
- `[CmdletBinding()]` on all non-trivial scripts
- `$ErrorActionPreference = 'Stop'` at script top
- No positional parameters in production code
- Use dbatools for all SQL Server operations (see `.claude/check-dbatools.md`)

## T-SQL Standards

See `.claude/rules/sql.md` for full rules.

- Always qualify objects with schema: `dbo.TableName`
- No `SELECT *` — list columns explicitly
- Every DML needs a `WHERE` clause unless intentionally full-table (comment why)
- Wrap multi-statement DML in explicit transactions
- UPPER-CASE T-SQL keywords; lower-case or PascalCase identifiers

## Output Preferences

- PowerShell: return structured objects, not formatted text
- SQL: return result sets, not PRINT statements
- Errors: throw terminating errors — never `Write-Warning` and continue
- Progress: `Write-Progress` (PS) or `RAISERROR` with `NOWAIT` (SQL) for long operations

## Git Workflow

See `.claude/rules/git.md` for commit and branch standards.
