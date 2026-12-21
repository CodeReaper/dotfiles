-- Project terminology should not produce spelling errors or pollute
-- the personal dictionary.
--
-- Import project vocabulary and inline CSpell directives into Neovim's
-- native spell checker, keeping personal additions separate.

local api = vim.api
local cspell = require("cspell")
local namespace = api.nvim_create_namespace("cspell")
local ignore_namespace = api.nvim_create_namespace("cspell-ignore")
local group = api.nvim_create_augroup("CSpell", { clear = true })
local projects, buffers = {}, {}

local function compile(list, words)
    if #words == 0 then
        return
    end
    if vim.deep_equal(words, list.words) then
        return list.path
    end

    -- Reuse the same path in Neovim's private temp directory so :mkspell
    -- reloads the list in every buffer that already uses it.
    local path = list.path or (vim.fn.tempname() .. ".utf-8.add")
    if vim.fn.writefile(words, path) ~= 0 then
        return
    end
    vim.cmd("silent mkspell! " .. vim.fn.fnameescape(path))
    list.path, list.words = path, words
    return path
end

local function project(path)
    local source, stat = cspell.source(path)
    if not source then
        return
    end

    local state = projects[source] or { list = {} }
    if state.size ~= stat.size or not vim.deep_equal(state.mtime, stat.mtime) then
        local lang, words, ignored = cspell.config(source)
        state.file = compile(state.list, words)
        state.lang, state.ignored = lang, ignored
        state.size, state.mtime = stat.size, stat.mtime
        projects[source] = state
    end
    return state.lang, state.file, state.ignored
end

local function directives(buf, state)
    local tick = api.nvim_buf_get_changedtick(buf)
    if state.tick == tick and state.filetype == vim.bo[buf].filetype then
        return state.file, state.ignored
    end

    local words, ranges, ignored = cspell.directives(buf)
    state.file = compile(state.list, words)
    state.ignored = ignored
    api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
    for _, range in ipairs(ranges) do
        api.nvim_buf_set_extmark(buf, namespace, range[1], 0, {
            end_row = range[2],
            end_col = 0,
            spell = false,
            priority = vim.hl.priorities.user,
        })
    end
    state.tick, state.filetype = tick, vim.bo[buf].filetype
    return state.file, state.ignored
end

local function spellfile(personal, shared, inline)
    if not shared and not inline then
        return personal
    end
    -- zg and zw write to the first entry. Both supported locales use en.
    if personal == "" then
        local dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site", "spell")
        vim.fn.mkdir(dir, "p")
        personal = vim.fs.joinpath(dir, "en.utf-8.add")
    end
    local files = { personal }
    if shared then
        files[#files + 1] = shared
    end
    if inline then
        files[#files + 1] = inline
    end
    return table.concat(files, ",")
end

local function refresh_ignores(buf, shared, inline)
    api.nvim_buf_clear_namespace(buf, ignore_namespace, 0, -1)
    if not (shared and next(shared)) and not (inline and next(inline)) then
        return
    end

    -- Spell files cannot accept arbitrary mixed casing with a single entry.
    for i, line in ipairs(api.nvim_buf_get_lines(buf, 0, -1, false)) do
        for _, issue in ipairs(vim.spell.check(line)) do
            local word, _, col = unpack(issue)
            local key = vim.fn.tolower(word)
            if (shared and shared[key]) or (inline and inline[key]) then
                api.nvim_buf_set_extmark(buf, ignore_namespace, i - 1, col - 1, {
                    end_col = col - 1 + #word,
                    spell = false,
                    priority = vim.hl.priorities.user,
                })
            end
        end
    end
end

local function refresh(buf, path)
    local options = vim.bo[buf]
    local state = buffers[buf] or { list = {}, personal = options.spellfile }
    buffers[buf] = state

    local lang, shared, project_ignored = project(path)
    lang = lang or vim.go.spelllang
    if options.spelllang ~= lang then
        options.spelllang = lang
    end
    local inline, inline_ignored = directives(buf, state)
    local files = spellfile(state.personal, shared, inline)
    if options.spellfile ~= files then
        options.spellfile = files
    end
    refresh_ignores(buf, project_ignored, inline_ignored)
end

api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "BufFilePost" }, {
    group = group,
    callback = function(event)
        local buf = event.buf
        local path = api.nvim_buf_get_name(buf)
        if path == "" or vim.bo[buf].buftype ~= "" then
            return
        end
        api.nvim_buf_call(buf, function()
            refresh(buf, path)
        end)
    end,
})

api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(event)
        buffers[event.buf] = nil
    end,
})
