include .env

CODE := /Applications/Visual\ Studio\ Code.app/Contents/Resources/app/bin/code

install-vscode:
	brew list --cask visual-studio-code >/dev/null 2>&1 || brew install --cask visual-studio-code

install-code-extensions:
	$(CODE) \
		--install-extension bierner.markdown-mermaid \
		--install-extension DavidAnson.vscode-markdownlint \
		--install-extension dbankier.vscode-quick-select \
		--install-extension eamodio.gitlens \
		--install-extension editorconfig.editorconfig \
		--install-extension enkia.tokyo-night \
		--install-extension esbenp.prettier-vscode \
		--install-extension github.vscode-github-actions \
		--install-extension golang.go \
		--install-extension hashicorp.terraform \
		--install-extension mechatroner.rainbow-csv \
		--install-extension mkhl.shfmt \
		--install-extension ms-kubernetes-tools.vscode-kubernetes-tools \
		--install-extension redhat.vscode-xml \
		--install-extension redhat.vscode-yaml \
		--install-extension sst-dev.opencode \
		--install-extension streetsidesoftware.code-spell-checker \
		--install-extension timonwong.shellcheck \
		--install-extension wayou.vscode-todo-highlight
ifeq ($(ZONE),WORK)
# sleep to avoid overloading poorly implemented extension system
	@sleep 2
	$(CODE) \
		--install-extension grafana.grafana-alloy \
		--install-extension ms-dotnettools.csdevkit \
		--install-extension redhat.ansible
endif


