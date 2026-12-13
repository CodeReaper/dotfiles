if vim.env.TERM_PROGRAM ~= "Apple_Terminal" then
    return
end

local function color_cube(channel)
    if channel < 48 then
        return 0
    elseif channel < 115 then
        return 1
    end
    return math.floor((channel - 35) / 40)
end

local function adapt_underlines()
    for name, hl in pairs(vim.api.nvim_get_hl(0, { link = true })) do
        if not hl.link and (hl.undercurl or (hl.underline and hl.sp)) then
            local color = hl.sp
            if color then
                hl.fg = color
                local r = color_cube(math.floor(color / 65536))
                local g = color_cube(math.floor(color / 256) % 256)
                local b = color_cube(color % 256)
                hl.ctermfg = 16 + 36 * r + 6 * g + b
            end

            hl.sp = nil
            hl.undercurl = nil
            hl.underline = true
            vim.api.nvim_set_hl(0, name, hl)
        end
    end
end

vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("TerminalHighlights", { clear = true }),
    callback = adapt_underlines,
})

adapt_underlines()
