-- Keep executable checks and language server commands consistent when
-- a server requires an absolute path rather than ordinary PATH lookup.

return {
    tsc = vim.fn.exepath("tsc"),
    nginx_conf = vim.fs.joinpath(
        vim.fn.stdpath("data"),
        "site",
        "tools",
        "nginx-conf"
    ),
}
