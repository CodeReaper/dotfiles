A clean separation of responsibilities for a sensible architecture:

- System package manager: installs tooling.
- Neovim: consumes tooling.
- Project: defines tooling versions where necessary.

~/.config/nvim is only for neovim and its configuration.

Prefer reading documentation over running playground tests.

Do not add editor tooling that uses node.js especially LSP, formatter, lint tooling.
