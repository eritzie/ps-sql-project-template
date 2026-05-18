# Git Standards

## Commit Messages

Format: `<type>(<scope>): <subject>`

| Type | Use for |
|------|---------|
| `feat` | new feature or script |
| `fix` | bug fix |
| `refactor` | restructure without behavior change |
| `test` | add or update tests |
| `docs` | documentation only |
| `chore` | maintenance, dependency updates |
| `perf` | performance improvement |

Examples:
```
feat(audit): add SOX compliance check for linked servers
fix(pre-commit): correct SELECT * detection regex
refactor(invoke-dba): replace Invoke-Sqlcmd with dbatools
docs(readme): update environment setup instructions
perf(query): add covering index hint to customer lookup proc
```

Rules:
- Subject line: max 72 characters, imperative mood, no trailing period
- Body: wrap at 72 chars, explain *why* not *what*
- Issue references: `Closes #123` or `Refs #456` in body

## Branches

- `main` — protected, no direct commits
- `feature/<short-description>` — new work
- `fix/<short-description>` — bug fixes
- `chore/<short-description>` — maintenance

## Protected Operations

The following are blocked by Claude's hooks and must be run manually by a human:

- `git push --force` / `git push -f`
- `git reset --hard`
- `git clean -f`
- `git commit --amend` (on already-pushed commits)
- `git rebase origin/*` / `git rebase upstream/*`
- `git branch -D`

## Pull Requests

- Squash-merge feature branches into main
- PR description must include: what changed, how to test, rollback plan
- SQL schema changes require DBA review before merge
