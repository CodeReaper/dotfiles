
-- TODO: consider packages
-- fallback theme: https://github.com/navarasu/onedark.nvim
-- https://github.com/aspeddro/slides.nvim
-- nvim-dap -- https://tamerlan.dev/a-guide-to-debugging-applications-in-neovim/
-- nvim-lint
-- hrsh7th/nvim-cmp
-- https://github.com/seblyng/roslyn.nvim
-- https://github.com/grafana/vim-alloy if alloy on path
-- https://github.com/iamcco/markdown-preview.nvim

-- TODO: review all vscode plugins for setup
-- TODO: investigate a session manager? - at least keep untitled around?

-- TODO: solve
-- finalize cspell vs spell vs codebook-lsp adventure
-- vaulate builtin window management vs overlays
-- code actions
-- completions

-- TODO: configure
-- https://github.com/stevearc/conform.nvim?tab=readme-ov-file#formatters -- https://github.com/CodeReaper/dotfiles/blob/e52ee276c917b88151bbcf96f07fcb3417c3b5c6/.config/nvim/lua/plugin/conform.lua#L5
-- https://github.com/neovim/nvim-lspconfig/tree/master/lsp -- https://github.com/CodeReaper/dotfiles/blob/e52ee276c917b88151bbcf96f07fcb3417c3b5c6/.config/nvim/lua/lsp.lua#L1
-- https://github.com/CodeReaper/dotfiles/blob/main/.config/nvim/lua/diagnostic.lua
-- rumdl for markdownlint unless node.js ...

| Type | Likely Homebrew tool |
|---|---|
| Markdown (rule-based fixes) | `rumdl` |
| C# (format-on-type) | `dotnet` for the SDK; Roslyn LSP handles on-type formatting and has no Homebrew Core formula |
| Python | `ruff` (`ruff format`) |
| TOML | `taplo` |
| SQL | `sqlfluff` (choose the SQL dialect) |
| Nginx config | `nginxfmt` is a candidate, but it has no Homebrew Core formula |
| Helm templates (Go templates, not YAML) | No Homebrew formatter selected; `helm` does not format template source |
| Ansible Jinja templates | `djlint` for HTML templates only; no general-purpose formatter selected |
| Ansible INI inventory | No Homebrew formatter selected |

keybindings in alacritty:

```
     Yes. To make ⌘W, ⌘T, and ⌘M do nothing in Alacritty, add this to ~/.config/alacritty/alacritty.toml:

     [keyboard]
     bindings = [
       { key = "W", mods = "Command", action = "None" },
       { key = "T", mods = "Command", action = "None" },
       { key = "M", mods = "Command", action = "None" },
     ]
```

plus https://github.com/alacritty/alacritty/issues/8890


```
-- Move lines up or down in normal and visual mode.
vim.keymap.set('n', '<A-j>', '<cmd>m .+1<CR>==', { silent = true })
vim.keymap.set('n', '<A-k>', '<cmd>m .-2<CR>==', { silent = true })
vim.keymap.set('v', '<A-j>', ":m '>+1<CR>gv=gv", { silent = true })
vim.keymap.set('v', '<A-k>', ":m '<-2<CR>gv=gv", { silent = true })
```
