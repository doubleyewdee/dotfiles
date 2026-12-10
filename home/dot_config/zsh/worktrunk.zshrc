# Interactive Worktrunk helpers, independent of oh-my-zsh.
if (( $+commands[wt] )); then
  eval "$(command wt config shell init zsh)"

  alias wtls='wt list'
  alias wtsc='wts -c'
  alias wtrm='wt remove'
  alias wtprune='wt step prune'

  if (( $+functions[compdef] )); then
    _wts() {
      local -a words=(wt switch "${words[@]:1}")
      local CURRENT=$(( CURRENT + 1 ))
      _normal "$@"
    }
    compdef _wts wts
  fi

  _worktrunk_mark_switch() {
    _worktrunk_switched=1
  }

  wts() {
    # Worktrunk's shell integration calls cd even for the current worktree.
    # A scoped hook distinguishes switches from help, cancellation, and --no-cd.
    local _worktrunk_switched=0
    local -a chpwd_functions=("${chpwd_functions[@]}" _worktrunk_mark_switch)
    wt switch "$@" || return
    (( _worktrunk_switched && $+commands[tmux] )) || return 0

    local session
    session=$(git symbolic-ref --quiet --short HEAD) || return 0
    session=${session#"users/$USERNAME/"}
    # tmux does not allow dots or colons in session names.
    session=${session//[.:]/_}

    if [[ -n "$TMUX" ]]; then
      tmux has-session -t "=$session" 2>/dev/null ||
        tmux new-session -d -s "$session" -c "$PWD" || return
      tmux switch-client -t "=$session"
    else
      tmux new-session -A -s "$session" -c "$PWD"
    fi
  }
fi
