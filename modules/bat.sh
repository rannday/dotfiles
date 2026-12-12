#!/bin/sh
# bat configuration module. Intended to be sourced.

module_bat() {
  log_info "Setting up bat configuration"

  install_user_file "$CONF_DIR/bat/config" "${XDG_CONFIG_HOME:-$HOME/.config}/bat/config" 0644
}
