-- Keep mode and file context readable at a glance without decorative clutter.
-- Use Lualine with plain separators and no icons.

require('lualine').setup {
    options = {
        component_separators = '|',
        section_separators = '',
        icons_enabled = false,
    }
}
