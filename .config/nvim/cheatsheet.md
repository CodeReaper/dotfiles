# Cheatsheet


## Code

- `shift+k` — show hover docs


## Neovim LSP defaults (`gr`)

| Key   | Action                                     |
| ----- | ------------------------------------------ |
| `gra` | Show code actions (Normal and Visual mode) |
| `gri` | Go to implementation                       |
| `grn` | Rename symbol                              |
| `grr` | Find references                            |
| `grt` | Go to type definition                      |
| `grx` | Run CodeLens action at the cursor          |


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
- `:%s/old/new/gc` — Replace every(g) match in the file, asking(c) before each replacement.


## Indent text

- `>>` - indent (move right) line one shiftwidth
- `<<` - de-indent (move left) line one shiftwidth
- `gg=G` - re-indent entire buffer
- `]p` - paste and adjust indent to current line


## Spelling

- `]s` / `[s` — Move to the next / previous spelling issue and show the word with up to five suggestions in a float.
- `z=` — Open the full suggestion list. `zg` / `zw` — Mark a word good / bad in your personal dictionary.
- The nearest `cspell.json` or `.cspell.json` up to the repository root supplies `words`, `ignoreWords`, and `language`. Unknown languages are skipped with a warning. The default is `en_us,en_gb`.
- In a standalone comment, `cspell:words Acme FooBar` or `cspell:ignore Acme FooBar` accepts those words throughout this file. Only plain words are imported.
- `cspell:disable` stops checking until `cspell:enable` or the end of the file. Put it at the top to skip the whole file.
- Spelling settings refresh on buffer entry, save, and rename.


## Exiting

- `:w !sudo tee %` - write out the current file using sudo.

More at <https://vim.rtorr.com>
