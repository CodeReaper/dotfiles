CURFILE := $(lastword $(MAKEFILE_LIST))
APP := /Applications/Alacritty.app
VERSIONFILE := .version
TMPDIR := /tmp/alacritty

all:
	@-rm -rf $(TMPDIR)
	mkdir $(TMPDIR)

	curl -fsSL -o - 'https://api.github.com/repos/alacritty/alacritty/releases/latest' > $(TMPDIR)/release.json

	< $(TMPDIR)/release.json jq -er '.tag_name' > /tmp/version

	cmp -s /tmp/version $(APP)/$(VERSIONFILE) 2>/dev/null && true || make -f $(CURFILE) install-alacritty

	@sh -c '$(APP)/Contents/MacOS/alacritty --version'

install-alacritty:
	make -f $(CURFILE) download-alacritty
	make -f $(CURFILE) replace-alacritty || make -f $(CURFILE) restore-alacritty

download-alacritty:
	< $(TMPDIR)/release.json jq -er '.assets[] | select(.name | endswith(".dmg"))| .browser_download_url' > $(TMPDIR)/download
	curl -fsSL -o $(TMPDIR)/app.dmg "$$(cat $(TMPDIR)/download)"

	< $(TMPDIR)/release.json jq -er '.assets[] | select(.name | endswith(".dmg"))| .digest' | cut -d: -f2 > $(TMPDIR)/digest
	shasum -a 256 $(TMPDIR)/app.dmg | cut -d' ' -f1 > $(TMPDIR)/checksum
	cmp -s $(TMPDIR)/checksum $(TMPDIR)/digest

replace-alacritty:
	@-rm -rf $(APP).backup
	-mv $(APP) $(APP).backup

	diskutil image attach --mountOptions nobrowse --mountPoint $(TMPDIR)/mount $(TMPDIR)/app.dmg
	cp -Rp $(TMPDIR)/mount/Alacritty.app $(APP) || { diskutil eject $(TMPDIR)/mount; exit 1; }
	diskutil eject $(TMPDIR)/mount

ifneq ($(shell uname -s),Linux)
	xattr -r -d com.apple.quarantine $(APP)
endif

	cp /tmp/version $(APP)/$(VERSIONFILE)

restore-alacritty:
	test -d $(APP).backup
	-rm -rf $(APP)
	mv $(APP).backup $(APP)

