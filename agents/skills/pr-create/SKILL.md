---
name: pr-create
description: Create a GitHub pull request with a complete branch-level summary. Open it ready for review by default and enable auto-merge whenever supported. Follow up with pr-finalize unless told to skip. Use when the user asks to open or create a PR.
---

# Create a Pull Request

Create a pull request for the current branch. Inspect the complete branch, preserve the user's work, and return the PR URL.

Use the `gh` CLI for every GitHub interaction (reading, commenting, reviewing, merging), including `gh api` for endpoints without a dedicated subcommand. Never use a GitHub connector, app integration, or MCP/plugin tool, even if one is available.

## Preflight

1. Read `git status --short`, the current branch, remotes, and the repository's default branch from `gh repo view --json defaultBranchRef,nameWithOwner`.
2. Compare the whole branch with the default branch using both the commit log and three-dot diff.
3. Stop if the working tree has uncommitted changes, the current branch is the default branch, or the branch has no commits or diff to submit.
4. Confirm `gh auth status` succeeds.
5. Before any push, verify no `.env` file or likely credential is included in the branch diff. Never publish credentials.

## PR readiness

Create the PR **ready for review** when the change is complete and suitable to ship once GitHub's usual merge requirements pass. Use a draft only when the PR should be held in its current state. Examples include a prototype, unfinished work, a known release blocker, missing verification needed to decide whether the change is safe to ship, or an explicit request for a draft.

Ordinary pending CI, required reviews, and nonblocking follow-ups are compatible with a ready-for-review PR. An auto-merge opt-out or an unavailable auto-merge feature has no bearing on draft status.

## Create the PR

1. Write the title as a standalone squash commit subject.

   - Use the original goal and the full branch diff to name the capability, behavior change, or fix that ships. Include each part essential to that outcome. Put supporting implementation details in the body.
   - Follow the repository's title conventions. Otherwise, use a plain-text, imperative subject in sentence case, under 72 characters and without a trailing period.
   - Read the title as a line in `git log`. A reader should understand what landed without opening the PR or reading its individual commits. For a branch that generates a demo report and serves it through an API, use `Add demo report generation and API endpoint`.

2. Write the PR body using the sections below. Make the Summary stand on its own as a short explanation of what changed and why. GitHub can use the PR description as the squash commit body, depending on repository settings.

   ```markdown
   ## Summary

   Briefly explain the outcome and why it matters.

   ## Changes

   - Describe the material changes across the full branch.

   ## Testing

   - List checks that were run, or state that testing was not performed.
   ```

3. Push the current branch, using `git push -u origin HEAD` when it has no upstream.
4. Create the PR non-interactively with the detected base branch and a temporary body file. Pass `--draft` to `gh pr create` only when the draft criteria above apply. Include the reason in the PR body for a draft.
5. Follow the auto-merge steps below before starting finalization or returning the result.

## Auto-merge

Always enable auto-merge for a ready-for-review PR when supported. A plain request to open a PR uses this default, including with `--skip-finalization`. Skip auto-merge for drafts and when the user explicitly opts out. When you mark a draft ready for review, apply this section then.

1. Check repository support and the target branch's merge queue using `gh api graphql` with `Repository.autoMergeAllowed` and `PullRequest.isMergeQueueEnabled`. A required merge queue supports the merge-when-ready workflow even when the repository's auto-merge setting is disabled. If neither is enabled, report that the repository has disabled auto-merge for this PR and leave the PR open.
2. Run `gh pr merge --auto --squash <PR>` immediately for a supported PR, even while CI or reviews are pending. If squash is unsupported, use a repository-supported strategy with `--auto`. For a required merge queue, GitHub uses the queue's configured strategy. If all requirements already pass, `gh` can merge the PR immediately or add it to the queue. Always keep `--auto` and never use `--admin` or bypass protections.
3. Verify the actual state via `gh pr view <PR> --json state,autoMergeRequest` and, for queue-backed PRs, `PullRequest.isInMergeQueue` via `gh api graphql`. Report whether auto-merge is enabled, the PR is queued, the PR has merged, or why auto-merge was skipped or blocked. Keep permission denials distinct from unsupported repository settings. If permission is denied, do not retry through another route. Continue finalization when requested or enabled by default.

## Finalization

By default, hand the new PR to a sub-agent that runs the `pr-finalize` skill in a watch loop until a stop condition is met. Skip finalization when the user passes `--skip-finalization` (or says so in words, such as "don't finalize"). Finalization can still address feedback, fix failing checks, and report readiness when auto-merge is off. A plain "create a PR" request uses both defaults.

### Handoff

1. Capture the PR URL and number, then spawn one sub-agent in the background if the client supports it. If it does not, run the same loop inline after reporting the PR URL.
2. Give the sub-agent only this task: invoke `pr-finalize` for the PR and run the watch loop below. It must not merge, approve, force-push, bypass protections, or do anything else.
3. Return the normal Result to the user without waiting, noting that finalization is running.

### Watch loop

Repeat until a stop condition is met:

1. Read the PR state, review decision, mergeability, checks, review and comment counts, head SHA, and auto-merge or queue status with `gh`.
2. Evaluate the stop conditions and exit if one applies.
3. If there is new feedback or a failing check, run `pr-finalize` and count it as activity.
4. Wait for the current poll interval, then repeat.

Activity is any new commit, review, review comment or issue comment, any check status or conclusion change, or any change in review decision or mergeability.

### Stop conditions

| Condition | Report |
| --- | --- |
| PR merged | Merged, with what was addressed |
| PR closed without merge | Closed |
| PR fully mergeable: review requirements satisfied, no unresolved feedback, every check completed successfully, and no merge conflicts or other blocking state | Merge-ready, noting whether auto-merge is enabled, the PR is queued, or why it was left open for manual merge |
| `pr-finalize` reports a blocked conclusion | Blocked, with the reason and what is needed |
| 15 minutes with no activity while no checks are pending | Idle timeout, with the last known state |

Approval alone is never a stop condition. If the PR is approved but checks are still queued or running, keep polling until they finish. If a check then fails, treat it as a failing check in the watch loop. The idle timer does not run while any check is pending, and restarts once checks complete.

### Poll interval

Start at 30 seconds, then back off to 60, 120, 240, and a cap of 300 seconds. Reset to 30 seconds on any activity. Use the client's supported wait mechanism and never busy-loop.

### Final report

Return the PR URL, stop reason, number of `pr-finalize` passes, commits pushed, threads resolved or left open, and final CI state.

## Result

Return the PR URL, base branch, title, checks performed, auto-merge status, and finalization status (running in the background, running inline, or skipped). State whether the PR is ready for review or a draft, and give the reason for any draft. If a command fails, return the actionable error instead of guessing.
