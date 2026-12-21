-- Share the current file's location without retyping it or leaving the editor.
-- Copy an absolute or cwd-relative path directly to the system clipboard.

local function copy_path(modifier)
    local path = vim.fn.expand("%:" .. modifier)
    if path == "" or vim.bo.buftype ~= "" then
        vim.notify("No file path to copy", vim.log.levels.WARN)
        return
    end

    vim.fn.setreg("+", path, "v")
    vim.notify("Copied: " .. path)
end

return {
    absolute = function()
        copy_path("p")
    end,
    relative = function()
        copy_path(".")
    end,
}
