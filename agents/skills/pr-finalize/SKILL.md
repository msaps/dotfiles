---
name: pr-finalize
description: Address outstanding GitHub pull-request feedback, commit and push required fixes, reply to comments, resolve completed threads, and report merge readiness. Use when the user asks to finalize or respond to review feedback on a PR.
---

# Finalize a Pull Request

Process all outstanding feedback on a PR without approving or merging it.

Use the `gh` CLI for every GitHub interaction (reading, commenting, reviewing, merging), including `gh api` for endpoints without a dedicated subcommand. Never use a GitHub connector, app integration, or MCP/plugin tool, even if one is available.

## Load context safely

1. Resolve the PR number from the user's input or current branch. Read its state, title, URL, base, head branch and repository, head SHA, checks, reviews, and mergeability.
2. Stop if the PR is not open or if its head branch is the default branch.
3. Preserve unrelated local work. Use the existing checkout only when it is clean and already on the PR head branch; otherwise use an isolated worktree or stop if safe isolation is unavailable.
4. Fetch feedback from every surface, not just inline review threads:
   - review threads (inline comments on code), including resolved state and comment IDs;
   - review bodies (`gh api repos/{owner}/{repo}/pulls/{n}/reviews`), since a review's summary text can carry feedback with no inline comment;
   - issue-level conversation comments (`gh api repos/{owner}/{repo}/issues/{n}/comments`), including bot comments such as reviewer guides, summaries, and "recommended focus areas";
   - relevant CI output.

   Paginate every endpoint so no comment is missed.

## Triage

Classify each item as:

- code change required;
- reply required;
- bot or CI signal requiring investigation but no direct reply;
- already addressed or informational.

Feedback is equally valid wherever it appears. Treat actionable points in review bodies and issue-level comments (including bot-authored ones, e.g. a "PR Reviewer Guide" flagging an ungrounded count or a recommended focus area) the same as inline line comments: verify the claim against the code, then fix it or explain why not. Only skip purely informational content such as effort estimates, badges, and status messages.

Do not dismiss substantive feedback. Leave genuinely ambiguous or out-of-scope requests open and explain the blocker rather than guessing.

## Address feedback

1. For each logical group of required changes, understand the affected code, implement the smallest correct fix, add or update meaningful tests, run focused checks, and commit immediately with an imperative message.
2. Before pushing, review the session's diff and verify no secret or `.env` file is included. Push once after all fix commits are ready.
3. Reply concisely to every human comment that was addressed or asked a question. Reply to a line comment through its reply endpoint and to an issue-level comment through the issue comments endpoint. Do not reply to automated status messages. For bot feedback in issue-level comments or review bodies, which has no thread to resolve, note the outcome in the final report rather than replying.
4. Resolve only review threads whose underlying concern is fully addressed. Never resolve a thread solely to make the count reach zero.
5. Re-read open threads, run a focused self-review of the fixes, and check CI with `gh pr checks`.

Wrap code identifiers such as class and type names in backticks in GitHub replies. Never force-push, approve the PR, request changes on behalf of a reviewer, bypass protections, or merge.

## Report

Return the PR URL, commits pushed, checks run, feedback addressed from each surface (inline threads, review bodies, issue comments), comments answered, threads resolved or left open, CI state, and a clear merge-ready or blocked conclusion.
