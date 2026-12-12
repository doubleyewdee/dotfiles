# Sweeping installer appends

After applying the dotfiles, run:

```sh
dotfiles-sweep --dry-run
dotfiles-sweep
```

By default this checks `~/.gitconfig`, `~/.zshrc`, and `~/.zshenv`. To check only
one, use `dotfiles-sweep ~/.gitconfig`. The helper requires Python 3 and chezmoi; Git config
validation also requires git.

The current file must exactly match `chezmoi cat <file>` followed by extra bytes.
Only that suffix moves to the corresponding unmanaged `.local` file, after any
existing contents. The managed file is restored to the rendered version. Existing
permissions are preserved; new local files are private. Re-running is a no-op.

Non-append edits are left untouched and produce a nonzero exit status; other
files are still checked. If a file has both edits and appends, neither is moved.
Resolve the edits first. Source changes that have not been applied can likewise
prevent a match. Symlinks and managed baselines without a final newline are refused.

Git appends must parse as standalone Git config, and the combined local file must
also parse. A complete `[credential "..."]` block works; bare keys belonging to a
section in the managed file do not. This checks syntax, not the meaning of settings.
Shell appends are moved verbatim and are not syntax-checked.

Before writing, originals are saved in a private `dotfiles-sweep.*` directory
under `${XDG_STATE_HOME:-~/.local/state}`; its path is printed. Keep or remove these
backups yourself. Writes to the two files are not transactional: if interrupted,
check both files and the backups before retrying, to avoid duplicating an append.
Nothing runs automatically during `chezmoi apply`, and the repository is never
updated by this command.
