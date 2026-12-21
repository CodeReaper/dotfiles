-- Keep syntax highlighting consistent across the languages I work with,
-- including embedded languages and filetypes that share a grammar.
--
-- Maintain the required parsers at startup and enable native Tree-sitter
-- highlighting where both a parser and highlight queries are available.

local parsers = {
    "bash", "c_sharp", "css", "dockerfile", "go", "gomod", "gosum",
    "gotmpl", "gowork", "hcl", "helm", "html", "ini", "javascript",
    "json", "json5", "make", "nginx", "python", "sql", "templ",
    "terraform", "toml", "xml", "yaml",
}

local languages = {
    cs = "c_sharp",
    dosini = "ini",
    jsonc = "json5",
    lua = "lua", -- shipped by Neovim
    sh = "bash",
    systemd = "ini",
    tf = "terraform",
    ["terraform-vars"] = "hcl",
    ["yaml.docker-compose"] = "yaml",
    ["yaml.helm-values"] = "yaml",
}
for _, lang in ipairs(parsers) do
    languages[lang] = lang
end

-- Used by injection queries, not as buffer filetypes here.
vim.list_extend(parsers, { "comment", "jsdoc", "printf", "regex" })

-- Only parser maintenance needs the CLI. Highlighting can still use
-- the parser libraries and queries that are already installed.
if vim.fn.executable("tree-sitter") == 1 then
    local ts = require("nvim-treesitter")
    for _, action in ipairs({ "install", "update" }) do
        local ok, complete = ts[action](parsers, { max_jobs = 6 }):pwait(300000)
        if not ok or not complete then
            vim.notify("Tree-sitter parser setup incomplete; see :TSLog.", vim.log.levels.WARN)
            break
        end
    end
else
    vim.notify("tree-sitter CLI not found; skipping parser builds.", vim.log.levels.WARN)
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("ConfiguredTreesitter", { clear = true }),
    pattern = vim.tbl_keys(languages),
    callback = function(event)
        local lang = languages[event.match]

        local ok, err = pcall(function()
            if vim.treesitter.language.add(lang) and vim.treesitter.query.get(lang, "highlights") then
                vim.treesitter.start(event.buf, lang)
            end
        end)
        if not ok then
            vim.notify_once("Tree-sitter " .. lang .. ": " .. tostring(err), vim.log.levels.WARN)
        end
    end,
})
