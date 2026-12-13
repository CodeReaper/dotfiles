## My panel shortcuts

- `,,c` — Open this cheat sheet. Edit it here and save with `:w`.
- `,,t` — Open or return to the shell panel.
- `,,o` — Open or return to the OpenCode panel.
- `,,n` — Focus the editor without closing the panel.
- `,,h` — Hide the panel.

## Movement

- `gg` — Go to the first line.
- `G` — Go to the last line.
- `%` — Jump to the matching bracket or delimiter.
- `f{char}` — Jump to the next occurrence of a character on this line.
- `;` — Repeat the last `f`, `F`, `t`, or `T` motion.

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

## Spelling

- `gra` — On a flagged word, choose a spelling replacement from Codebook.
- `:CodebookRefresh` — Restart Codebook and regenerate its cached config after editing CSpell's settings or word lists.
- Codebook prefers `codebook.toml` or `.codebook.toml`. Otherwise it imports vocabulary from `cspell.json` or `.cspell.json` and their enabled local plain-text dictionaries. Edit those source files to add words in translated mode.
- `cspell:disable` / `enable`, `disable-line`, `disable-next-line`, `ignore`, and `words` still suppress diagnostics in the buffer. Imported and inline words are accepted but aren't added to Codebook's replacement dictionary.
- `:setlocal spell` — Turn on native spell checking in this window. It's on by default only if `codebook-lsp` was missing at startup. Neovim doesn't install it.

More at https://vim.rtorr.com
