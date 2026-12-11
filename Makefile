
.PHONY: cqfd
cqfd:
	@./scripts/cqfd init > /dev/null
	@./scripts/cqfd run make tests

.PHONY: test tests
test tests:
	@cog check --from-latest-tag
	@nvim \
		--headless \
		-u tests/minimal_init.lua \
		-c "PlenaryBustedDirectory tests/ { minimal_init = 'tests/minimal_init.lua' }"

.PHONY: install
install:
	rm -rf $(HOME)/.local/share/nvim/site/pack/core/opt/foldterm.nvim/
	cp -r $(HOME)/src/foldterm.nvim/ $(HOME)/.local/share/nvim/site/pack/core/opt/

# doc/tags: doc/termfold.txt
# 	nvim --headless --noplugin -u NONE -c "helptags doc" -c quit
