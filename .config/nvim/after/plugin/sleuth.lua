-- Explicit project indentation rules should take precedence over guesses.
-- Disable Sleuth's automatic detection and run it only when EditorConfig
-- has found no applicable rules.

if vim.fn.exists(":Sleuth") ~= 2 then
    return
end

vim.api.nvim_clear_autocmds({
    group = "sleuth",
    event = { "BufReadPost", "BufNewFile", "BufFilePost", "FileType" },
})

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "BufFilePost" }, {
    group = vim.api.nvim_create_augroup("SleuthFallback", { clear = true }),
    callback = function(event)
        local rules = vim.b[event.buf].editorconfig
        if type(rules) == "table" and next(rules) == nil then
            vim.api.nvim_buf_call(event.buf, function()
                vim.cmd("silent Sleuth")
            end)
        end
    end,
})
