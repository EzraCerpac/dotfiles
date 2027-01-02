# Agents write commands for bash. zsh aborts a whole command when a glob such as
# --include=*.ts matches nothing; in agent shells, pass it through as bash does.
if [[ -n "${CLAUDECODE:-}${CODEX_CI:-}${CODEX_THREAD_ID:-}" ]]; then
    setopt no_nomatch
fi
