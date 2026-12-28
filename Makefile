SHELL := /bin/sh

.PHONY: all help lint test test-unit test-linux coverage check clean

help:
	@sh .github/scripts/targets.sh

lint:
	sh .github/scripts/lint.sh

test:
	bats --recursive test/

test-unit:
	bats --recursive test/lib/

test-linux:
	REVAMPED_TEST_PACKAGES=fzf sh test/linux-container.sh make test

coverage:
	sh .github/scripts/coverage.sh 95

check: lint test

all: check

clean:
	rm -rf coverage
