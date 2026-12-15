# Build with Codex

This repository tracks a solo entry for the [GeeksforGeeks × OpenAI build challenge](https://www.geeksforgeeks.org/build-with-codex-access-code). The current starter includes a local evidence generator and tests. Product development is pending.

## Run the checks

Use Node.js 22 or newer. The checks use only built-in modules.

```sh
git clone https://github.com/ARS1002/Build-with-Codex.git
cd Build-with-Codex
node --test
```

The tests cover incomplete entries, missing telemetry, transcript formatting and the evidence upload size limit. For local use, see the [evidence guide](evidence/README.md). The journal and generated report stay in the ignored `.local/` directory. Only use synthetic examples in this public repository.

See the [Windows workstation guide](docs/windows.md) for optional setup, diagnostics, local reviews and SQLite. Start a change with the [planning checklist](docs/plan.md).

## Pull request checks

[GitHub Actions](.github/workflows/pull-request.yml) checks pull requests when
opened, updated with new commits, reopened or marked ready for review.
Node tests and an in-memory SQLite check run on Linux with Node 22 and
Windows with Node 24. Gitleaks scans the commits introduced by the PR with
redaction enabled. A separate check rejects tracked private evidence and
local databases. The pnpm job verifies the lockfile without running install
scripts and fails on high or critical dependency advisories.

To reproduce locally, run `node --test`, `python -I scripts/check-db.py`,
`pnpm install --frozen-lockfile --ignore-scripts` and `pnpm audit --audit-level high`.
On Windows, `.\scripts\security.ps1` scans all local Git history and staged
changes. Inspect the full diff before sharing. Passing checks do not merge a PR.

## Development plan

| Stage | Deliverable | Acceptance check |
| --- | --- | --- |
| Understand | A real example and a baseline | Another person can reproduce the problem |
| Plan | A single user journey and scope limits | Define success, an error case and what to omit |
| Build | End-to-end prototype | Works with synthetic sample data |
| Test | Regression tests | Reproduce both the success and failure paths |
| Review | Findings and fixes | Retest each material finding |
| Document | Setup guide and demo | Follow the guide from a fresh checkout |
| Ship | Public repository and runnable release or live URL | Verify both links without signing in |
| Automate | Repeatable checks | Run the same checks on each change |

## Release checklist

- [ ] Add the product demo, source, setup instructions and regression tests.
- [ ] Check the release from a fresh checkout and verify the public links.
- [ ] Review the history and evidence for private information before submission.
