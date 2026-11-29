#!/bin/zsh

# Dump Homebrew
BREWFILE=~/.homebrew/Brewfile
BREWFILE_CASK=~/.homebrew/Brewfile_cask
BREWFILE_NPM=~/.homebrew/Brewfile_npm
BREWFILE_GO=~/.homebrew/Brewfile_go
TMP_DIRECTORY=$(mktemp -d)
TMP_BREWFILE="$TMP_DIRECTORY/Brewfile"
TMP_BREWFILE_CASK="$TMP_DIRECTORY/Brewfile_cask"
TMP_BREWFILE_NPM="$TMP_DIRECTORY/Brewfile_npm"
TMP_BREWFILE_GO="$TMP_DIRECTORY/Brewfile_go"

brew bundle dump -f --file $TMP_BREWFILE --formula --tap --no-describe
brew bundle dump -f --file $TMP_BREWFILE_CASK --cask --no-describe
brew bundle dump -f --file $TMP_BREWFILE_NPM --npm --no-describe
brew bundle dump -f --file $TMP_BREWFILE_GO --go --no-describe

dump_local() {
  local TMP_BREWFILE="$1"
  local TMP_LOCAL="$TMP_BREWFILE.local"
  local GLOBAL_BREWFILE="$2"
  local LOCAL_BREWFILE="$2.local"

  if [ ! -f "$LOCAL_BREWFILE" ]; then
    touch "$LOCAL_BREWFILE"
  fi

  while IFS= read -r line || [[ -n "$line" ]]; do
    if grep -Fxq "$line" "$GLOBAL_BREWFILE"; then
      continue
    fi
    if grep -Fxq "$line" "$LOCAL_BREWFILE"; then
      echo "$line" >> "$TMP_LOCAL"
    elif grep -Fxq "${line%, trusted: true}" "$LOCAL_BREWFILE"; then
      echo "${line%, trusted: true}" >> "$TMP_LOCAL"
    elif grep -Fxq "${line%, trusted: true}, trusted: true" "$LOCAL_BREWFILE"; then
      echo "${line%, trusted: true}, trusted: true" >> "$TMP_LOCAL"
    else
      while true; do
        read -k 1 "REPLY?Add ${(%):-%F{cyan}${line}${(%):-%f} to ${LOCAL_BREWFILE}? [y/N]: "
        echo
        case "$REPLY" in
          [Yy])
            echo "$line" >> "$TMP_LOCAL"
            break
            ;;
          [Nn]|$'\n')
            echo -e "\e[33mSkipped $line\e[0m"
            break
            ;;
          *)
            echo "Invalid input. Try again."
            ;;
        esac
      done
    fi
  done < "${TMP_BREWFILE}"
  if [ -s "$TMP_LOCAL" ] && [ -n "$(tail -c 1 "$TMP_LOCAL")" ]; then
    printf '\n' >> "$TMP_LOCAL"
  fi
  if [ ! -f "$TMP_LOCAL" ] || [ "$(cat "$TMP_LOCAL")" = '' ]; then
    return
  fi

  mv "$TMP_LOCAL" "$LOCAL_BREWFILE"
}

dump_local "$TMP_BREWFILE" "$BREWFILE"
dump_local "$TMP_BREWFILE_CASK" "$BREWFILE_CASK"
dump_local "$TMP_BREWFILE_NPM" "$BREWFILE_NPM"
dump_local "$TMP_BREWFILE_GO" "$BREWFILE_GO"

rm -rf $TMP_DIRECTORY
