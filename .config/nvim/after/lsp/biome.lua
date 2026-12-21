-- Get Biome diagnostics for selected web filetypes even without a Biome project config.
-- Use the installed executable and start it at the repository root or file directory.

return {
    cmd = { "biome", "lsp-proxy" },
    filetypes = { "json", "jsonc", "javascript", "html", "css" },
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        if file ~= "" then
            on_dir(vim.fs.root(bufnr, ".git") or vim.fs.dirname(file))
        end
    end,
}
