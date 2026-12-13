local function copy_path(modifier)
    local path = vim.fn.expand("%:" .. modifier)
    if path == "" or vim.bo.buftype ~= "" then
        vim.notify("No file path to copy", vim.log.levels.WARN)
        return
    end

    vim.fn.setreg("+", path, "v")
    vim.notify("Copied: " .. path)
end

vim.keymap.set("n", "<leader>yp", function() copy_path("p") end, { desc = "Copy absolute file path" })
vim.keymap.set("n", "<leader>yr", function() copy_path(".") end, { desc = "Copy relative file path" })
