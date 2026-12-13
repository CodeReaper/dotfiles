local api = vim.api
local apps = {
    o = { cmd = { "opencode" } },
    t = {},
}
local custom_leader = ",,"
local keys = {
    o = "OpenCode panel",
    t = "Shell panel",
    c = "Cheat sheet",
    n = "Return to editor",
    h = "Hide panel",
}
local panel, editor

local function is_editor(win, tab)
    return win and win ~= panel and api.nvim_win_is_valid(win)
        and api.nvim_win_get_tabpage(win) == tab
        and api.nvim_win_get_config(win).relative == ""
end

local function find_editor(tab)
    if is_editor(editor, tab) then
        return editor
    end
    for _, win in ipairs(api.nvim_tabpage_list_wins(tab)) do
        if is_editor(win, tab) then
            return win
        end
    end
end

local function return_target()
    local tab = api.nvim_get_current_tabpage()
    if panel and api.nvim_win_is_valid(panel) and api.nvim_win_get_tabpage(panel) == tab then
        return find_editor(tab)
    end
end

local function hide()
    if panel and api.nvim_win_is_valid(panel) then
        local win = find_editor(api.nvim_win_get_tabpage(panel))
        if win then
            local focused = api.nvim_get_current_win() == panel
            api.nvim_win_hide(panel)
            if focused then
                api.nvim_set_current_win(win)
            end
        else
            api.nvim_win_set_buf(panel, api.nvim_create_buf(true, false))
        end
    end
    panel, editor = nil, nil
end

api.nvim_create_autocmd("SessionWritePre", {
    callback = hide,
})

local function show_panel(buf)
    local current = api.nvim_get_current_win()
    if panel and api.nvim_win_is_valid(panel) then
        if is_editor(current, api.nvim_win_get_tabpage(panel)) then
            editor = current
        end
        if api.nvim_win_get_buf(panel) ~= buf then
            api.nvim_win_set_buf(panel, buf)
        end
        api.nvim_set_current_win(panel)
    else
        editor = current
        panel = api.nvim_open_win(buf, true, {
            split = "right",
            win = -1,
            width = math.max(1, math.floor(vim.o.columns * 0.4)),
            style = "minimal",
        })
    end
end

local function switch(key)
    if key == "n" then
        local win = return_target()
        if win and win ~= api.nvim_get_current_win() then
            api.nvim_set_current_win(win)
        end
        return
    elseif key == "h" then
        hide()
        return
    elseif key == "c" then
        local path = vim.fs.joinpath(vim.fn.stdpath("config"), "cheatsheet.md")
        local ok, lines = pcall(vim.fn.readfile, path)
        if not ok then
            vim.notify("Couldn't load cheat sheet: " .. path, vim.log.levels.WARN)
            return
        end

        local buf = api.nvim_create_buf(false, true)
        api.nvim_buf_set_lines(buf, 0, -1, false, lines)
        vim.bo[buf].bufhidden = "wipe"
        vim.bo[buf].filetype = "markdown"
        vim.bo[buf].modifiable = false
        show_panel(buf)
        return
    end

    local app = apps[key]
    local cwd = vim.fn.getcwd()
    local previous = app.buf and api.nvim_buf_is_valid(app.buf) and app.buf
    local running = previous and vim.fn.jobwait({ app.job }, 0)[1] == -1
    local buf = previous

    if not running then
        buf = api.nvim_create_buf(false, true)
        vim.bo[buf].bufhidden = "hide"
    end

    show_panel(buf)

    if not running then
        if previous then
            api.nvim_buf_delete(previous, { force = true })
        end
        local ok, job = pcall(vim.fn.jobstart, app.cmd or { vim.o.shell }, {
            cwd = cwd,
            term = true,
        })
        if not ok or job <= 0 then
            hide()
            api.nvim_buf_delete(buf, { force = true })
            app.buf, app.job = nil, nil
            vim.notify("Couldn't start " .. keys[key] .. ": " .. tostring(job), vim.log.levels.ERROR)
            return
        end
        app.buf, app.job = buf, job

        for target, desc in pairs(keys) do
            vim.keymap.set("t", custom_leader .. target, function()
                if target == "n" and not return_target() then
                    return
                end
                vim.cmd.stopinsert()
                -- Let Terminal mode exit before focusing the next window.
                vim.schedule(function()
                    switch(target)
                end)
            end, { buffer = buf, desc = desc })
        end
    end

    vim.cmd.startinsert()
end

for key, desc in pairs(keys) do
    vim.keymap.set("n", custom_leader .. key, function()
        switch(key)
    end, { desc = desc })
end
