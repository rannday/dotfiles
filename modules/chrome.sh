#!/bin/sh
# Chrome for Testing setup module. Intended to be sourced.

module_chrome() (
  log_info "Setting up Chrome for Testing"

  case "$(uname -m)" in
    x86_64|amd64) chrome_platform=linux64 ;;
    aarch64|arm64) chrome_platform=linux-arm64 ;;
    *) die "Chrome for Testing does not support this Linux architecture: $(uname -m)" ;;
  esac

  chrome_home="$HOME/tools/chrome-for-testing"
  chrome_dir="$chrome_home/chrome-linux"
  chrome_binary="$chrome_dir/chrome"

  if [ "$DRY_RUN" -eq 1 ]; then
    log_info "DRY RUN: install latest stable Chrome for Testing ($chrome_platform) to $chrome_dir"
    return 0
  fi

  require_cmd curl
  require_cmd unzip
  chrome_version=$(curl -fsSL --connect-timeout 20 \
    https://googlechromelabs.github.io/chrome-for-testing/LATEST_RELEASE_STABLE) ||
    die "Could not determine the latest stable Chrome for Testing version"
  printf '%s\n' "$chrome_version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' ||
    die "Invalid Chrome for Testing version: $chrome_version"

  if [ -e "$chrome_dir" ] && [ ! -x "$chrome_binary" ]; then
    die "Chrome installation exists without an executable: $chrome_dir"
  fi

  if [ -x "$chrome_binary" ]; then
    installed_version=$("$chrome_binary" --version 2>/dev/null || :)
    case "$installed_version" in
      *" $chrome_version")
        log_ok "Chrome for Testing $chrome_version already installed"
        return 0
        ;;
    esac
  fi

  mkdir -p "$chrome_home" || die "Could not create $chrome_home"
  chrome_stage=$(mktemp -d "$chrome_home/.chrome-stage.XXXXXX") ||
    die "Could not create Chrome staging directory"
  trap 'rm -rf -- "$chrome_stage"' 0
  trap 'exit 1' HUP INT TERM

  chrome_url="https://storage.googleapis.com/chrome-for-testing-public/$chrome_version/$chrome_platform/chrome-$chrome_platform.zip"
  log_info "Downloading Chrome for Testing $chrome_version ($chrome_platform)"
  curl -fsSL --connect-timeout 20 "$chrome_url" -o "$chrome_stage/chrome.zip" ||
    die "Chrome for Testing download failed"
  unzip -q "$chrome_stage/chrome.zip" -d "$chrome_stage" ||
    die "Chrome for Testing extraction failed"

  staged_binary="$chrome_stage/chrome-$chrome_platform/chrome"
  [ -x "$staged_binary" ] || die "Downloaded Chrome executable is missing"
  staged_version=$("$staged_binary" --version 2>/dev/null) ||
    die "Downloaded Chrome could not run; check its Linux library dependencies"
  case "$staged_version" in
    *" $chrome_version") ;;
    *) die "Downloaded Chrome version does not match $chrome_version: $staged_version" ;;
  esac

  chrome_backup=
  if [ -e "$chrome_dir" ]; then
    chrome_backup=$(mktemp -d "$chrome_home/chrome-backup.XXXXXX") ||
      die "Could not create Chrome backup directory"
    mv "$chrome_dir" "$chrome_backup/chrome-linux" ||
      die "Could not back up existing Chrome installation"
  fi

  if ! mv "$chrome_stage/chrome-$chrome_platform" "$chrome_dir"; then
    if [ -n "$chrome_backup" ]; then
      if mv "$chrome_backup/chrome-linux" "$chrome_dir"; then
        rmdir "$chrome_backup" || :
      else
        log_err "Previous Chrome installation remains at $chrome_backup/chrome-linux"
      fi
    fi
    die "Could not install Chrome for Testing"
  fi

  if [ -n "$chrome_backup" ]; then
    rm -rf -- "$chrome_backup" || log_warn "Could not remove Chrome backup: $chrome_backup"
  fi
  log_ok "Chrome for Testing $chrome_version installed at $chrome_binary"
)
