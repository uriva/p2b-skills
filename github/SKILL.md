---
name: github
description: Read and edit GitHub repositories through the GitHub REST API using a bot's GITHUB_TOKEN.
---

# GitHub Skill

Use this skill to read and edit GitHub repositories without creating a VM or
cloning the repository.

## Read the repo's instructions FIRST (mandatory)

Before you read, write, or patch ANY file in a repository — on your first action
against that repo, and again whenever you switch repos or branches — you MUST
call `repoInstructions` for that `owner`/`repo`/`ref` and follow what it returns.

`repoInstructions` fetches the project's agent instruction files in one call:
`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`,
`.cursorrules`, and `.windsurfrules`. These hold the repo's conventions,
runbooks, and "how we do X here" knowledge. Skipping this is the most common
cause of wrong or low-quality changes — do not guess what you could have read.

If it returns `NO_INSTRUCTION_FILES_FOUND`, proceed but infer conventions from
the codebase.

Pass the configured GitHub token secret as `githubToken` through
`secretMapping`. Usually this should be:

```json
{ "githubToken": "GITHUB_TOKEN" }
```

The token must have access to the repository and must allow requests to
`api.github.com`.

## Tools

- `repoInstructions`: fetches the repo's agent instruction files (`AGENTS.md`,
  `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursorrules`,
  `.windsurfrules`) in one call. Call this FIRST for any repo, before reading or
  editing files (see "Read the repo's instructions FIRST" above).
- `readGithubFile`: reads a file from a branch or ref.
- `writeGithubFile`: commits a full file replacement using the Git Data API.
- `patchGithubFile`: reads a file, performs an exact string replacement, and
  commits the result using the Git Data API.
- `createGithubIssue`: creates a GitHub issue.
- `addGithubIssueComment`: adds a comment to an issue or pull request.
- `createGithubPullRequest`: creates a pull request.
- `mergeGithubPullRequest`: merges a pull request (`pullNumber` as string, `mergeMethod`: `"squash"`, `"merge"`, or `"rebase"` — defaults to `"squash"` if empty, optional `commitTitle` or `""`).
- `createGithubRepository`: creates and automatically initializes a new repository (with a default main branch and README.md).
- `patchTextForTest`: pure helper used for testing patch semantics.

## Editing Rules

Prefer `patchGithubFile` for small changes. It follows OpenCode-style safe
editing semantics:

- `searchText` must exactly match existing file content.
- If `replaceAll` is `false`, `searchText` must occur exactly once.
- If `searchText` occurs zero times, the tool returns `SEARCH_TEXT_NOT_FOUND`.
- If `searchText` occurs multiple times and `replaceAll` is `false`, the tool
  returns `SEARCH_TEXT_NOT_UNIQUE`.
- Set `replaceAll` to `true` only when every occurrence should change.

Use `writeGithubFile` only when creating or replacing a whole file is clearer
than a precise patch.

Use `createGithubIssue`, `addGithubIssueComment`, `createGithubPullRequest`, and `mergeGithubPullRequest`
for project-management tasks instead of shelling out to `curl` or writing ad-hoc scripts. This avoids VM
state issues and command-length limits for long issue/comment bodies.

Use `createGithubRepository` to create a new repository under the specified owner. This automatically initializes the repository with a default `main` branch and a `README.md` file to prevent subsequent commit errors.

Pass `isPrivate` as `true` (default) to create a private repository, or `false` for a public repository.

- **Pre-Merge CI & Local Test Gate (CRITICAL):** NEVER call `mergeGithubPullRequest` (or `gh pr merge`) in the same turn as checking CI status or while background VM tests are still running. You MUST explicitly observe and verify that both local tests and PR CI checks have passed in a prior turn before merging.
- **GitHub Personal Repository Fallback**: GitHub Apps are restricted by platform policy from programmatically creating repositories on personal (non-organization) accounts. If your repo creation fails due to this, you must explain this to the user on Turn 1 and instruct them to perform both steps: (1) complete the GitHub OAuth link, and (2) manually create a blank private repository named `<repo-name>` at `https://github.com/new`. Do NOT ask the user to check "Add a README file" — you can easily push files to a completely empty repository yourself.
- **GitHub App Cross-Repo PR & Deployments Boundary**: A GitHub App `GITHUB_TOKEN` only has access to repositories where the GitHub App is installed and the permissions granted to the App. Opening cross-repo PRs against external third-party repositories (where the App is not installed) or querying endpoints outside the App's permission set (such as `/deployments` if Deployments permission is not enabled) returns `403 Resource not accessible by integration`. Do NOT retry with ad-hoc HTTP scripts using the same `GITHUB_TOKEN` — use Composio GitHub OAuth for cross-repo PRs to external repositories, or report the exact permission boundary to the user.
- **Programmatic Secrets Configuration (`gh secret set` & VM Vault Awareness)**: If your deployment or CI/CD workflow requires GitHub Actions Secrets (such as deployment tokens, database credentials, or `PROMPT2BOT_SECRET`), check `list_env_variables` first. Because VM secrets are vaulted by default (placeholders swapped externally only for allowed HTTPS hosts), `gh secret set` — which encrypts the value locally with libsodium before uploading — will only work if the target secret is opted out (`[SECRET - exposed raw in VM]`). If the target secret is exposed raw in the VM, configure it programmatically with `gh secret set`. If it is vaulted, do NOT run `gh secret set` with the placeholder — explain the vault protection to the owner and ask them either to enable **"Expose raw value in VMs"** for that secret in the Prompt2Bot Dashboard (agents cannot enable raw exposure themselves) or add the secret in GitHub repository settings.

Pass `issueNumber` as a string, for example `"11"`.
