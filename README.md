<div align="center">

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/readme/hero-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/readme/hero-light.png">
  <img src="assets/readme/hero-dark.png" alt="Scalefy Workspaces: every Claude account, side by side on one Mac" width="100%">
</picture>
</p>

<a href="https://github.com/iamtulioleite/scalefy-workspaces-releases/releases/latest"><img src="https://img.shields.io/github/v/release/iamtulioleite/scalefy-workspaces-releases?label=release&style=flat-square&labelColor=15152b&color=5b5ef0" alt="Latest release"></a>
<a href="https://github.com/iamtulioleite/scalefy-workspaces-releases/releases"><img src="https://img.shields.io/github/downloads/iamtulioleite/scalefy-workspaces-releases/total?label=downloads&style=flat-square&labelColor=15152b&color=5b5ef0" alt="Downloads"></a>
<img src="https://img.shields.io/badge/macOS-14%2B-5b5ef0?style=flat-square&labelColor=15152b&logo=apple&logoColor=white" alt="macOS 14 or later">
<img src="https://img.shields.io/badge/Apple%20silicon%20%2B%20Intel-universal-5b5ef0?style=flat-square&labelColor=15152b" alt="Universal: Apple silicon and Intel">
<a href="https://github.com/iamtulioleite/scalefy-workspaces-releases/discussions/categories/ideas"><img src="https://img.shields.io/github/discussions/iamtulioleite/scalefy-workspaces-releases?label=ideas&style=flat-square&labelColor=15152b&color=5b5ef0" alt="Ideas"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-5b5ef0?style=flat-square&labelColor=15152b" alt="MIT License"></a>

<br><br>

<a href="https://github.com/iamtulioleite/scalefy-workspaces-releases/releases/latest"><img src="assets/readme/badge-download.svg" alt="Download for macOS" height="48"></a>
&nbsp;
<a href="roadmap/"><img src="assets/readme/badge-roadmap.svg" alt="Public roadmap" height="48"></a>

<br>

[Download](https://github.com/iamtulioleite/scalefy-workspaces-releases/releases/latest) · [Roadmap](roadmap/) · [Suggest an idea](https://github.com/iamtulioleite/scalefy-workspaces-releases/discussions/new?category=ideas) · [Changelog](CHANGELOG.md) · [Scalefy](https://www.scalefy.pt)

</div>

## Why Scalefy Workspaces

If you work with Claude for more than one company, client or project, you know the routine: sign
out, sign in, lose the chat you had open, reconnect the MCP servers, check you're on the right
account before you paste anything confidential. The Claude desktop app holds one account at a time.

Scalefy Workspaces fixes that without touching Claude. It opens the **official, unmodified Claude
app** once per workspace, each with its own data folder. Your agency account, your personal
account and every client stay signed in at the same time, side by side, each with its own chats,
settings, MCP servers, extensions and Claude Code login.

It's a small native Mac app that lives in the menu bar. No account, no server, no telemetry.

## Features

**Separate workspaces**

- One workspace per account or client, each with its **own sign-in, chats, settings, MCP servers
  and extensions**. Open as many as you like at the same time.
- Every workspace gets its **own Dock icon** with a picture or initial and a colour, so
  <kbd>⌘</kbd><kbd>Tab</kbd> shows "Acme · Claude", not five identical Claude icons.
- An optional **coloured border** around each workspace's windows, and its name shown briefly
  when you switch, so you always know which account you're typing into.
- **Templates** set up a new client in one step: CLAUDE.md, skills, agents and MCP servers
  (variable *names* only, never secrets).

**Fast switching**

- A **quick switcher** on <kbd>⌥</kbd><kbd>Space</kbd>: type a few letters, press Return.
  <kbd>⌘</kbd><kbd>1</kbd>–<kbd>9</kbd> jump straight to a workspace.
- A **global shortcut per workspace** (for example <kbd>⌃</kbd><kbd>⌥</kbd><kbd>1</kbd>), and a
  menu-bar list that shows which ones are running.
- **Focus mode** hides the other workspaces' windows when you switch.
- **Open at login**, chosen per workspace.

**Claude Code, per workspace**

- Each workspace gets its own terminal command, such as `claude-acme`, with its **own Claude Code
  login and settings**. Your regular `claude` command is never replaced.
- **Bind a folder to a workspace**: inside `~/clients/acme`, Claude Code uses the Acme account.
- **Shared or Isolated**: a workspace can see your global CLAUDE.md, skills, agents and commands,
  or nothing at all. The choice is stated plainly in the app.
- A **shared skills library**: one folder of skills linked into every shared workspace.

**Links that land in the right place**

- Scalefy Workspaces can handle `claude://` links, including browser sign-in callbacks, and open
  each one in the workspace you pick.
- Remember the choice per app, domain or URL, or set a default workspace.

**Looked after**

- A **health check** per workspace (Claude version, data size, command, shortcut, link handler)
  with one-click **Repair**.
- A safe **settings export** (no secrets), or a full local backup clearly labelled as holding
  sign-in data.
- **Safe offboarding**: type the workspace's name to delete it; keep its data or move it to the
  Trash.
- **Signed automatic updates**: a notification and an **Update** button when a new version is out.
- In English and European Portuguese.

## Install

1. Download the latest **`.dmg`** from [Releases](https://github.com/iamtulioleite/scalefy-workspaces-releases/releases/latest).
2. Open it and drag **Scalefy Workspaces** to **Applications**.
3. Open it from Applications. A short welcome sets up your first workspaces; if you already use
   Claude, your current account becomes the first workspace and nothing is moved.

You need macOS 14 Sonoma or later (Apple silicon or Intel) and the [Claude desktop app](https://claude.ai/download) in
`/Applications`.

> [!NOTE]
> Builds aren't notarized by Apple yet, so the first time you open the app macOS will block it.
> Click **Done**, then go to **System Settings → Privacy & Security** and click **Open Anyway**.
> You only do this once; updates install without asking again.
>
> Sharing the app with someone? Send them this page or the `.dmg`. Don't zip and send the `.app`
> itself: chat apps strip the permissions it needs and macOS shows it as damaged.

## How it works

```mermaid
flowchart LR
    SW["Scalefy Workspaces<br/>(menu bar)"]
    subgraph W1["Workspace: Scalefy"]
      D1["Claude.app<br/>own data folder"]
      C1["claude-scalefy<br/>own Claude Code login"]
    end
    subgraph W2["Workspace: Acme Corp"]
      D2["Claude.app<br/>own data folder"]
      C2["claude-acme<br/>own Claude Code login"]
    end
    SW -- "opens, unmodified" --> D1
    SW -- "opens, unmodified" --> D2
    SW -. "creates" .-> C1
    SW -. "creates" .-> C2
```

Each workspace is a separate Claude process started through macOS Launch Services with its own
data folder (`--user-data-dir`) and its own Claude Code folder (`CLAUDE_CONFIG_DIR`). That's the
whole trick: no patching, no injected code, no proxy.

| Piece | What it does |
|---|---|
| **Launcher** | Opens `/Applications/Claude.app` as it is, once per workspace, each with its own data folder. |
| **Dock shortcuts** | A tiny app per workspace in `~/Applications/Scalefy Workspaces/`, with its own icon and name. Pin it to the Dock or find it in Spotlight. |
| **Commands** | `~/.local/bin/claude-<name>` runs Claude Code with that workspace's login. |
| **Link routing** (optional) | Opens each `claude://` link in the workspace you choose. |
| **Claude updates** | Claude keeps updating itself as usual. After each update, shortcuts, commands and link handling are checked again. |

## Privacy and safety

Scalefy Workspaces is built around what it **doesn't** do:

- **Claude.app is never modified**, patched, re-signed or copied.
- **Your credentials are never read.** Cookies, tokens and Keychain items are never opened,
  decrypted, exported, logged or sent anywhere. Claude's data folders are treated as sealed boxes:
  created empty, measured, or moved whole, only after you confirm and never while that workspace
  is running.
- **No telemetry, no analytics, no account.** The only network request the app makes is the update
  check against this repository, and you can turn it off in Settings → General.
- **Nothing changes without asking.** Your `~/.claude` folder, PATH and shell files are only
  changed after a confirmation that shows exactly what will change.
- **Logs are redacted.** Links are logged as scheme and host only, since sign-in links carry codes.
- **Updates are signed.** Every release is signed with an EdDSA key; the app refuses any download
  that doesn't match.

## Roadmap and ideas

What's in progress, planned and most wanted is on the **[public roadmap](roadmap/)**, rebuilt every
hour from the ideas people send.

- **Suggest an idea** from the app (menu bar → **Suggest an Improvement…**) or
  [here on GitHub](https://github.com/iamtulioleite/scalefy-workspaces-releases/discussions/new?category=ideas).
- **Vote** with ▲ on the [ideas you want most](https://github.com/iamtulioleite/scalefy-workspaces-releases/discussions/categories/ideas).
  One vote per GitHub account.

What changed in each version is in the [changelog](CHANGELOG.md).

## FAQ

<details>
<summary><b>Is this an official Anthropic app?</b></summary>

No. Scalefy Workspaces is made by [Scalefy](https://www.scalefy.pt) and isn't affiliated with
Anthropic. It opens the official Claude app you already have; you sign in to Claude as usual.
</details>

<details>
<summary><b>Does it break when Claude updates?</b></summary>

No. Claude updates itself as usual, and nothing in Claude is changed, so there's nothing to
rebuild. Scalefy Workspaces re-checks its shortcuts and commands after each Claude update.
</details>

<details>
<summary><b>Can I bring my current Claude setup?</b></summary>

Yes. During setup your existing account becomes the first workspace, using Claude's normal folders,
so nothing is moved or copied.
</details>

<details>
<summary><b>How do I uninstall it?</b></summary>

Settings → General → **Uninstall…** removes the commands, shortcuts, link handling and any PATH
lines it added. Your workspace data stays unless you choose to move it to the Trash. Then delete
the app from Applications.
</details>

<details>
<summary><b>What does it cost?</b></summary>

Nothing. Each workspace still needs its own Claude account and plan, as usual.
</details>

## How it's built

Scalefy Workspaces is a native Swift app (AppKit and SwiftUI), with
[Sparkle](https://sparkle-project.org) for signed updates. It's developed with
[Claude Code](https://claude.com/claude-code), and a person reviews, tests on real Macs and ships
every release.

- The core logic (workspace store and migrations, commands, link rules, folder bindings, log
  redaction) is a separate library covered by **127 unit tests**.
- An **integration test** with 31 checks runs every workspace in a throwaway home folder to prove
  they stay isolated from each other.
- The design decisions are written down as ADRs, starting with the rules in
  [Privacy and safety](#privacy-and-safety).

This repository holds the downloads, the update feed and the roadmap; the source code is private
for now.

## License

[MIT](LICENSE) © 2026 [Scalefy Design e Tecnologia Lda.](https://www.scalefy.pt) All rights reserved.

Not affiliated with Anthropic. Claude is a trademark of its owner.
