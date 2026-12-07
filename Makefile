# SPDX-FileCopyrightText: Copyright (c) 2026, Jared W. Cook
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Standard CI interface (every repository): `make CI=1 install`, then `make CI=1 test`.
# The checks cover what this repository contains: Docker Compose stacks, their shell helpers and the Dockerfile.

VENV := .venv
COMPOSE := $(sort $(wildcard */guacamole/docker-compose.yml))
SCRIPTS := $(sort $(shell find . -path ./$(VENV) -prune -o -name '*.sh' -print))
DOCKERFILES := $(sort $(shell find . -path ./$(VENV) -prune -o -path '*/Dockerfiles/*' -type f -print))

.PHONY: help install test

help: ## Show available targets.
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  %-10s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Install the test tools into .venv (pinned in requirements-test.txt).
	python3 -m venv $(VENV)
	$(VENV)/bin/pip install --quiet --requirement requirements-test.txt

test: ## Validate the compose stacks, shell scripts and Dockerfile.
	$(VENV)/bin/yamllint --config-data relaxed --no-warnings $(COMPOSE)
	$(VENV)/bin/python tests/check_compose.py $(COMPOSE)
	for script in $(SCRIPTS); do bash -n "$$script" || exit 1; done
	hadolint --failure-threshold error $(DOCKERFILES)
