# `/refine` — Prompt Generator Skill

A Claude Code skill that rewrites a raw prompt to a target **Prompt Level
(PL1–PL4, default PL4)**, explains *what changed and why*, and copies the
refined prompt to your clipboard so you can paste it straight into Claude.

It teaches you to climb the prompt-quality ladder — from "Claude is a search
engine" (PL1) to "Claude is a Staff-engineer peer in a design review" (PL4).

---

## What's in this folder

```
refine-skill/
├── README.md          ← you are here
├── install.sh         ← one-command installer (recommended)
└── refine/
    └── SKILL.md        ← the skill itself
```

---

## Requirements

- **Claude Code** installed (CLI, desktop, or IDE extension).
- **macOS** — the clipboard copy uses `pbcopy`. On Linux/Windows the skill still
  works; it just skips the auto-copy and tells you to copy manually.
- Bash command permission in Claude Code so the skill can run `pbcopy`
  (see "Permissions" below).

---

## Install (option A — script, recommended)

Open Terminal, `cd` into this folder, and run:

```bash
cd ~/Desktop/refine-skill      # or wherever you unzipped it
bash install.sh
```

This copies the skill to `~/.claude/skills/refine/`.

## Install (option B — manual)

Copy the `refine/` folder into your Claude Code skills directory:

```bash
mkdir -p ~/.claude/skills
cp -R refine ~/.claude/skills/refine
```

Then **restart Claude Code** (or start a new session) so it picks up the skill.

---

## Permissions (so the clipboard copy doesn't prompt every time)

The skill runs `pbcopy < /tmp/refine-clipboard.txt`. If Claude Code prompts you
for Bash permission, either approve it when asked, or pre-allow it by adding this
to `~/.claude/settings.json` under `permissions.allow`:

```json
"Bash(pbcopy *)"
```

(If you already have a bare `"Bash"` allow rule, you're covered — no change
needed.)

---

## Usage

```
/refine <level> <your raw prompt>     # level = 1|2|3|4 or PL1..PL4
/refine <your raw prompt>             # level defaults to PL4
/refine                               # refines your most recent prompt this session
```

Examples:

```
/refine 2 fix this bug
/refine PL3 design a pagination API for multi-tenant Apex
/refine here's my caching design, what's wrong with it      → PL4
/refine                                                      → upgrades your last real prompt
```

The skill outputs:
1. The **refined prompt** (copied to your clipboard 📋),
2. **What changed & why** — the teaching beats,
3. **To climb higher** — how to reach the next level.

It produces the upgraded prompt; it does **not** answer it. Paste the prompt
into Claude (or a new session) to run it.

---

## Uninstall

```bash
rm -rf ~/.claude/skills/refine
```

Enjoy — and watch your prompts climb from PL1 to PL4. 🟢
