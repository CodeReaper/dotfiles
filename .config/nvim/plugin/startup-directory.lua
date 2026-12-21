-- Make relative paths and file search start where a single launch argument points.
-- Use the file's parent or the supplied directory, and open the file picker
-- for a directory launch in an interactive session.

local args = vim.fn.argv()

if #args ~= 1 then
    return
end

local dir = vim.fn.fnamemodify(args[1], ":p")
local is_dir = vim.fn.isdirectory(dir) == 1
if not is_dir then
    dir = vim.fn.fnamemodify(dir, ":h")
end

if vim.fn.isdirectory(dir) == 0 then
    return
end

if is_dir then
    -- Clear the startup directory before the explorer can open it.
    vim.cmd("1argdelete")
    vim.cmd("silent keepalt 0file")
end

vim.api.nvim_create_autocmd("VimEnter", {
    group = vim.api.nvim_create_augroup("StartupDirectory", { clear = true }),
    once = true,
    callback = function()
        vim.api.nvim_set_current_dir(dir)
        if is_dir and #vim.api.nvim_list_uis() > 0 then
            vim.schedule(function()
                vim.cmd("FzfLua files")
            end)
        end
    end,
})
