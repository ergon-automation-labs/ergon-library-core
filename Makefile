SCRIPTS_DIRECTORY ?= $(abspath $(CURDIR)/../scripts)

.PHONY: test-handlers test-stores test-nats test-integration test-full setup help deps test dialyzer coverage check format clean setup-hooks logs push-and-publish compile

## Show this help message

## Initial setup
##@ Available commands
setup: init deps setup-hooks ## Set up project (deps.get + install git hooks)
	@echo "Setup complete. Run 'make check' to verify everything works."

## Install git hooks

## Initialize git repository (idempotent)
init:
	@if [ ! -d .git ]; then \
		git init; \
		echo "Git repository initialized."; \
	else \
		echo "Git repository already exists."; \
	fi

## Install dependencies
deps:
	mix deps.get

_compile-impl:
	$(MIX) compile

## Run all tests

test: ## Run all tests
	mix test

test-handlers:
	MIX_ENV=test mix test --only handlers --trace

test-stores:
	MIX_ENV=test mix test --only stores --trace

test-nats:
	MIX_ENV=test mix test --only nats --trace

test-integration:
	mix test --include integration --trace

test-full:
	mix test --include integration --include nats_live --trace

## Run static analysis
dialyzer: deps ## Run static analysis
	mix dialyzer

## Run tests with coverage reporting
coverage: ## Run tests with coverage
	mix coveralls --umbrella

## Run all checks
check: test credo dialyzer ## Run all checks (test, credo, dialyzer)
	@echo "All checks passed!"

## Format Elixir code
format: ## Format Elixir code
	mix format

## Clean build artifacts
clean: ## Clean build artifacts
	mix clean
	rm -rf _build cover doc


push-and-publish: git-push
	@$(MAKE) publish-release

logs: ## Tail bot_army_core log with grc (brew install grc; make -C .. install-grc)
	@$(SCRIPTS_DIRECTORY)/tail_bot_log.sh

# Shared targets (push, credo, pre-push-cleanup, bump-version, git-push).
# Defined once in bot_army_infra so they cannot drift per repo.
BOT_ARMY_COMMON_MK := $(abspath $(CURDIR)/../bot_army_infra/make/common.mk)
ifeq ($(wildcard $(BOT_ARMY_COMMON_MK)),)
$(warning bot_army_infra not found at $(BOT_ARMY_COMMON_MK) - shared targets unavailable)
else
include $(BOT_ARMY_COMMON_MK)
endif
HELP_TITLE := BotArmyCore - Elixir Library
