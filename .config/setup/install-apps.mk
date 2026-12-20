all: install-brews install-casks install-apps

install-apps:
	mas install 1160517834 # whiteboard
	mas install 425424353 # The Unarchiver
	mas install 497799835 # Xcode

ifeq ($(ZONE),PERSONAL)
	mas install 361304891 # Numbers
endif

ifeq ($(ZONE),WORK)
	mas install 1451685025 # wireguard
endif


install-brews:
	brew install -y \
		brotli \
		gh \
		go \
		helm \
		hugo \
		kind \
		kubernetes-cli \
		kustomize \
		lz4 \
		mas \
		shellcheck \
		shfmt \
		swiftlint \
		tree \
		watch \
		yq

ifeq ($(ZONE),WORK)
	brew install -y \
		azure-cli \
		wget
endif

install-casks:
	brew list --cask discord >/dev/null 2>&1 || brew install --cask discord
	brew list --cask hush >/dev/null 2>&1 || brew install --cask hush
	brew list --cask macpass >/dev/null 2>&1 || brew install --cask macpass
	brew list --cask rectangle >/dev/null 2>&1 || brew install --cask rectangle
	brew list --cask spotify >/dev/null 2>&1 || brew install --cask spotify
	brew list --cask macdirstat >/dev/null 2>&1 || brew install --cask macdirstat

ifeq ($(ZONE),PERSONAL)
	brew list --cask steam >/dev/null 2>&1 || brew install --cask steam
	brew list --cask tor-browser >/dev/null 2>&1 || brew install --cask tor-browser
	brew list --cask vlc >/dev/null 2>&1 || brew install --cask vlc
endif

ifeq ($(ZONE),WORK)
	brew list --cask slack >/dev/null 2>&1 || brew install --cask slack
	brew list --cask rocket-chat >/dev/null 2>&1 || brew install --cask rocket-chat
endif

