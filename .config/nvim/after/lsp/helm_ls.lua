-- Keep Helm template support separate from general YAML validation.
-- Disable Helm's delegated YAML server so the configured YAML server handles values.

return {
    settings = {
        ["helm-ls"] = {
            yamlls = { enabled = false },
        },
    },
}
