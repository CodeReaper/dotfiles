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
	brew install -yq \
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
	brew install -yq \
		azure-cli \
		wget
endif

install-casks:
	brew install -q --cask discord
	brew install -q --cask hush
	brew install -q --cask macpass
	brew install -q --cask rectangle
	brew install -q --cask spotify
	brew install -q --cask macdirstat

ifeq ($(ZONE),PERSONAL)
	brew install -q --cask steam
	brew install -q --cask tor-browser
	brew install -q --cask vlc
endif

ifeq ($(ZONE),WORK)
	brew install -q --cask slack
	brew install -q --cask rocket-chat
endif

