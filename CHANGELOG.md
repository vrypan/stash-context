# Changelog

All notable changes to `stash-context` are documented in this file.

## 0.1.0

- Initial standalone release extracted from `vrypan/stash`.
- `stash-context-tui`: interactive terminal UI (built against `vrypan/stash`
  `v0.13.0` and `vrypan/zooi` `v0.4.1`) for browsing, filtering, searching,
  reading, updating status, and deleting entries in `STASH_AGENTS_DIR`.
- `stash-ctx`: shell wrapper pinning `STASH_DIR` to `STASH_AGENTS_DIR`
  (default `~/.local/share/stash-agents`).
- `stash-transcript`: standalone CLI and pre-compaction hook helper for
  rendering and stashing session transcripts.
- `SKILL.md` and `INSTALL.md`: agent-agnostic skill and setup instructions.
