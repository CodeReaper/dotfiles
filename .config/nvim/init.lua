-- cspell:disable

-- -- global settings -- --

vim.g.mapleader = ' '
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0
vim.g.have_nerd_font = true
vim.g.AutoPairsMapCR = 0

-- setup packages
vim.pack.add({
    { src = "https://github.com/navarasu/onedark.nvim",           version = vim.version.range('1.x') },
    { src = "https://github.com/neovim/nvim-lspconfig",           version = vim.version.range('2.x') },
    { src = "https://github.com/stevearc/conform.nvim",           version = vim.version.range('9.x') },
    { src = "https://github.com/mechatroner/rainbow_csv",         version = vim.version.range('4.x') },
    { src = "https://github.com/folke/which-key.nvim",            version = vim.version.range('3.x') },
    { src = "https://github.com/tpope/vim-sleuth",                version = "v2.0" },
    { src = "https://github.com/ibhagwan/fzf-lua",                version = "ab9617d6f61075aec53d648416d61aa9c0b1f8cf" },
    { src = "https://github.com/nvim-lualine/lualine.nvim",       version = "221ce6b2d999187044529f49da6554a92f740a96" },
    { src = "https://github.com/jiangmiao/auto-pairs",            version = "39f06b873a8449af8ff6a3eee716d3da14d63a76" },
    { src = "https://github.com/lewis6991/gitsigns.nvim",         version = "5be654f2232c10ddcad19c1607a67b6b4b78fc29", },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "ac130d8d0b6bbcd7e1bb77c350790739557b224b" },
    { src = "https://github.com/mfussenegger/nvim-dap",           version = "844fb68fb8716fb85e68e133668f4f195ac7aa5f" },
    { src = "https://github.com/leoluz/nvim-dap-go",              version = "b4421153ead5d726603b02743ea40cf26a51ed5f" },
})

-- -- visual settings -- --

vim.opt.breakindent = true    -- preserve indentation on wrapped lines
vim.opt.cursorline = true     -- highlight the current line
vim.opt.inccommand = 'split'  -- show a live substitution preview in a split
vim.opt.number = true         -- show line numbers
vim.opt.relativenumber = true -- show other line numbers relative to the cursor
vim.opt.signcolumn = "yes"    -- always show the sign column
vim.opt.winborder = 'single'  -- use a single-line border on floating windows
vim.opt.cmdheight = 0         -- set the command line height to 0 to hide it when not in use
vim.opt.showmode = false      -- let lualine show the mode

-- theme
require("onedark").setup({ style = "darker" })
require("onedark").load()

-- update title
if vim.env.ALACRITTY_WINDOW_ID and not vim.env.TMUX then
    vim.opt.title = true
    vim.opt.titlestring = [[%{substitute(fnamemodify(getcwd(), ':~'), '^[~]/', '', '')}]]
end

-- highlight common markers
vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter" }, {
    callback = function()
        if not vim.w.todo_match then
            vim.w.todo_match = vim.fn.matchadd("Todo", [[\C\<\%(TODO\|FIXME\)\ze:]])
        end
    end,
})

-- default lualine without icons
require('lualine').setup {
    options = {
        component_separators = '|',
        section_separators = '',
        icons_enabled = false,
    }
}

-- setup git gutters indifferent to git stage and untracked aware
require("gitsigns").setup({
    base = "HEAD",
    attach_to_untracked = true,
    current_line_blame = true,
    current_line_blame_opts = {
        delay = 150,
    },
    worktrees = {
        { gitdir = vim.env.HOME .. "/.stowed", toplevel = vim.env.HOME },
    },
})

-- setup diagnostics
vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = vim.diagnostic.severity.ERROR },
}

-- -- behavior settings -- --

vim.opt.confirm = true                          -- prompt before discarding unsaved changes

vim.opt.expandtab = true                        -- insert spaces instead of tabs
vim.opt.shiftwidth = 4                          -- indent by four spaces
vim.opt.tabstop = 4                             -- set tab stops every four columns

vim.opt.ignorecase = true                       -- ignore case in searches by default
vim.opt.smartcase = true                        -- match case when the search contains uppercase
vim.opt.spell = true
vim.opt.spelllang = 'en_us,en_gb'               -- accept US and UK English spellings

vim.opt.scrolloff = 8                           -- keep eight lines above and below the cursor when possible
vim.opt.splitbelow = true                       -- open horizontal splits below the current window
vim.opt.splitright = true                       -- open vertical splits to the right

vim.opt.swapfile = false                        -- disable swap files
vim.opt.undofile = true                         -- save undo history across sessions

vim.opt.autocomplete = true                     -- show completion while typing
vim.opt.complete = "F"                          -- use completefunc as the only completion source
vim.opt.completeopt = "menu,menuone,noselect"   -- show even one completion without preselecting it
vim.opt.completefunc = "v:lua.vim.lsp.omnifunc" -- get suggestions from attached LSP clients

-- lsp
vim.lsp.config("efm", {
    filetypes = { "dockerfile", "make", "sh", "xml" },
    settings = {
        languages = {
            dockerfile = {
                {
                    lintCommand = "hadolint --no-color -",
                    lintStdin = true,
                    lintIgnoreExitCode = true,
                    lintSource = "hadolint",
                    lintFormats = {
                        "-:%l %.%# %trror: %m",
                        "-:%l %.%# %tarning: %m",
                        "-:%l %.%# %tnfo: %m",
                        "%I-:%l %.%# style: %m",
                    },
                },
            },
            make = {
                {
                    lintCommand =
                    [[checkmake --format='{{.LineNumber}}:{{.Rule}}: {{.Violation}}' --config="$HOME/.config/nvim/tool-configs/checkmake.ini" "${INPUT}"]],
                    lintStdin = false,
                    lintAfterOpen = true,
                    lintOnSave = true,
                    lintIgnoreExitCode = true,
                    lintSource = "checkmake",
                    lintFormats = { "%l:%m" },
                    lintSeverity = vim.diagnostic.severity.WARN,
                },
            },
            sh = {
                {
                    lintCommand = "shellcheck --color=never --format=gcc -",
                    lintStdin = true,
                    lintIgnoreExitCode = true,
                    lintSource = "shellcheck",
                    lintFormats = {
                        "-:%l:%c: %trror: %m",
                        "-:%l:%c: %tarning: %m",
                        "-:%l:%c: %tote: %m",
                    },
                },
            },
            xml = {
                {
                    lintCommand = "xmllint --nonet --noout -",
                    lintStdin = true,
                    lintIgnoreExitCode = true,
                    lintSource = "xmllint",
                    lintFormats = { "-:%l: parser error : %m" },
                },
            },
        },
    },
})
vim.lsp.config("yayamlls", {
    cmd = { "yayamlls" },
    filetypes = { "yaml", "yaml.docker-compose", "yaml.helm-values" },
    get_language_id = function()
        return "yaml"
    end,
    root_markers = { ".yayamlls.yaml", ".git" },
    -- init_options = {
    --     kubernetes = {
    --         schemaUrl =
    --         "https://raw.githubusercontent.com/CustomResourceDefinition/catalog/main/schema/{group:-core}/{kind@L}_{version@L}.json",
    --     },
    -- },
})
vim.lsp.config("biome", {
    cmd = { "biome", "lsp-proxy" },
    filetypes = { "json", "jsonc", "javascript", "html", "css" },
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        if file ~= "" then
            on_dir(vim.fs.root(bufnr, ".git") or vim.fs.dirname(file))
        end
    end,
})
vim.lsp.config("helm_ls", {
    settings = {
        ["helm-ls"] = {
            yamlls = { enabled = false },
        },
    },
})
local tsc = vim.fn.exepath("tsc")
vim.lsp.config("tsc", {
    cmd = { tsc, "--lsp", "--stdio" },
    cmd_env = { PATH = "/usr/bin:/bin:/usr/sbin:/sbin" },
    init_options = { runExternalCode = false },
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        if file == "" then
            return
        end

        local root = vim.fs.root(bufnr, {
            { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" },
            { ".git" },
        })
        local deno = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
        local deno_lock = vim.fs.root(bufnr, "deno.lock")

        if (deno and (not root or #deno >= #root))
            or (deno_lock and (not root or #deno_lock > #root)) then
            return
        end

        on_dir(root or vim.fs.root(bufnr, { "tsconfig.json", "jsconfig.json" }) or vim.fs.dirname(file))
    end,
})
vim.lsp.config("docker_language_server", {
    filetypes = { "dockerfile", "yaml.docker-compose" },
    root_markers = {
        "Dockerfile",
        "docker-compose.yaml",
        "docker-compose.yml",
        "compose.yaml",
        "compose.yml",
    },
})
local nginx_conf = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "tools", "nginx-conf")
vim.lsp.config("nginx_conf", {
    cmd = { nginx_conf, "lsp" },
    filetypes = { "nginx" },
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        if file ~= "" then
            local root = vim.fs.root(bufnr, { ".nginx-conf-lang.toml", "nginx.conf", ".git" })
            on_dir(root or vim.fs.dirname(file))
        end
    end,
})
local servers = {
    biome = "biome",
    docker_language_server = "docker-language-server",
    efm = "efm-langserver",
    gopls = "gopls",
    helm_ls = "helm_ls",
    lua_ls = "lua-language-server",
    nginx_conf = nginx_conf,
    roslyn_ls = "roslyn-language-server", -- fallback https://github.com/seblyng/roslyn.nvim
    ruff = "ruff",
    rumdl = "rumdl",
    sourcekit = "sourcekit-lsp",
    sqruff = "sqruff",
    systemd_lsp = "systemd-lsp",
    taplo = "taplo",
    templ = "templ",
    terraformls = "terraform-ls",
    tsc = tsc,
    ty = "ty",
    yayamlls = "yayamlls",
}
for server, executable in pairs(servers) do
    if vim.fn.executable(executable) == 1 then
        vim.lsp.enable(server)
    end
end
vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        if client and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, {
                cmp = function(a, b)
                    local a_word = a.word or a.abbr or ""
                    local b_word = b.word or b.abbr or ""
                    local a_len = vim.fn.strchars(a_word)
                    local b_len = vim.fn.strchars(b_word)

                    if a_len ~= b_len then
                        return a_len < b_len
                    end

                    return a_word < b_word
                end,
            })
        end
    end,
})

-- format on save
require("conform").setup({
    format_on_save = { timeout_ms = 500 },
    default_format_opts = { lsp_format = "fallback" },
    formatters_by_ft = {
        ["terraform-vars"] = { "terraform_fmt" },
        ["yaml.docker-compose"] = { "yamlfmt" },
        ["yaml.helm-values"] = { "yamlfmt" },
        css = { "biome" },
        html = { "biome" },
        javascript = { "biome" },
        javascriptreact = { "biome" },
        json = { "biome" },
        jsonc = { "biome" },
        python = { "ruff_format" },
        sh = { "shfmt" },
        sql = { "sqruff" },
        swift = { "swift" },
        templ = { "templ" },
        terraform = { "terraform_fmt" },
        toml = { "taplo" },
        typescript = { "biome" },
        typescriptreact = { "biome" },
        xml = { "xmllint" },
        yaml = { "yamlfmt" },
        ["_"] = function(bufnr)
            local clients = vim.lsp.get_clients({
                bufnr = bufnr,
                method = "textDocument/formatting",
            })
            return #clients == 0 and { "trim_whitespace" } or {}
        end,
    },
    formatters = {
        -- Start Biome's EditorConfig lookup from the buffer's directory.
        -- Use Prettier-style spaces unless EditorConfig specifies an indent style.
        -- Both presets add trailing commas in multiline JSONC, but not in strict JSON.
        biome = {
            command = "biome",
            cwd = function(_, ctx)
                return ctx.dirname
            end,
            env = function(_, ctx)
                local rules = vim.b[ctx.buf].editorconfig
                local style = type(rules) == "table" and rules.indent_style
                local config = (style == "space" or style == "tab")
                    and "biome-editorconfig.json"
                    or "biome-prettier.json"
                local config_path = vim.fs.joinpath(vim.fn.stdpath("config"), "tool-configs", config)
                return { BIOME_CONFIG_PATH = config_path }
            end,
        },
    },
})
vim.opt.formatexpr = "v:lua.require'conform'.formatexpr()"

-- automatically read updated files
vim.opt.autoread = true
vim.api.nvim_create_autocmd(
    { "FocusGained", "BufEnter", "CursorHold" },
    { command = "checktime" }
)

-- file explorer
require "fzf-lua".setup({
    "telescope",
    files = {
        file_ignore_patterns = { "node_modules" },
    },
    grep = {
        stderr_to_stdout = false,
    },
    winopts = { preview = { default = "bat" } }
})

-- keybindings
local map = vim.keymap.set

-- files and buffer maps
map("n", "<leader>ff", "<cmd>FzfLua files<cr>")
map("n", "<leader>fn", "<cmd>Explore .<cr>")
map("n", "<leader>fb", "<cmd>FzfLua buffers<cr>")
map("n", "<leader>fg", "<cmd>FzfLua live_grep<cr>")
map("n", "<leader>ft", "<cmd>FzfLua live_grep regex=TODO|FIXME<cr>")
map("n", "<leader>fs", "<cmd>FzfLua grep_cword<cr>")
map("n", "<leader>fh", "<cmd>FzfLua history cwd_only=true<cr>")
map("n", "<leader>fk", "<cmd>FzfLua keymaps<cr>")

map("n", "<leader>w", "<cmd>wall<cr>")

map('n', '<leader>?', function() require("which-key").show({ global = true }) end, { desc = 'Show which keys' })

-- completion handling
map("i", "<C-Space>", "<C-n>")
map("i", "<Tab>", function()
    if vim.fn.pumvisible() == 1 then
        local selected = vim.fn.complete_info({ "selected" }).selected
        return selected == -1 and "<C-n><C-y>" or "<C-y>"
    end

    if vim.snippet.active({ direction = 1 }) then
        return "<Cmd>lua vim.snippet.jump(1)<CR>"
    end

    return "<Tab>"
end, { expr = true, silent = true, desc = "Accept completion, jump snippet, or indent" })
map("i", "<CR>", function()
    if vim.fn.pumvisible() == 1 then
        local selected = vim.fn.complete_info({ "selected" }).selected
        return selected == -1 and "<C-n><C-y>" or "<C-y>"
    end

    if vim.b.autopairs_loaded == 1 then
        return "<CR><Plug>AutoPairsReturn"
    end

    return "<CR>"
end, { expr = true, silent = true, desc = "Accept completion or insert newline" })

-- diagnostic and spelling maps
local function close_jump_popup(win)
    local popup = vim.w[win].jump_popup
    vim.w[win].jump_popup = nil

    if popup and vim.api.nvim_win_is_valid(popup) then
        vim.api.nvim_win_close(popup, false)
    end
end

local function jump_diagnostic(direction)
    local win = vim.api.nvim_get_current_win()
    close_jump_popup(win)

    vim.diagnostic.jump({
        count = direction * vim.v.count1,
        on_jump = function(_, buf)
            if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf then
                return
            end

            local _, opened = vim.diagnostic.open_float({
                scope = "cursor",
                focusable = false,
            })
            vim.w[win].jump_popup = opened
        end,
    })
end
map("n", "[d", function() jump_diagnostic(-1) end, { desc = "Show previous diagnostic" })
map("n", "]d", function() jump_diagnostic(1) end, { desc = "Show next diagnostic" })

local function jump_spelling(motion)
    local win = vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_get_current_buf()
    close_jump_popup(win)
    vim.cmd.normal({ vim.v.count1 .. motion, bang = true })

    -- Wrapping can land on the same word. Only accept an issue at the
    -- destination, since spellbadword() can move to a later word on the line.
    local cursor = vim.api.nvim_win_get_cursor(win)
    local word, kind = unpack(vim.fn.spellbadword())
    if not vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(win)) then
        vim.api.nvim_win_set_cursor(win, cursor)
        return
    end
    if word == "" then
        return
    end

    local foldopen = vim.opt.foldopen:get()
    if vim.list_contains(foldopen, "search") or vim.list_contains(foldopen, "all") then
        vim.cmd.normal({ "zv", bang = true })
    end

    vim.schedule(function()
        if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf
            or not vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(win)) then
            return
        end

        local lines = { word }
        vim.list_extend(lines, vim.fn.spellsuggest(word, 5, kind == "caps"))
        local _, opened = vim.lsp.util.open_floating_preview(lines, "plaintext", {
            border = "rounded",
            focusable = false,
        })
        vim.w[win].jump_popup = opened
    end)
end
map("n", "[s", function() jump_spelling("[s") end, { desc = "Show previous spelling issue" })
map("n", "]s", function() jump_spelling("]s") end, { desc = "Show next spelling issue" })

-- git maps
map("n", "<leader>gb", "<cmd>Gitsigns blame<cr>")
map("n", "]g", "<cmd>Gitsigns nav_hunk next<cr>")
map("n", "[g", "<cmd>Gitsigns nav_hunk prev<cr>")

-- remaps ---

-- yanks and paste always uses the system clipboard
map({ "n", "x" }, "y", '"+y')
map("n", "p", '"+p')
map("x", "p", '"+P')

-- move lines
map('n', '<A-Down>', '<cmd>m .+1<CR>==', { silent = true })
map('n', '<A-Up>', '<cmd>m .-2<CR>==', { silent = true })
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", { silent = true })
map('v', '<A-Up>', ":m '<-2<CR>gv=gv", { silent = true })
map('n', '∆', '<cmd>m .+1<CR>==', { silent = true })
map('n', '˚', '<cmd>m .-2<CR>==', { silent = true })
map('v', '∆', ":m '>+1<CR>gv=gv", { silent = true })
map('v', '˚', ":m '<-2<CR>gv=gv", { silent = true })

-- Add undo breakpoints
map('i', ',', ',<C-g>u', { desc = 'Add undo breakpoint for comma' })
map('i', '.', '.<C-g>u', { desc = 'Add undo breakpoint for period' })
map('i', ';', ';<C-g>u', { desc = 'Add undo breakpoint for semicolon' })
map('i', ' ', ' <C-g>u', { desc = 'Add undo breakpoint for space bar' })

-- Clear search highlights when pressing <Esc> in normal mode
map('n', '<Esc>', '<cmd>nohls<CR>')

-- Center the cursor in the screen then navigating up or down.
map('n', '<C-u>', '<C-u>zz', { desc = 'Center cursor in screen when navigating up' })
map('n', '<C-d>', '<C-d>zz', { desc = 'Center cursor in screen when navigating down' })
map('n', 'n', 'nzz', { desc = 'Center cursor in screen when searching down' })
map('n', 'N', 'Nzz', { desc = 'Center cursor in screen when searching down' })

-- Emulate macOS text movement in insert mode
map('i', '<D-Left>', '<Home>', { desc = 'Move to start of line' })
map('i', '<D-Right>', '<End>', { desc = 'Move to end of line' })
map('i', '<A-Left>', function() vim.fn.search([[\<]], 'bW') end, { desc = 'Move to start of previous word' })
map('i', '<A-Right>', function() vim.fn.search([[\>]], 'W') end, { desc = 'Move to end of next word' })

-- Dedent with shift-tab in insert mode.
map('i', '<S-Tab>', '<C-o><<', { desc = 'Dedent in insert mode' })
map('v', '>', '>gv', { desc = 'Repeat last selection after indenting' })
map('v', '<', '<gv', { desc = 'Repeat last selection after dedenting' })
