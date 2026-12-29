# Personal website (Jaspr, static pre-rendering). Run `make help`.
JASPR = dart pub global run jaspr_cli:jaspr
DOMAIN = https://renes.dev

.PHONY: help setup dev build analyze check clean deploy-only deploy open

help:
	@echo "make setup        Install dependencies and the Jaspr CLI"
	@echo "make dev          Dev server with hot reload"
	@echo "make build        Static build into build/jaspr (pages, sitemap, llms.txt)"
	@echo "make analyze      Static analysis"
	@echo "make check        Analysis + ES/EN content parity"
	@echo "make deploy-only  Deploy build/jaspr to Firebase Hosting (run make build first)"
	@echo "make deploy       Clean + build + deploy"
	@echo "make open         Open the live site"

setup:
	dart pub global activate jaspr_cli
	dart pub get

dev:
	$(JASPR) serve

build:
	$(JASPR) build --sitemap-domain $(DOMAIN)
	dart run tool/postbuild.dart

analyze:
	dart analyze lib

check: analyze
	dart run tool/check_content.dart

clean:
	rm -rf build .dart_tool

deploy-only:
	@test -f build/jaspr/index.html || (echo "Run 'make build' first" && exit 1)
	firebase deploy --only hosting

deploy: clean check build deploy-only

open:
	open $(DOMAIN)
