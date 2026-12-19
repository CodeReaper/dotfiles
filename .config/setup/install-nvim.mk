include .env

install-nvim:
	brew install neovim
	brew install tree-sitter-cli
	brew install ripgrep
	brew install fd
	brew install fzf
	brew install bat -y
	brew install efm-langserver
	brew install gopls
	brew install lua-language-server
	brew install yaml-language-server
	brew install home-operations/tap/yayamlls -y
	brew install yamlfmt -y
	brew install biome
	brew install taplo
	brew install sqruff
	brew install ruff ty
	brew install rumdl
	brew install codebook-lsp
ifeq ($(ZONE),WORK)
	brew install terraform-ls
	brew install ansible-lint
	dotnet tool install --global roslyn-language-server --prerelease
endif
	make -f .config/nvim/install-alacritty.mk

