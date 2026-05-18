#!/usr/bin/env pwsh
# PreToolUse hook — validates PowerShell style before Edit|Write saves a .ps1/.psm1/.psd1 file.
# Requires PSScriptAnalyzer. If not installed, warns and allows the save.

$inputJson = $input | ConvertFrom-Json

$filePath = $inputJson.tool_input.file_path
if (-not $filePath -or $filePath -notmatch '\.(ps1|psm1|psd1)$') {
    exit 0
}

if (-not (Get-Command -Name Invoke-ScriptAnalyzer -ErrorAction SilentlyContinue)) {
    @{
        hookSpecificOutput = @{
            hookEventName    = 'PreToolUse'
            additionalContext = 'PSScriptAnalyzer not installed — style checks skipped. Run: Install-Module PSScriptAnalyzer -Scope CurrentUser'
        }
    } | ConvertTo-Json -Compress
    exit 0
}

$newContent = $inputJson.tool_input.new_string ?? $inputJson.tool_input.content
if (-not $newContent) {
    exit 0
}

$tmp = [System.IO.Path]::GetTempFileName() + '.ps1'
Set-Content -Path $tmp -Value $newContent -Encoding UTF8

try {
    $results = Invoke-ScriptAnalyzer -Path $tmp -Severity @('Error', 'Warning') -ErrorAction SilentlyContinue

    $blockedRules = @(
        'PSAvoidUsingInvokeExpression',
        'PSAvoidUsingPlainTextForPassword',
        'PSAvoidUsingConvertToSecureStringWithPlainText',
        'PSUseApprovedVerbs',
        'PSAvoidGlobalVars',
        'PSAvoidUsingCmdletAliases'
    )

    $errors   = $results | Where-Object Severity -eq 'Error'
    $warnings = $results | Where-Object { $_.Severity -eq 'Warning' -and $_.RuleName -in $blockedRules }

    if ($errors -or $warnings) {
        $lines = ($errors + $warnings) | ForEach-Object {
            "  [$($_.Severity)] $($_.RuleName) line $($_.Line): $($_.Message)"
        }
        $report = $lines -join "`n"

        @{
            hookSpecificOutput = @{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = "PSScriptAnalyzer violations in $filePath — fix before saving:`n$report"
            }
        } | ConvertTo-Json -Compress
        exit 0
    }
}
finally {
    Remove-Item $tmp -ErrorAction SilentlyContinue
}

exit 0
