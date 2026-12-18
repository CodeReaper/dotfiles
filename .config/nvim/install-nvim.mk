include .env

install-nvim:
	brew install neovim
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
	brew install codebook-lsp
ifeq ($(ZONE),WORK)
	brew install terraform-ls
endif

install-alacritty:
	make -f .config/nvim/install-alacritty.mk
