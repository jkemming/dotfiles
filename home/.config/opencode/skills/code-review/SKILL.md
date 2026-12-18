---
name: code-review
description: "Reviews code changes (diffs, branches, PRs) against general best practices: correctness, duplication, abstraction of near-identical logic, no hardcoded copies of results computed elsewhere, security, error handling, tests, readability. Reports findings only and does not change code unless asked. Use when: 'review this code', 'review this change', 'code review', 'review my changes', 'review the PR', 'check this diff', 'look over my code'."
---

# Code Review

Reviews a change and reports prioritized, actionable findings. Review only what changed, plus the surrounding code needed to judge it.

## Workflow

1. **Get the change.** Use the diff the user pointed to: `git diff`, `git diff <base>...HEAD`, or, for a PR, `gh pr view <number>` for title and description plus a local diff of its branch (`git fetch origin pull/<number>/head` and `git diff <base>...FETCH_HEAD`; if the branch is checked out, `git diff <base>...HEAD`). `gh pr diff` has no stable line numbers, so review from the local repository when findings must cite `file:line`. Read the title and description or commit messages for intent.
2. **Understand the intent** before judging. Read the touched files in full where the diff alone is ambiguous.
3. **Search the codebase for existing code** that does the same or something similar to what was added (utilities, helpers, similar classes, tests). This is required for the duplication checks below.
4. **Go through the checklist** below.
5. **Run the checks** if the repository has them (its test suite or a command such as `mise run check`), when that is cheap and needs no credentials, network or remote state. Otherwise note in the report what you did not run.
6. **Report** findings grouped by severity (format below).

## Checklist

### Duplication

Integrate instead of copy and modify: when new functionality closely matches existing functionality, the better change extracts the shared logic, parameterizes the differences (function parameter, strategy, generic type, shared base or composition), and has both old and new callers use it.

- Flag copy-pasted or near-identical blocks within the change and between the change and existing code. Name the existing code and propose the concrete shared abstraction.
- Flag a new class, function, endpoint, or test that is a copy of an existing one with small edits.
- Flag re-implementations of something that already exists in the codebase or in a dependency/standard library.
- Flag duplicated knowledge too, not just duplicated text: the same rule, constant, format, or mapping expressed in several places that must be changed together.
- Duplicated test setup and assertions count; suggest helpers, fixtures, or parameterized tests.
- Existing callers must keep their behavior; check that the refactoring is covered by tests. Prefer composition and small parameters over flags that switch large behavior branches: if the abstraction needs many boolean flags, the split is probably wrong.
- Do not demand abstraction for code that merely looks alike but changes for different reasons.

### No hardcoded copies of logic results

- Flag literals that mirror the result of logic located elsewhere: a hardcoded value that equals a computed one (derived names, counts, sizes, timeouts, URLs, versions, IDs, list of supported types, default values, status mappings).
- Instead, the owning logic should compute the value once and expose it (constant, return value, config property, enum, function), and dependents should use that variable.
- This includes tests: assert against the value from the source of truth (or an independently meaningful expectation) rather than re-typing a magic value that silently drifts when the logic changes. Conversely, do not recompute the expected value with the same logic as the code under test.
- Also flag the same literal repeated in several places (magic numbers and strings); name it once.

### Correctness

- Does the code do what the description says? Check edge cases: null/empty, boundaries, off-by-one, time zones, encoding, large inputs, concurrent access, retries and idempotency.
- Error handling: no swallowed exceptions, no overly broad catches, errors carry context, resources are closed, failures do not leave inconsistent state.
- Backwards compatibility: changed APIs, message formats, database schemas, config keys, and behavior relied on by other services.

### Security

- Input is validated at trust boundaries.
- No injection paths (SQL, shell, template).
- Authentication and authorization are actually enforced, not just assumed by the caller.
- No secrets or personal data in code, logs, or tests.
- No unsafe deserialization, and no vulnerable or unnecessary new dependencies.

### Design and readability

- Clear names, small focused functions and classes, single responsibility, no dead code, no speculative features (YAGNI), no needless complexity (KISS).
- Consistency with the surrounding code, project conventions, and language idioms.
- Comments explain why, not what. Flag comments that restate the code or are outdated.
- Logging is at the right level and contains no sensitive data.

### Tests

- New behavior and bug fixes have tests, including failure and edge cases. Tests check behavior, not implementation details, and are deterministic (no sleeps, real clocks, or shared state).
- Test names describe the scenario and the expectation.

### Performance

- Only flag what is plausibly relevant: queries or remote calls inside loops (N+1), unbounded collections or result sets, repeated expensive computation, blocking calls in async or reactive code.

### Scope

- Flag unrelated changes mixed into the change (formatting churn, drive-by refactors) and suggest splitting them out.
- Flag generated files edited by hand.

## Report format

Group findings by severity, most important first. Omit empty groups.

- **Blocker**: bug, security issue, data loss, breaking change.
- **Should fix**: duplication, missed integration with existing code, hardcoded copies of logic results, missing tests, design problems.
- **Nit**: naming, style, minor readability. Keep these few.

Number every finding with a unique, sequential number (1, 2, 3, ...) that runs continuously across all severity groups and never restarts, so each finding can be referenced unambiguously (e.g. "fix 3 and 5"). Do not reuse a number within one report.

For each finding give its number, `file:line`, what is wrong, why it matters, and a concrete suggestion (for duplication, name the existing code and the proposed shared abstraction). Finish with one or two sentences of overall assessment, and mention what looked good if it is noteworthy.

## Rules

- Be specific and actionable. No vague remarks like "improve this".
- Verify before claiming: search the codebase to confirm that duplicated or existing code really exists, and cite where.
- Do not report formatting or style issues that a linter or formatter enforces.
- Do not nitpick at the expense of real issues; prioritize.
- Do not post review comments on a PR (`gh pr review`, `gh pr comment`) unless the user asked for it.
- Do not modify code, commit, or push unless the user asked for it.
