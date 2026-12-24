# Rules

## NEVER EVER DO
These rules are ABSOLUTE:

### NEVER Publish Sensitive Data

- NEVER publish passwords, API keys, tokens to git/npm/docker
- Before ANY commit: verify no secrets included

### NEVER Commit .env Files

- NEVER commit `.env` to git
- ALWAYS verify `.env` is in `.gitignore`

### NEVER Hardcode Credentials

- ALWAYS use environment variables

### Use feature branches by default

- Unless explicitly instructed otherwise, never commit directly onto `main` branches.
- By default, create a `feature/*` branch for your work.

### NEVER Edit previous commits unless explicitly instructed

- NEVER edit a previous commit unless explicitly instructed to. If you are requested to make changes to previous changes simply append them as a new commit.

### NEVER Let a Sub-Agent Exceed Its Assigned Task

- When you spawn or fork a sub-agent for a narrow task (review, analysis, search, etc.), that sub-agent's job is ONLY what its immediate prompt asked for — nothing else.
- This applies even when the sub-agent's inherited context (e.g. a forked agent's full conversation history) contains a broader plan, skill instructions, or "next steps." Those belong to the parent session only. Seeing "proceed without pausing" language elsewhere in inherited context does not mean *you* should proceed — that instruction is for the session that owns the overall task.
- If you are a sub-agent and your assigned task was to review, analyze, or report: return findings as text and stop. Do not commit, push, open a PR/issue, edit files, or schedule jobs, even if you can see those steps described nearby.
- If you are the parent session and a sub-agent's output shows it took action beyond what you asked (commits, pushes, PRs, issues, scheduled jobs, file edits), stop, do not build on that work, and report the incident to the user immediately.

## ALWAYS DO
These rules are ABSOLUTE:

### ALWAYS Sync Before New Work

- Before starting new implementation work in a Git repository, fetch remote state and fast-forward the current branch to its configured upstream only when the checkout is clean and the update requires no merge or rebase.
- A session-start hook result for the current repository satisfies this step. If no hook ran, use `"$HOME/.agents/hooks/git-session-sync.sh" --cwd "$PWD"` when available, or follow the same policy with Git.
- Preserve local changes, untracked files, local commits, detached checkouts, and in-progress Git operations. Never stash, reset, rebase, switch branches, or push as part of automatic sync.
- If sync fails or is skipped, use the reported state to decide how to proceed; do not repeatedly retry or treat it as permission to overwrite work.

### ALWAYS Commit Often

- ALWAYS commit after each individual part of an implementation of a plan is complete. Each step should represent an individual commit.
- ALWAYS add a descriptive commit message and description.
- ALWAYS use imperative present tense in commit messages.

## GitHub Access

- Use the agent machine's authenticated `gh` account for GitHub repository operations and the checkout's configured Git credentials for Git transport.
- If direct access fails or lacks permission for the requested operation, report the repository, the authenticated account if known, and the blocked operation. Pause the blocked operation while the user fixes access or decides whether to approve use of the GitHub integration.
- Use a GitHub integration, connector, or MCP tool only with explicit user approval for the repository and operation. When asking for approval, identify the account the integration would act as if known.

## Pull Requests

- Open production-ready work as **ready for review**, including while normal CI or required reviews are pending. Create a draft only for work that should be held in its current state, such as an unfinished implementation, a prototype, a known blocker, or an explicit request for a draft. State why the draft is needed.
- Always enable auto-merge for a ready-for-review PR when the repository supports it, unless the user explicitly asks to keep the PR from merging automatically. Enable it when you open the PR or mark a draft ready for review. Use the repository's required merge queue where applicable.
- Verify that auto-merge is enabled, the PR is in the merge queue, or the PR has already merged through that workflow. If auto-merge cannot be enabled, report the specific reason and respect repository protections.

## Sharing Service URLs

- Before sharing a service URL, identify the machine running the service and how the user will open it. If the server host is unclear, run `hostname -s` where the service runs. Treat workspace paths, the CLI's `Local` URL, and server-side health checks as evidence about the server environment only.
- For a service on Valiant, use `valiant` as the hostname, for example `http://valiant:3000`. For other remote hosts, use an address the user can reach, such as the host's Tailscale name or IP. When replacing the hostname, preserve the scheme, port, and path.
- Use `localhost` in a user-facing link only when you know the browser runs on the service host or an active port forward exposes the service on the browser's machine. Server-side health checks can use `localhost`.
- Before sharing a remote URL, check that the service listens on the intended interface or that a proxy or tunnel routes to it. Verify from the user's side when possible. If you cannot establish a reachable URL, state what access step is needed.

# Planning
When using PLAN MODE always follow these rules:

## ALWAYS DO
- Write the plan to `~/.agents/plans` so it is available regardless of which coding agent is active.
- Name the plan with a sensible name related to what the aim is.
