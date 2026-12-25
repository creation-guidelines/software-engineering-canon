# Thin entry point. The data engine is tad (creation-guidelines/tad-engine), a released Rust tool;
# tables.toml declares the tables and the rules across them; queries/page-*.sql say how the pages read, and ikb writes them.
SHELL := /bin/bash
TAD ?= tad

.PHONY: setup check canon pages land-regen sql verify
setup:            ## install tad from its pinned release (its checksum checked)
	./bin/install-tad.sh
	$(TAD) engine
	sh bin/install-ikb.sh
check:            ## every row and every rule across tables (tables.toml)
	$(TAD) check
canon:            ## rewrite data/ in canonical form (only when it checks out)
	$(TAD) canon
pages: canon     ## docs/ from the data: every page written whole by its query (composed_pages)
	$(TAD) engine >/dev/null
	ikb compose
land-regen: pages ## what land runs after it brought a branch up to a moved main
sql:              ## ask the data in SQL: make sql Q="SELECT ..." (a change is kept only if every rule holds)
	$(TAD) sql "$(Q)"
verify: check     ## what CI runs: data is valid and canonical, and docs/ is what the data says
	$(TAD) engine >/dev/null
	ikb compose --check
	@before="$$(find data -type f -print0 | sort -z | xargs -0 sha256sum)"; \
	$(TAD) canon; \
	after="$$(find data -type f -print0 | sort -z | xargs -0 sha256sum)"; \
	if [ "$$before" != "$$after" ]; then \
	  echo "data/ was not canonical and has been rewritten. Review and commit:"; \
	  diff <(echo "$$before") <(echo "$$after") || true; exit 1; \
	fi; echo "verify: data canonical, docs what the data says"
