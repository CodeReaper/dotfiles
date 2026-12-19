-- Neovim's built-in Tree-sitter runtime loads parsers and applies highlight
-- queries. This config starts the highlighter for the filetypes listed below.
--
-- The nvim-treesitter plugin manages extra parsers and supplies their .scm
-- query files, which describe what to highlight and where to parse embedded code.
--
-- A parser binary (such as parser/make.so) is a native library for one
-- language. Neovim loads it directly; it does not run it as a command.
--
-- The tree-sitter CLI is a separate executable installed through Homebrew.
-- The plugin invokes it to build parser libraries. Neovim does not need
-- it for highlighting once the parser libraries and queries are available.

local function is_helm_template(path)
    if path == "" then
        return false
    end

    local child
    for dir in vim.fs.parents(vim.fs.normalize(path)) do
        local marker = vim.uv.fs_stat(vim.fs.joinpath(dir, "Chart.yaml"))
        if marker and marker.type == "file" then
            return child == "templates"
        end
        child = vim.fs.basename(dir)
    end
    return false
end

local extensions = { gotmpl = "gotmpl" }
for _, suffix in ipairs({
    "service", "socket", "timer", "target", "mount", "automount",
    "path", "slice", "scope", "swap", "device",
}) do
    extensions[suffix] = "systemd"
end

vim.filetype.add({
    extension = extensions,
    pattern = {
        [".*/templates/.*%.tpl"] = function(path)
            return is_helm_template(path) and "helm" or nil
        end,
    },
})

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
}
for _, lang in ipairs(parsers) do
    languages[lang] = lang
end

-- Used by injection queries, not as buffer filetypes here.
vim.list_extend(parsers, { "comment", "jsdoc", "printf", "regex" })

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
        local path = vim.api.nvim_buf_get_name(event.buf)
        if ((lang == "yaml" and path:match("%.ya?ml$")) or lang == "gotmpl")
            and is_helm_template(path) then
            lang = "helm"
        end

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
