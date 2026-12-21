-- Apply Docker language support to Dockerfiles and Compose files.
-- Limit attachment and workspace markers to those two kinds of configuration.

return {
    filetypes = { "dockerfile", "yaml.docker-compose" },
    root_markers = {
        "Dockerfile",
        "docker-compose.yaml",
        "docker-compose.yml",
        "compose.yaml",
        "compose.yml",
    },
}
