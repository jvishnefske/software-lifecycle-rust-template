# Makefile for Safe Verifiable Rust Agent System
#
# Documentation-only repository: the quality gates are a Markdown linter at
# zero findings and a structure check. There is no executable code here, so
# there is no line coverage to measure; `make coverage` writes the lint report.

.PHONY: all build test lint coverage clean help

# Pinned so a new linter release cannot change the result of the gate. CI uses
# this same version through these targets.
MARKDOWNLINT_CLI2_VERSION := 0.24.2
MARKDOWNLINT := npx --yes markdownlint-cli2@$(MARKDOWNLINT_CLI2_VERSION)

# Documents the README tree and design.md name, which must exist.
REFERENCED_DOCS = $$(grep -ohE '[A-Za-z0-9_]+\.md' README.md design.md | sort -u)

# Default target
all: test

# Build target: validate the repository structure. Every document named in
# README.md or design.md must exist, and every document in the repository must
# be listed in the README directory tree.
build:
	@echo "Validating repository structure..."
	@status=0; \
	for f in $(REFERENCED_DOCS); do \
		test -f "$$f" || { echo "ERROR: $$f is referenced in README.md or design.md but does not exist"; status=1; }; \
	done; \
	for f in *.md; do \
		grep -qF "$$f" README.md || { echo "ERROR: $$f is not listed in README.md"; status=1; }; \
	done; \
	exit $$status
	@echo "Repository structure validated."

# Test target - runs all quality checks
test: lint build
	@echo "All tests passed."

# Lint markdown files. Any finding fails the target; so does a missing npx.
lint:
	@echo "Linting markdown files..."
	@$(MARKDOWNLINT) '*.md'
	@echo "Markdown linting complete."

# Coverage target - write the lint report to coverage/lint-report.txt. Fails
# like `make lint` when there are findings, after the report has been written.
coverage:
	@echo "Generating markdown lint report..."
	@mkdir -p coverage
	@$(MARKDOWNLINT) '*.md' > coverage/lint-report.txt 2>&1; status=$$?; \
	cat coverage/lint-report.txt; \
	exit $$status
	@echo "Lint report generated: coverage/lint-report.txt"

# Clean generated files
clean:
	@echo "Cleaning generated files..."
	@rm -rf coverage/
	@echo "Clean complete."

# Help target
help:
	@echo "Safe Verifiable Rust Agent System - Makefile targets"
	@echo ""
	@echo "  make          - Run default target (test)"
	@echo "  make build    - Validate repository structure"
	@echo "  make test     - Run all quality checks (lint + build)"
	@echo "  make lint     - Lint all markdown files (needs Node.js for npx)"
	@echo "  make coverage - Write the lint report to coverage/"
	@echo "  make clean    - Remove generated files"
	@echo "  make help     - Show this help message"
