-- Validate ordinary YAML, Compose files and Helm values with the same server.
-- Send them all as YAML while retaining their more specific editor filetypes.

return {
    cmd = { "yayamlls" },
    filetypes = { "yaml", "yaml.docker-compose", "yaml.helm-values" },
    get_language_id = function()
        return "yaml"
    end,
    root_markers = { ".yayamlls.yaml", ".git" },
    -- TODO: swap over to the schema catalog
    -- init_options = {
    --     kubernetes = {
    --         schemaUrl =
    --         "https://raw.githubusercontent.com/CustomResourceDefinition/catalog/main/schema/{group:-core}/{kind@L}_{version@L}.json",
    --     },
    -- },
}
