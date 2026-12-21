-- Reuse vocabulary and spelling exceptions already written for CSpell.
-- Read the nearest project config and inline directives, keeping only
-- values that Neovim's native spell checker can use.

local M = {}

local names = { "cspell.json", ".cspell.json" }
local languages = { en_us = true, en_gb = true }

local function warn(message)
    vim.notify_once("CSpell: " .. message, vim.log.levels.WARN)
end

function M.source(path)
    for dir in vim.fs.parents(path) do
        for _, name in ipairs(names) do
            local source = vim.fs.joinpath(dir, name)
            local stat = vim.uv.fs_stat(source)
            if stat and stat.type == "file" then
                return source, stat
            end
        end
        if vim.uv.fs_stat(vim.fs.joinpath(dir, ".git")) then
            break
        end
    end
end

local function spelllang(value, source)
    if value == nil then
        return
    end
    if type(value) ~= "string" then
        warn("Expected a language string in " .. source)
        return
    end

    local accepted = {}
    for locale in vim.gsplit(value, ",", { plain = true }) do
        locale = vim.trim(locale)
        local lang = locale:lower():gsub("-", "_")
        if lang == "en" then
            lang = "en_us"
        end
        if languages[lang] then
            accepted[#accepted + 1] = lang
        else
            warn(("Skipping unknown language %q in %s"):format(locale, source))
        end
    end
    if #accepted > 0 then
        return table.concat(vim.list.unique(accepted), ",")
    end
end

local function vocabulary(entries, source)
    local words, skipped = {}, 0
    for _, word in ipairs(entries) do
        -- An .add line can set flags or directives, not just add a word.
        if type(word) == "string" and word ~= "" and #word <= 254
            and not word:find("[%s%c:#*+!~\\/]")
            and not word:find("->", 1, true) then
            words[#words + 1] = word
        else
            skipped = skipped + 1
        end
    end
    if skipped > 0 then
        warn(("Skipped %d non-plain word entries in %s"):format(skipped, source))
    end
    table.sort(words)
    return vim.list.unique(words)
end

local function ignore_set(words)
    local ignored = {}
    for _, word in ipairs(words) do
        ignored[vim.fn.tolower(word)] = true
    end
    return ignored
end

local function config_words(config, field, source)
    local entries = config[field]
    if vim.islist(entries) then
        return vocabulary(entries, source)
    end
    if entries ~= nil then
        warn(field .. " must be an array in " .. source)
    end
    return {}
end

function M.config(source)
    local file, err = io.open(source, "rb")
    if not file then
        warn("Cannot open " .. source .. ": " .. err)
        return nil, {}
    end
    local text, read_err = file:read("*a")
    file:close()
    if not text then
        warn("Cannot read " .. source .. ": " .. read_err)
        return nil, {}
    end

    local ok, config = pcall(vim.json.decode, text, { skip_comments = true })
    if not ok or type(config) ~= "table" or vim.islist(config) then
        warn("Invalid configuration in " .. source)
        return nil, {}
    end

    local words = config_words(config, "words", source)
    local ignored = ignore_set(config_words(config, "ignoreWords", source))
    return spelllang(config.language, source), words, ignored
end

local function in_comment(buf, row, col)
    for _, item in ipairs(vim.treesitter.get_captures(buf, { row, col })) do
        if item.capture == "comment" or vim.startswith(item.capture, "comment.") then
            return true
        end
    end
    local id = vim.fn.synID(row + 1, col + 1, 1)
    return vim.fn.synIDattr(vim.fn.synIDtrans(id), "name") == "Comment"
end

-- Called in the target buffer's context for the legacy syntax fallback.
-- Ranges use zero-based rows with an exclusive end, like extmarks.
function M.directives(buf)
    local words, ignored, ranges = {}, {}, {}
    local disabled
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    for i, line in ipairs(lines) do
        local row = i - 1
        local first, name, args = line:lower():match("^%s*%p*%s*()cspell:%s*([%a%-]+)()")
        if first and in_comment(buf, row, first - 1) then
            if name == "disable" then
                disabled = disabled or row
            elseif name == "enable" then
                ranges[#ranges + 1] = { disabled or row, i }
                disabled = nil
            elseif name == "words" or name == "ignore" then
                local entries = name == "words" and words or ignored
                local text = line:sub(args):gsub("%*/.*$", ""):gsub("%-%->.*$", ""):gsub("%]%].*$", "")
                for word in text:gmatch("[^%s,]+") do
                    entries[#entries + 1] = word
                end
                if not disabled then
                    ranges[#ranges + 1] = { row, i }
                end
            end
        end
    end
    if disabled then
        ranges[#ranges + 1] = { disabled, #lines }
    end
    local source = vim.api.nvim_buf_get_name(buf)
    return vocabulary(words, source), ranges, ignore_set(vocabulary(ignored, source))
end

return M
