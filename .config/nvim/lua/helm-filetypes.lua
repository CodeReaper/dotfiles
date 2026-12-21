-- Avoid treating ordinary YAML and template files as Helm resources.
-- Recognize templates and values only when their location relative to
-- a Chart.yaml file identifies them as part of a chart.

local function has_chart(dir)
    local marker = vim.uv.fs_stat(vim.fs.joinpath(dir, "Chart.yaml"))
    return marker ~= nil and marker.type == "file"
end

local M = {}

function M.template(path)
    if path == "" then
        return nil
    end

    local child
    for dir in vim.fs.parents(vim.fs.normalize(path)) do
        if has_chart(dir) then
            return child == "templates" and "helm" or nil
        end
        child = vim.fs.basename(dir)
    end
    return nil
end

function M.values(path)
    local dir = vim.fs.dirname(path)
    if dir and has_chart(dir) then
        return "yaml.helm-values"
    end
end

return M
