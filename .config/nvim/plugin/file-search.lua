-- Find files and matches without leaving the editor or wading through dependencies.
-- Use FzfLua with familiar Telescope-style controls and previews powered by bat.

require "fzf-lua".setup({
    "telescope",
    files = {
        file_ignore_patterns = { "node_modules" },
    },
    grep = {
        stderr_to_stdout = false,
    },
    winopts = { preview = { default = "bat" } }
})
