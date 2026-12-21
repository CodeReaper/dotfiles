-- Make unfinished work stand out even where syntax highlighting misses it.
-- Highlight TODO and FIXME followed by a colon in each window.

vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter" }, {
    group = vim.api.nvim_create_augroup("TaskMarkers", { clear = true }),
    callback = function()
        if not vim.w.todo_match then
            vim.w.todo_match = vim.fn.matchadd("Todo", [[\C\<\%(TODO\|FIXME\)\ze:]])
        end
    end,
})
