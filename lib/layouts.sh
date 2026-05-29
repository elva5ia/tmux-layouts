#!/usr/bin/env bash
# Line-oriented reader for config/layouts.json.
# Sourced by bin/tmux-up and tests/run.sh; defines functions only.
# shellcheck shell=bash

_json_string() {  # _json_string LINE KEY
  local line=$1 key=$2
  if [[ $line =~ \"$key\":\ \"([^\"]*)\" ]]; then
    printf '%s' "${BASH_REMATCH[1]}"
  fi
}

_json_number() {  # _json_number LINE KEY
  local line=$1 key=$2
  if [[ $line =~ \"$key\":\ ([0-9]+) ]]; then
    printf '%s' "${BASH_REMATCH[1]}"
  fi
}

layout_names() {  # layout_names FILE
  local file=$1 line
  while IFS= read -r line; do
    case $line in
      *'"panes"'*) continue ;;
    esac
    if [[ $line == *'"name"'* ]]; then
      _json_string "$line" name
      printf '\n'
    fi
  done < "$file"
}

layout_windows() {  # layout_windows FILE LAYOUT -> TSV rows
  local file=$1 want=$2 line pending="" active=0
  while IFS= read -r line; do
    case $line in
      *'"panes"'*)
        [ "$active" -eq 1 ] || continue
        printf 'W\t%s\n' "$(_json_string "$line" name)"
        continue
        ;;
      *'"split"'*)
        [ "$active" -eq 1 ] || continue
        printf 'P\t%s\t%s\t%s\n' \
          "$(_json_string "$line" split)" \
          "$(_json_number "$line" size)" \
          "$(_json_string "$line" cmd)"
        continue
        ;;
    esac
    if [[ $line == *'"name"'* ]]; then
      pending=$(_json_string "$line" name)
    elif [[ $line == *'"session"'* ]]; then
      if [ "$pending" = "$want" ]; then active=1; else active=0; fi
    fi
  done < "$file"
}
