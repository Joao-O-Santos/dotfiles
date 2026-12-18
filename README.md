# Dotfiles

My dotfiles for the programs I use. Updated continuously since 2022.

## Programs Configured

| Program | Config Files | Purpose |
|--------|-------------|---------|
| **kitty** | `kitty/kitty.conf` | Primary terminal emulator |
| **ghostty** | `ghostty/config.ghostty` | Retained terminal fallback |
| **zen** | `zen/profiles.ini`, `zen/installs.ini` | Browser (replaced firefox) |
| **i3** | `i3/config` | X11 fallback session |
| **Niri** | `niri/config.kdl` | Desktop Wayland session with Oniri single-window maximize; i3/Xorg remains available via `startx` |
| **shell** | `shellrc`, `profile` | Shell config (bash) |
| **git/GnuPG** | `git/config`, `scripts/exclude`, `gnupg/gpg-agent.conf` | Version control with GTK pinentry and GPG-backed SSH |
| **nvim** | `nvim/init.vim` | Plugin-free text editor with Markdown, Quarto and R support |
| **pandoc** | `pandoc/docx/word/styles.xml` | Document conversion |
| **R** | `R/Rprofile` | Statistics (browser, packages) |
| **mutt** | `mutt/muttrc` | Mail client |
| **mimeapps** | `mimeapps.list` | Default app associations |
| **xorg** | `xorg/xinitrc` | X11 init |
| **wallpapers** | `wallpapers/` | Desktop backgrounds |
| **pi** | `pi/*` | Pi Sych supervisor overlay, Pi Auch quota display, skills, and workbench preferences |
| **applications** | `applications/*.desktop` | Custom Kitty-backed file viewers and editor launchers |
| **scripts** | `scripts/` | Utilities and regression tests |

Pi Sych is the active workbench. Prior OpenCode configuration is no longer
tracked or loaded; any retained remnants are private ignored state.

## Versioning

This project uses annotated [semver](https://semver.org/) tags across the
entire repository. **Current version:** v9.1.0. See
[CHANGELOG.md](CHANGELOG.md) for the full release history back to v0.1.0
(2022-03-30).

## Scripts

Standalone scripts live in the `scripts/` directory and are added to
`PATH` via `shellrc`. The symlink helper `link_configs.sh` lives at the
repository root.

**Converters:**
- `convert.sh` — Pandoc wrapper for Markdown, HTML, and DOCX output; DOCX
  conversion applies the repository's APA table filter

**Literature tools (~/lit):**
- `litsearch.sh` — Read-only search of the v2 literature database

**Drafting tools:**
- `chkdrft.sh` — Check drafts for TODOs, missing citations, and unaddressed
  comments
- `toc.sh` — Generate a table of contents from markdown headings
- `tso.sh` — Generate a topic sentence outline from paragraphs

**Utilities:**
- `backup.sh` — Tar backup; refuses to replace an existing `bp.tar` or `bp.tar.xz`
- `f.sh` — Find files by name pattern (ripgrep wrapper)
- `o.sh` — Open PDFs in TDF, images in viu, and text files in Neovim in the current terminal; send HTML to Zen and other files to xdg-open
- `pull_all.sh` — Pull all git repositories under `$HOME`
- `update-all.sh` — Update Arch, R, and Pi in sequence

**Tests:**
- `test_scripts.sh` — Run the script regression suites
- `test_*.sh` — Focused tests for the utilities, converters, and shell setup;
  literature search tests use a temporary database
- `nvim/tests/behavior.sh` — Headless Neovim editing and syntax checks

To run the complete update sequence:

```bash
update-all.sh
```

Use `update-all.sh --dry-run` to inspect the commands first. Generic global npm
packages are intentionally not updated here: this installation contains both
pacman-owned Node packages and Pi's separately managed global installation.
Neovim uses no external plugins in this configuration.

## Literature Library

The `~/lit` directory is a separate git repository (independently
version-controlled, not part of this dotfiles repo) containing ~1,500
academic papers organized by topic. Its SQLite + FTS5 database indexes title,
abstract, topic tags and DOI/URL. `litsearch.sh` requires Python 3 with SQLite
FTS5, opens `~/lit/_index.db` read-only, and supports FTS5 expressions,
`--dir`, `--count`, `--recent N`, `--year DIR YEAR`,
`--dir DIR --year START END`, `--doi TEXT`, and `--file TEXT` (see `--help`).
Substring searches treat `%` and `_` literally. Results are tab-separated;
`--file` returns all columns. Invalid FTS expressions report an error.

Follow `~/lit/AGENTS.md` and `~/lit/README.md` to verify metadata against
the actual PDF and record evidence before manually updating the database and
indexes.

## Quick Start

```bash
# Install GTK pinentry, then link all tracked configuration into place.
# On Arch, /usr/bin/pinentry-gtk is provided by the pinentry package.
sudo pacman -S pinentry
./link_configs.sh

# Reload gpg-agent after linking its configuration.
gpgconf --kill gpg-agent
gpg-connect-agent --quiet /bye

# Start the Pi Sych workbench:
pi

# First signed commit in a session: pre-warm GPG to cache passphrase
gpgwarm
git commit --allow-empty -m "First commit"
```

## GPG and SSH

`gnupg/gpg-agent.conf` is the repository's sole, non-secret GPG-agent
configuration. `link_configs.sh` links it to `~/.gnupg/gpg-agent.conf`, the
path read by `gpg-agent`, and preserves an existing regular config as
`~/.gnupg/gpg-agent.conf.pre-dotfiles` before linking. It uses GTK pinentry
for a separate graphical prompt and enables GPG-backed SSH authentication.
GPG signing and SSH both use 12-hour default and maximum cache TTLs, so use
cannot extend either cache entry beyond 12 hours.

The repository tracks **only** that settings file beneath `gnupg/`. Private
keys, keyboxes, trust databases, `sshcontrol`, sockets, and passphrase caches
remain local under `~/.gnupg/` and are never tracked.

`shellrc` updates `GPG_TTY` for each interactive terminal and gets
`SSH_AUTH_SOCK` from `gpgconf`. Verify the live setup after linking:

```bash
readlink -f ~/.gnupg/gpg-agent.conf
/usr/bin/pinentry-gtk --version
echo test | gpg --clearsign -o /dev/null
ssh-add -l
```

## Documentation

- `ARCHITECTURE.md` — system layers, data flow, and entry points
- `STRUCTURE.md` — directory purposes and extension conventions
- `CHANGELOG.md` — release history and unreleased changes since 2022

## Legalities

The files or sets of modifications that I've authored in this project,
if ever considered copyrightable, are hereby licensed under CC0-1.0 (see
`./LICENSES/CC0-1.0`). **You still need to comply with the
original licenses for files others have authored (see table below).**

**WARNING: Some configuration files are the works of other authors and
are under different licenses.** In those cases the original licenses
must be obeyed. This mostly means that if you share those files you must
include the original author's copyright notice and the full text of the
license. The copyright notice is at the top of said files. The full text
for the license is in `./LICENSES/` and is named after the corresponding
spdx license identifier. Below is a table with the files and their
corresponding licenses, please refer to it if the file does not include
an spdx license identifier.

| File                          | SPDX-License-Identifier      |
|-------------------------------|------------------------------|
| `.gitignore`                  | CC0-1.0                      |
| `README.md`                   | CC0-1.0                      |
| `R/Rprofile`                  | GPL-2.0-only or GPL-3.0-only |
| `kitty/kitty.conf`            | CC0-1.0                      |
| `ghostty/config.ghostty`      | CC0-1.0                      |
| `git/config`                  | CC0-1.0                      |
| `i3/config`                   | BSD-3-Clause                 |
| `link_configs.sh`             | CC0-1.0                      |
| `mimeapps.list`               | CC0-1.0                      |
| `mutt/muttrc`                 | CC0-1.0                      |
| `niri/config.kdl`             | BSD-3-Clause                 |
| `nvim/init.vim`               | CC0-1.0                      |
| `pandoc/docx/word/styles.xml` | CC0-1.0                      |
| `playlist.m3u`                | CC0-1.0                      |
| `profile`                     | CC0-1.0                      |
| `scripts/backup.sh`           | CC0-1.0                      |
| `scripts/chkdrft.sh`          | CC0-1.0                      |
| `scripts/convert.sh`          | CC0-1.0                      |
| `scripts/exclude`             | CC0-1.0                      |
| `scripts/f.sh`                | CC0-1.0                      |
| `scripts/litsearch.sh`        | CC0-1.0                      |
| `scripts/o.sh`                | CC0-1.0                      |
| `scripts/pull_all.sh`         | CC0-1.0                      |
| `scripts/toc.sh`              | CC0-1.0                      |
| `scripts/tso.sh`              | CC0-1.0                      |
| `scripts/update-all.sh`       | CC0-1.0                      |
| `scripts/test_backup_pull_all.sh` | CC0-1.0                   |
| `scripts/test_litsearch.sh`   | CC0-1.0                      |
| `scripts/test_script_regressions.sh` | CC0-1.0                |
| `scripts/test_scripts.sh`     | CC0-1.0                      |
| `shellrc`                     | CC0-1.0                      |
| `xorg/xinitrc`                | CC0-1.0                      |
| `zen/installs.ini`            | CC0-1.0                      |
| `zen/profiles.ini`            | CC0-1.0                      |

## Author

Joao-O-Santos (joao.filip.oliv.santos94@gmail.com)
