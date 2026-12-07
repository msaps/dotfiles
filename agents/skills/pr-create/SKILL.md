---
name: pr-create
description: Create a GitHub pull request from the current feature branch, with a complete branch-level summary and optional squash auto-merge, then follow up with pr-finalize until the PR is resolved unless told to skip. Use when the user asks to open or create a PR.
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

Create the PR **ready for review** by default. Use a draft only when the user explicitly requests one or there is a concrete reason the branch is not production-ready, such as unfinished work, a known failing check, required verification that could not be completed, or an unresolved question that could change what ships.

Ordinary pending CI, pending review, and nonblocking follow-ups are compatible with a ready-for-review PR.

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
4. Create the PR non-interactively with the detected base branch and a temporary body file. Pass `--draft` to `gh pr create` only when the draft criteria above apply.
5. Attempt `gh pr merge --auto --squash` unless the user opted out. Never use `--admin` and never run a non-auto merge. If squash auto-merge is unsupported, try another repository-supported strategy only with `--auto`. If auto-merge cannot be enabled for any reason, continue; it never blocks finalization. Report the exact reason from the command output or tool denial, distinguishing "not permitted or not authorized in this session" (for example an approval check rejecting the merge) from "unsupported by the repository" (auto-merge disabled, or no required checks or branch protection). Never describe a permission denial as "unavailable", and never retry it through another route.

## Finalization

By default, hand the new PR to a sub-agent that runs the `pr-finalize` skill in a watch loop until a stop condition is met. Skip finalization only when the user passes `--skip-finalization` (or says so in words, such as "don't finalize"). Whether auto-merge was opted out, denied, or unsupported has no effect: finalization (addressing feedback, fixing failing checks, reporting readiness) never requires merging. When auto-merge is not enabled, the watch loop ends at the merge-ready stop condition and leaves the merge to the user. Finalization alone is the default for a plain "create a PR" request.

### Handoff

1. Capture the PR URL and number, then spawn one sub-agent in the background if the client supports it. If it does not, run the same loop inline after reporting the PR URL.
2. Give the sub-agent only this task: invoke `pr-finalize` for the PR and run the watch loop below. It must not merge, approve, force-push, bypass protections, or do anything else.
3. Return the normal Result to the user without waiting, noting that finalization is running.

### Watch loop

Repeat until a stop condition is met:

1. Read the PR state, review decision, mergeability, checks, review and comment counts, and head SHA with `gh`.
2. Evaluate the stop conditions and exit if one applies.
3. If there is new feedback or a failing check, run `pr-finalize` and count it as activity.
4. Wait for the current poll interval, then repeat.

Activity is any new commit, review, review comment or issue comment, any check status or conclusion change, or any change in review decision or mergeability.

### Stop conditions

| Condition | Report |
| --- | --- |
| PR merged | Merged, with what was addressed |
| PR closed without merge | Closed |
| PR fully mergeable: approved (review decision satisfied), no unresolved feedback, every check completed successfully, and no merge conflicts or other blocking state | Merge-ready, noting whether auto-merge is pending, or why it is not enabled and that the user must merge |
| `pr-finalize` reports a blocked conclusion | Blocked, with the reason and what is needed |
| 15 minutes with no activity while no checks are pending | Idle timeout, with the last known state |

Approval alone is never a stop condition. If the PR is approved but checks are still queued or running, keep polling until they finish. If a check then fails, treat it as a failing check in the watch loop. The idle timer does not run while any check is pending, and restarts once checks complete.

### Poll interval

Start at 30 seconds, then back off to 60, 120, 240, and a cap of 300 seconds. Reset to 30 seconds on any activity. Use the client's supported wait mechanism and never busy-loop.

### Final report

Return the PR URL, stop reason, number of `pr-finalize` passes, commits pushed, threads resolved or left open, and final CI state.

## Result

Return the PR URL, base branch, title, checks performed, auto-merge status, and finalization status (running in the background, running inline, or skipped). State whether the PR is ready for review or a draft, and give the reason for any draft. If a command fails, return the actionable error instead of guessing.
