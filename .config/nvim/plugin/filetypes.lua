-- Recognize filetypes that cannot be determined from an extension alone,
-- or that should work outside their conventional installation directories.
--
-- Register shared detection rules so highlighting, formatting and language
-- servers agree on what each file represents.

local helm = require("helm-filetypes")

local extensions = {
    gotmpl = "gotmpl",
    playbook = "yaml",
}

local systemd = {
    "service", "socket", "timer", "target", "mount", "automount",
    "path", "slice", "scope", "swap", "device",
}

local patterns = {
    -- Docker Compose
    ["compose%.ya?ml"] = "yaml.docker-compose",
    ["docker%-compose%.ya?ml"] = "yaml.docker-compose",

    -- Helm templates
    [".*/templates/.*%.ya?ml"] = { helm.template, { priority = 10 } },
    [".*/templates/.*%.tpl"] = helm.template,
    [".*/templates/.*%.gotmpl"] = helm.template,

    -- Helm values
    ["values%.ya?ml"] = helm.values,
    ["values[._%-].+%.ya?ml"] = helm.values,
}

for _, suffix in ipairs(systemd) do
    extensions[suffix] = "systemd"
end

vim.filetype.add({
    extension = extensions,
    pattern = patterns,
})
