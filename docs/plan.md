# Work plan

Copy this outline for each small change. Use synthetic examples in Git.

## Ready

- [ ] Describe one user's task, the current difficulty and a measurable baseline.
- [ ] Write the expected result and a failure case before implementing.
- [ ] List what is out of scope and which data must stay local.

## In progress

- [ ] Pick a development branch and record the design decision in [architecture.md](architecture.md).
- [ ] Implement the smallest change that passes both checks.
- [ ] Record the exact reproduction command, expected result and observed result.

## Review

- [ ] Inspect staged files, test the failure path and check for private data.
- [ ] Follow the [workstation guide](windows.md) from an ordinary terminal.
- [ ] Record remaining risks and link the reviewed commit.

A starter example is the local evidence renderer. Its empty input must fail with
`Add a real entry first`. A valid entry with unknown usage must show
`Tokens — unavailable`. Run `node --test test/evidence.test.mjs` for both checks.
Product selection and product tests are still open.
