-- Debug Go programs and standalone Swift executables without leaving the editor.
-- Use dap-go for Go and launch Swift binaries with Apple's LLDB adapter.

require("dap-go").setup()

local dap = require("dap")

dap.adapters["lldb-dap"] = {
    type = "executable",
    command = "/usr/bin/xcrun",
    args = { "lldb-dap" },
}

-- Xcode projects need build context this launch configuration does not provide.
-- See https://github.com/okwasniewski/xcode-build-server.nvim, which uses
-- https://github.com/SolaWing/xcode-build-server.
dap.configurations.swift = {
    {
        name = "Launch Swift executable",
        type = "lldb-dap",
        request = "launch",
        cwd = "${workspaceFolder}",
        program = function()
            local path = vim.fn.input({ prompt = "Swift executable: ", completion = "file" })
            return path ~= "" and path or dap.ABORT
        end,
    },
}
