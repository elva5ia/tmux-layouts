# tmux-layouts

tmux sessions for nginx log triage, described in one versioned JSON file.
Layouts live next to the scripts that build them, so a fresh box ends up with
the same window tree as the one you set up last month.

## Why

Ad-hoc tmux setup drifts: the access log tail lands in a different window on
every host and the deploy checklist lives in someone's scrollback.
`config/layouts.json` pins the windows, splits and start commands.

## What it does

- `bin/tmux-up <layout>` creates a detached session from a layout entry.
- `-n` prints the tmux commands instead of running them.
- `-l` lists the layout names in the file.
- `-c FILE` reads an alternative layout file for one-off hosts.
- Sessions are created, never attached; `tmux attach -t <session>` is yours.

## Usage

```
./bin/tmux-up -l
nginx-logs
nginx-deploy
scratch

./bin/tmux-up -n nginx-logs logs
tmux new-session -d -s logs -n access
tmux split-window -t logs:access -v -l 30%
tmux send-keys -t logs:access tail\ -F\ access.log C-m
```

## Edge cases

- `split` is `root` for the first pane of a window, then `h` or `v`.
- Sizes are percentages applied in file order, so a 30% split after a 60%
  split gets whatever is left.
- Commands go through `send-keys`, so the pane keeps a shell afterwards; add
  `exec` when you want the pane to close.
- Unknown layout names exit 1, bad flags exit 2.
- Session names accept letters, digits, `-` and `_` only.

## Caveats

The reader is line-oriented: one window object and one pane object per line.
That keeps the repo dependency-free, but a reformatted JSON file can break the
parser. The smoke tests cover the shapes we actually ship.

## Tests

```
./tests/run.sh
```
