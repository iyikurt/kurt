# bin/kurt, and the framework's own tests.
#
#   make            build bin/kurt
#   make install    link it into $(PREFIX)/bin (~/.local/bin), next to iyi;
#                   on Windows, put bin\ on the user's PATH
#   make test       the tests on SQLite (in memory)
#   make test-pg    the tests that touch the database, on PostgreSQL: PG_URL=postgres://user@host:port/db
IYI ?= iyi
PG_URL ?= postgres://localhost/kurt_test

# What bin/kurt is built from; a new folder has to be added here. `find` would
# do it alone, but cmd.exe has another command by that name.
SOURCES = $(wildcard *.iyi support/*.iyi databases/*.iyi testing/*.iyi views/*.iyi cmd/kurt/*.iyi cmd/kurt/commands/*.iyi \
          cmd/kurt/autoload/*.iyi cmd/kurt/generators/*.iyi cmd/kurt/generators/authentication/*.iyi)

ifeq ($(OS),Windows_NT)
# make may run these under cmd.exe, which has no `mkdir -p` or `ln`, and
# Windows has no libsqlite3-dev: script/windows.ps1 does both shells' part and
# puts sqlite3.lib where iyi links from. iyi writes bin/kurt.exe.
WINDOWS = powershell -NoProfile -ExecutionPolicy Bypass -File script/windows.ps1

bin/kurt.exe: cmd/kurt.iyi $(SOURCES)
	@$(WINDOWS) build "$(IYI)"
	$(IYI) build cmd/kurt.iyi -o bin/kurt

install: bin/kurt.exe
	@$(WINDOWS) install "$(IYI)"
else
PREFIX ?= $(HOME)/.local

bin/kurt: cmd/kurt.iyi $(SOURCES)
	@mkdir -p bin
	$(IYI) build cmd/kurt.iyi -o bin/kurt

# A link, not a copy: kurt finds this checkout through it (the logo new
# applications get, KURT_PATH's default for working on Kurt).
install: bin/kurt
	@mkdir -p $(PREFIX)/bin
	ln -sf $(CURDIR)/bin/kurt $(PREFIX)/bin/kurt
	@echo "kurt -> $(PREFIX)/bin/kurt"
endif

test:
	DATABASE_URL="sqlite3:%3Amemory%3A?max_pool_size=1" $(IYI) test -p 1

test-pg:
	DATABASE_URL="$(PG_URL)" $(IYI) run test/models/record_test.iyi
	DATABASE_URL="$(PG_URL)" $(IYI) run test/models/querying_test.iyi
	DATABASE_URL="$(PG_URL)" $(IYI) run test/models/edge_cases_test.iyi
	DATABASE_URL="$(PG_URL)" $(IYI) run test/testing/fixtures_test.iyi
	DATABASE_URL="$(PG_URL)" $(IYI) run test/models/authentication_test.iyi
	DATABASE_URL="$(PG_URL)" $(IYI) run test/jobs/jobs_test.iyi
	DATABASE_URL="$(PG_URL)" $(IYI) run test/storage/storage_test.iyi

.PHONY: install test test-pg
