-- Use language features where the required tools are installed,
-- without errors on machines that don't have every server.
-- Check executables before enabling servers.

local completion = require("completion")
local executables = require("lsp-executables")
local servers = {
    biome = "biome",        -- generel web development lsp
    docker_language_server = "docker-language-server",
    efm = "efm-langserver", -- general purpose lsp
    gopls = "gopls",
    helm_ls = "helm_ls",
    lua_ls = "lua-language-server",
    nginx_conf = executables.nginx_conf,
    roslyn_ls = "roslyn-language-server", -- fallback https://github.com/seblyng/roslyn.nvim
    ruff = "ruff",                        -- python
    rumdl = "rumdl",                      -- markdown
    sourcekit = "sourcekit-lsp",
    sqruff = "sqruff",                    -- sql
    systemd_lsp = "systemd-lsp",
    taplo = "taplo",                      -- toml
    templ = "templ",
    terraformls = "terraform-ls",
    tsc = executables.tsc,
    ty = "ty", -- python
    yayamlls = "yayamlls",
}
for server, executable in pairs(servers) do
    if vim.fn.executable(executable) == 1 then
        vim.lsp.enable(server)
    end
end

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("LanguageServerCompletion", { clear = true }),
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        if client and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, {
                cmp = completion.compare,
            })
        end
    end,
})

if vim.fn.executable("ansible-lint") == 1 and vim.fn.executable("efm-langserver") == 1 then
    vim.lsp.enable("efm_ansible")
end
