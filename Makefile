# Thin entry point. The data engine is tad (creation-guidelines/tad-engine), a released Rust tool;
# tables.toml declares the tables, the rules across them, and how the pages read.
SHELL := /bin/bash
TAD ?= tad

.PHONY: setup check canon sql verify
setup:            ## install tad from its pinned release (its checksum checked)
	./bin/install-tad.sh
	$(TAD) engine
	sh bin/install-ikb.sh
check:            ## every row and every rule across tables (tables.toml)
	$(TAD) check
canon:            ## rewrite data/ in canonical form (only when it checks out)
	$(TAD) canon
sql:              ## ask the data in SQL: make sql Q="SELECT ..." (a change is kept only if every rule holds)
	$(TAD) sql "$(Q)"
verify: check     ## what CI runs: data is valid and canonical (tad has no render since 2026-12-11: the pages in docs/ are not made here)
	@before="$$(find data -type f -print0 | sort -z | xargs -0 sha256sum)"; \
	$(TAD) canon; \
	after="$$(find data -type f -print0 | sort -z | xargs -0 sha256sum)"; \
	if [ "$$before" != "$$after" ]; then \
	  echo "data/ was not canonical and has been rewritten. Review and commit:"; \
	  diff <(echo "$$before") <(echo "$$after") || true; exit 1; \
	fi; echo "verify: data canonical"
