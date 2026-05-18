#!/usr/bin/env bash
# PreToolUse hook for Bash — blocks destructive git operations.
# Claude should never force-push, reset hard, or rewrite published history.

input=$(cat)
command=$(echo "$input" | grep -oP '"command"\s*:\s*"\K[^"]*' | head -1)

# Block git push --force / -f / --force-with-lease / --force-if-includes
if echo "$command" | grep -qiP 'git\s+push\s+.*(-f\b|--force\b|--force-with-lease\b|--force-if-includes\b)'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Force push is blocked. Use regular git push. If force push is truly needed, ask the user to run it manually."}}
EOF
    exit 0
fi

# Block git reset --hard
if echo "$command" | grep -qiP 'git\s+reset\s+.*--hard\b'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"git reset --hard is blocked — it discards uncommitted changes. Use git stash or git checkout -- <file> instead."}}
EOF
    exit 0
fi

# Block git clean -f (force-delete untracked files)
if echo "$command" | grep -qiP 'git\s+clean\s+.*-[a-zA-Z]*f'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"git clean -f is blocked — it permanently deletes untracked files. Ask the user to run it manually."}}
EOF
    exit 0
fi

# Block git checkout --force / -f
if echo "$command" | grep -qiP 'git\s+checkout\s+(-f|--force)\b'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"git checkout --force is blocked — it discards local changes. Run git stash first, then checkout."}}
EOF
    exit 0
fi

# Block git branch -D (force delete)
if echo "$command" | grep -qiP 'git\s+branch\s+.*-D\b'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"git branch -D (force delete) is blocked. Use git branch -d for safe deletion, or ask the user to force-delete manually."}}
EOF
    exit 0
fi

# Block rebase against remote branches
if echo "$command" | grep -qiP 'git\s+rebase\s+.*(origin|upstream)\b'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Rebasing against remote branches is blocked to prevent history rewrites. Ask the user before rebasing."}}
EOF
    exit 0
fi

# Block git commit --amend
if echo "$command" | grep -qiP 'git\s+commit\s+.*--amend\b'; then
    cat <<'EOF'
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"git commit --amend is blocked — it rewrites commit history. Create a new commit instead, or ask the user to amend manually."}}
EOF
    exit 0
fi

exit 0
