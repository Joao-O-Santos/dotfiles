# Pi Sych private overlay

This tracked, secret-free directory configures the local Pi supervisor. Pi
loads Pi Sych for its workbench and shared skills, Pi Auch for passive quota
visibility, and Plannotator as a separate Pi extension. Plannotator's Inbox is
enabled in `$PLANNOTATOR_DATA_DIR/config.json` and is separate from Pi Sych's
proposal inbox. On this machine `PLANNOTATOR_DATA_DIR` is `~/.cache/plannotator`.

`AGENTS.md` holds the short personal context loaded by Pi. `STACK.md` records
machine tools for tasks that need them. Project-specific conventions stay in
project files; the reusable writing and R defaults are in Pi Sych.

`pi-sych/config.json` contains the Pi Sych compaction and reassessment settings.
`pi-sych/worker-models.json` and `pi-sych/worker-agent/` hold the worker catalog
and separate Pi configuration.

Credentials, model stores, sessions, worker state, installed packages, and
runtime artifacts remain ignored or outside Git. This machine loads Pi Sych from the Git-managed package configured in
`settings.json`. Use `pi update --extensions --no-approve` to update managed
packages. The Plannotator CLI is installed system-wide by `plannotator-bin`;
run `plannotator inbox` to open its local Inbox.
