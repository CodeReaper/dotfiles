-- Get TypeScript language support without letting projects pick the executable
-- or run external code.
--
-- Use the resolved compiler with a restricted environment.

local executables = require("lsp-executables")

return {
    cmd = { executables.tsc, "--lsp", "--stdio" },
    cmd_env = { PATH = "/usr/bin:/bin:/usr/sbin:/sbin" },
    init_options = { runExternalCode = false },
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        if file == "" then
            return
        end

        local root = vim.fs.root(bufnr, {
            {
                "package-lock.json", "yarn.lock", "pnpm-lock.yaml",
                "bun.lockb", "bun.lock",
                "deno.json", "deno.jsonc", "deno.lock",
            },
            { ".git" },
        })

        on_dir(root or vim.fs.root(bufnr, { "tsconfig.json", "jsconfig.json" }) or vim.fs.dirname(file))
    end,
}
