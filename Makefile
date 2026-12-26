# Makefile

.PHONY: build lint test eval clean install setup release release-tag package docs help

PLUGIN_NAME     := $(shell jq -r '.name'    .claude-plugin/plugin.json)
VERSION         := $(shell jq -r '.version' .claude-plugin/plugin.json)
REPO_DIR        := $(shell realpath .)
CACHE_DIR       := $(HOME)/.claude/plugins/cache/$(PLUGIN_NAME)/$(PLUGIN_NAME)/$(VERSION)

## help - show available targets
help:
	@grep -E '^## [a-zA-Z_-]+ - ' Makefile | awk 'BEGIN {FS=" - "} {printf "  %-15s %s\n", substr($$1, 4), $$2}'

## build - validate plugin structure (no compile step for plugins)
build:
	@$(MAKE) lint
	@$(MAKE) test

## lint - validate JSON manifests with jq
lint:
	@echo "Validating .claude-plugin/plugin.json..."
	@jq . .claude-plugin/plugin.json > /dev/null
	@echo "JSON validation passed."

## test - check required plugin files exist and run skill tests
test:
	@echo "Checking plugin structure..."
	@test -f .claude-plugin/plugin.json || (echo "ERROR: missing .claude-plugin/plugin.json" && exit 1)
	@test -d commands || (echo "ERROR: missing commands/ directory" && exit 1)
	@test -d skills   || (echo "ERROR: missing skills/ directory"   && exit 1)
	@test -d agents   || (echo "ERROR: missing agents/ directory"   && exit 1)
	@echo "Structure check passed."
	@echo ""
	@echo "Running skill tests..."
	@bash tests/test-planning-session.sh
	@echo ""
	@echo "Running finalize-agent tests..."
	@bash tests/test-finalize-agents.sh
	@echo ""
	@echo "Running prd-researcher tempfile tests..."
	@bash tests/test-prd-researcher-tempfile.sh
	@echo ""
	@echo "Running issue-slicer tempfile tests..."
	@bash tests/test-issue-slicer-tempfile.sh
	@echo ""
	@echo "Running init-project tests..."
	@bash tests/test-init-project.sh
	@echo ""
	@echo "Running manifest tests..."
	@bash tests/test-manifests.sh
	@echo ""
	@echo "Running README tests..."
	@bash tests/test-readme.sh
	@echo ""
	@echo "Running settings tests..."
	@bash tests/test-settings.sh
	@echo ""
	@echo "Running .claude/CLAUDE.md tests..."
	@bash tests/test-claude-md.sh
	@echo ""
	@echo "Running ywflow.yaml tests..."
	@bash tests/test-ywflow-yaml.sh
	@echo ""
	@echo "Running setup/lint config tests..."
	@bash tests/test-setup-lint-config.sh
	@echo ""
	@echo "Running hooks refuse-commit tests..."
	@bash tests/test-hooks-refuse-commit.sh
	@echo ""
	@echo "Running hooks refuse-merge tests..."
	@bash tests/test-hooks-refuse-merge.sh
	@echo ""
	@echo "Running lint frontmatter tests..."
	@bash tests/test-lint-frontmatter.sh
	@echo ""
	@echo "Running hooks refuse-push tests..."
	@bash tests/test-hooks-refuse-push.sh
	@echo ""
	@echo "Running pre-push validate hook tests..."
	@bash tests/test-pre-push-validate-hook.sh
	@echo ""
	@echo "Running hooks refuse-non-squash-pr-merge tests..."
	@bash tests/test-hooks-refuse-non-squash.sh
	@echo ""
	@echo "Running model frontmatter tests..."
	@bash tests/test-model-frontmatter.sh
	@echo ""
	@echo "Running agent tool-allowlist tests..."
	@bash tests/test-agent-tool-allowlists.sh
	@echo ""
	@echo "Running prd-researcher no-import tests..."
	@bash tests/test-prd-researcher-no-claude-md-import.sh
	@echo ""
	@echo "Running issue-runner no-claude-md-import tests..."
	@bash tests/test-issue-runner-no-claude-md-import.sh
	@echo ""
	@echo "Running issue-runner branch-namespacing tests..."
	@bash tests/test-issue-runner-branch-namespacing.sh
	@echo ""
	@echo "Running loop halt-semantics tests..."
	@bash tests/test-loop-halt-semantics.sh
	@echo ""
	@echo "Running eval suite tests..."
	@bash tests/test-evals.sh
	@echo ""
	@echo "Running live eval target tests..."
	@bash tests/test-live-evals.sh
	@echo ""
	@echo "Running commit skill tests..."
	@bash tests/test-commit-skill-no-claude-md-import.sh
	@echo ""
	@echo "Running pr-creator rebase-recipe tests..."
	@bash tests/test-pr-creator-rebase-recipe.sh
	@echo ""
	@echo "Running rebase-before-pr hook tests..."
	@bash tests/test-rebase-before-pr-hook.sh
	@echo ""
	@echo "Running review-pr skill tests..."
	@bash tests/test-review-pr-skill.sh
	@echo ""
	@echo "Running review-retry tests..."
	@bash tests/test-review-retry.sh
	@echo ""
	@echo "Running loop-orchestrator frontmatter tests..."
	@bash tests/test-loop-orchestrator-frontmatter.sh
	@echo ""
	@echo "Running execute dispatch tests..."
	@bash tests/test-execute-dispatch.sh
	@echo ""
	@echo "Running workflow tests..."
	@bash tests/test-workflows.sh
	@echo ""
	@echo "Running release tests..."
	@bash tests/test-release.sh

## eval - run the live evals, which call Claude and cost money
eval:
	@scripts/eval.sh

## clean - nothing to clean for a plugin
clean:
	@echo "Nothing to clean for a Claude plugin."

## install - register marketplace and install plugin via Claude CLI
install:
	echo "Installing ywflow-dev@yanctab-marketplace..."; \
	claude plugin install ywflow-dev@yanctab-marketplace; \
	echo "Disable official ywflow@yanctab-marketplace..."; \
	claude plugin disable ywflow@yanctab-marketplace; \
	echo ""; \
	echo "✓ Dev plugin installed successfully!"; \
	echo "Try running a skill: /ywflow:execute"; \
	echo ""; \
	echo "To install the official release instead, run:"; \
	echo "  claude plugin install ywflow@yanctab-marketplace"
	echo "  claude plugin disable ywflow-dev@yanctab-marketplace"

## setup - install tools required to work on this plugin
setup:
	@command -v jq    >/dev/null 2>&1 || sudo apt-get install -y jq
	@command -v rsync >/dev/null 2>&1 || sudo apt-get install -y rsync
	@command -v claude >/dev/null 2>&1 || curl -fsSL https://code.claude.com/install.sh | sh
	@command -v gh    >/dev/null 2>&1 || sudo apt-get install -y gh
	@echo ""
	@echo "Install the skill-creator plugin in Claude Code (required for development):"
	@echo "  /plugin marketplace add claude-plugins-official/skill-creator"
	@echo "  /plugin install skill-creator@skill-creator"

## release - open a pull request with the new version (interactive)
release:
	@scripts/release.sh

## release-tag - after its merge: tag main, which starts the release (VERSION=X.Y.Z)
# VERSION counts only from the command line: the one above is the checkout's
release-tag:
	@scripts/release-tag.sh "$(if $(filter command line,$(origin VERSION)),$(VERSION))"

## package - no packaging step for Claude plugins
package:
	@echo "Claude plugins are distributed via GitHub — no packaging step needed."

## docs - no doc generation step for Claude plugins
docs:
	@echo "Document your plugin in README.md and the individual command/skill files."

# ── Project-specific targets ──────────────────────────────────────────────────
# Add targets below that are unique to this project. They will appear in
# `make help` automatically if you use the `## target - description` convention.
