This is a Blood package (`package.blood` + `.blood` files).
Run `blood guide` for syntax/laws, `blood guide std` for typed stdlib signatures, and `blood guide list` for all topics.
Run `blood check` and `blood test` after edits (both auto-sync disk).

## Delivery

- One issue, one branch, one PR. Conventional Commit titles, `Refs #N` in commits, `Closes #N` in the PR.
- Before pushing: `blood check`, `blood lint`, `blood test`, `blood test --release`, `sh scripts/ci/guard.sh`, `intentline check`.
- `main` is protected. Squash merge once the `gate` check is green.
- Release PRs: GitHub holds their CI run for approval. Approve it (`gh api -X POST repos/{owner}/{repo}/actions/runs/{id}/approve`), then merge on green.
- Move the issue on the project board: Todo, In progress, In review, Done.
- The repository is public: no content, dumps, media, tokens, real emails or server addresses. Fixtures are synthetic.
- Ask the owner before adding any dependency.

# intentline-managed: begin
# Intentline

Intentline stores a short record of why a change exists, next to the code, and links it to the commit with a `Intentline-Id` trailer. Recall that record at a file and line instead of guessing.

## Commands

- `intentline why path/to/file.blood:88` shows the records for that line. Read the status.
- `intentline capture --goal "..." --pending` drafts a record from the user's stated goal and marks it for the next commit.
- `intentline check` exits 3 when a large change has no record.

## Rules

- Do not invent a why. Leave `rejected`, `assumptions`, and `falsifier` empty unless the user typed them.
- Do not run `intentline affirm`. Affirming is a human action.
- A draft is a claim, not a fact. An affirmed record is a constraint: do not contradict it unless the user explicitly overrides it, and then capture a new draft that names the old id.
# intentline-managed: end
