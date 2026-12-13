local M = {}

M.names = { "cspell.json", ".cspell.json" }
M.native_names = { "codebook.toml", ".codebook.toml" }

local supported = {
    ["$schema"] = true,
    version = true,
    words = true,
    ignoreWords = true,
    flagWords = true,
    minWordLength = true,
    dictionaries = true,
    dictionaryDefinitions = true,
}

local function warn(message)
    vim.notify("Codebook: " .. message, vim.log.levels.WARN)
end

local function config_at(dir, names)
    for _, name in ipairs(names) do
        local path = vim.fs.joinpath(dir, name)
        local stat = vim.uv.fs_stat(path)
        if stat and stat.type == "file" then
            return path
        end
    end
end

function M.source(root)
    if not root or config_at(root, M.native_names) then
        return
    end
    for parent in vim.fs.parents(root) do
        if config_at(parent, M.native_names) then
            return
        end
    end
    return config_at(root, M.names)
end

local function read(path)
    local file, err = io.open(path, "rb")
    if not file then
        return nil, err
    end
    local text, read_err = file:read("*a")
    file:close()
    return text, read_err
end

local function list(value, label)
    if value == nil then
        return {}
    end
    if vim.islist(value) then
        return value
    end
    warn(label .. " must be an array; skipping it.")
    return {}
end

local function plain_word(word)
    return type(word) == "string" and word ~= "" and not word:find("[%s%c:#*+!~\\/]")
        and not word:find("->", 1, true)
end

local function dictionary_words(config, source, add)
    local definitions = {}
    for _, definition in ipairs(list(config.dictionaryDefinitions, "dictionaryDefinitions")) do
        if type(definition) == "table" and type(definition.name) == "string" then
            definitions[definition.name] = definition
        else
            warn("Skipping an invalid dictionary definition in " .. source)
        end
    end
    local enabled = {}
    for _, name in ipairs(list(config.dictionaries, "dictionaries")) do
        if type(name) ~= "string" then
            warn("Skipping a non-string dictionary name in " .. source)
        elseif vim.startswith(name, "!!") then
            enabled[name:sub(3)] = true
        elseif vim.startswith(name, "!") then
            enabled[name:sub(2)] = false
        elseif enabled[name] == nil then
            enabled[name] = true
        end
    end
    for _, name in ipairs(vim.tbl_keys(enabled)) do
        if enabled[name] then
            local definition = definitions[name]
            local path = definition and definition.path
            if type(path) ~= "string" or path == "" or path:find("://", 1, true)
                or path:match("%.gz$") or path:match("%.trie$")
                or (definition.type and definition.type ~= "words") then
                warn("Skipping " .. name .. "; only enabled local plain-text word lists are imported.")
            else
                if not vim.startswith(path, "/") then
                    path = vim.fs.joinpath(vim.fs.dirname(source), path)
                end
                local stat = vim.uv.fs_stat(path)
                local text, err
                if stat and stat.type == "file" then
                    text, err = read(path)
                end
                if not text or text:find("\0", 1, true) then
                    warn("Cannot read a plain-text word list at " .. path .. (err and ": " .. err or "."))
                else
                    local skipped = 0
                    for line in vim.gsplit(text, "\n", { plain = true }) do
                        local word = vim.trim((line:gsub("#.*$", "")))
                        if word ~= "" then
                            if plain_word(word) then
                                add(word)
                            else
                                skipped = skipped + 1
                            end
                        end
                    end
                    if skipped > 0 then
                        warn(("Skipped %d non-plain dictionary entries in %s"):format(skipped, path))
                    end
                end
            end
        end
    end
end

local function array(words)
    table.sort(words)
    return (vim.json.encode(words):gsub("\127", "\\u007F"))
end

function M.generate(root, source)
    local text, err = read(source)
    if not text then
        warn("Cannot read " .. source .. ": " .. err)
        return
    end
    local ok, config = pcall(vim.json.decode, text, { skip_comments = true })
    if not ok or type(config) ~= "table" or vim.islist(config) then
        warn("Invalid CSpell config: " .. source)
        return
    end
    local unsupported = {}
    for key in pairs(config) do
        if not supported[key] then
            unsupported[#unsupported + 1] = key
        end
    end
    if #unsupported > 0 then
        table.sort(unsupported)
        warn("Unsupported settings in " .. source .. ": " .. table.concat(unsupported, ", "))
    end

    local words, flags = {}, {}
    for _, field in ipairs({ "words", "ignoreWords", "flagWords" }) do
        for _, word in ipairs(list(config[field], field)) do
            if type(word) ~= "string" or (field == "flagWords" and not plain_word(word)) then
                warn("Skipping an unsupported " .. field .. " entry in " .. source)
            elseif field == "flagWords" then
                flags[#flags + 1] = word
            else
                words[#words + 1] = word
            end
        end
    end
    dictionary_words(config, source, function(word)
        words[#words + 1] = word
    end)

    local lines = {
        "words = " .. array(vim.list.unique(words)),
        "flag_words = " .. array(vim.list.unique(flags)),
    }
    local length = config.minWordLength
    if length ~= nil then
        if type(length) == "number" and length >= 0 and length % 1 == 0 then
            lines[#lines + 1] = "min_word_length = " .. tostring(length)
        else
            warn("Skipping an invalid minWordLength in " .. source)
        end
    end

    local dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "codebook")
    vim.fn.mkdir(dir, "p")
    local path = vim.fs.joinpath(dir, vim.fn.sha256(root) .. ".toml")
    local temp = path .. "." .. vim.fn.getpid()
    local written, status = pcall(vim.fn.writefile, lines, temp)
    if not written or status ~= 0 then
        warn("Cannot write generated config for " .. source)
        return
    end
    local renamed, rename_err = vim.uv.fs_rename(temp, path)
    if not renamed then
        vim.uv.fs_unlink(temp)
        warn("Cannot replace generated config for " .. source .. ": " .. rename_err)
        return
    end
    return path
end

return M
