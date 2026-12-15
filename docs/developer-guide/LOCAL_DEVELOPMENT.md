# Local development without AI

Recommended Windows checkout: C:\Projects\Build-with-Codex. Install Git and Node.js 22+; run `git clone https://github.com/ARS1002/Build-with-Codex.git`, then `cd Build-with-Codex` and `node --test`. Existing evidence tooling needs no dependencies. To inspect the foundation branch, run `git fetch origin` and `git switch --track origin/docs/m0-project-possibilities` (if not already checked out).

Future app setup will use pinned dependencies, lockfiles, migrations, synthetic seeds and documented commands. No AI API key will be needed. External integrations use clearly labeled local adapters. Real OAuth and publishing require connectivity. Do not commit secrets or private evidence. Keep STATUS.md current. Application commands are not implemented yet.
