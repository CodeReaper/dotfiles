# TODOs

-- FIXME: nvim-dap -- <https://tamerlan.dev/a-guide-to-debugging-applications-in-neovim/>
-- TODO: evaluate current roslyn, fallback to <https://github.com/seblyng/roslyn.nvim>
-- TODO: investigate a session manager? - at least keep untitled around?

-- TODO: solve
-- FIXME: finalize cspell vs spell vs codebook-lsp adventure
-- TODO: vaulate builtin window management vs overlays
-- FIXME: code actions
-- FIXME: do i need/want this: <https://github.com/CodeReaper/dotfiles/blob/main/.config/nvim/lua/diagnostic.lua>

-- TODO: configure remaining file types:

| Files                                                                    | Missing Neovim integration                                 |
| ------------------------------------------------------------------------ | ---------------------------------------------------------- |
| `*.jq`                                                                   | jq language server (`jqls`)                                |
| `*.templ`                                                                | templ language server (`templ`)                            |
| `Dockerfile`, `Dockerfile.*`, `*.dockerfile`                             | Docker language server and Hadolint                        |
| `docker-bake.hcl`, `docker-bake.override.hcl`                            | Docker Bake language support                               |
| `nginx.conf`, `*.nginx`, Nginx-specific `*.conf` files                   | Nginx language server                                      |
| systemd units (`*.service`, `*.timer`, `*.socket`, `*.target`, etc.)     | systemd language server                                    |
| Helm chart templates (`templates/*.yaml`, `templates/*.tpl`, `*.gotmpl`) | Helm-aware language tooling                                |
| `Makefile`, `*.mk`                                                       | Makefile linting (`checkmake` was on the old install list) |
