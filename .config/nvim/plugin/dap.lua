require("dap-go").setup()

local dap = require("dap")

dap.adapters["lldb-dap"] = {
    type = "executable",
    command = "/usr/bin/xcrun",
    args = { "lldb-dap" },
}

-- support for stand along swift
-- xcode projects/workspaces need more like https://github.com/okwasniewski/xcode-build-server.nvim
-- - this depends on https://github.com/SolaWing/xcode-build-server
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
