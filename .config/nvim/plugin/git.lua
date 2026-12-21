-- See all changes since the last commit, regardless of staging state,
-- including untracked files and dotfiles managed outside a normal checkout.
--
-- Compare against HEAD, register the home directory's bare Git worktree,
-- and show blame on the current line without opening another window.

require("gitsigns").setup({
    base = "HEAD",
    attach_to_untracked = true,
    current_line_blame = true,
    current_line_blame_opts = {
        delay = 150,
    },
    worktrees = {
        { gitdir = vim.env.HOME .. "/.stowed", toplevel = vim.env.HOME },
    },
})
