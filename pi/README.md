# Pi Sych private overlay

This tracked, secret-free directory configures the local Pi supervisor. Pi
loads Pi Sych for its workbench, Plannotator integration, and shared skills,
plus Pi Auch for passive quota visibility. Do not configure Plannotator
separately.

`AGENTS.md` holds the short personal context loaded by Pi. `STACK.md` records
machine tools for tasks that need them. Project-specific conventions stay in
project files; the reusable writing and R defaults are in Pi Sych.

`pi-sych/config.json` contains the Pi Sych compaction and reassessment settings.
`pi-sych/worker-models.json` and `pi-sych/worker-agent/` hold the worker catalog
and separate Pi configuration.

Credentials, model stores, sessions, worker state, installed packages, and
runtime artifacts remain ignored or outside Git. This machine loads Pi Sych
from the local checkout at `~/hacks/pies/pi-sych`, so a fresh session can use
local changes before they are published. To return to the Git-managed copy,
replace the local source in `settings.json` with
`git:git@gitlab.com:Joao-O-Santos/pi-sych`. Use
`pi update --extensions --no-approve` for managed packages; it does not update
the local checkout.
