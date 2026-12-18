# Local stack

- Arch Linux, x86_64. Bash shell; Neovim is the configured editor.
- R and Rscript for analysis; Quarto and Pandoc for reports, teaching sites, and slides. Panache is available for Markdown and Quarto formatting. Prefer the project's own render, check, and format targets.
- Git, Make, ripgrep, Node.js, npm, and `glab` are available. Use local Git commits when requested or conventional for the project. Treat pushes, tags, and publication as separate decisions.
- Pi's active user configuration is `~/.config/pi`; `pi-sych/worker-agent` is separate. Use the tools exposed in the current session and verify availability before running machine-dependent work.
- Avoid creating new top-level home-directory dotfiles or directories. Prefer existing XDG-style locations and honor configured data-directory variables.
- Prefer system-wide software installation when practical; user-scoped Pi-managed packages are also appropriate when useful.
