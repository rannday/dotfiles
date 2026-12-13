#!/bin/sh
# Codex setup module. Intended to be sourced.

module_codex() {
  log_info "Setting up codex"

  require_cmd install

  pkg_install_missing_named jq

  if [ "$PROFILE" = wsl ]; then
    pkg_install_missing_named bubblewrap
  fi

  if command -v codex >/dev/null 2>&1 || [ -x "$HOME/.local/bin/codex" ]; then
    log_ok "Codex CLI already installed"
  elif [ "$PROFILE" = wsl ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      log_info "DRY RUN: install Codex from https://chatgpt.com/codex/install.sh"
    else
      (codex_installer=$(mktemp)
        trap 'rm -f -- "$codex_installer"' EXIT HUP INT TERM
        curl -fsSL https://chatgpt.com/codex/install.sh -o "$codex_installer"
        sh "$codex_installer"
      )
    fi
  else
    pkg_aur_install_missing_named openai-codex
  fi

  CODEX_DIR=$CONF_DIR/codex
  AGENTS_FILE=$CODEX_DIR/AGENTS.md
  WORKFLOW_FILE=$CODEX_DIR/workflow.md
  CONFIG_FILE=$CODEX_DIR/linux.config.toml
  RULES_DIR=$CODEX_DIR/rules
  CREW_DIR=$CODEX_DIR/agents
  CODEX_HOME=$HOME/.codex
  CODEX_RULES=$CODEX_HOME/rules

  require_file "$AGENTS_FILE"
  require_file "$WORKFLOW_FILE"
  require_file "$CONFIG_FILE"
  require_dir "$RULES_DIR"
  require_dir "$CREW_DIR"

  run_cmd install -d -m 0755 "$CODEX_HOME"
  run_cmd install -d -m 0755 "$CODEX_RULES"

  install_user_file "$AGENTS_FILE" "$CODEX_HOME/AGENTS.md" 0644
  install_user_file "$WORKFLOW_FILE" "$CODEX_HOME/workflow.md" 0644
  install_user_file "$CONFIG_FILE" "$CODEX_HOME/config.toml" 0644
  for agent_file in "$CREW_DIR"/*.toml; do
    require_file "$agent_file"
    install_user_file "$agent_file" "$CODEX_HOME/agents/$(basename -- "$agent_file")" 0644
  done

  for rule_file in "$RULES_DIR"/*.rules; do
    require_file "$rule_file"
    [ "$(basename -- "$rule_file")" = "windows.rules" ] && continue
    install_user_file "$rule_file" "$CODEX_RULES/$(basename -- "$rule_file")" 0644
  done

  log_ok "Codex config installed: $CODEX_HOME"
}
