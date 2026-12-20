install-opencode: install-skills
	brew install -yq \
		anomalyco/tap/opencode-v2 \
		ripgrep \
		fd

install-skills:
	@mkdir -p .agents/vendor/skills/
# 	DISABLED:
# 	test -d .agents/vendor/repositories/spf13/go-skills || git clone https://github.com/spf13/go-skills.git .agents/vendor/repositories/spf13/go-skills
# 	git -C .agents/vendor/repositories/spf13/go-skills pull
# 	ln -sf $(CURDIR)/.agents/vendor/repositories/spf13/go-skills/go $(CURDIR)/.agents/vendor/skills/go
