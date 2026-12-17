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
Do not remove the existing X11 session or alter shared startup paths
just to experiment with Wayland.

## Architecture

```mermaid
flowchart TD
    A["Existing desktop / laptop configuration"] --> B["i3 / Xorg (retained)"]
    A --> C["Niri / Wayland (desktop trial)"]
    C --> D["Supported XWayland integration"]
    C --> E["Desktop portals"]
    E --> F["GTK file picker"]
    E --> G["PipeWire screen sharing"]
    B --> H["Bash / Ghostty / Neovim"]
    C --> H
    H --> I["CLI navigation / viu / terminal PDF viewer"]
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
- Retain i3/Xorg as an immediately available session. No laptop
  migration until the desktop trial has established a useful setup.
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
where appropriate), a small launcher (fuzzel is a candidate), lock
screen/idle handling, notifications, clipboard and a minimal bar only
where necessary. Reuse existing utilities when compatible.

Keep the GTK file picker used by Firefox and other applications;
a full GNOME or KDE desktop is not required. Configure
xdg-desktop-portal-gtk for FileChooser and a Niri-supported portal
backend for ScreenCast (the GNOME portal is a candidate). Verify
backend selection, session environment and PipeWire/WirePlumber
rather than assuming an arbitrary portal will provide capture.

Acceptance checks:

- Firefox and normal WebRTC screen sharing work, including monitor
  sharing and individual-window capture where supported.
- Existing browser and desktop applications work, including X11-only
  applications where needed.
- GTK open/save dialogs work.
- Clipboard, keyboard layout, display scaling, suspend/resume and
  multi-monitor behavior are acceptable.
- The previous i3 session still starts without repair.

## 2. Terminal

Keep Ghostty as the working baseline. Its Kitty graphics protocol and
scrollback/reflow cover the important requirements. Extra tabs,
multiplexing or built-in splits are not reasons to switch.

The tracked ghostty/config.ghostty currently disables new-window
working-directory inheritance and enables maximization. Experiment
with enabling window-inherit-working-directory and verify Bash shell
integration so a new OS terminal window starts in the current project
directory. Consider disabling forced maximization for the Niri
session if it interferes with compositor-managed sizing. Preserve
existing theme, font and other preferences unless deliberately changed.

| Terminal | Reason to evaluate |
| --- | --- |
| Ghostty | Current baseline; fast output and Kitty graphics |
| Kitty | Fast GPU terminal, native graphics and new-window CWD binding |
| Foot | Low memory/startup overhead; Sixel rather than Kitty graphics |
| Rio | Optional Rust GPU terminal; no need to change just for Rust |
| Alacritty | Fast minimalist terminal, but no native pixel graphics |

Use comparable local measurements on the actual desktop: launch to
first visible prompt, idle PSS, peak PSS/RSS during large output,
throughput, typing/scroll responsiveness, resize/reflow, GPU overhead
where measurable and repeated terminal-window startup. Record versions
and settings. Do not treat different published workloads as a single
ranking or assume GPU allocation is covered by RSS. Kitty development
benchmarks do not necessarily represent its installed release.

Test image display and inline PDF rendering before selecting a
replacement. Foot is a useful low-resource baseline, but its graphics
protocol may exclude the chosen PDF viewer. Choose one ordinary
terminal unless a second has a concrete purpose.

Use Bash job control when appropriate: Ctrl-Z suspends; bg resumes
in the background and fg in the foreground. An interactive Pi session
is usually better kept in a separate compositor-managed terminal.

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

The tracked nvim/init.vim declares eight plugins, and
nvim/lua/quarto_setup.lua adds guarded Quarto/Otter/R language-server
integration. Much of this is no longer used or needed. Prefer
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

Evaluate Weavon as a possible replacement for Pandoc in local
conversion scripts only after checking existing APA tables, citations,
templates and draft-checking behavior. Preserve existing conversion
scripts until their relevant outputs and regressions are verified.
Retain LibreOffice for native Office interoperability and visual
checks where needed. No automatic dependency installation or agent
package upgrade is part of this desktop trial.

## 7. Rollout and rollback

1. Inspect actual desktop package versions and session startup paths.
   Keep current i3/Xorg configuration and a recoverable session.
2. Install and start Niri as an additional desktop session. Add only
   the required native configuration and integration components.
3. Exercise real application, screen-sharing and monitor workflows.
   Refine bindings and sizing rather than copying all i3 settings.
4. Evaluate Ghostty CWD inheritance, terminal alternatives and inline
   PDF viewers. Keep existing defaults until a candidate is useful.
5. Simplify Neovim independently, with explicit hard-wrap and syntax
   checks before replacing the current configuration.
6. After a successful desktop trial, decide whether to test Niri on
   the laptop. The old laptop stack stays in place in the meantime.
7. Update ARCHITECTURE.md to reflect implemented changes, document
   actual verification and remove this plan when completed.

Keep changes in small reversible commits. Do not modify shared
configuration in ways that break the existing laptop session. No
hardware-specific setup should silently become a global default.

This plan records decisions and experiments only. It does not claim
that installations, configuration edits or local benchmarks have
already been performed.
