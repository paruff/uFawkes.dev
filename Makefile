# Site commands use Homebrew's Ruby if it is installed (Apple silicon, then
# Intel), or else the bundler on PATH. If neither can run the bundler version
# pinned in Gemfile.lock, they use the ruby:3.3 image, the Ruby version CI uses.
BREW_RUBY := $(firstword $(wildcard /opt/homebrew/opt/ruby/bin /usr/local/opt/ruby/bin))
RUBY_PATH := $(if $(BREW_RUBY),$(BREW_RUBY):)$$PATH
ifeq ($(shell PATH="$(RUBY_PATH)" bundle --version >/dev/null 2>&1 && echo ok),ok)
JEKYLL = export PATH="$(RUBY_PATH)"; { bundle check >/dev/null || bundle install; } && bundle exec jekyll
else
JEKYLL = docker run --rm $(DOCKER_ARGS) -v "$(CURDIR)":/site -v ufawkes-dev-gems:/usr/local/bundle -w /site ruby:3.3 \
	bash -c 'bundle install --quiet && exec bundle exec jekyll "$$@"' jekyll
serve: DOCKER_ARGS = -p 127.0.0.1:4000:4000 -p 127.0.0.1:35729:35729
serve: SERVE_ARGS = --host 0.0.0.0
endif

build:
	$(JEKYLL) build

serve:
	$(JEKYLL) serve --livereload $(SERVE_ARGS)

# GitOps targets
pre-commit-setup: ## Install pre-commit hooks
	@pip install pre-commit
	@pre-commit install
	@echo "✅ Pre-commit hooks installed"

pre-commit-run: ## Run all pre-commit hooks
	@pre-commit run --all-files

validate: pre-commit-run ## Validate all files (alias for pre-commit-run)

clean: ## Remove Jekyll build output, agent tooling caches, and generated reports
	rm -rf _site/ .jekyll-cache/
	rm -rf .opencode/node_modules/
	rm -rf graphify-out/
	rm -rf .agents/logs/
	find . -name '*.pyc' -delete
	rm -f ci-diagnosis.md ci-fix-report.md
	@echo "Cleaned Jekyll build output and agent tooling artifacts"

# Suite status dashboard (docs/ai-sdlc/suite-status/)
# status/ is a directory too: without .PHONY, make sees the target as up to date.
.PHONY: build serve pre-commit-setup pre-commit-run validate clean status status-check-drift live-checks design-check ci-determinism-audit shift-left-audit doctor suite-integration-test

status: ## Run the suite acceptance checks and write _data/suite_status.json (token needs read:project)
	@GH_TOKEN="$${GH_TOKEN:-$$(gh auth token 2>/dev/null)}" bash scripts/suite-status.sh

status-check-drift: ## Fail if suite-release/spec.md and acceptance.yml disagree
	@bash scripts/check-status-drift.sh

live-checks: ## Latest run of every scheduled workflow in the suite (ARGS for flags)
	@bash scripts/live-checks.sh $(ARGS)

# Design tokens (DESIGN.md, design/tokens.json)
design-check: ## Fail if a design token pair is below its contrast floor
	@bash scripts/check-design-tokens.sh

# CI determinism (docs/ai-sdlc/ci-pipeline/)
ci-determinism-audit: ## Matrix of CI determinism checks x suite repo
	@bash scripts/ci-determinism-audit.sh

# Shift left (docs/ai-sdlc/shift-left/)
shift-left-audit: ## Matrix of shift-left checks x suite repo (add --time via ARGS=--time)
	@bash scripts/shift-left-audit.sh $(ARGS)

doctor: ## Are this clone's checks actually running? (hooks installed, tools, stamps)
	@bash scripts/shift-left.sh doctor

suite-integration-test: ## Cross-repo DORA + Dojo grading harness, offline in Docker (ARGS=pytest flags, RUNS=n repeats)
	@bash tests/suite-integration/run.sh $(ARGS)
