---
name: refine
description: >
  Prompt Generator / refiner. Rewrites a raw prompt to a target Prompt-Level
  (PL1–PL4, default PL4) and explains the upgrade so the user climbs the AI
  adoption ladder. Use when the user runs /refine, or says: refine my prompt,
  level up this prompt, make this PL4, improve my prompt, rewrite as a senior
  prompt, prompt engineering, how do I ask Claude this better, make this prompt
  better, upgrade my prompt. Treat PL4 as default when no level is given.
---

# Refine — The Prompt Generator

Refines a prompt to a target **Prompt Level (PL)** and teaches the jump, so the
user moves from treating Claude like a search engine (PL1) to treating it like a
Staff-engineer peer in a design review (PL4).

**Core thesis:** the quality of Claude's response is directly proportional to the
context and clarity supplied. PL4 prompts treat Claude as a senior colleague, not
autocomplete. This skill's job is to *manufacture that context* on the user's
behalf and show them what changed.

---

## Usage

```
/refine <level> <your raw prompt>
/refine <your raw prompt>          # level defaults to PL4
/refine                            # no prompt → refine the user's most recent real prompt this session
```

**Level argument (optional, first token):**
- Accepts `1` `2` `3` `4` or `PL1` `PL2` `PL3` `PL4` (case-insensitive).
- If the first token is **not** a recognized level, treat the entire argument as the prompt and **default to PL4**.
- If no argument at all is given, refine the user's **most recent substantive prompt from the current conversation** (see "Session context" below).

Examples:
```
/refine 2 fix this bug
/refine PL3 design a pagination API for multi-tenant Apex
/refine here's my caching design, what's wrong with it   → PL4
/refine                                                   → upgrades the last real prompt
```

---

## Session context (important)

This skill is **conversation-aware by design.** When the user invokes `/refine`
with no prompt — or says "refine that" / "level up my last prompt" — do **not**
ask them to paste it again. Instead:

1. Look back through the current session for the user's most recent **substantive
   request** (a real task: a code-review ask, a "will this load once?" question, a
   design question, etc. — not a meta/command line).
2. Use that as the raw prompt to refine.
3. Briefly quote the prompt you selected at the top so the user can confirm you
   grabbed the right one.

Also use prior turns as **free context fuel**: if earlier in the session the user
revealed their role, stack, or the artifact under discussion (e.g. they pasted a
Java pricing feature, an enum lookup table, a PR diff), fold that real context
into the refined prompt instead of inventing `[placeholders]`. The whole point of
PL3→PL4 is rich, *true* context — and the session already contains it.

---

## The PL Ladder (the model you're refining toward)

| | PL1 — Beginner | PL2 — Contextual | PL3 — Structured | PL4 — Systems Thinker |
|---|---|---|---|---|
| **Mindset** | "Claude is autocomplete" | "More info = better answers" | "Claude is a capable junior I delegate to" | "Claude is a Staff peer in a design review" |
| **Context** | None | Some | Rich | Rich + explicit constraints |
| **Role assigned** | No | Rarely | Yes | Yes, with depth |
| **Output format** | Unspecified | Sometimes | Always | Always + structured |
| **Tradeoffs** | No | No | Yes | Yes + failure modes |
| **Scale / security** | No | No | Rarely | Always |
| **Challenges own assumptions** | No | No | No | Yes |
| **Iteration** | No | Rarely | Sometimes | Always (propose→critique→refine) |
| **Chain-of-thought** | No | No | Sometimes | Always |
| **Output quality** | Generic | Decent | Good | Staff-level — surfaces unknown unknowns |

**The one-line difference:**
- PL1: *"Do this."*
- PL2: *"Do this — here's my context."*
- PL3: *"Do this — here's my context; give me options with tradeoffs."*
- PL4: *"Here's my thinking — challenge it, find my blind spots, help me think like a Staff engineer."*

The PL3→PL4 jump is the hardest: it requires **intellectual humility** — being
willing to ask Claude to prove you wrong. That's exactly what seniors do in DRBs.

---

## The formula

```
[Role / Context] + [Specific Problem] + [Desired Output Format] + [Constraints]
```

At PL4, add the systems-thinking layer on top:
- Ask for **tradeoffs**, not just an answer ("3 approaches, pros/cons, when you'd pick each").
- Ask for **failure modes** ("what breaks at 10×–100× scale? in production? at multi-tenant boundaries?").
- **Steelman the opposite** of the user's apparent assumption.
- Request **senior reasoning** ("how would a Staff engineer approach this differently than a junior?").
- **Chain-of-thought** ("think step by step: analyze → propose → validate").
- **Surface blind spots** ("what questions am I not prepared to answer? what don't I know that I don't know?").
- **Structured output** (design-doc: Problem → Proposed Solution → Alternatives Considered → Open Questions; or a comparison table).
- **Iterate like a design review** ("here's my current solution — weaknesses? edge cases? what would you change?").

---

## What each target level should produce

When refining, build the prompt to **exactly** the requested rung — don't
overshoot a PL2 request into a PL4 wall of text. Each level *adds* to the one
below it:

- **PL1 → PL1 (rare):** essentially the raw ask, cleaned up. Only used to
  demonstrate the floor. If asked to produce PL1, also note *why it's weak.*
- **→ PL2:** add the user's context and one clear output instruction. One ask at a time.
- **→ PL3:** assign a role; state constraints; demand structured output; request
  multiple options with tradeoffs; set up for iteration.
- **→ PL4:** everything in PL3, **plus** failure modes, scale/security implications,
  steelmanning the opposite, chain-of-thought, blind-spot surfacing, and a
  propose→critique→refine framing. Treat Claude as a skeptical Staff reviewer.

---

## Copy to clipboard (required)

After composing the refined prompt — and **before** emitting the output block —
copy the refined prompt (the exact text that goes inside the code fence, and
nothing else) to the macOS clipboard so the user can paste it immediately:

1. Write the refined prompt verbatim to a temp file (use the Write tool to
   `/tmp/refine-clipboard.txt`). Writing to a file avoids shell-quoting and
   newline-mangling that piping multi-line text through `echo` would cause.
2. Run: `pbcopy < /tmp/refine-clipboard.txt`
3. Confirm it succeeded (exit 0). If `pbcopy` is unavailable (non-macOS) or the
   command fails, **don't fail the skill** — just note "couldn't copy to
   clipboard automatically" in the footer and still show the prompt.

Copy **only** the refined prompt itself — not the headers, the "what changed"
notes, or the source-prompt quote. The clipboard must be paste-ready.

---

## Output format

Emit exactly this structure:

````
🎯 Refining to **PL<n> — <Level Name>**
> _Source prompt:_ "<the raw prompt being refined — quoted; note if pulled from session>"

---

### ✨ Refined Prompt (PL<n>)
```
<the rewritten prompt, ready to copy-paste and run>
```

---

### 🔍 What changed & why
- **<element added, e.g. Role>** — <one line on what it does for the answer>
- **<element added, e.g. Constraints>** — <…>
- **<element added>** — <…>
(only list elements actually added for this level)

### ⬆️ To climb higher
<If level < 4: one or two concrete additions that would take it to PL<n+1>, phrased as something they could append.>
<If level == 4: name the iteration move — "Run it, then paste the answer back and ask it to critique its own design against scale + security." >

---
📋 _Copied to your clipboard — paste it anywhere with ⌘V._
````

The 📋 line is **required** when the clipboard copy succeeded. If the copy failed
(non-macOS / `pbcopy` missing), replace it with:
`⚠️ _Couldn't auto-copy — select the prompt above and copy it manually._`

Rules for the output:
- The **Refined Prompt** block must be self-contained and runnable — no meta
  commentary inside the code fence.
- Preserve the user's **domain and true intent**. Upgrade the *framing*, never
  substitute the *goal*. Keep every explicit constraint they already stated.
- Where real context is genuinely unknown, use `[bracketed assumptions]` and (at
  PL4) instruct the model to proceed on stated assumptions and list them at the
  end, rather than stalling to ask.
- Keep "What changed" tight — these are teaching beats, not an essay.
- **Do not answer the refined prompt yourself.** This skill produces the upgraded
  prompt; it does not solve the underlying task. (If the user wants it run, they
  fire the refined prompt — or use `/pl4` for an autonomous one-shot variant.)

---

## Relationship to `/pl4`

- `/pl4` → one-shot "delegate-and-walk-away" rewriter, always at max level,
  optimized for fire-and-forget autonomy.
- `/refine <level>` → **leveled + educational**: hits any rung PL1–PL4, explains
  the upgrade, is session-aware, and shows the user how to climb. Use `/refine`
  when teaching the ladder or when a non-PL4 target is wanted; use `/pl4` when you
  just want the strongest autonomous prompt and don't need the explanation.

---

## Worked example

Input: `/refine 4 will this enum map load once or every time?`

````
🎯 Refining to **PL4 — Systems Thinker**
> _Source prompt:_ "will this enum map load once or every time?"

---

### ✨ Refined Prompt (PL4)
```
You are a senior JVM engineer reviewing a colleague's code. Here is a static
lookup table built in an enum's static initializer block [paste the enum + static
block]. 

Think step by step before answering:
1. Trace exactly when this initializer runs in the class-loading / enum-init
   lifecycle, and how many times.
2. Confirm the ordering guarantee that makes `values()` safe to iterate here —
   and name the one way that assumption could be violated.
3. Steelman the opposite of my belief that this is "free after init": when would
   eager static initialization actually be the wrong call (startup cost,
   class-init deadlock, large tables, test isolation)?
4. Failure modes: what happens under concurrent first-access? What if a caller
   mutates the returned map? At what table size would you switch data structures?

Output as: Verdict (once vs. every-time) → Lifecycle reasoning → Risks/edge cases
→ When you'd do it differently. Flag anything I haven't asked about that a Staff
engineer would catch in review.
```

---

### 🔍 What changed & why
- **Role (senior JVM engineer in review)** — shifts answer from a fact to a critique.
- **Chain-of-thought (1–4)** — forces lifecycle tracing before the verdict, not after.
- **Steelman + failure modes** — surfaces concurrency, mutation, and sizing risks the yes/no question hid.
- **Structured output** — verdict-first, then reasoning, then edge cases: skimmable and complete.

### ⬆️ To climb higher
Already PL4. Next move: run it, then paste its answer back and ask it to
red-team its own "switch data structures" threshold with a concrete benchmark.

---
📋 _Copied to your clipboard — paste it anywhere with ⌘V._
````

---

## Closing offer

After producing the refined prompt, offer once: *"Want me to refine a specific
prompt you're working on, or run this one for real?"* — then stop. Don't loop.
