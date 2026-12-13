local api = vim.api
local apps = {
    o = { cmd = { "opencode" } },
    t = {},
}
local keys = {
    o = "OpenCode overlay",
    t = "Shell overlay",
    n = "Return to editor",
}
local float, editor

local function layout()
    return {
        relative = "editor",
        row = 0,
        col = 0,
        width = vim.o.columns,
        height = math.max(1, vim.o.lines - math.max(1, vim.o.cmdheight)),
        style = "minimal",
        border = "none",
    }
end

local function hide()
    if float and api.nvim_win_is_valid(float) then
        local focused = api.nvim_get_current_win() == float
        api.nvim_win_hide(float)
        if focused and editor and api.nvim_win_is_valid(editor) then
            api.nvim_set_current_win(editor)
        end
    end
    float, editor = nil, nil
end

local function switch(key)
    hide()
    local app = apps[key]
    if not app then
        return
    end

    local cwd = vim.fn.getcwd()
    local valid = app.buf and api.nvim_buf_is_valid(app.buf)
    local running = valid and vim.fn.jobwait({ app.job }, 0)[1] == -1

    if not running then
        if valid then
            api.nvim_buf_delete(app.buf, { force = true })
        end
        app.buf = api.nvim_create_buf(false, true)
        vim.bo[app.buf].bufhidden = "hide"
    end

    editor = api.nvim_get_current_win()
    float = api.nvim_open_win(app.buf, true, layout())

    if not running then
        local ok, job = pcall(vim.fn.jobstart, app.cmd or { vim.o.shell }, {
            cwd = cwd,
            term = true,
        })
        if not ok or job <= 0 then
            hide()
            api.nvim_buf_delete(app.buf, { force = true })
            app.buf, app.job = nil, nil
            vim.notify("Couldn't start " .. keys[key] .. ": " .. tostring(job), vim.log.levels.ERROR)
            return
        end
        app.job = job

        for target, desc in pairs(keys) do
            vim.keymap.set("t", ",," .. target, function()
                vim.cmd.stopinsert()
                -- Let Terminal mode exit before focusing the next window.
                vim.schedule(function()
                    switch(target)
                end)
            end, { buffer = app.buf, desc = desc })
        end
    end

    vim.cmd.startinsert()
end

for key, desc in pairs(keys) do
    vim.keymap.set("n", ",," .. key, function()
        switch(key)
    end, { desc = desc })
end

api.nvim_create_autocmd("VimResized", {
    group = api.nvim_create_augroup("TerminalOverlay", { clear = true }),
    callback = function()
        if float and api.nvim_win_is_valid(float) then
            api.nvim_win_set_config(float, layout())
        end
    end,
})
