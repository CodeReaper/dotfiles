vim.filetype.add({
    extension = { playbook = "yaml" },
})

if vim.fn.executable("ansible-lint") == 0 or vim.fn.executable("efm-langserver") == 0 then
    return
end

local function is_playbook(bufnr)
    return vim.endswith(vim.api.nvim_buf_get_name(bufnr), ".playbook")
end

local ansible_lint = {
    lintCommand = "ansible-lint --offline --nocolor -f pep8 --project-dir .",
    lintSource = "ansible-lint",
    lintFormats = { "%f:%l:%c: %m", "%f:%l: %m" },
    lintIgnoreExitCode = true,
    lintOnSave = true,
}

vim.lsp.config("efm_ansible", {
    cmd = { "efm-langserver" },
    filetypes = { "yaml" },
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        if file == "" then return end

        local root = vim.fs.root(bufnr, {
            "ansible.cfg", ".ansible-lint", ".ansible-lint.yml", ".ansible-lint.yaml",
        })
        if root then
            on_dir(root)
        elseif is_playbook(bufnr) then
            on_dir(vim.fs.dirname(file))
        end
    end,
    get_language_id = function(bufnr)
        return is_playbook(bufnr) and "ansible-playbook" or "yaml"
    end,
    settings = {
        languages = {
            yaml = {
                vim.tbl_extend("force", ansible_lint, { lintWorkspace = true }),
            },
            ["ansible-playbook"] = {
                vim.tbl_extend("force", ansible_lint, {
                    lintCommand = ansible_lint.lintCommand .. " -",
                    lintStdin = true,
                }),
            },
        },
    },
})
vim.lsp.enable("efm_ansible")
