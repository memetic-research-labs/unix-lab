# Security

Unix Lab is a set of instructions that an AI agent follows on a student's own
computer, with shell access. A problem in those instructions can harm a real
machine, so please report one privately.

## Reporting a problem

Use GitHub's private reporting form:
https://github.com/memetic-research-labs/unix-lab/security/advisories/new

Please don't open a public issue for anything that could harm a student before
it is fixed.

## What counts

- Wording in `AGENTS.md` that leads the tutor to do something unsafe, such as
  changing files outside `~/unix-lab`, exposing a student's log, or probing a
  system the student isn't authorized to test.
- A way to get instructions into this repository that a reviewer wouldn't see.
- An outside resource named in `AGENTS.md` or the README whose site has been
  taken over or now serves something harmful.
- A weakness in this repository's workflows or settings.

Only the latest version on `main` is supported.

## What the repository does

- `main` is protected. Changes arrive through a pull request, and a review and
  passing checks are required of everyone except the organization's owners.
- Every pull request is checked for hidden text: all files must be plain
  ASCII, and Markdown may not contain raw HTML or link reference definitions.
  See `tests/check-text.sh`.
- Every pull request is checked to confirm that a student's `log/`,
  `sandbox/` and `private/` folders stay invisible to Git. See
  `tests/check-ignore.sh`.
- Workflows are linted with zizmor, actions are pinned to commit hashes, and
  links are checked weekly.
- Secret scanning with push protection is on.

## Limits

The safety rules in `AGENTS.md` are instructions to a language model, not
technical controls, and the checks above can't tell how an agent behaves when
it follows them. Behavioural tests are tracked in
https://github.com/memetic-research-labs/unix-lab/issues/1.
