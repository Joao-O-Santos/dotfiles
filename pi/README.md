# Pi Sych private overlay

This tracked, secret-free directory configures the local Pi supervisor. Pi
loads Pi Sych and the other in-house packages from unversioned Git sources;
Plannotator is the regular npm Pi extension. Pi Auch provides passive quota
visibility. Plannotator provides its own review and annotation commands; Pi
Sych does not write its former automatic feedback sidecars.

`AGENTS.md` holds the short personal context loaded by Pi. `STACK.md` records
machine tools for tasks that need them. Project-specific conventions stay in
project files; reusable writing and R defaults are in Pi Sych.

`pi-sych/config.json` contains the Pi Sych compaction and reassessment settings.
`pi-sych/worker-models.json` and `pi-sych/worker-agent/` hold the worker catalog
and separate Pi configuration.

The `git:` package entries in `settings.json` track the in-house repositories
without pinning a tag or version; Plannotator uses the unversioned
`npm:@plannotator/pi-extension` package. Pi installs Git checkouts under
`~/.config/pi/git` and npm packages under `~/.config/pi/npm`; these are install
locations, not version pins. Update managed packages with
`pi update --extensions --no-approve`. The Pi extension includes
Plannotator's review UI; its separate CLI is needed for Inbox and
command-line use.

Plannotator data uses `PLANNOTATOR_DATA_DIR=$HOME/.cache/plannotator` in the
shell and in `environment.d/pi.conf` for future graphical sessions. Its config
is `~/.cache/plannotator/config.json`, including the enabled Pi Inbox tool.
Plannotator plan mode is not a security boundary: Bash and other extension
tools are not blocked, and the `write`/`edit` gate allows Markdown files inside
the working directory, not only the plan file. Credentials, model stores,
sessions, worker state, installed packages, and runtime artifacts remain
ignored or outside Git.
