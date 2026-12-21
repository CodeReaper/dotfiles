-- Keep supporting tools available without losing the editing layout
-- or restarting terminal sessions when switching between tasks.
--
-- Track two editor slots per tab and reuse one right-hand split
-- for terminals, notes and the cheat sheet.

local api = vim.api
local opencode = { cmd = { "opencode" }, desc = "OpenCode panel" }
local shell = { desc = "Shell panel" }
local panel = {}
local editors = {}
local shortcuts

local hl = api.nvim_get_hl(0, { name = "Normal", link = false })
hl.bg = "#1a1b26"
api.nvim_set_hl(0, "OverlayShell", hl)

local function is_editor(win, tab)
    return win and win ~= panel.win and api.nvim_win_is_valid(win)
        and api.nvim_win_get_tabpage(win) == tab
        and api.nvim_win_get_config(win).relative == ""
end

local function find_editor(tab)
    if is_editor(panel.return_win, tab) then
        return panel.return_win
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
    local panel_win = panel.win
    if panel_win and api.nvim_win_is_valid(panel_win) then
        local win = find_editor(api.nvim_win_get_tabpage(panel_win))
        if win then
            local focused = api.nvim_get_current_win() == panel_win
            api.nvim_win_hide(panel_win)
            if focused then
                api.nvim_set_current_win(win)
            end
        else
            vim.wo[panel_win].winfixwidth = false
            vim.wo[panel_win].winhighlight = panel.winhighlight
            api.nvim_win_set_buf(panel_win, api.nvim_create_buf(true, false))
        end
    end
    panel.win, panel.return_win, panel.winhighlight = nil, nil, nil
end

api.nvim_create_autocmd("SessionWritePre", {
    group = api.nvim_create_augroup("SidePanel", { clear = true }),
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
    if left[1] == "leaf" and right[1] == "leaf" and app[1] == "leaf" and app[2] == panel.win
        and ((left[2] == windows[1] and right[2] == windows[2])
            or (left[2] == windows[2] and right[2] == windows[1]))
    then
        vim.cmd("wincmd =")
    end
end

local function show_panel(buf, shell_view)
    local current = api.nvim_get_current_win()
    if panel.win and api.nvim_win_is_valid(panel.win) then
        if is_editor(current, api.nvim_win_get_tabpage(panel.win)) then
            panel.return_win = current
        end
        if api.nvim_win_get_buf(panel.win) ~= buf then
            api.nvim_win_set_buf(panel.win, buf)
        end
        api.nvim_set_current_win(panel.win)
    else
        panel.return_win = current
        panel.win = api.nvim_open_win(buf, true, {
            split = "right",
            win = -1,
            width = math.max(1, math.floor(vim.o.columns * 0.4)),
            style = "minimal",
        })
        vim.wo[panel.win].winfixwidth = true
        panel.winhighlight = vim.wo[panel.win].winhighlight
        balance_editors()
    end

    vim.wo[panel.win].winhighlight = panel.winhighlight
    if shell_view then
        vim.opt_local.winhighlight:append({ Normal = "OverlayShell", NormalNC = "OverlayShell" })
    end
end

local function show_notes()
    local buf = vim.fn.bufadd(vim.fn.expand("~/Documents/NOTES.md"))
    vim.fn.bufload(buf)
    vim.bo[buf].bufhidden = "hide"
    show_panel(buf)
end

local function show_cheatsheet()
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
end

local function map_terminal(buf)
    for key, shortcut in pairs(shortcuts) do
        vim.keymap.set("t", "<D-" .. key .. ">", function()
            if (key == 1 or key == 2) and not find_editor(api.nvim_get_current_tabpage()) then
                return
            end
            vim.cmd.stopinsert()
            -- Let Terminal mode exit before focusing the next window.
            vim.schedule(shortcut.action)
        end, { buffer = buf, desc = shortcut.desc })
    end
end

local function show_app(app)
    local cwd = vim.fn.getcwd()
    local previous = app.buf and api.nvim_buf_is_valid(app.buf) and app.buf
    local shell_view = app == shell
    if previous and vim.fn.jobwait({ app.job }, 0)[1] == -1 then
        show_panel(previous, shell_view)
        vim.cmd.startinsert()
        return
    end

    local buf = api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "hide"
    show_panel(buf, shell_view)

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
        vim.notify("Couldn't start " .. app.desc .. ": " .. tostring(job), vim.log.levels.ERROR)
        return
    end
    app.buf, app.job = buf, job

    map_terminal(buf)
    vim.cmd.startinsert()
end

shortcuts = {
    [1] = { desc = "Focus editor 1", action = function() focus_editor(1) end },
    [2] = { desc = "Focus or split editor 2", action = function() focus_editor(2) end },
    [3] = { desc = opencode.desc, action = function() show_app(opencode) end },
    [4] = { desc = shell.desc, action = function() show_app(shell) end },
    [5] = { desc = "Hide panel", action = hide },
    [6] = { desc = "Notes", action = show_notes },
    [9] = { desc = "Cheat sheet", action = show_cheatsheet },
}

for key, shortcut in pairs(shortcuts) do
    vim.keymap.set("n", "<D-" .. key .. ">", shortcut.action, { desc = shortcut.desc })
end
