# TODOs

-- TODO: consider packages
-- fallback theme: <https://github.com/navarasu/onedark.nvim>
-- <https://github.com/aspeddro/slides.nvim>
-- nvim-dap -- <https://tamerlan.dev/a-guide-to-debugging-applications-in-neovim/>
-- <https://github.com/seblyng/roslyn.nvim>
-- <https://github.com/iamcco/markdown-preview.nvim>

-- TODO: review all vscode plugins for setup
-- TODO: investigate a session manager? - at least keep untitled around?

-- TODO: solve
-- finalize cspell vs spell vs codebook-lsp adventure
-- vaulate builtin window management vs overlays
-- code actions

-- TODO: configure
-- <https://github.com/stevearc/conform.nvim?tab=readme-ov-file#formatters> -- <https://github.com/CodeReaper/dotfiles/blob/e52ee276c917b88151bbcf96f07fcb3417c3b5c6/.config/nvim/lua/plugin/conform.lua#L5>
-- <https://github.com/neovim/nvim-lspconfig/tree/master/lsp> -- <https://github.com/CodeReaper/dotfiles/blob/e52ee276c917b88151bbcf96f07fcb3417c3b5c6/.config/nvim/lua/lsp.lua#L1>
-- <https://github.com/CodeReaper/dotfiles/blob/main/.config/nvim/lua/diagnostic.lua>

| Type                                    | Likely Homebrew tool                                                   |
| --------------------------------------- | ---------------------------------------------------------------------- |
| Helm templates (Go templates, not YAML) | No Homebrew formatter selected; `helm` does not format template source |


```text
-- Move lines up or down in normal and visual mode.
vim.keymap.set('n', '<A-j>', '<cmd>m .+1<CR>==', { silent = true })
vim.keymap.set('n', '<A-k>', '<cmd>m .-2<CR>==', { silent = true })
vim.keymap.set('v', '<A-j>', ":m '>+1<CR>gv=gv", { silent = true })
vim.keymap.set('v', '<A-k>', ":m '<-2<CR>gv=gv", { silent = true })
```
