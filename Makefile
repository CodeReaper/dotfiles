include .env
ifeq ($(origin ZONE),undefined)
$(error ZONE is not set)
endif
export ZONE

all:
	# correctly place git directory for ~
	-test -d .git && ! test -d .stowed && mv .git .stowed

	# configure macOS defaults
	make -f .config/setup/defaults.mk

	# ensure brew with auto update is available
	arch -arch x86_64 uname -m | grep x86_64 > /dev/null || softwareupdate --install-rosetta --agree-to-license
	which brew > /dev/null || { \
		echo "Install brew via pkg from https://github.com/Homebrew/brew/releases/latest"; \
		exit 1; \
	}
	brew tap | grep 'domt4/autoupdate' > /dev/null || brew tap domt4/autoupdate
	brew trust --command domt4/autoupdate/autoupdate
	brew autoupdate status | grep installed || brew autoupdate start 43200 --upgrade --cleanup --immediate --ac-only

	# run setup installers
	$(MAKE) -f .config/setup/install-docker.mk
	$(MAKE) -f .config/setup/install-nvim.mk
	$(MAKE) -f .config/setup/install-vscode.mk
	$(MAKE) -f .config/setup/install-apps.mk
ifeq ($(ZONE),WORK)
	$(MAKE) -f .config/setup/install-asdf.mk
	$(MAKE) -f .config/setup/install-dotnet.mk
endif

list: # list installed (non-transitive) software
	brew list --installed-on-request
	brew list --cask
	mas list
	/Applications/Visual\ Studio\ Code.app/Contents/Resources/app/bin/code --list-extensions
	asdf plugin list
