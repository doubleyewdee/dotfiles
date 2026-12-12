# Neovim

This is a small custom configuration using **lazy.nvim**, not the LazyVim
distribution. `.vimrc` remains available for machines without Neovim; Neovim
does not source it. Plugin versions are recorded in `lazy-lock.json`.

## Setup

Use Neovim 0.13+, git, curl, ripgrep, and a C compiler. Install Node.js for
Node-based language servers, plus tree-sitter's CLI for installing parsers.
On macOS/Homebrew:

```sh
brew install neovim node ripgrep fd tree-sitter-cli
chezmoi apply
nvim
```

The first launch downloads plugins. `:Lazy` manages them; `:Lazy restore`
restores the lockfile's versions. After intentional updates with `:Lazy update`,
bring the lockfile back into the chezmoi source with
`chezmoi re-add ~/.config/nvim/lazy-lock.json`.

## Languages

Filetypes are detected automatically; only matching language servers start.
Mason installs this daily set automatically:

| Language | Tools |
| --- | --- |
| Python | Pyright for completion/types, Ruff for linting/formatting |
| Go | gopls |
| Rust | rust-analyzer |
| C# | Roslyn (`roslyn_ls`, standard Mason `roslyn-language-server` package) |
| Bash | bash-language-server |
| Lua / Neovim config | lua-language-server |

Install Node.js, Go, a Rust toolchain, and .NET 10+ for the corresponding
languages. Mason installs editor tools, not language SDKs. Python prefers a
project-root `.venv/bin/python`, then an inherited `VIRTUAL_ENV`, then Pyright's
normal interpreter discovery. Launching from an activated environment works.
`:LspPyrightSetPythonPath /path/to/python` changes an attached Python server.
Ruff handles formatting/import actions, while Pyright handles hover/type info.
Formatting remains explicit (Space-cf), never on save.

Zsh retains native syntax highlighting and buffer/path completion. BashLS is
deliberately not attached to Zsh: Bash diagnostics can reject valid Zsh syntax.
Use `zsh -n file.zsh` for syntax checking.

`.kql` and `.csl` files load **kql-nvim** only when needed. Its offline
completion feeds the usual completion menu; `K` shows built-in table info.
This is not a full Kusto language server: built-in schemas cover common Log
Analytics tables, not arbitrary ADX databases. No Azure connection or query
execution happens automatically.

Rarer servers are opt-in:

```vim
:MasonInstall typescript-language-server html-lsp css-lsp clangd
:TSInstall javascript typescript tsx html css c cpp
```

These cover JS/TS, HTML, CSS, and C/C++ respectively. Mason-installed servers
are enabled automatically through mason-lspconfig. There is no downloader
that guesses and installs arbitrary tools when opening an unfamiliar file.
Installed-but-unused servers cost disk space, not running processes. Started
servers can stay alive for reuse while Neovim is open. Project indexing,
especially for Rust and C#, is the main CPU/memory cost; C# background
diagnostics are limited to open files rather than whole-solution analysis.

Language servers provide diagnostics, navigation, and semantic completion;
Tree-sitter provides syntax highlighting. Common/daily syntax parsers install
automatically; built-in Vim highlighting works while parsers are unavailable.
Use `:checkhealth lazy mason nvim-treesitter codecompanion sidekick` to diagnose
setup issues.
Sidekick's health check may report a missing Copilot LSP: that is expected
in this CLI-only setup, since its automatic next-edit feature is disabled.

## Everyday keys

`Space` is the leader; pause after it to see available shortcuts.

| Key | Action |
| --- | --- |
| Alt/Meta-1…9,0 | Select file buffer 1…10, matching the numbers in the top bar |
| Space-1…9,0 | Same selection if the terminal intercepts Alt |
| `]b` / `[b` | Next / previous buffer |
| Space-bd | Close buffer without discarding unsaved edits |
| Space-w | Save |
| Space-e / Space-fe | Toggle file tree / reveal current file |
| Space-: / Space-? | Command palette / search keybindings |
| Ctrl-p / Space-ff | Find file |
| Space-fg / Space-fb / Space-fh | Search project text / buffers / help |
| Space-ft | Preview installed colorschemes |
| Ctrl-h,j,k,l | Move between splits |
| Space-sv / Space-sh | Vertical / horizontal split |
| Space-uz | Toggle automatic centered editing for this tab |
| `gd` / `gr` / `gi` / `K` | Definition / references / implementation / hover |
| Space-rn / Space-ca / Space-cf | Rename / code action / format |
| `[d` / `]d` / Space-xd / Space-xx | Previous / next diagnostic / detail / list |
| Ctrl-Space / Ctrl-n,p / Ctrl-y | Show completion / select / accept |
| `Q` / F2 / F3 | Reflow paragraph / toggle whitespace / search highlights |

These are **file buffers**, not Vim tabpages (which contain window layouts).
Alt switching works in normal and insert mode. In iTerm2, set the relevant
Option key to **Esc+** in Profiles → Keys, and remove conflicting digit
shortcuts if necessary. tmux retains its prefix-based window shortcuts.

TokyoDark is the startup theme; Cyberdream, Rose Pine, and Catppuccin are also
installed. Themes use opaque backgrounds without italic comments, and line
numbers are absolute. Nerd Font icons identify file types and folders;
diagnostic signs retain readable E/W/I/H labels. Change font size in the
terminal profile; Neovim cannot set a TUI font size. UI choices live in
`lua/plugins/ui.lua`, ordinary settings in `lua/config/options.lua`.

Browse themes at [Dotfyle](https://dotfyle.com/neovim/colorscheme/top) or
[vimcolorschemes](https://vimcolorschemes.com/). Space-ft previews installed
themes only, including the variants shipped by each theme. The statusline
follows the selected colorscheme. A picker selection lasts for this session
only: the next run starts in TokyoDark again. Change `vim.cmd.colorscheme(...)`
in `ui.lua` to set a different startup theme.

## Rulers and reflow

Theme-colored rulers mark columns 80 and 120 (`colorcolumn`); they are visual
guides, not line-length limits. Paragraph/selection reflow with `Q` (or `gq`)
uses the buffer's `textwidth`.

Use `:setlocal textwidth=100` to change the current buffer's reflow width.
Neovim's built-in EditorConfig support sets this from `max_line_length`,
allowing project/file-specific widths in `.editorconfig`, for example:

```ini
[*.md]
max_line_length = 120
```

There is no Neovim-specific Markdown width override. With `textwidth=0`,
manual reflow normally falls back to 79 columns. A nonzero `textwidth` can
also hard-wrap text while typing, depending on the buffer's `formatoptions`;
`:setlocal formatoptions-=t formatoptions-=c` disables that automatic wrapping.

For VS Code-style visual word wrapping without modifying the file, use
`:setlocal wrap linebreak`; `:setlocal nowrap` turns it off. This is separate
from both `textwidth` (hard reflow) and the 160-column centered pane width.

## Command discovery and centered editing

Space-: opens Telescope's searchable plugin/custom-command palette. Space-?
searches keybindings and their descriptions, including Lua-backed actions
that do not have their own Ex commands. Together these complement WhichKey's
delayed prefix hints. Search by typing; use Ctrl-n/p to select and Enter to
run (commands taking arguments open the command line for you to finish).
For built-in Ex commands, type `:` followed by a prefix and use Tab completion.

**no-neck-pain.nvim** automatically adds empty side padding around wide editing
layouts, targeting 160 columns per code pane. Narrow layouts need no padding;
splits and the file tree count toward the available space. This is centering,
not full-screen Zen mode: the buffer bar, statusline, diagnostics, and other
windows remain available. It does not change wrapping or reformat text.
Space-uz (or `:NoNeckPain`) toggles it for the current tab; turning it off stays
off in that tab until toggled back on. New launches enable it again.

## Terminal buffers and tmux

`:terminal` opens a shell in a buffer; `:vsplit | terminal` opens one beside
your code. Ctrl-\\ Ctrl-n leaves terminal input mode, after which normal window
and buffer shortcuts work; `i` resumes terminal input.

Use terminal buffers for short-lived shells, tests, and REPLs alongside code.
Keep tmux for persistent shells, long-running work, and SSH detach/reattach:
closing Neovim normally terminates its terminal jobs. Restoring an editor
session can restore layouts, but not live processes.

## AI

There are two independent workflows. Neither starts an AI session nor sends
requests merely by opening a source file. Automatic Copilot next-edit
suggestions are disabled; normal completion comes from language servers,
buffer words, paths, and snippets.

**CodeCompanion** provides editor-native chat and inline transformations:

| Key | Action |
| --- | --- |
| Space-ac | Toggle chat |
| Space-aa | Action palette (also works on a visual selection) |
| Space-ai | Enter an inline edit prompt; type the instruction and press Enter |
| Space-ay (visual) | Add selection to chat |

Run `:Copilot auth` once to sign in for CodeCompanion (separate from CLI
authentication). The copilot.lua plugin is loaded only for this command;
its automatic suggestions, panel, and source-buffer attachment are disabled.
Credentials stay in Copilot's per-machine store, not in these dotfiles.

Copilot is the default provider, without a hardcoded model. Use `ga` in the
chat to select a provider/model; availability follows your subscription.
Other built-in providers include Anthropic, OpenAI, Gemini, Azure OpenAI,
and Ollama. API-backed providers use their environment variables, e.g.
`ANTHROPIC_API_KEY` or `OPENAI_API_KEY`; do not put credentials in this repo.
See the [adapter documentation](https://codecompanion.olimorris.dev/configuration/adapters-http).

**Sidekick** hosts AI CLIs and sends them context on demand:

| Key | Action |
| --- | --- |
| Space-at | Open/focus Copilot CLI |
| Space-as | Choose an installed CLI (Copilot, Claude, Codex, Gemini, etc.) |
| Space-af / Space-av (visual) | Send file / selected text |
| Space-ap | Choose a context-aware prompt |
| Ctrl-\\ Ctrl-n | Leave terminal input mode to use normal editor keys |

Install/authenticate each CLI separately. Sidekick starts CLI executables,
not interactive zsh aliases/functions; work-specific shell wrappers do not
automatically apply. Its sessions are editor-local for now, not persistent
tmux sessions. Changes made externally are reloaded when the buffer is
unmodified; Neovim does not silently overwrite your unsaved edits.

## Shell and Git

`.zshenv` sets `EDITOR` and `VISUAL` to `nvim`, falling back to `vim` then
`vi`. This also applies inside VS Code terminals and over SSH. Interactive
`vi`/`vim` aliases and completion use Neovim when installed; `command vim`
still runs the original executable. `fdc` uses `$EDITOR`.

Git inherits the editor rather than forcing VS Code. Its explicit diff/merge
tools still use VS Code. Machine-local Git includes and `GIT_EDITOR` can
override this; inspect with `git var GIT_EDITOR` and
`git config --show-origin --get core.editor`. Per-machine shell overrides
belong in `.zshenv.local` / `.zshrc.local`.
