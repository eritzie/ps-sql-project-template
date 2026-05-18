#!/usr/bin/env bash
# PreToolUse hook for Bash — runs quality checks when git commit is detected.
# Inspects staged files for common problems before allowing the commit.

input=$(cat)
command=$(echo "$input" | grep -oP '"command"\s*:\s*"\K[^"]*' | head -1)

# Only act on git commit commands
if ! echo "$command" | grep -qiP '^git\s+commit\b'; then
    exit 0
fi

errors=""

# --- SQL file checks ---
staged_sql=$(git diff --cached --name-only 2>/dev/null | grep -iE '\.(sql)$')
if [[ -n "$staged_sql" ]]; then
    while IFS= read -r sqlfile; do
        [[ -f "$sqlfile" ]] || continue
        # Detect SELECT * in newly added lines
        hits=$(git diff --cached -- "$sqlfile" | grep '^+' | grep -v '^+++' | grep -iP 'SELECT\s+\*')
        if [[ -n "$hits" ]]; then
            errors+="SELECT * found in $sqlfile — list columns explicitly\n"
        fi
    done <<< "$staged_sql"
fi

# --- PowerShell file checks ---
staged_ps=$(git diff --cached --name-only 2>/dev/null | grep -iE '\.(ps1|psm1|psd1)$')
if [[ -n "$staged_ps" ]]; then
    while IFS= read -r psfile; do
        [[ -f "$psfile" ]] || continue
        # Detect possible hardcoded credentials in new lines
        cred_hits=$(git diff --cached -- "$psfile" | grep '^+' | grep -v '^+++' \
            | grep -iP '(password|passwd|pwd)\s*=\s*["'"'"'][^"'"'"']{2,}')
        if [[ -n "$cred_hits" ]]; then
            errors+="Possible hardcoded credential in $psfile — use Get-Credential or Credential Manager\n"
        fi
    done <<< "$staged_ps"
fi

if [[ -n "$errors" ]]; then
    escaped=$(printf '%s' "$errors" | jq -Rs .)
    jq -n --argjson msg "$escaped" '{
        hookSpecificOutput: {
            hookEventName: "PreToolUse",
            permissionDecision: "deny",
            permissionDecisionReason: ("Pre-commit checks failed:\n" + $msg + "\nFix these issues before committing.")
        }
    }'
    exit 0
fi

exit 0
