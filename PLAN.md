# Desktop and editor migration plan

Status: proposed experiments; no active configuration changes yet.

## Objectives

Keep the setup lightweight, modular and practical. Favor demonstrable
functionality, responsiveness and low resource usage over programming
language, novelty or feature count. Experimental software is acceptable
if it is an actual usable project.

Start with the desktop, where reverting is easy. Keep the laptop on the
existing i3/Xorg stack for longer, particularly until browser screen
sharing, touchpad behavior and external monitors have been checked.
Preserve the existing X11 configuration and shared startup paths.
Unused desktop packages may be uninstalled after the trial establishes
that they are no longer needed; reinstalling them is an acceptable
rollback. Keep the laptop's installed stack unchanged for now.

## Architecture

```mermaid
flowchart TD
    A["Existing desktop / laptop configuration"] --> B["i3 / Xorg (configuration retained)"]
    A --> C["Niri / Wayland (desktop trial)"]
    C --> D["Supported XWayland integration"]
    C --> E["Desktop portals"]
    E --> F["GTK file picker"]
    E --> G["PipeWire screen sharing"]
    B --> H["Bash / Kitty / Neovim"]
    C --> H
    H --> I["CLI navigation / viu / terminal PDF viewer"]
    B --> J["DAC / ALSA hardware volume; audio backend selectable"]
    C --> J
```

Keep program-native configuration directories and existing XDG
conventions. Reuse shared configuration only where genuinely shared.
New Wayland configuration must coexist with the i3 and Xorg directories
rather than replacing them. Do not introduce a desktop configuration
framework.

## 1. Niri desktop trial

Use Niri as the first Wayland compositor to evaluate. Its horizontally
scrolling columns, independent vertical workspaces and manually
adjustable sizes are attractive for a terminal-centric workflow.
It is not a recursive i3 layout engine.

- Add a separate Niri configuration/session on the desktop.
- Retain the i3/Xorg configuration. Keep a working session during
  initial testing; obsolete desktop packages can subsequently be
  removed if they can be reinstalled. No laptop migration yet.
- Reuse familiar i3 keybindings where practical, without fighting
  Niri's horizontal column / vertical workspace model.
- Experiment with half- and full-width default columns, manual sizing
  and presets, consuming/expelling windows into vertically stacked
  columns, tabbed columns, floating and full-width splits.
- Do not require terminal-level splits or tabs; compositor-managed
  windows can serve that purpose.
- Check keyboard navigation, named workspaces, moving windows,
  columns and workspaces between monitors, independent workspace
  stacks, output placement and external monitor reconnects.
- On the laptop later, evaluate three-finger horizontal column
  navigation and vertical workspace gestures. Preserve ordinary
  application scrolling. Check current gesture bindings before
  changing them rather than assuming old custom mappings.
- Prefer normal compositor behavior over a custom automatic tiling
  daemon. Evaluate single-window maximization helpers only if the
  actual default behavior proves inconvenient.
- Sway is a conventional Wayland/i3 fallback if scrolling tiling is
  less practical than expected. No X server rewrite or compositor
  development is planned.

### Essential desktop integration

Install only the needed components, using current Arch packages and
upstream documentation rather than freezing a package list here.
Evaluate Niri's supported XWayland integration (xwayland-satellite
where appropriate), launcher, lock screen/idle handling, notifications
and clipboard only where necessary. Reuse existing working utilities
and replacements; do not change them merely because the compositor
changes. The tracked i3 configuration disables its bar on the desktop;
do not assume a bar is wanted.

Keep the GTK file picker used by Firefox and other applications;
a full GNOME or KDE desktop is not required. Configure
xdg-desktop-portal-gtk for FileChooser and a Niri-supported portal
backend for ScreenCast (the GNOME portal is a candidate). Verify
backend selection, session environment and PipeWire/WirePlumber
rather than assuming an arbitrary portal will provide capture. Use
PipeWire for video/screen capture; evaluate audio migration separately
against the requirements in section 7.

Acceptance checks:

- Firefox and normal WebRTC screen sharing work, including monitor
  sharing and individual-window capture where supported.
- Existing browser and desktop applications work, including X11-only
  applications where needed.
- GTK open/save dialogs work.
- Clipboard, keyboard layout, display scaling, suspend/resume and
  multi-monitor behavior are acceptable.
- i3/Xorg can be restored using the retained configuration and, if
  needed, reinstallation of its packages.
- Playback fidelity, default DAC routing, hardware volume control and
  microphone use meet the requirements in section 7.

## 2. Terminal: replace Ghostty with Kitty

Trial Kitty as the intended replacement, not a second permanent
terminal. Keep the Ghostty configuration even if its package is
uninstalled on the desktop. Do not evaluate Foot, Rio or Alacritty
as part of this migration. Keep the laptop's working configuration
and packages in place for now.

The existing ghostty/config.ghostty correctly starts ordinary OS
windows in home and disables working-directory inheritance. Preserve
that distinction in Kitty:

- Ordinary new terminals, including the compositor's launch binding,
  start in the home directory, not the previously focused shell's CWD.
- Provide a separate, deliberate shortcut for launching an OS window
  in the current shell directory. This is occasional behavior, not
  the default.
- Keep an optional internal split that inherits the current directory
  for temporary project work, if useful. Terminal tabs and complex
  layouts are not otherwise required.

Candidate Kitty configuration (verify locally before adoption):

```conf
working_directory ~
map ctrl+shift+n new_os_window
map ctrl+alt+n new_os_window_with_cwd
map ctrl+shift+enter launch --cwd=current --location=vsplit
```

The example keys are suggestions, not established preferences.
Confirm the splits layout is enabled if using the split action.
Keep shell integration's CWD reporting available. An ordinary
compositor launch can explicitly pass `kitty --directory ~` through
a shell or use an expanded home path. Do not globally enable CWD
inheritance. Keep theme, Hermit font and scrollback/resizing behavior
unless a specific change is wanted; let Niri control window sizing.

Verify native Kitty graphics, inline PDF display and both launch
behaviors. Compare startup, idle memory, throughput, scroll and
resize responsiveness with the existing Ghostty baseline if useful.
No comprehensive benchmark campaign or second terminal is required.
After a satisfactory trial, remove Ghostty from the desktop if
desired while retaining its config and reinstall instructions. Keep
session-specific bindings functional and avoid breaking the laptop.

References:
[Kitty actions](https://sw.kovidgoyal.net/kitty/actions/),
[launch](https://sw.kovidgoyal.net/kitty/launch/),
[shell integration](https://sw.kovidgoyal.net/kitty/shell-integration/).

## 3. File navigation and inline document viewing

Keep CLI navigation and ordinary Bash tools. No graphical file
manager or terminal file manager is required. Yazi remains optional
if preview/navigation actually improves the workflow. Retain the
standard GTK file picker rather than replacing it with a terminal
portal by default.

Keep viu if already installed and working. Test its native Kitty
graphics path in the chosen terminal; Chafa is a useful alternative
for protocol compatibility.

Try kitpdf first for inline PDF viewing, with tdf and TermPDF as
alternatives. A focused, responsive viewer is sufficient; complex
PDFs can still be opened in Firefox or the existing graphical viewer.
Do not add an extraction framework to the desktop merely to share
pi-filler's agent-facing extraction functionality.

Check installation from current upstream instructions, startup,
memory, page navigation, zoom, resize, text search and image quality.
Measure on the same small and large synthetic PDFs if comparison is
useful. No head-to-head performance winner has been established.
Do not select a reader solely for implementation language or novelty.

## 4. Bash

Retain Bash as the interactive shell and scripting baseline. Avoid
switching to Fish or Zsh merely to acquire optional interactive
features. Existing scripts and Bash-specific behavior should continue
to work. Consider bash-completion, fzf or zoxide only where not already
available and where they address a concrete need. No prompt framework
or additional history system is required.

## 5. Neovim: subtractive refactor

The tracked nvim/init.vim currently declares eight plugins, and
nvim/lua/quarto_setup.lua adds guarded Quarto/Otter/R language-server
integration. Much of this is no longer used or needed. Check the
actual local setup before changing it; do not reinstall tooling that
has already been replaced successfully. Prefer
Neovim's built-in functionality, not a different editor merely to
reduce plugin count.

Requirements:

- Preserve Vim navigation and familiar manual formatting commands.
- Preserve automatic hard wrapping during typing, not just soft wrap.
  Keep explicit manual reflow (gq), but no automatic paragraph
  reflow when editing existing text. Test textwidth and formatoptions
  in real filetypes because runtime plugins can override defaults.
- Use ordinary real tabs for indentation. Spaces-for-alignment
  behavior from vim-stabs is no longer required, including for R
  pipelines. Keep language-specific exceptions (e.g. YAML).
- Preserve useful syntax highlighting, particularly Markdown, R,
  RMarkdown and Quarto. Test mixed-language highlighting and filetype
  detection after removing specialist plugins.
- Preserve existing useful settings, including prose width (72),
  code width (79), light theme, spell-language shortcuts, clipboard,
  folding, thesaurus and filetype exceptions unless explicitly
  reconsidered.

Aim for a plugin-free configuration: remove vim-stabs, NERDCommenter
(native commenting), Goyo and unused Pandoc/Quarto/Otter plugins
where built-in equivalents or actual usage justify removal. Remove
unused Lua setup and its tests only once their scope is intentionally
retired; retain any genuinely useful syntax support if needed.
Remove vim-plug initialization if no external plugins remain.
Do not make editor changes contingent on the Wayland migration.

Test an independent minimal configuration before replacing the
existing one. Measure startup with nvim --startuptime and compare
configured versus clean startup using hyperfine if useful. Helix is
an optional experiment, not the default migration target: its
documented soft wrap and manual reflow do not establish parity with
automatic hard wrapping, and its modal editing is not identical to
Vim. A switch would need an actual benefit and hard-wrap parity.

## 6. Document tools and agent integration

The separate [pi-filler plan](https://gitlab.com/Joao-O-Santos/pi-filler/-/blob/main/PLAN.md)
covers the proposed Weavon/LiteParse viewing pipeline and native
DOCX/XLSX adapters. Keep that implementation and agent interface in
pi-filler, not duplicated in dotfiles or a Pi Sych skill.

Weavon has already replaced Pandoc in the user's working setup. Do
not plan another migration or reinstall Pandoc by default. Check the
tracked conversion scripts and configuration against the actual local
setup; reconcile stale references where necessary, preserving APA
tables, citations, templates and draft-checking behavior.
Retain LibreOffice for native Office interoperability and visual
checks where needed. No automatic dependency installation or agent
package upgrade is part of this desktop trial.

## 7. Audio: preserve output behavior

The current DAC has changed. All applications now use the selected
sound card by default; the old device-specific dacmpv and dacradio
aliases in the tracked shellrc are obsolete and need not be preserved
(remove them when implementing the cleanup).

The requirement is bit-perfect playback where the source and hardware
permit it, and volume adjustment through the DAC's ALSA hardware
controls (alsamixer), rather than unnecessary software attenuation.
The existing PulseAudio/ALSA setup is a working baseline, not a
mandatory architecture. PipeWire audio is acceptable if configured
to meet the same requirements; it may simplify Wayland screen sharing.

- Inspect the active DAC, ALSA PCM and mixer controls, default routing,
  supported sample rates and formats before selecting a configuration.
  Do not hard-code the previous DAC's device identifier.
- Evaluate PipeWire/WirePlumber with the current DAC. Ensure output
  follows the source sample rate and format where supported, with no
  unwanted resampling, DSP or software gain. Verify rather than assume
  that unity volume or a matching sample rate proves bit perfection.
- Retain hardware volume control through alsamixer; check whether
  software mixer controls or session policy interfere with it.
- Bit-perfect exclusive playback and simultaneous mixed application
  audio may have different requirements. If necessary, retain a direct
  ALSA playback path for critical listening without device-specific
  shell aliases.
- Check browser calls, microphone, screen capture, normal playback
  and DAC volume. Preserve the existing working audio configuration
  until the proposed replacement meets the requirements.

References: [ArchWiki PipeWire](https://wiki.archlinux.org/title/PipeWire),
[WirePlumber](https://wiki.archlinux.org/title/WirePlumber).

## 8. Rollout and rollback

1. Inspect actual desktop package versions and session startup paths.
   Keep current i3/Xorg configuration and a recoverable session.
   Inspect and preserve the existing audio stack.
2. Install and start Niri as an additional desktop session. Add only
   the required native configuration and integration components.
3. Exercise real application, screen-sharing and monitor workflows.
   Refine bindings and sizing rather than copying all i3 settings.
4. Replace Ghostty with Kitty on the desktop after confirming ordinary
   home-directory launches and explicit current-directory launches.
   Keep old configuration files; evaluate inline PDF viewers.
5. Simplify Neovim independently, with explicit hard-wrap and syntax
   checks before replacing the current configuration.
6. After a successful desktop trial, decide whether to test Niri on
   the laptop. The old laptop stack stays in place in the meantime.
7. Update ARCHITECTURE.md to reflect implemented changes, document
   actual verification and remove this plan when completed.

Keep changes in small reversible commits. Retain configuration files
for uninstalled software; reinstalling is a valid rollback. Do not
modify shared configuration in ways that break the existing laptop
session. No hardware-specific setup should silently become a global
default.

This plan records decisions and experiments only. It does not claim
that installations, configuration edits or local benchmarks have
already been performed.
