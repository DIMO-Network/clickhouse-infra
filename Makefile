.PHONY: clean run build install dep test lint format docker
# Set the bin path
PATHINSTBIN = $(abspath ./bin)
export PATH := $(PATHINSTBIN):$(PATH)

BIN_NAME					?= migration
DEFAULT_INSTALL_DIR			:= $(go env GOPATH)/bin
DEFAULT_ARCH				:= $(shell go env GOARCH)
DEFAULT_GOOS				:= $(shell go env GOOS)
ARCH						?= $(DEFAULT_ARCH)
GOOS						?= $(DEFAULT_GOOS)
INSTALL_DIR					?= $(DEFAULT_INSTALL_DIR)
.DEFAULT_GOAL 				:= run


VERSION   := $(shell git describe --tags || echo "v0.0.0")
VER_CUT   := $(shell echo $(VERSION) | cut -c2-)

# Dependency versions
GOLANGCI_VERSION   = v2.16.0

help:
	@echo "\nSpecify a subcommand:\n"
	@grep -hE '^[0-9a-zA-Z_-]+:.*?## .*$$' ${MAKEFILE_LIST} | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[0;36m%-20s\033[m %s\n", $$1, $$2}'
	@echo ""


all: clean target

clean: ## Clean the project binaries
	@rm -rf $(PATHINSTBIN)
	
tidy:  ## tidy the go modules
	@go mod tidy

test: ## Run the all tests
	@go test ./...

lint: ## Run the linter
	@golangci-lint run --timeout 5m

tools-golangci-lint: ## Install golangci-lint (pinned release, checksum-verified)
	@mkdir -p $(PATHINSTBIN)
	@set -e; V=$(GOLANGCI_VERSION:v%=%); F=golangci-lint-$$V-$$(go env GOOS)-$$(go env GOARCH); T=$$(mktemp -d); \
	U=https://github.com/golangci/golangci-lint/releases/download/v$$V; \
	curl -sSfL -o $$T/$$F.tar.gz $$U/$$F.tar.gz; \
	curl -sSfL -o $$T/sums.txt $$U/golangci-lint-$$V-checksums.txt; \
	cd $$T && grep " $$F.tar.gz$$" sums.txt | (sha256sum -c - 2>/dev/null || shasum -a 256 -c -); \
	tar -xzf $$T/$$F.tar.gz -C $$T && mv $$T/$$F/golangci-lint $(PATHINSTBIN)/golangci-lint && rm -rf $$T

tools: tools-golangci-lint  ## Install all tools