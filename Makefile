.PHONY: help test

help:
	@printf '%s\n' \
		'make test  Run the complete CLI acceptance suite'

test:
	bash tests/test-cli.sh

