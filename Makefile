# Heredoc Project Automation
#░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░
.SHELL := bash
# .SHELLFLAGS := -euo pipefail -c
MAKEFLAGS += --warn-undefined-variables
.DEFAULT_GOAL := help

THIS_MAKEFILE := $(abspath $(firstword $(MAKEFILE_LIST)))
SRC_ROOT := $(shell dirname ${THIS_MAKEFILE})
docs.root=docs

export CMK_LOG_IMPORTS?=0
export MKDOCS_LISTEN_PORT=8004
.PHONY: build docs docs/includes README.md

include .cmk/compose.mk
$(call mk.import.plugins, actions.mk docs.mk pdoc.mk py.mk)
# include heredoc.mk

__main__: help.local

clean: flux.stage/clean py.clean docker.pymcmas.clean
	@# Project Clean {`py.clean docker.pymcmas.clean`}

build: flux.stage/build docs
	@# Project build

init: flux.stage/init mk.stat docker.stat docs.init
	@# Project init.

docs: flux.stage/docs \
	docs.init \
	README.md docs.jinja \
	docs.pynchon.dispatch/.docs.build

# docs/includes:
# 	set -x \
# 	&& echo generate index here

.docs.build:
	$(call log.target, building)
	set -x && (mkdocs build --clean --verbose && tree site) \
	; find site docs | xargs chmod o+rw; ls site/index.html

validate lint:; echo niy

serve: docs.serve

README.md:; ${docs.render.mirror}

docs.pages.meta: docs.pages.metadata
docs.pages.drafts:
	@# JSON output: like `docs.pages.metadata` but returns drafts only
	${docs.pages.metadata} | ${jq} 'to_entries | map(select((.key | contains("draft")) or .value.draft == true)) | from_entries'
docs.pages.pub:
	@# JSON output: like `docs.pages.metadata` but returns non-drafts only
	${docs.pages.metadata} | ${jq} 'to_entries | map(select((.key | contains("draft") | not) and ((.value.draft // false) | not) or ((.value.active // false) ))) | from_entries'

mkdocs.set.%:; $(call log.target.part1,setting ${*});$(call log.target.part2,$${${*}:-dev}); echo "${*}: $${${*}:-dev}" >> ${mkdocs.config}

# site_env=prod make mkdocs.set.site_env docs