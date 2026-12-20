install-nvim: install-supporting-tools
	$(MAKE) -f .config/setup/install-alacritty.mk

	brew install neovim -yq \
		tree-sitter-cli \
		ripgrep \
		fd \
		fzf \
		bat

install-supporting-tools:
	brew install -yq \
		biome \
		checkmake \
		codebook-lsp \
		docker-language-server \
		efm-langserver \
		gopls \
		hadolint \
		helm-ls \
		home-operations/tap/yayamlls \
		lua-language-server \
		ruff \
		rumdl \
		sqruff \
		systemd-lsp \
		taplo \
		templ \
		ty \
		typescript \
		yamlfmt

	$(MAKE) -f .config/setup/install-nginx-conf-lang.mk

ifeq ($(ZONE),WORK)
	brew install -yq \
		terraform-ls \
		ansible-lint

	dotnet tool install --global roslyn-language-server --prerelease
endif
