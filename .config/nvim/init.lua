-- cspell:disable

-- Global settings
vim.g.mapleader = ' '
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0
vim.g.have_nerd_font = true
vim.g.AutoPairsMapCR = 0

vim.pack.add({
    -- Appearance
    { src = "https://github.com/navarasu/onedark.nvim",           version = vim.version.range('1.x') },
    { src = "https://github.com/nvim-lualine/lualine.nvim",       version = "221ce6b2d999187044529f49da6554a92f740a96" },

    -- Navigation and discovery
    { src = "https://github.com/folke/which-key.nvim",            version = vim.version.range('3.x') },
    { src = "https://github.com/ibhagwan/fzf-lua",                version = "ab9617d6f61075aec53d648416d61aa9c0b1f8cf" },

    -- Editing
    { src = "https://github.com/tpope/vim-sleuth",                version = "v2.0" },
    { src = "https://github.com/jiangmiao/auto-pairs",            version = "39f06b873a8449af8ff6a3eee716d3da14d63a76" },
    { src = "https://github.com/lewis6991/gitsigns.nvim",         version = "5be654f2232c10ddcad19c1607a67b6b4b78fc29", },

    -- Language support
    { src = "https://github.com/neovim/nvim-lspconfig",           version = vim.version.range('2.x') },
    { src = "https://github.com/stevearc/conform.nvim",           version = vim.version.range('9.x') },
    { src = "https://github.com/mechatroner/rainbow_csv",         version = vim.version.range('4.x') },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "ac130d8d0b6bbcd7e1bb77c350790739557b224b" },

    -- Debugging
    { src = "https://github.com/mfussenegger/nvim-dap",           version = "844fb68fb8716fb85e68e133668f4f195ac7aa5f" },
    { src = "https://github.com/leoluz/nvim-dap-go",              version = "b4421153ead5d726603b02743ea40cf26a51ed5f" },
})

-- Display and windows
vim.opt.breakindent = true    -- preserve indentation on wrapped lines
vim.opt.cursorline = true     -- highlight the current line
vim.opt.inccommand = 'split'  -- show a live substitution preview in a split
vim.opt.number = true         -- show line numbers
vim.opt.relativenumber = true -- show other line numbers relative to the cursor
vim.opt.signcolumn = "yes"    -- always show the sign column
vim.opt.winborder = 'single'  -- use a single-line border on floating windows
vim.opt.cmdheight = 0         -- set the command line height to 0 to hide it when not in use
vim.opt.showmode = false      -- let lualine show the mode
vim.opt.scrolloff = 8         -- keep eight lines above and below the cursor when possible
vim.opt.splitbelow = true     -- open horizontal splits below the current window
vim.opt.splitright = true     -- open vertical splits to the right

if vim.env.ALACRITTY_WINDOW_ID and not vim.env.TMUX then
    vim.opt.title = true                                            -- set the terminal window title
    vim.opt.titlestring =
    [[%{substitute(fnamemodify(getcwd(), ':~'), '^[~]/', '', '')}]] -- show the working directory without the home prefix
end

-- Files and editing
vim.opt.confirm = true                                     -- prompt before discarding unsaved changes
vim.opt.autoread = true                                    -- reload externally changed files when there are no unsaved edits
vim.opt.swapfile = false                                   -- disable swap files
vim.opt.undofile = true                                    -- save undo history across sessions
vim.opt.expandtab = true                                   -- insert spaces instead of tabs
vim.opt.shiftwidth = 4                                     -- indent by four spaces
vim.opt.tabstop = 4                                        -- set tab stops every four columns
vim.opt.formatexpr = "v:lua.require'conform'.formatexpr()" -- use Conform for gq formatting

-- Search and spelling
vim.opt.ignorecase = true         -- ignore case in searches by default
vim.opt.smartcase = true          -- match case when the search contains uppercase
vim.opt.spell = true              -- highlight spelling issues
vim.opt.spelllang = 'en_us,en_gb' -- accept US and UK English spellings

-- Completion
vim.opt.autocomplete = true                     -- show completion while typing
vim.opt.complete = "F"                          -- use completefunc as the only completion source
vim.opt.completeopt = "menu,menuone,noselect"   -- show even one completion without preselecting it
vim.opt.completefunc = "v:lua.vim.lsp.omnifunc" -- get suggestions from attached LSP clients

-- Set the colorscheme before the side panel derives its highlight from Normal mode.
require("onedark").setup({ style = "darker" })
require("onedark").load()

local map = vim.keymap.set
local completion = require("completion")
local issues = require("issue-navigation")
local paths = require("path-copying")

-- Files and discovery
map("n", "<leader>ff", "<cmd>FzfLua files<cr>", { desc = "Find files" })
map("n", "<leader>fn", "<cmd>Explore .<cr>", { desc = "Browse the working directory" })
map("n", "<leader>fb", "<cmd>FzfLua buffers<cr>", { desc = "Find open buffers" })
map("n", "<leader>fg", "<cmd>FzfLua live_grep<cr>", { desc = "Search file contents" })
map("n", "<leader>ft", "<cmd>FzfLua live_grep regex=TODO|FIXME<cr>", { desc = "Find unfinished work" })
map("n", "<leader>fs", "<cmd>FzfLua grep_cword<cr>", { desc = "Search for the word under the cursor" })
map("n", "<leader>fh", "<cmd>FzfLua history cwd_only=true<cr>", { desc = "Find recent files in the working directory" })
map("n", "<leader>fk", "<cmd>FzfLua keymaps<cr>", { desc = "Find key mappings" })
map("n", "<leader>w", "<cmd>wall<cr>", { desc = "Save all changed buffers" })
map('n', '<leader>?', function() require("which-key").show({ global = true }) end, { desc = 'Show global key mappings' })

-- Completion
map("i", "<C-Space>", "<C-n>", { desc = "Start completion or select the next suggestion" })
map("i", "<Tab>", completion.tab, {
    expr = true,
    silent = true,
    desc = "Accept completion, jump snippet, or indent",
})
map("i", "<CR>", completion.enter, {
    expr = true,
    silent = true,
    desc = "Accept completion or insert newline",
})

-- Diagnostics and spelling
map("n", "[d", issues.previous_diagnostic, { desc = "Show previous diagnostic" })
map("n", "]d", issues.next_diagnostic, { desc = "Show next diagnostic" })
map("n", "[s", issues.previous_spelling, { desc = "Show previous spelling issue" })
map("n", "]s", issues.next_spelling, { desc = "Show next spelling issue" })

-- Git
map("n", "<leader>gb", "<cmd>Gitsigns blame<cr>", { desc = "Show file blame" })
map("n", "]g", "<cmd>Gitsigns nav_hunk next<cr>", { desc = "Go to next Git hunk" })
map("n", "[g", "<cmd>Gitsigns nav_hunk prev<cr>", { desc = "Go to previous Git hunk" })

-- System clipboard
map({ "n", "x" }, "y", '"+y', { desc = "Yank to the system clipboard" })
map("n", "p", '"+p', { desc = "Paste from the system clipboard" })
map("x", "p", '"+P', { desc = "Replace selection from the system clipboard" })
map("n", "<leader>yp", paths.absolute, { desc = "Copy absolute file path" })
map("n", "<leader>yr", paths.relative, { desc = "Copy relative file path" })

-- Move lines
map('n', '<A-Down>', '<cmd>m .+1<CR>==', { silent = true, desc = "Move line down" })
map('n', '<A-Up>', '<cmd>m .-2<CR>==', { silent = true, desc = "Move line up" })
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selected lines down" })
map('v', '<A-Up>', ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selected lines up" })
map('n', '∆', '<cmd>m .+1<CR>==', { silent = true, desc = "Move line down" })
map('n', '˚', '<cmd>m .-2<CR>==', { silent = true, desc = "Move line up" })
map('v', '∆', ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selected lines down" })
map('v', '˚', ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selected lines up" })

-- Add undo breakpoints
map('i', ',', ',<C-g>u', { desc = 'Add undo breakpoint for comma' })
map('i', '.', '.<C-g>u', { desc = 'Add undo breakpoint for period' })
map('i', ';', ';<C-g>u', { desc = 'Add undo breakpoint for semicolon' })
map('i', ' ', ' <C-g>u', { desc = 'Add undo breakpoint for space bar' })

-- Search and scrolling
map('n', '<Esc>', '<cmd>nohls<CR>', { desc = 'Clear search highlights' })
map('n', '<C-u>', '<C-u>zz', { desc = 'Center cursor in screen when navigating up' })
map('n', '<C-d>', '<C-d>zz', { desc = 'Center cursor in screen when navigating down' })
map('n', 'n', 'nzz', { desc = 'Center cursor on the next search match' })
map('n', 'N', 'Nzz', { desc = 'Center cursor on the previous search match' })

-- Emulate macOS text movement in insert mode
map('i', '<D-Left>', '<Home>', { desc = 'Move to start of line' })
map('i', '<D-Right>', '<End>', { desc = 'Move to end of line' })
map('i', '<A-Left>', function() vim.fn.search([[\<]], 'bW') end, { desc = 'Move to start of previous word' })
map('i', '<A-Right>', function() vim.fn.search([[\>]], 'W') end, { desc = 'Move to end of next word' })

-- Indentation
map('i', '<S-Tab>', '<C-o><<', { desc = 'Dedent in insert mode' })
map('v', '>', '>gv', { desc = 'Repeat last selection after indenting' })
map('v', '<', '<gv', { desc = 'Repeat last selection after dedenting' })
