if vim.fn.executable("codebook-lsp") == 0 then
    return
end

local cspell = require("codebook_cspell")
local api = vim.api
local writes = {
    ["codebook.addWord"] = true,
    ["codebook.addWordGlobal"] = true,
    ["codebook.ignoreFile"] = true,
}

local function directives(lines)
    local ranges, skipped, words = {}, {}, {}
    local disabled = false
    for row, line in ipairs(lines) do
        local lower = line:lower()
        local start = disabled and 0 or nil
        local offset = 1
        local function suppress(first, last)
            ranges[row] = ranges[row] or {}
            ranges[row][#ranges[row] + 1] = { first, last }
        end
        while true do
            local first, last, name = lower:find("%f[%w]cspell:%s*([%a%-]+)", offset)
            if not first then
                break
            end
            offset = last + 1
            if name == "disable" then
                start = start or first - 1
            elseif name == "enable" then
                suppress(start or first - 1, last)
                start = nil
            elseif name == "disable-line" or name == "disable-next-line" then
                suppress(first - 1, last)
                skipped[name == "disable-line" and row or row + 1] = true
            elseif name == "ignore" or name == "words" then
                suppress(first - 1, last)
                local args = lower:sub(offset):gsub("%*/.*$", ""):gsub("%-%->.*$", ""):gsub("%]%].*$", "")
                for word in args:gmatch("[^%s,]+") do
                    words[word] = true
                end
                break
            end
        end
        disabled = start ~= nil
        if disabled then
            suppress(start, #line)
        end
    end
    return ranges, skipped, words
end

local function publish(err, params, ctx)
    local buf = params and vim.fn.bufnr(vim.uri.to_fname(params.uri))
    if buf and buf > 0 and api.nvim_buf_is_loaded(buf) and #params.diagnostics > 0 then
        local client = vim.lsp.get_client_by_id(ctx.client_id)
        if not client or (params.version and params.version ~= vim.lsp.util.buf_versions[buf]) then
            return
        end
        local lines = api.nvim_buf_get_lines(buf, 0, -1, false)
        local ranges, skipped, words = directives(lines)
        params = vim.tbl_extend("force", params, {
            diagnostics = vim.tbl_filter(function(item)
                local start, finish = item.range.start, item.range["end"]
                local row = start.line + 1
                if skipped[row] then
                    return false
                end
                local line = lines[row]
                if not line then
                    return true
                end
                local col = vim.str_byteindex(line, client.offset_encoding, start.character, false)
                for _, range in ipairs(ranges[row] or {}) do
                    if col >= range[1] and col < range[2] then
                        return false
                    end
                end
                if start.line == finish.line then
                    local last = vim.str_byteindex(line, client.offset_encoding, finish.character, false)
                    return not words[line:sub(col + 1, last):lower()]
                end
                return true
            end, params.diagnostics),
        })
    end
    vim.lsp.diagnostic.on_publish_diagnostics(err, params, ctx)
end

local function action_writes_config(action)
    local command = action.command
    return writes[type(command) == "table" and command.command or command]
end

local function translated_actions(client)
    if not (client.config.init_options and client.config.init_options.configPath) then
        return
    end
    -- Keep native quick fixes, but never offer actions that would write to the generated config.
    local request = client.rpc.request
    client.rpc.request = function(method, params, callback, reply)
        if method == "textDocument/codeAction" then
            return request(method, params, function(err, result, id)
                if type(result) == "table" then
                    result = vim.tbl_filter(function(action)
                        return not action_writes_config(action)
                    end, result)
                end
                callback(err, result, id)
            end, reply)
        end
        if method == "workspace/executeCommand" and writes[params.command] then
            return false
        end
        return request(method, params, callback, reply)
    end
end

vim.lsp.config("codebook", {
    exit_timeout = 1000,
    root_dir = function(buf, start)
        local name = api.nvim_buf_get_name(buf)
        if name == "" or vim.bo[buf].buftype ~= "" then
            return
        end
        local markers = vim.list_extend({ ".git" }, cspell.native_names)
        vim.list_extend(markers, cspell.names)
        start(vim.fs.root(buf, markers) or vim.fs.dirname(name))
    end,
    before_init = function(params, config)
        local source = cspell.source(config.root_dir)
        local options = vim.tbl_extend("force", vim.empty_dict(), config.init_options or {})
        options.configPath = source and cspell.generate(config.root_dir, source) or nil
        config.init_options = options
        params.initializationOptions = options
    end,
    on_init = translated_actions,
    handlers = { ["textDocument/publishDiagnostics"] = publish },
})
vim.lsp.enable("codebook")

api.nvim_create_user_command("CodebookRefresh", function()
    if #vim.lsp.get_clients({ bufnr = api.nvim_get_current_buf(), name = "codebook" }) == 0 then
        vim.notify("Codebook is not attached to this buffer.", vim.log.levels.WARN)
        return
    end
    vim.cmd("lsp restart codebook")
end, {})
