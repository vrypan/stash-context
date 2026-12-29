ZIG     := zig
PREFIX  ?= /usr/local

.PHONY: build release check test clean install size help

## build       Build stash-context-tui (debug)
build:
	$(ZIG) build

## release     Build stash-context-tui optimized for size
release:
	$(ZIG) build -Doptimize=ReleaseSmall

## check       Type-check by building stash-context-tui
check:
	$(ZIG) build

## test        Run unit tests
test:
	$(ZIG) build test

## clean       Remove Zig build artifacts
clean:
	rm -rf zig-out .zig-cache zig-pkg

## install     Install stash-context-tui, stash-ctx, and stash-transcript to PREFIX/bin
install: release
	install -d "$(PREFIX)/bin"
	install -m 755 zig-out/bin/stash-context-tui "$(PREFIX)/bin/stash-context-tui"
	install -m 755 stash-ctx "$(PREFIX)/bin/stash-ctx"
	install -m 755 stash-transcript "$(PREFIX)/bin/stash-transcript"

## size        Show release binary size
size: release
	ls -lh zig-out/bin/stash-context-tui

## help        Show this help
help:
	@grep -E '^##' Makefile | sed 's/^## //'
