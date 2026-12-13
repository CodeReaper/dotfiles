local args = vim.fn.argv()

if #args == 1 and vim.fn.isdirectory(args[1]) == 1 then
    local dir = vim.fn.fnamemodify(args[1], ":p")

    vim.api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
            vim.api.nvim_set_current_dir(dir)
        end,
    })
end
