#!/usr/bin/env bash
# PreToolUse hook for Bash — blocks dangerous SQL and PowerShell operations.

input=$(cat)
command=$(echo "$input" | grep -oP '"command"\s*:\s*"\K[^"]*' | head -1)

# Block SELECT * inside Invoke-Sqlcmd queries
if echo "$command" | grep -qiP 'Invoke-Sqlcmd.*SELECT\s+\*'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"SELECT * is prohibited. Specify column names explicitly in your SQL query."}}
EOF
    exit 0
fi

# Block Invoke-Sqlcmd against production instances (names containing prod/prd/live)
if echo "$command" | grep -qiP 'Invoke-Sqlcmd\s+'; then
    instance=$(echo "$command" | grep -oiP '(?i)(?<=-ServerInstance\s)["\x27]?[a-zA-Z0-9\-\.\\]+' | head -1 | tr -d "'\"")
    if [[ -n "$instance" ]] && echo "$instance" | grep -qiP '(prod|prd|live)'; then
        cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Invoke-Sqlcmd against production instances is blocked. Use a dev/test instance or ask the user to run this manually."}}
EOF
        exit 0
    fi
fi

# Block DROP TABLE / DROP DATABASE / DROP SCHEMA
if echo "$command" | grep -qiP '\bDROP\s+(TABLE|DATABASE|SCHEMA)\b'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"DROP TABLE/DATABASE/SCHEMA is blocked. If intentional, ask the user to run it manually."}}
EOF
    exit 0
fi

# Block TRUNCATE TABLE
if echo "$command" | grep -qiP '\bTRUNCATE\s+TABLE\b'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"TRUNCATE TABLE is blocked. If intentional, ask the user to run it manually."}}
EOF
    exit 0
fi

exit 0
