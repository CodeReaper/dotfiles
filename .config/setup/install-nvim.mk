install-nvim: install-supporting-tools
	$(MAKE) -f .config/setup/install-alacritty.mk

	brew install neovim -y \
		tree-sitter-cli \
		ripgrep \
		fd \
		fzf \
		bat

install-supporting-tools:
	brew install efm-langserver -y \
		gopls \
		lua-language-server \
		yaml-language-server \
		home-operations/tap/yayamlls \
		yamlfmt \
		biome \
		taplo \
		sqruff \
		ruff \
		ty \
		rumdl \
		codebook-lsp

ifeq ($(ZONE),WORK)
	brew install -y \
		terraform-ls \
		ansible-lint

	dotnet tool install --global roslyn-language-server --prerelease
endif
