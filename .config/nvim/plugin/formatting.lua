-- Keep files consistently formatted on save without overriding project indentation.
-- Prefer dedicated formatters, fall back to LSP, and trim trailing whitespace
-- in filetypes with no configured formatter or formatting client.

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
