---
name: implement
description: Implement a request, specification, or existing plan through independent planning, coding, and acceptance review. Use when the user requests this implementation workflow or another skill delegates implementation to it.
---

# Implement

Take the supplied request, specification, or plan through a verified implementation. The parent agent coordinates the work and is the only agent that asks the user questions. Standalone `implement` ends with a local handoff for the user to decide what to do next.

## Set up the handoff

- Take the input from the conversation or the referenced artifact. A calling workflow may supply the workspace, review baseline, plan path, test or commit requirements, and model overrides. Honor repository instructions and reuse a workspace already prepared by the caller. Before editing, record the starting state so the review can isolate this request's changes.
- Use two independent, resumable subagents with fresh context and bounded assignments. Keep their IDs for clarifications, review, and fixes. If the client cannot support this, report the blocker before implementation.
- Select the client's equivalent capability tiers for each role. Use strong reasoning (Sol level) for planning and review and efficient coding (Terra level) for implementation. Accept overrides for either role in the request, such as `planner model: <model>, implementation model: <model>`. The planner override also applies to review.
- If the client cannot select an equivalent tier, use its native subagent default for that role and disclose the substitution. If an explicit override is unavailable, ask before proceeding with a substitute.
- If a delegated agent exceeds its assignment, stop and report the incident.

## 1. Plan with a read-only agent

1. Spawn the planner with the input, relevant repository instructions, workspace, and caller constraints. Assign a read-only task. Have it independently inspect the current code, tests, and conventions, including when the input is already a plan.
2. Ask it to return the intended outcome, scope, relevant files and dependencies, implementation steps, edge cases, and testable acceptance criteria with verification steps. Have it identify decisions still needed from the user after investigating the available context.
3. If an unresolved choice could materially affect the outcome, ask the user a focused question and resume the same planner with the answer. Repeat until the planner confirms the requirements and verification are actionable. Record reasonable, reversible assumptions in the plan. Save the finished plan if the caller or repository requires a plan file.

## 2. Implement with a separate agent

1. Spawn a separate agent with the original input, clarified requirements, final plan, workspace, and applicable test and commit requirements. Give it ownership of the affected files and tell it about unrelated changes or concurrent work to preserve.
2. Have it implement the plan, run the relevant checks, and return the changed files, results, and any deviations or blockers. Permit local commits only as required by the user, repository, or caller. Keep the work local.
3. If new information materially changes the plan or acceptance criteria, resume the planner before proceeding. Get any necessary user decision through the parent and pass the revised plan to the implementation agent.

## 3. Review with the original planner

1. Resume the same planner with a new read-only assignment. Supply the actual diff or its workspace and baseline, the implementation report, and any agreed plan revisions. Exclude unrelated work from the review.
2. Have it inspect the code for concrete correctness and regression risks and check each acceptance criterion against the implementation and verification evidence. Ask it to return findings with file locations and impact, plus the outcome of each criterion, including any verification gaps. It may run focused, non-destructive checks.
3. Send confirmed in-scope findings and unmet acceptance criteria to the implementation agent for fixes and rerun affected checks. Return the updated diff to the original planner. Repeat until the planner accepts the result or a specific blocker prevents verification.

## Hand off

Report the outcome, verification and review results, any assumptions or deviations, and remaining blockers. A calling workflow may continue with its own authorized steps once review passes. Standalone `implement` leaves pushes, pull requests, and other external changes to a separate user decision.
