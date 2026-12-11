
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
