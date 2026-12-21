-- See what needs fixing as soon as a diagnostic or spelling jump lands.
-- Replace the previous popup in the window with details for the new issue.

local function close_jump_popup(win)
    local popup = vim.w[win].jump_popup
    vim.w[win].jump_popup = nil

    if popup and vim.api.nvim_win_is_valid(popup) then
        vim.api.nvim_win_close(popup, false)
    end
end

local function jump_diagnostic(direction)
    local win = vim.api.nvim_get_current_win()
    close_jump_popup(win)

    vim.diagnostic.jump({
        count = direction * vim.v.count1,
        on_jump = function(_, buf)
            if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf then
                return
            end

            local _, opened = vim.diagnostic.open_float({
                scope = "cursor",
                focusable = false,
            })
            vim.w[win].jump_popup = opened
        end,
    })
end

local function jump_spelling(motion)
    local win = vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_get_current_buf()
    close_jump_popup(win)
    vim.cmd.normal({ vim.v.count1 .. motion, bang = true })

    -- Wrapping can land on the same word. Only accept an issue at the
    -- destination, since spellbadword() can move to a later word on the line.
    local cursor = vim.api.nvim_win_get_cursor(win)
    local word, kind = unpack(vim.fn.spellbadword())
    if not vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(win)) then
        vim.api.nvim_win_set_cursor(win, cursor)
        return
    end
    if word == "" then
        return
    end

    local foldopen = vim.opt.foldopen:get()
    if vim.list_contains(foldopen, "search") or vim.list_contains(foldopen, "all") then
        vim.cmd.normal({ "zv", bang = true })
    end

    vim.schedule(function()
        if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf
            or not vim.deep_equal(cursor, vim.api.nvim_win_get_cursor(win)) then
            return
        end

        local lines = { word }
        vim.list_extend(lines, vim.fn.spellsuggest(word, 5, kind == "caps"))
        local _, opened = vim.lsp.util.open_floating_preview(lines, "plaintext", {
            border = "rounded",
            focusable = false,
        })
        vim.w[win].jump_popup = opened
    end)
end

return {
    previous_diagnostic = function()
        jump_diagnostic(-1)
    end,
    next_diagnostic = function()
        jump_diagnostic(1)
    end,
    previous_spelling = function()
        jump_spelling("[s")
    end,
    next_spelling = function()
        jump_spelling("]s")
    end,
}
