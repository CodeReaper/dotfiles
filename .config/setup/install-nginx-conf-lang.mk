CURFILE := $(lastword $(MAKEFILE_LIST))
TOOLS_DIR := $(HOME)/.local/share/nvim/site/tools
APP := $(TOOLS_DIR)/nginx-conf
TMPDIR := $(TOOLS_DIR)/.nginx-conf-lang

all:
	@-rm -rf $(TMPDIR)
	mkdir -p $(TMPDIR)

	curl -fsSL -o - 'https://api.github.com/repos/tadams42/nginx-conf-lang/releases/latest' > $(TMPDIR)/release.json

	< $(TMPDIR)/release.json jq -er '.tag_name' | tr -d v > $(TMPDIR)/version
	$(APP) --version | grep nginx-conf | cut -d' ' -f2 > $(TMPDIR)/version2

	cmp -s $(TMPDIR)/version $(TMPDIR)/version2 2>/dev/null && true || $(MAKE) -f $(CURFILE) install

	@sh -c '$(APP) --version'

install:
	$(MAKE) -f $(CURFILE) download
	$(MAKE) -f $(CURFILE) replace || $(MAKE) -f $(CURFILE) restore
	@-rm -rf $(TMPDIR)

download:
	printf 'https://github.com/tadams42/nginx-conf-lang/releases/download/v%s/nginx-conf-%s-aarch64-apple-darwin.tar.gz' "$$(cat $(TMPDIR)/version)" "$$(cat $(TMPDIR)/version)" > $(TMPDIR)/download

	curl -fsSL -o $(TMPDIR)/app.tar.gz "$$(cat $(TMPDIR)/download)"
	curl -fsSL -o $(TMPDIR)/digest "$$(cat $(TMPDIR)/download)".sha256

	< $(TMPDIR)/digest cut -d' ' -f1 > $(TMPDIR)/digest2
	shasum -a 256 "$(TMPDIR)/app.tar.gz" | cut -d' ' -f1 > $(TMPDIR)/checksum
	cmp -s $(TMPDIR)/checksum $(TMPDIR)/digest2

	tar -xzf $(TMPDIR)/app.tar.gz -C $(TMPDIR) --strip-components 1

replace:
	@-rm -f $(TMPDIR)/nginx-conf.backup
	-mv $(APP) $(TMPDIR)/nginx-conf.backup

	mv -f $(TMPDIR)/nginx-conf $(APP)
ifneq ($(shell uname -s),Linux)
	xattr -r -d com.apple.quarantine $(APP)
endif

restore:
	test -f $(TMPDIR)/nginx-conf.backup
	-rm -f $(APP)
	mv $(TMPDIR)/nginx-conf.backup $(APP)
