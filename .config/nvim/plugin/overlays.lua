local api = vim.api
local apps = {
    [3] = { cmd = { "opencode" } },
    [4] = {},
}
local keys = {
    "Focus editor 1",
    "Focus or split editor 2",
    "OpenCode panel",
    "Shell panel",
    "Hide panel",
    "Cheat sheet",
}
local panel, editor, panel_highlight
local editors = {}

local hl = api.nvim_get_hl(0, { name = "Normal", link = false })
hl.bg = "#1a1b26"
api.nvim_set_hl(0, "OverlayShell", hl)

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

local function focus_editor(key)
    local tab = api.nvim_get_current_tabpage()
    local windows = editors[tab] or {}
    editors[tab] = windows

    if not is_editor(windows[2], tab) then
        windows[2] = nil
    end
    if not is_editor(windows[1], tab) then
        local current = api.nvim_get_current_win()
        windows[1] = windows[2] or (is_editor(current, tab) and current) or find_editor(tab)
        windows[2] = nil
    end

    local win = windows[key] or windows[1]
    if not win then
        return
    end
    if api.nvim_get_current_win() ~= win then
        api.nvim_set_current_win(win)
    end
    if key == 2 and not windows[2] then
        vim.cmd("rightbelow vsplit")
        windows[2] = api.nvim_get_current_win()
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
            vim.wo[panel].winfixwidth = false
            vim.wo[panel].winhighlight = panel_highlight
            api.nvim_win_set_buf(panel, api.nvim_create_buf(true, false))
        end
    end
    panel, editor, panel_highlight = nil, nil, nil
end

api.nvim_create_autocmd("SessionWritePre", {
    callback = hide,
})

local function balance_editors()
    local windows = editors[api.nvim_get_current_tabpage()]
    if not windows or not windows[2] then
        return
    end

    local layout = vim.fn.winlayout()
    local columns = layout[2]
    if layout[1] ~= "row" or #columns ~= 3 then
        return
    end

    local left, right, app = columns[1], columns[2], columns[3]
    if left[1] == "leaf" and right[1] == "leaf" and app[1] == "leaf" and app[2] == panel
        and ((left[2] == windows[1] and right[2] == windows[2])
            or (left[2] == windows[2] and right[2] == windows[1]))
    then
        vim.cmd("wincmd =")
    end
end

local function show_panel(buf, key)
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
        vim.wo[panel].winfixwidth = true
        panel_highlight = vim.wo[panel].winhighlight
        balance_editors()
    end

    vim.wo[panel].winhighlight = panel_highlight
    if key == 4 then
        vim.opt_local.winhighlight:append({ Normal = "OverlayShell", NormalNC = "OverlayShell" })
    end
end

local function switch(key)
    if key == 1 or key == 2 then
        focus_editor(key)
        return
    elseif key == 5 then
        hide()
        return
    elseif key == 6 then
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
        show_panel(buf, key)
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

    show_panel(buf, key)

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

        for target, desc in ipairs(keys) do
            vim.keymap.set("t", "<D-" .. target .. ">", function()
                if (target == 1 or target == 2) and not find_editor(api.nvim_get_current_tabpage()) then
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

for key, desc in ipairs(keys) do
    vim.keymap.set("n", "<D-" .. key .. ">", function()
        switch(key)
    end, { desc = desc })
end
