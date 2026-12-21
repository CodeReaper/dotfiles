-- Make completion predictable enough to accept without inspecting the menu.
-- Prefer shorter matches and give visible suggestions precedence over
-- the usual Tab and Enter behavior.

local function accept()
    if vim.fn.pumvisible() == 1 then
        local selected = vim.fn.complete_info({ "selected" }).selected
        return selected == -1 and "<C-n><C-y>" or "<C-y>"
    end
end

local M = {}

function M.tab()
    local keys = accept()
    if keys then
        return keys
    end

    if vim.snippet.active({ direction = 1 }) then
        return "<Cmd>lua vim.snippet.jump(1)<CR>"
    end

    return "<Tab>"
end

function M.enter()
    local keys = accept()
    if keys then
        return keys
    end

    if vim.b.autopairs_loaded == 1 then
        return "<CR><Plug>AutoPairsReturn"
    end

    return "<CR>"
end

-- Accepting a fully typed word should not unexpectedly extend it.
-- Prefer shorter matches so another character narrows the suggestions
-- when a longer completion is wanted.
function M.compare(a, b)
    local a_word = a.word or a.abbr or ""
    local b_word = b.word or b.abbr or ""
    local a_len = vim.fn.strchars(a_word)
    local b_len = vim.fn.strchars(b_word)

    if a_len ~= b_len then
        return a_len < b_len
    end

    return a_word < b_word
end

return M
