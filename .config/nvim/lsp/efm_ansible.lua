-- Surface Ansible lint diagnostics without treating every YAML file as a playbook.
-- Lint files in marked Ansible workspaces and accept standalone .playbook files.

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

return {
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
}
