#!/usr/bin/env bash
# get.sh - the one command for a new project: signs in to GitHub, clones the starter, runs its installer.
#   bash get.sh [<folder name>] [<address of your new, empty repository>]
#   bash get.sh --join <owner/repository>      join a project that exists: copies that project instead
# Holds no secrets. Access is decided by GitHub: only people invited to the repository can copy it.
set -uo pipefail
main() {
  local dir="" repo="GlobalLogic-a-Hitachi-Company/program-starter" what="the starter" b
  if [ "${1:-}" = --join ]; then
    repo="${2:-}"; what="the project"
    [[ "$repo" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || { echo "Give the project as owner/repository, for example: --join my-org/my-device" >&2; return 1; }
    dir="${repo#*/}"; set --
  else dir="${1:-}"; fi
  local tty=/dev/null; if (: </dev/tty) 2>/dev/null; then tty=/dev/tty; fi
  if [ -z "$dir" ] && [ "$tty" = /dev/tty ]; then read -r -p "Folder name for your project [my-device]: " dir <"$tty"; fi
  dir="${dir:-my-device}"
  case "$(uname -s)" in Darwin|Linux) ;; *) echo "On Windows, run this inside WSL (the Linux subsystem)." >&2; return 1 ;; esac
  if grep -qi microsoft /proc/version 2>/dev/null; then
    case "$PWD" in /mnt/[a-z]|/mnt/[a-z]/*) cd "$HOME" || return 1; echo "Your project goes in your Linux home folder: $HOME/$dir" ;; esac
    if [ -z "${BROWSER:-}" ] && command -v explorer.exe >/dev/null 2>&1; then export BROWSER=explorer.exe; fi
  fi
  brew_path() { for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do if [ -x "$b" ]; then eval "$("$b" shellenv)"; return; fi; done; }
  brew_path
  if [ -e "$dir/install.sh" ] && [ -e "$dir/starter.json" ]; then
    if [ "$what" = "the project" ] && ! git -C "$dir" remote get-url origin 2>/dev/null | grep -qE "[:/]$repo(\.git)?$"; then
      echo "$dir already exists and is another project. Move or rename it first." >&2; return 1
    fi
    echo "$dir is already there. Continuing its installation."
  elif [ -e "$dir" ]; then
    echo "$dir already exists and is something else. Choose another name." >&2; return 1
  else
    if ! command -v gh >/dev/null 2>&1; then
      if ! command -v brew >/dev/null 2>&1; then
        echo "Installing Homebrew. Your computer password is needed once."
        sudo -v <"$tty" || return 1
        NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/null || return 1
        brew_path
      fi
      echo "Installing the GitHub tool."
      brew install git gh </dev/null || return 1
    fi
    if ! gh auth status >/dev/null 2>&1; then
      echo "Sign in to GitHub in the browser window that opens."
      gh auth login --hostname github.com --git-protocol https --web <"$tty" && gh auth setup-git || return 1
    fi
    if ! gh repo clone "$repo" "$dir"; then
      echo "Could not copy $what. Ask its owner to invite your GitHub account: $(gh api user -q .login 2>/dev/null)" >&2; return 1
    fi
  fi
  bash "$dir/install.sh" ${2:+"$2"} <"$tty"
}
main "$@"
