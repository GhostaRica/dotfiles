#!/usr/bin/env bash
# Interactive system cleanup (Arch Linux).
# Pick one or more tasks from the menu; each task asks before deleting anything.

set -uo pipefail

RED=$'\e[0;31m'
GREEN=$'\e[0;32m'
YELLOW=$'\e[1;33m'
CYAN=$'\e[0;36m'
BOLD=$'\e[1m'
RESET=$'\e[0m'

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}"
CACHE_MAX_AGE_DAYS=14
CACHE_KEEP=(yay yarn)   # folders inside $CACHE_DIR that are never touched

JOURNAL_MAX_TIME=2weeks
JOURNAL_MAX_SIZE=100M

info()    { printf '%s\n' "${CYAN}$*${RESET}"; }
ok()      { printf '%s\n' "${GREEN}✔ $*${RESET}"; }
warn()    { printf '%s\n' "${YELLOW}⚠ $*${RESET}"; }
err()     { printf '%s\n' "${RED}✘ $*${RESET}" >&2; }
confirm() { local reply; read -rp "${YELLOW}$1 [y/N] ${RESET}" reply; [[ $reply =~ ^[Yy]$ ]]; }
free_mb() { df -Pm / | awk 'NR==2 {print $4}'; }
human()   { numfmt --to=iec --suffix=B "$1"; }

need() {
  command -v "$1" >/dev/null 2>&1 && return 0
  err "'$1' not found, skipping."
  return 1
}

# Remove orphaned packages, keeping ones that are an optional dependency of something.
clean_orphans() {
  need pacman || return
  info "Looking for orphaned packages..."
  local -a orphans removable
  local pkg optional_for
  while true; do
    orphans=() removable=()
    mapfile -t orphans < <(pacman -Qdtq)
    if (( ${#orphans[@]} == 0 )); then
      ok "No orphaned packages."
      return
    fi

    for pkg in "${orphans[@]}"; do
      optional_for=$(LC_ALL=C pacman -Qi "$pkg" | awk -F' *: ' '/^Optional For/ {print $2}')
      if [[ $optional_for == None ]]; then
        removable+=("$pkg")
      else
        warn "Keeping $pkg (optional for: $optional_for)"
      fi
    done

    if (( ${#removable[@]} == 0 )); then
      ok "No orphaned packages left to remove."
      return
    fi

    # pacman shows the list and asks for confirmation itself.
    sudo pacman -Rn "${removable[@]}" || return
    # Removing packages can orphan others, so go around again.
  done
}

# Clear the pacman (and yay) package caches.
clean_pkg_cache() {
  info "Cleaning package cache..."
  if command -v yay >/dev/null 2>&1; then
    yay -Sc
  elif need pacman; then
    sudo pacman -Sc
  fi
}

# Shrink the systemd journal.
clean_journal() {
  need journalctl || return
  info "Journal: $(journalctl --disk-usage 2>/dev/null | sed 's/^Archived and active journals take up //')"
  confirm "Vacuum to the last $JOURNAL_MAX_TIME / at most $JOURNAL_MAX_SIZE?" || return
  sudo journalctl --vacuum-time="$JOURNAL_MAX_TIME" --vacuum-size="$JOURNAL_MAX_SIZE"
}

# Delete files in ~/.cache that haven't been accessed in a while.
clean_cache_files() {
  [[ -d $CACHE_DIR ]] || { ok "$CACHE_DIR does not exist."; return; }

  local -a exclude=()
  local dir
  for dir in "${CACHE_KEEP[@]}"; do
    exclude+=(-not -path "$CACHE_DIR/$dir" -not -path "$CACHE_DIR/$dir/*")
  done

  info "Scanning $CACHE_DIR (skipping: ${CACHE_KEEP[*]})..."
  local count bytes
  read -r count bytes < <(
    find "$CACHE_DIR" "${exclude[@]}" -type f -atime +"$CACHE_MAX_AGE_DAYS" -printf '%s\n' 2>/dev/null |
      awk '{n++; s+=$1} END {print n+0, s+0}'
  )

  if (( count == 0 )); then
    ok "No cache files older than $CACHE_MAX_AGE_DAYS days."
    return
  fi

  confirm "Delete $count file(s) ($(human "$bytes")) not accessed in $CACHE_MAX_AGE_DAYS+ days?" || return
  find "$CACHE_DIR" "${exclude[@]}" -type f -atime +"$CACHE_MAX_AGE_DAYS" -delete 2>/dev/null
  find "$CACHE_DIR" -mindepth 1 "${exclude[@]}" -type d -empty -delete 2>/dev/null
  ok "Cleaned $CACHE_DIR."
}

LABELS=(
  "Remove orphaned packages"
  "Clean package cache (pacman/yay)"
  "Vacuum journal logs ($JOURNAL_MAX_TIME / $JOURNAL_MAX_SIZE)"
  "Delete ~/.cache files unused for $CACHE_MAX_AGE_DAYS+ days"
)
ACTIONS=(clean_orphans clean_pkg_cache clean_journal clean_cache_files)

run() {
  local i=$1
  printf '\n%s\n' "${BOLD}== ${LABELS[i]} ==${RESET}"
  "${ACTIONS[i]}"
}

menu() {
  printf '\n%s\n' "${BOLD}System cleanup${RESET}  (free on /: $(free_mb) MB)"
  local i
  for i in "${!LABELS[@]}"; do
    printf '  %d) %s\n' $((i + 1)) "${LABELS[i]}"
  done
  printf '  a) All of the above\n  q) Quit\n'
}

main() {
  local start choice i
  local -a choices
  start=$(free_mb)

  while true; do
    menu
    read -rp "Choose (e.g. 1 3, a, q): " -a choices || break
    for choice in "${choices[@]}"; do
      case $choice in
        q|Q) break 2 ;;
        a|A) for i in "${!ACTIONS[@]}"; do run "$i"; done ;;
        *)
          if [[ $choice =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#ACTIONS[@]} )); then
            run $((choice - 1))
          else
            warn "Unknown option: $choice"
          fi
          ;;
      esac
    done
  done

  local saved=$(( $(free_mb) - start ))
  printf '\n%s\n' "${CYAN}Freed: ${GREEN}${saved} MB${RESET}"
}

main "$@"
