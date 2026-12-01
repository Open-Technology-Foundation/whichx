# Makefile - Install which
# BCS1212 compliant
#
# Installs as which.whichx and registers it with update-alternatives as the
# 'which' alternative (debianutils' which.debianutils is priority 0), so
# /usr/bin/which and its man page switch together and package upgrades
# cannot silently overwrite it.

PREFIX   ?= /usr
BINDIR   ?= $(PREFIX)/bin
MANDIR   ?= $(PREFIX)/share/man/man1
DESTDIR  ?=
PRIORITY ?= 50

ALTNAME  := which.whichx

.PHONY: all install uninstall check test test-posix test-compat test-all help

all: help

install:
	install -d $(DESTDIR)$(BINDIR)
	install -m 755 which $(DESTDIR)$(BINDIR)/$(ALTNAME)
	install -d $(DESTDIR)$(MANDIR)
	gzip -9nc which.1 > $(DESTDIR)$(MANDIR)/$(ALTNAME).1.gz
	chmod 644 $(DESTDIR)$(MANDIR)/$(ALTNAME).1.gz
	@if [ -z "$(DESTDIR)" ]; then \
	  if [ -f $(BINDIR)/which ] && [ ! -L $(BINDIR)/which ]; then \
	    if cmp -s which $(BINDIR)/which; then \
	      echo 'Removing stale copy $(BINDIR)/which (identical to ./which)'; \
	      rm -f $(BINDIR)/which; \
	    else \
	      echo '✗ $(BINDIR)/which is a real file not managed by alternatives;' \
	           'move it aside and re-run make install' >&2; \
	      exit 1; \
	    fi; \
	  fi; \
	  update-alternatives --install $(BINDIR)/which which \
	    $(BINDIR)/$(ALTNAME) $(PRIORITY) \
	    --slave $(MANDIR)/which.1.gz which.1.gz $(MANDIR)/$(ALTNAME).1.gz; \
	  $(MAKE) --no-print-directory check; \
	fi

uninstall:
	@if [ -z "$(DESTDIR)" ]; then \
	  update-alternatives --remove which $(BINDIR)/$(ALTNAME) || true; \
	fi
	rm -f $(DESTDIR)$(BINDIR)/$(ALTNAME)
	rm -f $(DESTDIR)$(MANDIR)/$(ALTNAME).1.gz

check:
	@if [ "$$(readlink -f $(BINDIR)/which)" = '$(BINDIR)/$(ALTNAME)' ]; then \
	  echo 'which: OK ($(BINDIR)/which -> $(BINDIR)/$(ALTNAME))'; \
	else \
	  echo "which: NOT ACTIVE ($(BINDIR)/which -> $$(readlink -f $(BINDIR)/which))"; \
	fi

test:
	./tests/test_which.sh

test-posix:
	/bin/sh ./tests/test_which_posix.sh

test-compat:
	./tests/test_compat.sh

test-all: test test-posix test-compat

help:
	@echo 'Usage: make [target]'
	@echo ''
	@echo 'Targets:'
	@echo '  install     Install to $(PREFIX) and register with update-alternatives'
	@echo '  uninstall   Unregister alternative and remove installed files'
	@echo '  check       Verify which is the active alternative'
	@echo '  test        Run Bash test suite'
	@echo '  test-posix  Run POSIX test suite'
	@echo '  test-compat Run compatibility tests vs Debian legacy'
	@echo '  test-all    Run all test suites'
	@echo '  help        Show this message'
	@echo ''
	@echo 'Variables: PREFIX=$(PREFIX) PRIORITY=$(PRIORITY) (debianutils is 0)'
	@echo ''
	@echo 'Install from GitHub:'
	@echo '  git clone https://github.com/Open-Technology-Foundation/whichx.git'
	@echo '  cd whichx && sudo make install'
