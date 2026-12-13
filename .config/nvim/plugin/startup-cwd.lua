local args = vim.fn.argv()

if #args ~= 1 then
    return
end

local dir = vim.fn.fnamemodify(args[1], ":p")
if vim.fn.isdirectory(dir) == 0 then
    dir = vim.fn.fnamemodify(dir, ":h")
end

if vim.fn.isdirectory(dir) == 0 then
    return
end

vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        vim.api.nvim_set_current_dir(dir)
    end,
})
