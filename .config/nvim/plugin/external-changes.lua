-- Keep open files synchronized with changes made by external tools
-- without interrupting ongoing edits.
--
-- Check for changes when returning to the editor, entering a buffer
-- or pausing at the cursor.

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
    group = vim.api.nvim_create_augroup("ExternalChanges", { clear = true }),
    command = "checktime",
})
