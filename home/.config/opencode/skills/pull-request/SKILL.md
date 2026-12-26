---
name: pull-request
description: "Creates GitHub pull requests whose title and description are written as the final squash-merge commit message (Conventional Commit title, short plain-text body). Use when: 'create a PR', 'open a pull request', 'make a PR', 'raise a PR', 'push and open a PR', 'write a PR description'. Records AI assistance with Assisted-by, never AI co-authorship."
---

# Pull Request

Creates a PR with `gh`. Repos use **squash merge with the PR title and description as the commit message**, so the title becomes the commit subject and the description becomes the commit body. Write both as a commit message, not as a PR template.

## Workflow

1. **Inspect the branch.** Determine the base branch (default branch unless told otherwise). Run `git status`, `git log <base>..HEAD --oneline` and `git diff <base>...HEAD`. Do not include uncommitted changes unless the user asked to commit them (use the `commit` skill for that).
2. **Check the branch is pushed.** If it has no upstream or is behind local commits, push with `git push -u origin HEAD`. Never force-push. If the branch is the default branch, stop and ask.
3. **Check for an existing PR** with `gh pr view` on the current branch. If one exists, update it with `gh pr edit` instead of creating another.
4. **Write title and description** (format below) based on the whole branch, not just the last commit.
5. **Create the PR** with `gh pr create --base <base> --title "<title>" --body "<body>"` (use `--body-file` for multi-line bodies). Open it as ready for review unless the user asks for a draft (`--draft`).
6. **Report** the PR URL and the title.

## Title

Identical to a Conventional Commit subject, because it becomes the squash commit subject:

```
<type>: <description>
```

- `type`: one of `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- Semantic release only deploys `feat` and `fix`. If the PR contains any functional change (behavior, features, bug fixes, runtime dependency changes), use `feat` or `fix`. Use other types only for changes that must not trigger a release.
- `description`: imperative mood, only the first word lowercase (keep proper names and abbreviations such as `Kafka`, `JDK`, `API` capitalized), no trailing period, max 72 characters.
- Describe the net result of the whole PR as one change. If the branch mixes unrelated concerns, point it out to the user and suggest splitting it instead of writing a vague title.
- `[skip ci]`: same rule as in the `commit` skill. Only in repos with CI and only when the whole PR needs neither deployment nor testing.
- Breaking changes (`!` or `BREAKING CHANGE:` footer): only when the user explicitly asks.

## Description

Becomes the commit body, so it must read well in `git log`:

- Plain text only. No headings, no checklists, no tables, no HTML comments, no PR template sections, no emojis, no screenshots.
- Short: usually 1 to 3 short paragraphs or up to about 5 bullet lines, max roughly 15 lines. Wrap is not required.
- Explain the **why** and anything non-obvious (context, trade-offs, notable decisions). Do not restate the diff or list changed files.
- Omit the body entirely if the title says it all.
- Use `-` bullets only for genuinely separate points.
- Optional trailing reference lines such as `Closes #123`, only when there is a real link. Do not add reviewer instructions or test plans.
- When AI assistance contributes to the PR, add one `Assisted-by: <agent-name> <agent-version> (<provider-slug>/<model-slug>)` trailer per agent/model combination in the final trailer block, separated from the body by a blank line. Use the same metadata rules as the `commit` skill.
- No `Co-authored-by` trailer for an AI and no "Generated with …" footer.

Example:

```
Title: fix: handle empty response from product service

Body:
The product service returns an empty body instead of 404 for unknown
IDs since its last release, which made the mapper throw an NPE.
Treat an empty body as "not found" and cover it with a test.
```

## Rules

- Title and description are the future commit message: Conventional Commit title, concise plain-text body.
- Never add an AI as co-author or a "Generated with …" line, in the title, description, or commits.
- Do not force-push, rebase, or merge unless the user asked for it.
- Do not request reviewers, add labels, or enable auto-merge unless the user asked for it.
- If `gh` is not installed or not authenticated, tell the user and give the proposed title and description instead.
