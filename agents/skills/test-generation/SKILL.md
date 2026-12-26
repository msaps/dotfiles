---
name: test-generation
description: Add and run missing unit and integration tests for changes on the current branch, following the project's testing conventions. Use when asked to generate tests for a branch or diff, cover regressions, or close coverage gaps in changed code. Excludes UI and end-to-end testing.
---

# Generate tests for branch changes

The parent coordinates two independent agents with fresh contexts, then verifies the result. Select the client's equivalent capability tiers for each role. Use strong reasoning (Sol level) for strategy and efficient coding (Terra level) for implementation. Where model selection is unavailable, use native agent defaults and disclose that. If the client cannot delegate independently, stop before editing and explain the limitation.

Give each agent the workspace, request, applicable instructions, scope and explicit assignment. The parent handles user questions and any required commits. Agents must preserve concurrent and unrelated edits, stay within their assignment and return results without committing, publishing or delegating further. Stop and report any overreach.

## Establish scope

- Record the starting branch, HEAD, status and existing edits. Use the requested base, otherwise the branch's actual merge target when known, then the repository default branch. Resolve ambiguity before editing. Inspect commits in `<base>..HEAD` and the full merge-base diff in `<base>...HEAD`.
- Include related staged, unstaged and untracked work in the requested changes. Distinguish it from committed work and preserve it. If there is no relevant diff, report that and stop.
- Only generate and run unit and integration tests. Exclude all UI tests, visual snapshots and end-to-end suites, even when bundled in a default test command. Logic behind a screen can qualify through an existing non-UI interface.

## 1. Plan with a read-only agent

Have the strategist inspect the whole change, its callers and dependencies, existing tests, nearby fixtures, test targets, CI and project guidance. Infer intended behavior from requirements, contracts and history. Flag conflicts with the implementation instead of encoding a suspected bug as expected behavior.

Ask for a concise strategy that maps each changed behavior to existing evidence, missing scenarios, expected observable results, test level and target files. Include relevant boundaries, failures and regressions, reusable helpers, exact test and coverage commands, and any gaps with reasons.

- Aim for 100% coverage of meaningful changed behavior and executable changed lines and branches where practical. Check assertions even on covered lines. Skip redundant cases and tests that only exercise code or mirror implementation details.
- Prefer focused units for isolated rules. Use integration tests for interactions across real components where wiring, persistence or translation matters. Follow the local framework, structure, naming and isolation patterns.
- Allow small fixtures, stubs, builders and test-support APIs using existing seams. Skip and explain cases that require extensive refactoring, new production abstractions or uncontrolled external dependencies. Keep production behavior and visibility unchanged.

If no meaningful cases remain, report existing coverage and gaps, then stop. Otherwise run the relevant existing tests before edits, with project coverage when available. Verify the commands work locally. Record the command, scope, failures and metrics for comparison. A blocked baseline limits comparisons but need not prevent writing tests.

## 2. Implement with a separate agent

Give the implementer the strategy, baseline, intended behavior and ownership of the relevant tests and test support. Have it verify conventions in the checkout and add the smallest set of deterministic tests that distinguishes correct behavior from plausible regressions. Assert exact error wording or internal call order only when part of the contract. Control time, randomness, I/O and shared state where relevant. Reuse local infrastructure and clean up resources.

Do not weaken existing assertions, change coverage exclusions or introduce a new framework to reach a number. Have the agent return changed files, cases, deviations and blockers. Revisit material strategy changes with the strategist.

## 3. Verify and report

1. Review the resulting diff against the starting state and strategy. Run the new tests, confirm discovery and run the affected unit and integration suites. Repeat the baseline coverage command where possible. Check skipped tests and distinguish pre-existing failures from new ones.
2. For key regressions, where practical, show the test fails for the intended assertion against the old behavior or a targeted fault in a disposable copy. Never disturb the user's checkout. A build failure alone proves nothing.
3. Send test defects or meaningful remaining gaps back to the implementer, then rerun affected checks. If a test exposes a product defect, report the failing case and evidence. Do not silently fix production code or relax the expectation. Stop when the strategy is satisfied or further progress needs a specific dependency, decision or refactor.
4. Summarize scope, tests and helpers changed, commands, pass/fail/skip counts, regression evidence and remaining risks. Report measured before/after coverage with metric and scope. Prefer changed-line and branch coverage when supported. Label file or suite totals accurately and only compare like measurements. If coverage cannot be measured, explain why and list behaviors verified and gaps without inventing a percentage.
