SHELL := /bin/sh
PREFIX ?= $(HOME)/.local
TOOL = tiling-revamped
SCRIPTS = $(shell git ls-files --cached --others --exclude-standard -- '*.sh' '*.bash' '*.bats' '*.tmux' 'bin/*' 'test/bin/*')

.PHONY: all help fmt lint test test-all test-linux coverage check screens install clean

help:
	@sh .github/scripts/targets.sh

fmt:
	shfmt -i 2 -w $(SCRIPTS)

lint:
	sh .github/scripts/lint.sh

test:
	REVAMPED_TEST_SHELLS=sh sh test/run-matrix.sh

test-all:
	sh test/run-matrix.sh

test-linux:
	sh test/linux-container.sh sh test/run-matrix.sh

coverage:
	sh .github/scripts/coverage.sh && cp -f coverage/.resultset.json coverage-macos.json
	REVAMPED_TEST_PACKAGES=ruby-bundler sh test/linux-container.sh sh .github/scripts/linux-coverage.sh
	python3 .github/scripts/coverage-gate.py '/(lib/[a-z]+\.sh|bin/[a-z-]+)\Z' 100 coverage-macos.json coverage-linux.json

check: lint test

all: check

screens:
	sh screens/record.sh

install:
	sh .github/scripts/install.sh "$(PREFIX)" "$(TOOL)"


clean:
	rm -rf coverage coverage-macos.json coverage-linux.json coverage-linux-warnings.log
