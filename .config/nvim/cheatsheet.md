## Editor and panel shortcuts

- `Cmd+1` — Focus editor window 1.
- `Cmd+2` — Focus editor window 2, or split window 1 to create it on the right.
- `Cmd+3` — Open or return to the OpenCode panel in Terminal mode.
- `Cmd+4` — Open or return to the shell panel in Terminal mode.
- `Cmd+5` — Hide the panel without closing either editor window.
- `Cmd+6` — Open the cheat sheet panel.

These shortcuts work in Normal mode and in Terminal mode inside the app panel. Use `:q` to close an editor split.

## Navigation

Use `<leader>f{char}`:

- `n` for `:netrw` the builtin file explorer for creating, renaming and deleting files.
- `b` for open buffers.
- `f` for finding a file by name.
- `g` for finding a file by grepping.
- `s` for finding a file by grepping word under cursor.
- `t` for todo markers across files.

## Cursor movement

- `w` | `W` - Go the start of next word or next word including punctuation.
- `b` | `B` - Go the start of previous word or previous word including punctuation.
- `gg` — Go to the first line.
- `G` — Go to the last line.
- `%` — Jump to the matching bracket or delimiter.
- `f{char}` | `F{char}` — Jump to the next occurrence of a character on this line.
- `;` — Repeat the last `f`, `F`, `t`, or `T` motion.

## Text selection
- `v` - for character selection.
- `V` - for line selection.
- `gv` - re-select previous selection.

## Navigation in files

- `gx` - Go to the url under the cursor.
- `{` - Go to next paragraph or code block.
- `}` - Go to previous paragraph or code block.

## Editing

- `ciw` — Replace the word under the cursor.
- `diw` — Delete the word under the cursor.
- `yy` — Copy the current line.
- `p` — Paste after the cursor, or below the current line for whole lines.
- `u` — Undo the last change.
- `.` — Repeat the last change.

## Search

- `/pattern` — Search forward for a pattern.
- `n` — Repeat the search in the same direction.
- `N` — Repeat the search in the opposite direction.
- `:%s/old/new/gc` — Replace every match in the file, asking before each replacement.
- `:noh` - Turn search highlighted matches.

## Indent text

- `>>` - indent (move right) line one shiftwidth
- `<<` - de-indent (move left) line one shiftwidth
- `gg=G` - re-indent entire buffer
- `]p` - paste and adjust indent to current line

## Spelling

- `gra` — On a flagged word, choose a spelling replacement from Codebook.
- Codebook imports vocabulary from `cspell.json` or `.cspell.json` and their enabled local plain-text dictionaries.
- `cspell:disable` / `enable`, `disable-line`, `disable-next-line`, `ignore`, and `words` still suppress diagnostics in the buffer. Imported and inline words are accepted but aren't added to Codebook's replacement dictionary.

## Exiting

- `:w !sudo tee %` - write out the current file using sudo.

More at https://vim.rtorr.com
