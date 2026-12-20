---
name: issue-resolver
description: Resolve a specific GitHub issue by reading the full discussion, preparing a feature branch, running the implement skill, and opening a pull request.
---

# Resolve a GitHub Issue

Take a specific issue number or URL from specification through an open pull request. Stay within the issue's scope and preserve unrelated user work.

## Understand the issue

1. Resolve the repository and read the issue title, body, labels, state, assignees, and all comments. Stop if the issue is closed.
2. Load the [implement skill](../implement/SKILL.md) and check its delegation and model requirements before assigning the issue or preparing a worktree.
3. Assign the current GitHub user with `gh issue edit --add-assignee @me`.
4. Use the issue and discussion as the implementation input. Record the outcome, requirements, constraints, and explicit exclusions. Comments override stale text in the original body when they clearly clarify it.

## Isolate the work

Work on a fresh `feature/issue-<number>-<slug>` branch based on the latest remote default branch. Use the host's isolated-worktree capability when available. Otherwise create a Git worktree with `git worktree add` and run all subsequent commands in it. If the session already has an isolated worktree, update that worktree and rename its branch instead of nesting another one.

Never modify the user's original checkout to simulate isolation, and never discard local changes.

## Run the implementation workflow

Run `implement` with the issue input and any user-specified model overrides. Pass the prepared worktree as the workspace and its starting commit as the review baseline. Ask the workflow to save the plan to `~/.agents/plans/issue-<number>-<slug>.md`.

Pass these implementation requirements to the workflow.

- Run the relevant checks for each change. Add meaningful coverage for new behavior or a regression test for a bug when the repository has a relevant test framework.
- Commit each coherent step, including review fixes, in a new commit with an imperative summary, a useful body, and `Resolves #<number>`. Verify that each commit excludes credentials and `.env` files.

## Open the pull request

1. Continue once `implement` reports that code and acceptance review passed. Report implementation blockers before any push.
2. Create follow-up issues through `issue-creator` only for confirmed work that cannot safely fit this PR.
3. Use `pr-create` to push the branch and open the PR. Include `Closes #<number>` and any follow-up issue URLs in its body. Follow its ready-for-review and auto-merge rules, honoring any explicit user opt-out. Pass `--skip-finalization` unless the user requests finalization.
4. Report the PR URL, draft or ready-for-review status, auto-merge status, commits, tests, review outcome, and remaining external blockers such as failing CI.
