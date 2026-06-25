# Layout file format

`config/layouts.json` is plain JSON. `bin/tmux-up` reads it with a
line-oriented parser, so the formatting rules below are load-bearing.

## Top level

| key | type | notes |
| --- | --- | --- |
| `version` | number | currently `1` |
| `defaults` | object | informational, not applied yet |
| `layouts` | array | one entry per named session |

## Layout entry

- `name` — the value passed to `bin/tmux-up`.
- `session` — default session name, used when no second argument is given.
- `root` — working directory noted in the file, not enforced.
- `windows` — ordered array of window objects.

## Window object

One object per line, `name` first:

    {"name": "access", "panes": [

## Pane object

One object per line, with `split`, `size` and `cmd`:

    {"split": "v", "size": 30, "cmd": "tail -F error.log"}

- `split` — `root` for the first pane, otherwise `h` or `v`.
- `size` — percentage handed to `tmux split-window -l`.
- `cmd` — typed into the pane with `send-keys`; may be empty.

## Rules

- Keep one window and one pane per line; the parser does not span lines.
- Do not put double quotes inside `cmd`; use single quotes or none.
- Window names must be unique inside a layout.
- Check a change with `./bin/tmux-up -n <layout>` before applying it.
