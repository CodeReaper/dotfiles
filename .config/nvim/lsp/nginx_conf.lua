-- Get language support for Nginx configs, including files outside a project.
-- Use the local nginx-conf binary and fall back to the file's directory
-- when there is no configuration or repository marker.

local executables = require("lsp-executables")

return {
    cmd = { executables.nginx_conf, "lsp" },
    filetypes = { "nginx" },
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        if file ~= "" then
            local root = vim.fs.root(bufnr, { ".nginx-conf-lang.toml", "nginx.conf", ".git" })
            on_dir(root or vim.fs.dirname(file))
        end
    end,
}
