
-- TODO: consider packages
-- fallback theme: https://github.com/navarasu/onedark.nvim
-- https://github.com/aspeddro/slides.nvim
-- nvim-dap -- https://tamerlan.dev/a-guide-to-debugging-applications-in-neovim/
-- nvim-lint
-- https://github.com/seblyng/roslyn.nvim
-- https://github.com/grafana/vim-alloy if alloy on path
-- https://github.com/iamcco/markdown-preview.nvim

-- TODO: review all vscode plugins for setup
-- TODO: investigate a session manager?

-- TODO: solve
-- finalize cspell vs spell vs codebook-lsp adventure
-- evaulate builtin window management vs overlays
-- code actions
-- completions

-- TODO: configure
-- https://github.com/stevearc/conform.nvim?tab=readme-ov-file#formatters -- https://github.com/CodeReaper/dotfiles/blob/e52ee276c917b88151bbcf96f07fcb3417c3b5c6/.config/nvim/lua/plugin/conform.lua#L5
-- https://github.com/neovim/nvim-lspconfig/tree/master/lsp -- https://github.com/CodeReaper/dotfiles/blob/e52ee276c917b88151bbcf96f07fcb3417c3b5c6/.config/nvim/lua/lsp.lua#L1
-- https://github.com/CodeReaper/dotfiles/blob/main/.config/nvim/lua/diagnostic.lua
-- rumdl for markdownlint unless node.js ...

stopping point
```
VS Code selected a formatter per language. editor.defaultFormatter says which tool runs, not when it runs. The only formatting trigger shown here is C# format-on-type. These settings don’t tell us whether format-on-save was enabled elsewhere, or which Prettier and Markdownlint rules were active.
Files	What VS Code did	Closest Node-free setup in your Neovim
JSON / JSONC	Prettier formatted both, including JSONC comments.	Biome through Conform for both json and jsonc. It’s a standalone Homebrew binary and doesn’t need a project config. For Prettier-style two-space indentation, set it explicitly; Biome defaults to tabs.
Markdown	Markdownlint fixed violations of enabled rules that supported autofix. It wasn’t a general-purpose Prettier pass.	rumdl through Neovim’s LSP. It provides diagnostics and rule-based formatting. Your existing Conform LSP fallback can run it on save, so you don’t need a separate Markdown formatter entry. It reads common Markdownlint configs, but fixes aren’t guaranteed identical.
YAML	Prettier was the selected formatter.	Keep yamlfmt through Conform. It’s already configured and handles formatting independently of yayamlls. Expect some layout differences from Prettier.
Docker Compose / GitHub Actions	These selected Red Hat YAML instead of your generic YAML formatter. Compose also had separate typing settings: two-space indentation and suggestion rules.	Use the same yamlfmt setup unless you want different formatting for those files. If you want two-space indentation while typing in Compose files, that’s a buffer setting, separate from the formatter.
XML	Red Hat XML formatted through LemMinX.	Keep xmllint through Conform. It’s already wired up and is the simplest option. LemMinX is the closer match if you miss its XML-specific formatting controls.
C#	You enabled format-on-type, but this snippet doesn’t identify the formatter. The tokenization limit isn’t a formatting setting.	For the same trigger, use Neovim’s built-in LSP on-type formatting if the C# server advertises it. CSharpier through Conform is an alternative for whole-file formatting on save, not while typing.
My recommendation: keep Conform as the dispatcher and add only Biome and rumdl. Map json and jsonc to biome, and add rumdl = "rumdl" to your existing LSP server table. Keep YAML and XML as they are, and handle C# when you set up its language server. No new Neovim plugins or Node.js.
The other reasonable option is dprint instead of Biome if you want one configurable formatter for several languages. It uses formatter plugins and more setup, and its Markdown printer is not a substitute for Markdownlint rule fixes. Neovim’s built-in = is useful for reindenting, but it doesn’t replace these language-aware formatters.
```
