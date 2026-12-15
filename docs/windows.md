# Windows workstation

## Start here

Open PowerShell at the repository root. For the four starter tests, all you
need is Node.js 22 or newer. No sign-in or package install is required.

```powershell
node --test
code --new-window --profile Build-with-Codex .
```

Keep your existing execution policy. Call `pnpm.cmd` and `npm.cmd` explicitly
if Windows blocks command wrappers. The scripts use Windows PowerShell 5.1
and do not need Codex, PowerShell 7, WSL or a running Docker engine.

## Set up another Windows x64 checkout

Use a fresh directory. Check out the reviewed setup branch or a revision
containing these scripts, then create a development branch. Do not work on main.
Use an existing Git for Windows installation, Node LTS with npm, VS Code and
Python 3.12+ with SQLite. Open the named VS Code profile once as shown above.

```powershell
git switch -c work/my-task
.\scripts\setup.ps1 -InstallTools -Editor
.\scripts\enable-guards.ps1
.\scripts\doctor.ps1
```

- Plain `setup.ps1` sets missing clone-local values for fast-forward pulls,
  simple pushes, long paths and `code --wait`. It leaves identity and global
  configuration alone. Review existing local settings if they differ.
- `-InstallTools` installs missing pnpm 12.29.0 under the existing user npm
  prefix and checksum-verifies Gitleaks 8.30.1 in
  `%LOCALAPPDATA%\Programs\Gitleaks`. The user npm prefix must be on PATH.
  Inspect the pinned [Gitleaks release](https://github.com/gitleaks/gitleaks/releases/tag/v8.30.1)
  before changing its hash. This switch needs network access for missing tools.
- `-Editor` adds missing recommendations to the named profile. Use Test Explorer
  for Node tests, markdownlint for plans, PowerShell for scripts and GitHub Pull
  Requests for optional online reviews. Built-in Git and Markdown work offline.
- `enable-guards.ps1` copies the two reviewed hooks into the local Git hooks
  folder. It refuses to replace different hooks. The hooks reject commits on
  main and pushes targeting main, check staged whitespace and scan staged
  changes for secrets. Local hooks do not enforce remote branch rules.
- Initialize the private journal once per new checkout with
  `node scripts/evidence.mjs init`. This creates the ignored `.local` directory.
  Follow the [evidence guide](../evidence/README.md). Keep independent backups.
- `doctor.ps1` checks the toolchain, Git identity, profile, SQLite, staged
  changes, WSL, Docker and tests. Use `-RequireDocker` for strict container
  checks. It prints failures and exits unsuccessfully if required checks fail.

## Daily workflow

1. Start with `git status -sb`. Check the [plan](plan.md) and record an
   [architecture decision](architecture.md) for material design changes.
2. Run `node --test` or `pnpm.cmd test`. Run `pnpm.cmd run coverage` for
   coverage, or press F5 to debug. These checks cover the evidence tooling.
3. Use **Terminal → Run Task** for the SQLite check or private SQL shell. Try
   `SELECT 2 + 3;` and expect 5. The shell uses `.local/sandbox.sqlite`.
   Use synthetic data. The automated check uses an in-memory database and
   verifies a round trip, rejection of a missing title and rollback.
4. Stage only intended files with `git add -- <path>`. Read `git diff --cached`
   and run `.\scripts\review.ps1`. It uses the local merge base with
   `origin/main`, prints a summary, checks whitespace, scans history and the
   index, then runs tests. Run `git fetch origin` first for current remote refs.
5. Review untracked and unstaged changes separately. The scanner can miss
   secrets. Review the [PR checklist](../.github/pull_request_template.md)
   before sharing. GitHub CLI and hosted reviews require separate authentication.
   If dependencies are added, review lockfile changes and use `pnpm.cmd audit`
   with network access after checking what metadata will be sent.

## Troubleshooting and reversal

- A failed test should be reproduced with `node --test test/evidence.test.mjs`.
  An empty journal is intentionally rejected by the renderer. Never fill gaps
  with invented records. A failed Gitleaks check needs manual review before
  committing. Keep real credentials out of all fixtures.
- If Docker is unavailable, open Docker Desktop and check `wsl.exe -l -v` and
  `docker.exe version`. On Windows Home use Linux containers. See
  [Docker's Windows requirements](https://docs.docker.com/desktop/setup/install/windows-install/).
- To undo the local setup, compare the two hooks with `scripts/hooks` and
  remove only matching copies. Unset only local Git values added by setup
  with `git config --local --unset <key>`. Remove the dedicated profile in
  VS Code if unused. Check other projects before uninstalling user tools.
  Keep private data backed up before retiring any clone.
