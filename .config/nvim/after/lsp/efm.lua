-- See diagnostics from standalone linters alongside language server diagnostics.
-- Route each filetype to its own linter and let EFM parse the results.

return {
    filetypes = { "dockerfile", "make", "sh", "xml" },
    settings = {
        languages = {
            dockerfile = {
                {
                    lintCommand = "hadolint --no-color -",
                    lintStdin = true,
                    lintIgnoreExitCode = true,
                    lintSource = "hadolint",
                    lintFormats = {
                        "-:%l %.%# %trror: %m",
                        "-:%l %.%# %tarning: %m",
                        "-:%l %.%# %tnfo: %m",
                        "%I-:%l %.%# style: %m",
                    },
                },
            },
            make = {
                {
                    lintCommand =
                    [[checkmake --format='{{.LineNumber}}:{{.Rule}}: {{.Violation}}' --config="$HOME/.config/nvim/tool-configs/checkmake.ini" "${INPUT}"]],
                    lintStdin = false,
                    lintAfterOpen = true,
                    lintOnSave = true,
                    lintIgnoreExitCode = true,
                    lintSource = "checkmake",
                    lintFormats = { "%l:%m" },
                    lintSeverity = vim.diagnostic.severity.WARN,
                },
            },
            sh = {
                {
                    lintCommand = "shellcheck --color=never --format=gcc -",
                    lintStdin = true,
                    lintIgnoreExitCode = true,
                    lintSource = "shellcheck",
                    lintFormats = {
                        "-:%l:%c: %trror: %m",
                        "-:%l:%c: %tarning: %m",
                        "-:%l:%c: %tote: %m",
                    },
                },
            },
            xml = {
                {
                    lintCommand = "xmllint --nonet --noout -",
                    lintStdin = true,
                    lintIgnoreExitCode = true,
                    lintSource = "xmllint",
                    lintFormats = { "-:%l: parser error : %m" },
                },
            },
        },
    },
}
