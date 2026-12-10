# Load native completion directly, without invoking the work-directory wrapper.
if (( $+commands[copilot] && $+functions[compdef] )); then
  eval "$(command copilot completion zsh)"
fi
