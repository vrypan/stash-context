# `stash-context`

An agent-agnostic skill, helper scripts, and terminal UI for parking exploratory conversations into [`stash`](https://github.com/vrypan/stash)—so you can rewind or compact your active chat without losing the work—and optionally auto-stashing raw transcripts before compaction.

Everything is stored in a dedicated shared agent store (`~/.local/share/stash-agents`, overridable via `STASH_AGENTS_DIR`) so agent entries stay out of your personal `~/.stash` while remaining shared across all agents you use (Claude Code, Gemini CLI, Codex, Antigravity, etc.).

## Prerequisites

- [`stash`](https://github.com/vrypan/stash) on your `PATH`
- `jq` *(optional; lets `stash-transcript` render JSONL session logs into readable markdown instead of storing raw JSONL)*
- Zig 0.17.0+ *(only if building `stash-context-tui` from source)*

## Install

### Homebrew (recommended)

Installs `stash-context-tui`, `stash-ctx`, `stash-transcript`, `stash`, and `jq`, plus `SKILL.md` and `INSTALL.md` under `$(brew --prefix)/share/stash-context/`:

```bash
brew install vrypan/tap/stash-context
```

Then wire the skill (and optional pre-compaction hook) into your coding agent by pasting:

> Read `$(brew --prefix)/share/stash-context/INSTALL.md` and install `stash-context` for this harness.

### Pre-built binaries

Download from [GitHub Releases](https://github.com/vrypan/stash-context/releases).

### Skill & scripts only (via your agent)

Instead of a harness-specific install script, let your agent install it using [INSTALL.md](INSTALL.md). Paste this into any coding agent:

> Read `https://raw.githubusercontent.com/vrypan/stash-context/main/INSTALL.md` and install `stash-context` for this harness.

*(If you have a local clone of this repo, you can point your agent at `INSTALL.md` instead.)*

The agent will install the `stash-ctx` wrapper on `PATH`, place `SKILL.md` in its native skills directory, optionally install `stash-transcript` and wire a pre-compaction hook if supported, and run an isolated smoke test.

### From source (requires Zig 0.17.0+)

```bash
zig build -Doptimize=ReleaseSmall
# or install stash-context-tui, stash-ctx, and stash-transcript to /usr/local/bin:
make install
```

## Usage

### Park a tangent before rewinding or compacting

When an exploration reaches a dead end or you want to save it for later, tell your agent:

- *"Stash this part of the conversation."*
- *"Park this exploration for later."*

The agent distills the tangent (question, key findings with file/line refs, outcome, next steps) into a write-once snapshot and replies with its short ID (e.g. `wve1pgsd`). You can then:
- **Rewind** past the tangent (reclaims context while keeping your prompt cache hot), or
- Run **`/compact`** keeping only the stash ID as a pointer.

### Recall later (in any session or agent)

- *"Check what we stashed about in-place mutations."*
- *"Pull up stash `wve1pgsd`."*

### Browse interactively with `stash-context-tui`

```bash
stash-context-tui
```

### Inspect or prune from your terminal

```bash
# List parked context for a project
stash-ctx ls --pocket my-repo -a kind=context --format '%i  %dh  %a{status}  %a{name}  %p\n'

# Search across all projects
stash-ctx grep -i "timeout" -a kind=context

# Read an entry
stash-ctx cat <id>

# Prune older auto-saved transcripts
stash-ctx rm -a kind=transcript --before @20
```

## Storage conventions

| Mechanism | Purpose | Values |
| --- | --- | --- |
| `STASH_AGENTS_DIR` | Shared store for all agents | `~/.local/share/stash-agents` (default) |
| `pocket` | Project scope | `<git-repo-name>` or `global` |
| `kind` | Entry type | `context` (distilled), `transcript` (pre-compact log) |
| `name` | Stable slug (for `context`) | e.g. `in-place-mutations` |
| `status` | Lifecycle (for `context`) | `parked`, `abandoned`, `reference` |
| `agent` | Provenance | e.g. `claude`, `gemini`, `codex` |

## Files

- [stash-ctx](stash-ctx) — thin `stash` wrapper pinned to `STASH_AGENTS_DIR` (keeps commands clean and auto-approvable without touching `~/.stash`)
- [SKILL.md](SKILL.md) — skill instructions loaded by the agent
- [INSTALL.md](INSTALL.md) — setup prompt for agents to install `stash-ctx`, the skill, and optional hook
- [stash-transcript](stash-transcript) — standalone CLI and pre-compaction hook helper for stashing session transcripts
- [src/main.zig](src/main.zig) — `stash-context-tui` interactive terminal browser (built with `stash` and `zooi`)
