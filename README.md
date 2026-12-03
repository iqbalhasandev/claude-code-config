# Claude Code — Global Configuration

A complete, reproducible snapshot of my global (user-scope) Claude Code setup: settings, status line,
plugins, MCP servers, skills and global rules.

Point Claude Code at this repository on a fresh machine and it can configure itself without manual
clicking. Everything here is user-scope — it applies to every project on the machine, not just one repo.

**Snapshot taken:** 2026-09-21 on macOS (Darwin 27.0.0), zsh, Claude Code 2.1.278 ·
**Last full refresh:** 2026-12-03 on macOS, Claude Code 2.1.335, Node 26.13.0 ·
**Windows support added:** 2026-10-10 on Windows 11 (Git Bash), Claude Code 2.1.292

**Supported platforms:** macOS and Windows 11. Both use the same `settings.json`, rules, skills and
`install.sh`. The installer detects the platform and handles the differences. See the
[Platform guide](#platform-guide) for step-by-step setup on each one.

---

## Quick start

### Option A — let Claude Code do it

Open Claude Code on the new machine and paste:

> Clone `https://github.com/iqbalhasandev/claude-code-config` and set up Claude Code from it, following
> its CLAUDE.md fresh setup procedure.

Claude asks for your name, emails and GitHub accounts (nothing personal is stored in this repository),
asks whether you want the caveman proxy layer and a Context7 key, then runs `install.sh`.

On a machine that is already set up, use [Keeping machines in sync](#keeping-machines-in-sync) instead.

### Option B — run the installer yourself

macOS (Terminal):

```bash
git clone https://github.com/iqbalhasandev/claude-code-config.git
cd claude-code-config
export CONTEXT7_API_KEY="ctx7sk-..."   # optional; skip and Context7 runs on the free tier
./install.sh
```

Windows (Git Bash, not PowerShell or CMD):

```bash
git clone https://github.com/iqbalhasandev/claude-code-config.git
cd claude-code-config
export CONTEXT7_API_KEY="ctx7sk-..."   # optional; skip and Context7 runs on the free tier
./install.sh
```

The installer is idempotent. It backs up any existing `~/.claude/settings.json` and
`~/.claude/statusline-command.sh` to `*.bak.<timestamp>` before overwriting.

### After the installer

The installer also asks once for your name, emails, GitHub accounts and work organisation (for
`rules/git-identity.md`, see [Identity placeholders](#identity-placeholders)) and runs `caveman setup` (see
[section 7](#7-always-on-modes--caveman-and-ponytail)).

Three things need a human, on both platforms:

1. `claude` → `/login` — authenticate the Claude account.
2. `npx ctx7@latest login` — or set `CONTEXT7_API_KEY`, for higher Context7 doc-fetch limits.
3. `claude` → `/design-login` — only if the `claude-design` MCP server is wanted.

---

## Platform guide

### Differences at a glance

| | macOS | Windows 11 |
| --- | --- | --- |
| Shell for `install.sh` and the status line | zsh / bash, built in | Git Bash, from Git for Windows |
| Install Claude Code | `curl -fsSL https://claude.ai/install.sh \| bash` | `irm https://claude.ai/install.ps1 \| iex` in PowerShell |
| Package manager for tools | Homebrew | winget |
| `~/.claude` | `/Users/<you>/.claude` | `C:\Users\<you>\.claude` (`~/.claude` in Git Bash) |
| `date` used by the status line | BSD | GNU — the script handles both |
| Caveman skills | `caveman` plugin, plus `~/.agents/skills` symlinks | `caveman` plugin only; the installer skips the symlinks |
| `markitdown` MCP server | installed with `uv` | optional; added only when `markitdown-mcp` is installed |
| Line endings | LF | LF for `*.sh`, enforced by `.gitattributes` |

### macOS setup

1. Install Claude Code natively (not via npm), so `autoUpdates: false` behaves as intended:

   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   ```

2. Install the tools:

   ```bash
   brew install node jq gh
   curl -LsSf https://astral.sh/uv/install.sh | sh
   uv tool install markitdown-mcp
   ```

3. Clone the repository and run `./install.sh` (see [Quick start](#option-b--run-the-installer-yourself)).
4. Do the three [after-installer steps](#after-the-installer).

Versions on the macOS source machine:

| Tool | Version | Needed for |
| --- | --- | --- |
| Claude Code | 2.1.278, native install | everything |
| Node.js | 24.18.1 | `npx`-launched MCP servers, `ctx7` CLI |
| npm | 11.16.0 | same |
| `jq` | 1.7.1 | status line (parses the JSON Claude Code pipes in) |
| `awk`, `date` | system BSD versions | status line gauges and reset timestamps |
| `uv` / `uvx` | installed at `~/.local/bin` | `markitdown-mcp` |
| Python | 3.9+ | `markitdown-mcp` |
| `gh` | any recent | optional, for GitHub work |

macOS needs no settings beyond the shared `settings.json`.

### Windows setup

1. Install Git for Windows. It provides Git Bash, which Claude Code's Bash tool, the status line and
   `install.sh` all need:

   ```powershell
   winget install -e --id Git.Git
   ```

2. Install Claude Code natively from PowerShell (no Administrator needed):

   ```powershell
   irm https://claude.ai/install.ps1 | iex
   ```

3. Install the tools:

   ```powershell
   winget install -e --id OpenJS.NodeJS.LTS
   winget install -e --id jqlang.jq
   winget install -e --id GitHub.cli
   ```

   Optional, only if the `markitdown` MCP server is wanted:

   ```powershell
   winget install -e --id astral-sh.uv
   uv tool install markitdown-mcp
   ```

4. Close and reopen the terminal so the new tools are on `PATH`.
5. Open **Git Bash**, clone the repository and run `./install.sh` (see
   [Quick start](#option-b--run-the-installer-yourself)). From PowerShell, run it through Git Bash
   instead:

   ```powershell
   & "C:\Program Files\Git\bin\bash.exe" ./install.sh
   ```

6. Do the three [after-installer steps](#after-the-installer).

Versions on the Windows source machine:

| Tool | Version | Needed for |
| --- | --- | --- |
| Claude Code | 2.1.292, native install | everything |
| Git for Windows (Git Bash) | bash 5.3 | Bash tool, status line, `install.sh` |
| Node.js | 26.9.0 | `npx`-launched MCP servers, `ctx7` CLI |
| npm | 11.19.1 | same |
| `jq` | 1.8.2 | status line |
| `awk`, `date` | GNU, bundled with Git Bash | status line gauges and reset timestamps |
| `gh` | 2.101.0 | optional, for GitHub work |

#### Windows-only settings

The shared `settings.json` works on Windows unchanged. Add these to `~/.claude/settings.json` only on a
Windows machine that needs them. `sync.sh` keeps `CLAUDE_CODE_GIT_BASH_PATH` and `MCP_TIMEOUT` on the machine: `publish`
never sends them to the repository, and `import` leaves them in place.

- **Claude Code cannot find Git Bash.** Point it at `bash.exe` inside the existing `env` block:

  ```json
  "env": {
    "CLAUDE_CODE_SUBAGENT_MODEL": "sonnet",
    "CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"
  }
  ```

- **MCP servers time out while connecting.** Slow servers such as `windows-mcp` need longer than the
  default. Add `"MCP_TIMEOUT": "60000"` (milliseconds) to the same `env` block.

- **`swift-lsp` is not useful without a Swift toolchain.** It is harmless, but it can be turned off by
  setting `"swift-lsp@claude-plugins-official": false` in `enabledPlugins`.

#### Windows troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `$'\r': command not found` or `set: pipefail\r: invalid option name` when running `install.sh` | The script was checked out with CRLF line endings | Fresh clones are protected by `.gitattributes`. For an old clone: `sed -i 's/\r$//' install.sh sync.sh statusline-command.sh` |
| Status line is empty | `jq` is missing or not on `PATH` in Git Bash | `winget install -e --id jqlang.jq`, then reopen the terminal |
| `npx`-based MCP server does not start | Native Windows cannot always launch `npx` directly | Re-add it through `cmd`: `claude mcp add --scope user playwright -- cmd /c npx -y @playwright/mcp@latest` |
| `claude: command not found` in Git Bash | `PATH` not refreshed after install | Reopen Git Bash, or run `claude` from PowerShell once |

---

## Keeping machines in sync

Every machine — macOS, Windows or Linux — uses one shared copy of the config below. [`sync.sh`](sync.sh)
moves it between `~/.claude` and this repository. Branches and pull requests move it between machines.
Nothing is ever pushed straight to `main`.

### What is shared and what is not

| Shared on every machine (synced) | Stays on each machine (never synced) |
| --- | --- |
| `settings.json`, except machine-only keys | `hooks`, the caveman proxy env keys, `env.CLAUDE_CODE_GIT_BASH_PATH`, `env.MCP_TIMEOUT` (see `MACHINE_ONLY_ENV` and `MACHINE_ONLY_KEYS` in `sync.sh`) |
| `statusline-command.sh` | `~/.claude.json` — MCP servers, account, OAuth |
| `global/CLAUDE.md` → `~/.claude/CLAUDE.md` | `~/.claude/identity.env` — emails behind the rule placeholders |
| `rules/*.md`, with emails as placeholders | memories, sessions, history, caches |
| `skills/<name>/` — real directories only, not `synced/`, not symlinks | plugin and MCP installs — `install.sh` handles those |
| `agent-skills.txt` — the symlinked `~/.agents/skills` packages | |

### Commands

Run from the repository root: Terminal on macOS, Git Bash on Windows. All commands need `jq`; `publish`
also needs `gh` logged in (`gh auth login`).

| Command | What it does |
| --- | --- |
| `./sync.sh status` | Lists every shared item as `same`, `differs`, `machine-only` or `repo-only`. Changes nothing. |
| `./sync.sh publish` | Creates branch `sync/<platform>-<timestamp>` from `origin/main`, exports this machine's config, commits, pushes and opens a PR. Deletes the branch again if nothing changed. |
| `./sync.sh import` | Copies the repo config into `~/.claude`. Backs up `settings.json`, `statusline-command.sh` and changed rules to `*.bak.<timestamp>` first. Keeps machine-only keys. |
| `./sync.sh export` | Copies `~/.claude` into the repo working tree only — no branch, commit or PR. |
| `--prune` | With `publish` or `export`: also deletes repo rules and skills that are missing on this machine. Without it they are kept. |

### This machine has new rules, settings or skills — publish them

Use this after adding a rule, changing `settings.json` or editing a local skill on any machine:

```bash
cd claude-code-config
git switch main && git pull
./sync.sh status        # check what differs before publishing
./sync.sh publish       # new branch + commit + push + PR; prints the PR link
```

Then review and merge the PR on GitHub.

`publish` stops without changing anything when:

- the repository has uncommitted changes — commit or stash them first;
- `settings.json` has an `env` key that looks like a secret (`KEY`, `TOKEN`, `SECRET`, `PASSWORD`,
  `CREDENTIAL`). This repository is public. Move the secret out of `settings.json`, or add the key to
  `MACHINE_ONLY_ENV` in `sync.sh` if it must stay local.

The same steps by hand:

```bash
git switch main && git pull
git switch -c sync/<platform>-<date>
./sync.sh export
git diff                                    # review every change
git add -A && git commit -m "Sync global config from <platform>"
git push -u origin HEAD
gh pr create --base main --fill
```

### Another machine published — import its changes

After a sync PR is merged, on every other machine:

```bash
cd claude-code-config
git switch main && git pull
./sync.sh import
```

Restart Claude Code so it reloads settings and rules. `import` never deletes a rule that exists only on
this machine; it warns instead, so that rule can be published or removed on purpose.

### New plugins or MCP servers

These are not file-synced. When adding or removing one:

1. Run `./sync.sh publish` as usual — this records the `enabledPlugins` and `extraKnownMarketplaces`
   change in `settings.json`. `install.sh` reads plugins from there, so nothing else is needed for them.
2. For an MCP server, add an `add_mcp` line to `install.sh` on the same `sync/...` branch. Update
   sections [3](#3-plugins) or [4](#4-mcp-servers) of this README either way. Commit and push; the open
   PR updates.
3. After merge, other machines run `git pull && ./install.sh`. It is idempotent.

### Reading `status` and fixing differences

| Label | Meaning | Usual fix |
| --- | --- | --- |
| `same` | Identical on both sides | Nothing |
| `differs` | Both sides have it, contents differ | Publish if this machine's copy is newer; import if the repo's copy is newer. Unsure which is newer: compare with `git diff --no-index` and merge by hand |
| `machine-only` | Only in `~/.claude` | Publish to share it, or delete it locally if another machine removed it on purpose |
| `repo-only` | Only in the repository | Import to get it, or `publish --prune` to delete it from the repository |

Before changing global config on a machine, start with `git pull && ./sync.sh import`. Then every
machine edits the latest version, and two sync PRs rarely conflict.

### Letting Claude Code do the sync

Open Claude Code in this repository and say **"sync my global config"**. [`CLAUDE.md`](CLAUDE.md) gives
Claude the exact procedure. Whenever a step is unclear — which side of a `differs` item is newer, a
deletion, a secret-looking key, a conflict — Claude must stop and ask with its question tool: four
options, recommended option first and marked **(Recommended)**.

---

## 1. Global settings — `~/.claude/settings.json`

The full file lives in [`settings.json`](settings.json). What each key does:

### Model and reasoning

```json
"model": "opus",
"effortLevel": "high",
"modelSettings": {
  "claude-opus-5": { "effortLevel": "xhigh" },
  "claude-opus-5-5": { "effortLevel": "medium" },
  "claude-sonnet-5-5": { "effortLevel": "medium" }
},
"switchModelsOnFlag": true
```

Default model is Opus with the standard context window. Baseline reasoning effort is `high`; Opus 5
runs at `xhigh`, Opus 5.5 and Sonnet 5.5 at `medium`. The per-model blocks override the global `effortLevel`, so
changing `effortLevel` alone will not affect those sessions. `switchModelsOnFlag` is on as set by
`/config`.

### Subagent model

```json
"env": {
  "CLAUDE_CODE_SUBAGENT_MODEL": "sonnet",
  "CLAUDE_CODE_DISABLE_BG_SHELL_PRESSURE_REAP": "1",
  "ENABLE_TOOL_SEARCH": "true"
}
```

`ENABLE_TOOL_SEARCH` defers MCP tool schemas until a tool is searched for, which keeps the many plugin
MCP servers from filling the context. `CLAUDE_CODE_DISABLE_BG_SHELL_PRESSURE_REAP` stops long
background shells (dev servers, test runs) from being killed under memory pressure.

Subagents run on Sonnet unless a launch names a model explicitly. This pairs with
[`rules/subagent-models.md`](rules/subagent-models.md), which tells Claude when to override it with Opus.

### Appearance

```json
"theme": "dark-daltonized",
"editorMode": "normal",
"timeFormat": "12-hour"
```

Dark theme with a colour-blind-safe palette, normal (non-vim) prompt editing and 12-hour clock times. The same value is mirrored into `~/.claude.json` by the
app itself on first run — it does not need to be set there by hand.

### Status line

```json
"statusLine": { "type": "command", "command": "bash \"$HOME/.claude/statusline-command.sh\"" }
```

See [section 2](#2-status-line--the-gauge-bars).

### Voice input

```json
"voice": { "enabled": true, "mode": "hold" },
"voiceEnabled": true
```

Push-to-talk rather than toggle: hold the key to dictate, release to stop.

### Notifications

```json
"agentPushNotifEnabled": true
```

Lets agent sessions send push notifications.

### Permissions

```json
"permissions": { "defaultMode": "bypassPermissions" },
"skipDangerousModePermissionPrompt": true
```

Every session starts in bypass-permissions mode, so tool calls run without approval prompts, and the
confirmation dialog for entering that mode is suppressed. Both remove safety prompts — only keep them on
a machine where that trade-off is acceptable.

### Commit attribution

```json
"attribution": { "commit": "", "pr": "", "sessionUrl": false }
```

Empty strings disable the "Generated with Claude Code" trailer on commits and the equivalent line on
pull requests. `sessionUrl: false` also leaves the Claude Code session link out of that text.

### Workflow usage warning

```json
"skipWorkflowUsageWarning": true,
"workflowKeywordTriggerEnabled": false
```

Skips the usage warning shown before a multi-agent workflow starts, and stops prompt keywords from
starting a workflow on their own.

### Plugins and marketplaces

`enabledPlugins` and `extraKnownMarketplaces` are documented in [section 3](#3-plugins). They are the
single source for `install.sh`.

---

## 2. Status line — the gauge bars

[`statusline-command.sh`](statusline-command.sh) → installs to `~/.claude/statusline-command.sh`
(must be executable).

Claude Code pipes a JSON blob to the script on stdin on every render; the script prints one ANSI-coloured
line. Output looks like:

```
Opus 5 [xhigh] | $4.21 | ctx ▮▮▮▯▯▯▯▯ 34% | 5h ▮▮▯▯▯ 41% (18:30) | 7d ▮▯▯▯▯ 12% (Sep 28)
```

Segments, left to right, joined by a dim `|`:

| Segment | Source field | Notes |
| --- | --- | --- |
| Model name | `.model.display_name` | dim grey |
| `[effort]` | `.effort.level` | violet, only when present |
| Cost | `.cost.total_cost_usd` | session cost, 2 decimals |
| `ctx` gauge | `.context_window.used_percentage` | 8 cells |
| `5h` gauge | `.rate_limits.five_hour` | 5 cells, reset shown as `HH:MM` |
| `7d` gauge | `.rate_limits.seven_day` | 5 cells, reset shown as `Mon D` |

The gauges are the "highlight bars": `▮` filled, `▯` empty, and the colour is a threshold on the same
percentage — green (256-colour `71`) below 50%, amber (`178`) from 50% to 79%, red (`203`) at 80% and
above. A non-zero percentage always shows at least one filled cell, so a 1% usage never renders as an
empty bar. Rate-limit segments are skipped entirely when the API reports `-1` (unknown).

Hard dependencies: `jq` for parsing, `awk` for the number formatting and gauge loops, and `date` for the
reset timestamps. The script works on macOS, Linux and Windows (Git Bash):

- Reset timestamps try GNU `date -d @<epoch>` first, then fall back to BSD `date -r <epoch>`.
- The `jq` output is piped through `tr -d '\r'`, because the Windows `jq` build ends lines with CRLF. A
  trailing `\r` on the last field would otherwise break the `7d` reset timestamp.

---

## 3. Plugins

`install.sh` reads both lists straight from `settings.json` (`extraKnownMarketplaces` and
`enabledPlugins`), so adding a plugin on one machine and running `./sync.sh publish` is enough: the next
`./install.sh` on any machine installs it. No hard-coded list to keep in step.

Eight marketplaces:

| Marketplace | Source |
| --- | --- |
| `claude-plugins-official` | github: `anthropics/claude-plugins-official` |
| `caveman` | github: `JuliusBrussee/caveman` |
| `ponytail` | github: `DietrichGebert/ponytail` |
| `remotion` | github: `remotion-dev/claude-code-plugin` |
| `ui-ux-pro-max-skill` | github: `nextlevelbuilder/ui-ux-pro-max-skill` |
| `agricidaniel-claude-seo` | github: `AgriciDaniel/claude-seo` |
| `cloudflare` | github: `cloudflare/skills` |
| `hyperframes` | github: `heygen-com/hyperframes` |

Fifteen plugins, all at **user** scope, all enabled. Versions as of 2026-12-03 on macOS:

| Plugin | Version | What it adds | Why it is on |
| --- | --- | --- | --- |
| `superpowers` | 7.0.2 | Process skills: brainstorming, TDD, systematic debugging, writing and executing plans, subagent-driven development, code review, worktrees | The working method for every non-trivial task: brainstorm, spec, plan, build with subagents, review |
| `caveman` | git `a0109974` | Terse "caveman" output mode, `cavecrew` subagents, workflow skills, compression tools | Cuts output tokens on every reply. Always on, see [section 7](#7-always-on-modes--caveman-and-ponytail) |
| `ponytail` | 5.2.0 | "Lazy senior developer" mode: smallest complete change, audit, review and debt skills | Stops over-building. Always on, see [section 7](#7-always-on-modes--caveman-and-ponytail) |
| `frontend-design` | 1.1.1 | Visual design guidance for new or reshaped UI | Better first drafts of UI |
| `ui-ux-pro-max` | 2.15.0 | UI/UX knowledge base: styles, palettes, font pairings, UX rules, design-system, banner and slide skills | Reference for UI phases and design reviews |
| `context7` | git `e599fbce` | Context7 MCP server and doc-lookup skill | Current library docs instead of training data (see `rules/context7.md`) |
| `playwright` | git `e599fbce` | Playwright browser MCP server | Browser checks without asking (see `rules/browser-checks.md`) |
| `chrome-devtools-mcp` | 1.11.0 | Chrome DevTools MCP: performance traces, network, a11y, memory, cookies | Performance and front-end debugging |
| `playground` | git `e599fbce` | Single-file interactive HTML playgrounds | Mock new UI before building it |
| `claude-code-setup` | 1.0.0 | Automation recommender for hooks, subagents and skills | Setting up Claude Code in a new codebase |
| `swift-lsp` | 1.0.0 | Swift language server | Swift / macOS app work. Harmless elsewhere; turn off on Windows if wanted |
| `remotion` | 4.0.535 | Remotion video skills: create, render, captions, maps, studio | Tutorial videos rendered from React |
| `hyperframes` | 0.9.10 | HTML-to-video skills and CLI | Second video pipeline (launch films, explainers, captions) |
| `claude-seo` | 2.5.0 | SEO audits: technical, schema, content, local, GEO, sitemap and more, plus SEO subagents | Ranking work on public sites |
| `cloudflare` | 1.0.2 | Workers, Durable Objects, Wrangler, Turnstile, web-perf skills and the Cloudflare MCP | Cloudflare config and Workers code |

### Plugins synced from claude.ai

More plugins load from the Claude account after `/login`, under `~/.claude/plugins/synced/`:
`design`, `product-management`, `engineering` and `data`. They are not installed by `install.sh` and do
not appear in `enabledPlugins`. Some ship MCP connectors (Figma, Linear, Notion, Slack, Amplitude and
others) that stay unauthenticated until each one is connected.

---

## 4. MCP servers

Stored in `~/.claude.json` under `mcpServers`, not in `settings.json`. `install.sh` adds each one with
`claude mcp add --scope user` and skips any that already exist.

| Name | Transport | Endpoint / command | Auth | Why |
| --- | --- | --- | --- | --- |
| `context7` | http | `https://mcp.context7.com/mcp` | `CONTEXT7_API_KEY` header, optional | Library docs |
| `playwright` | stdio | `npx -y @playwright/mcp@latest` | none | Browser automation |
| `sequential-thinking` | stdio | `npx @modelcontextprotocol/server-sequential-thinking` | none | Step-by-step reasoning tool |
| `claude-design` | http | `https://api.anthropic.com/v1/design/mcp` | `/design-login` | Claude Design canvas |
| `rea` | stdio | `npx -y rea-agents@6.7.0 mcp` | none | Reverse engineering: binaries, bundles, APKs, web apps |
| `markitdown` | stdio | `~/.local/bin/markitdown-mcp` | none | Converts PDF, Office and HTML to Markdown. Optional, needs `uv tool install markitdown-mcp` |
| `caveman` | stdio | `~/.caveman/bin/caveman-mcp` | none | Recovers byte-exact output the caveman layer compressed. Added by `caveman setup` |

Not reproduced on purpose: work-only servers (company task tracker and HR API). Their URLs and
credentials stay off this public repository; add them by hand on a work machine.

The `context7`, `playwright`, `chrome-devtools-mcp` and `cloudflare` plugins ship their own MCP servers
too, so some tools appear twice (once user-scope, once as `plugin_<name>_<server>`). Harmless.

---

## 5. Global instructions — `~/.claude/CLAUDE.md` and `~/.claude/rules/`

Both load into every session in every project.

- [`global/CLAUDE.md`](global/CLAUDE.md) → `~/.claude/CLAUDE.md`. Only points at the `graphify` skill
  (`/graphify`). Not to be confused with this repo's own [`CLAUDE.md`](CLAUDE.md), which is the sync
  procedure Claude follows inside this repository.
- [`rules/`](rules/) → `~/.claude/rules/`. Each file is one standing rule:

| File | Effect |
| --- | --- |
| [`ask-questions.md`](rules/ask-questions.md) | Every question goes through the AskUserQuestion tool: 4 options, recommended first, one-line trade-off each |
| [`artifact-publish-permission.md`](rules/artifact-publish-permission.md) | Never publish or redeploy an Artifact without asking for that specific publish |
| [`brainstorming-no-ponytail.md`](rules/brainstorming-no-ponytail.md) | Ponytail's "smallest change" bias is off while brainstorming or designing; think wide, the user picks scope |
| [`browser-checks.md`](rules/browser-checks.md) | Full permission to verify UI in a real browser (Chrome extension, DevTools MCP, Playwright) without asking; no destructive actions |
| [`code-comments.md`](rules/code-comments.md) | Zero inline comments by default; rare exceptions only (invariant, prevented bug, spec reference) |
| [`context7.md`](rules/context7.md) | Use the `ctx7` CLI for any library, framework, SDK or CLI question; no silent fallback to training data |
| [`deploy-guides.md`](rules/deploy-guides.md) | A branch with deploy-time steps gets `docs/deployment/<branch>.md` before the PR |
| [`git-identity.md`](rules/git-identity.md) | Which GitHub account and commit email to use for personal work and for work projects. Emails are placeholders, see below |
| [`model-usage.md`](rules/model-usage.md) | Never run Fable models, never Opus at ultra or max effort, never ultracode runs without asking |
| [`pr-assignee.md`](rules/pr-assignee.md) | Every PR is assigned to the user and labelled from the repo's own labels |
| [`project-memory.md`](rules/project-memory.md) | Save, update and prune project memory automatically. See [section 8](#8-memory-guide) |
| [`subagent-models.md`](rules/subagent-models.md) | Sonnet builds, Opus reviews; every subagent gets a complete nine-part brief |
| [`test-runs.md`](rules/test-runs.md) | Targeted tests while working, full suite once at the end |
| [`token-optimization.md`](rules/token-optimization.md) | Search before reading, small review diffs, one review pass, short replies |

### Identity placeholders

This repository is public and meant to be reused, so it holds nobody's identity. Rules use
placeholders; the real values live only in `~/.claude/identity.env` on each machine:

```
GIT_NAME=Your Name
PERSONAL_EMAIL=you@example.com
PERSONAL_GH=your-github-user
WORK_ORG=Company
WORK_EMAIL=you@company.example
WORK_GH=your-work-github-user
```

Claude asks for them during setup (repo `CLAUDE.md`, fresh setup procedure), or `install.sh` asks in a
terminal; either way the file is written with mode 600. Leave the work keys out if you have no second
account: lines with an unfilled placeholder do not apply. `sync.sh import` fills the
placeholders in; `sync.sh export` and `publish` turn the values back into placeholders, and refuse to
export if any other email address is left in a rule, `global/CLAUDE.md` or `settings.json`.

To add a rule: drop a `.md` file in `~/.claude/rules/`, then `./sync.sh publish`.

---

## 6. Skills

Four sources feed the skill list:

| Source | Where | Synced how |
| --- | --- | --- |
| Plugins | `plugin:skill` names, from [section 3](#3-plugins) | `install.sh` installs the plugins |
| Local skill folders | real folders in `~/.claude/skills/` | copied by `sync.sh` from [`skills/`](skills/) |
| `skills` CLI packages | `~/.agents/skills/`, symlinked into `~/.claude/skills/` | listed in [`agent-skills.txt`](agent-skills.txt); `install.sh` runs `npx skills add <source> --skill <names> -g -a claude-code -y` |
| claude.ai account | `~/.claude/skills/synced/` | automatic after `/login`; never copy it |

Local skill folders: `animation-vocabulary`, `apple-design`, `context7-mcp`, `find-docs`, `graphify`,
`multi-account-subagent-driven-development`, `omni-subagent-driven-development`, `remotion-*` (13),
`reverse-engineer-anything`, `tailwind-design-system`. `graphify` also needs the Python package:
`uv tool install graphifyy` (the installer does it when `uv` exists).

`agent-skills.txt` packages (macOS and Linux; Windows uses the plugin copies, since symlinks need
Developer Mode):

- `JuliusBrussee/caveman`: the un-namespaced caveman set plus the workflow skills `investigate-first`,
  `lean-build`, `migration`, `safe-refactor`, `surgical-patch`, `verify-and-stop`, `megacave`,
  `ultracave`.
- `shadcn/ui`: `shadcn`, `migrate-radix-to-base`.
- `vercel-labs/skills`: `find-skills`.

`sync.sh export` rebuilds `agent-skills.txt` from `~/.agents/.skill-lock.json`, for every symlink in
`~/.claude/skills/`.

---

## 7. Always-on modes — caveman and ponytail

Both turn on by themselves at the start of every session. Nothing to activate by hand.

| Mode | Turned on by | What it does | Change or stop it |
| --- | --- | --- | --- |
| **caveman** (level `full`) | `SessionStart` hook of the `caveman` plugin, plus the caveman CLI layer hooks | Terse replies: no filler, articles or pleasantries; all technical content kept. Code, commits, PRs and memory files stay normal prose | `/caveman lite\|full\|ultra`, or say "stop caveman" / "normal mode" |
| **ponytail** (level `full`) | `SessionStart` hook of the `ponytail` plugin | "Lazy senior developer": smallest complete change, reuse before writing, no speculative code, ends each reply with what was skipped | `/ponytail lite\|full\|ultra`, or "stop ponytail". Off during brainstorming by `rules/brainstorming-no-ponytail.md` |
| **superpowers** | `SessionStart` hook of the `superpowers` plugin | Loads `using-superpowers`, so the matching process skill runs before any task | Always on; skills decide when they apply |

### The caveman CLI layer

Separate from the plugin. `@caveman-ai/cli` (`npm install -g @caveman-ai/cli`) runs
`caveman setup --yes --agents claude`, which:

- starts a local proxy (`~/.caveman/bin/caveman-proxy`) and points Claude Code at it with
  `env.ANTHROPIC_BASE_URL=http://127.0.0.1:8787/w/claude`;
- adds the "Auto" model option (`caveman-auto`) that picks model and effort per turn;
- writes hooks for every event (session, prompt, tool use, compaction, stop) that compress tool output
  and keep the originals recoverable through the `caveman` MCP server;
- installs `caveman-blocks`, a `PreToolUse` Bash hook that turns repeated shell scripts into verified
  blocks.

Those hooks and env keys hold absolute paths for one machine, so `sync.sh` treats them as
**machine-only**: `publish` never sends them, `import` keeps them. Each machine gets its own copy from
`caveman setup`. Skip the layer with `CAVEMAN_LAYER=0 ./install.sh`. If Claude Code cannot reach the
API after a reboot, the proxy is not running: run `caveman setup` again, or remove
`ANTHROPIC_BASE_URL` from `~/.claude/settings.json`.

---

## 8. Memory guide

Memory is per project and private, so none of it is in this repository. What is shared is the rule
that drives it, [`rules/project-memory.md`](rules/project-memory.md):

- Location: `~/.claude/projects/<project-slug>/memory/`. `MEMORY.md` is the index loaded into every
  session; one line per memory, at most 150 characters, under 30 lines.
- Each memory is one file with frontmatter (`name`, `description`, `metadata.type`: `user`,
  `feedback`, `project` or `reference`), at most about 12 lines. Feedback and decisions carry
  **Why:** and **How to apply:** lines.
- Saved without asking: decisions, context a later session needs, local dev logins and test accounts,
  tools set up in the session, corrections. Never production secrets.
- Read `MEMORY.md` at the start of every session; open a linked file only when relevant; fix or delete
  wrong and stale entries right away.

On a new machine memory starts empty and rebuilds as you work. To carry a project's memory over, copy
its `~/.claude/projects/<slug>/memory/` folder by hand (the slug is the project path with `/` turned
into `-`). Long-running work keeps its ledger in the project (for example `docs/superpowers/`), not in
memory.

---

## 9. Not in this repository (and why)

| Thing | Why it is excluded |
| --- | --- |
| Context7 API key | Secret. Supply via `CONTEXT7_API_KEY`. |
| `~/.claude/identity.env` | Your name, emails, GitHub accounts and work org. Asked during setup. |
| Caveman hooks and proxy env | Absolute per-machine paths. Rebuilt by `caveman setup`. |
| Work MCP servers | Company endpoints and credentials. Added by hand at work. |
| `~/.claude.json` in full | OAuth account data, IDs, caches, per-project history. MCP servers are re-added as commands. |
| `~/.claude/projects/*/memory/` | Per-project and private. See [section 8](#8-memory-guide). |
| `history.jsonl`, `sessions/`, `telemetry/`, `shell-snapshots/`, `paste-cache/`, `file-history/` | Session state and caches. |
| `~/.claude/plugins/cache/`, `marketplaces/`, `installed_plugins.json` | Rebuilt by `claude plugin install`. |
| `~/.claude/skills/synced/`, `~/.claude/plugins/synced/` | Re-synced from the Claude account on login. |
| `remote-settings.json`, `policy-limits.json` | Server-issued. |

---

## 10. Verification

After `install.sh` and `/login`:

```bash
claude --version                    # 2.1.335 or newer
claude plugin list                  # 15 enabled plugins (+ claude.ai synced ones)
claude mcp list                     # context7, playwright, sequential-thinking, claude-design, rea, caveman (+ markitdown)
ls ~/.claude/rules                  # 14 rule files
grep -c '{{' ~/.claude/rules/git-identity.md   # 0 once identity.env is filled (work keys optional)
ls -l ~/.claude/skills              # local folders + symlinks into ~/.agents/skills (macOS/Linux)
caveman status                      # proxy layer running
./sync.sh status                    # every item: same
```

Then start a session: the first reply should already be terse (caveman), end with a "skipped / risk"
line (ponytail), and the status line should show the gauge bars.

---

## 11. Reference — where each thing lives

```
~/.claude/
├── settings.json              # repo: settings.json (minus machine-only hooks and proxy env)
├── statusline-command.sh      # repo: statusline-command.sh
├── CLAUDE.md                  # repo: global/CLAUDE.md
├── identity.env               # machine only: emails for rule placeholders
├── rules/                     # repo: rules/
├── skills/                    # repo: skills/ + symlinks from agent-skills.txt + synced/
├── plugins/                   # installed by install.sh from settings.json
└── projects/<slug>/memory/    # per-project memory, never synced

~/.agents/
├── .skill-lock.json           # provenance for skills CLI packages (source of agent-skills.txt)
└── skills/

~/.caveman/                    # caveman CLI layer: proxy, MCP, local stats DB
~/.claude.json                 # account state + mcpServers
```

---

## License

[MIT](LICENSE) © Iqbal Hasan
