-- Keep diagnostics from shifting attention while typing and make errors easy to spot.
-- Defer insert-mode updates, sort by severity, and underline only errors.

vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = vim.diagnostic.severity.ERROR },
}
