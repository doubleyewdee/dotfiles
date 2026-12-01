# Interactive tmux helpers, independent of oh-my-zsh.
if (( $+commands[tmux] )); then
  # tms <name>: attach to an existing session, or create it.
  alias tms='tmux new-session -A -s'
  alias tls='tmux list-sessions'
fi
