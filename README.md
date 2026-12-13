# fundamentals

50 AI-agent skills for **fundamental** investment analysis across three
market groups:
a GPW-native data layer (stooq, Biznesradar, ESPI/EBI), a US/SEC stack
(EDGAR, Form 4, 10-K), and market-agnostic frameworks - chained by a
`deep-analysis` orchestrator that runs 10 modules + 2 validators in one
report, including a macro-exposure watch that catches the news a ticker
search misses.

Prompt-engineering only: skills are markdown frameworks a tool-enabled
assistant (Devin, Claude Code, Cursor, Copilot) executes - there is no
runtime, no service, no database. Reports default to Polish narrative;
`--lang en` for English.

## What's inside

| Group | Skills | Highlights |
|---|---|---|
| Polish (GPW) | `gpw-data`, `gpw-fundamentals`, `gpw-filings`, `gpw-dividend-scan`, `gpw-portfolio`, `fundamentals-PL` | Biznesradar + stooq + ESPI/EBI sources, sector-relative ratios |
| US | `us-10k-digest`, `us-financial-report-analyst`, `us-credit-check`, `us-earnings-*`, `us-forensic-accounting`, `us-insider-trading`, `us-institutional-ownership`, `us-options-analysis`, `us-sector-analysis`, `us-short-interest`, `us-tax-lens`, `us-economics-analysis`, `fundamentals-USA` | EDGAR primary; `stockanalysis.com` fast path |
| Global | `stock-eval`, `deep-analysis`, `etf-analysis`, `compare`, `bear-case`, `catalyst-calendar`, `founder-check`, `macro-watch`, `economics-analysis`, `fact-check`, `result-validator`, `full-report`, `technical-analysis`, `stock-screener`, `stock-valuation`, `dividend-analysis`, `industry-map`, `portfolio-review`, `basket-report`, `learning-coach`, `thesis-tracker`, `trade-postmortem`, `chart-master`, `report-generator`, `position-ladder`, `risk-stress-test`, `fundamentals` | market-agnostic frameworks + orchestrators |

## Install

The skills are plain markdown with a small YAML frontmatter block. The
directory is flat by design (so `../<skill>/` links resolve identically
everywhere) - `skills/INDEX.md` groups them by market for browsing. Tools
that auto-discover `SKILL.md` files pick them up as slash commands:

```bash
git clone https://github.com/codezaur/fundamentals.git
cd fundamentals
./install.sh -a devin    # or: ./install.sh -a claude

# one-liner, no clone needed - fetches the repo itself:
curl -fsSL https://raw.githubusercontent.com/codezaur/fundamentals/main/install.sh | bash -s -- -a devin
```

The installer links every `skills/<name>/` (junctions on Windows Git
Bash, symlinks on Linux/macOS; copies as fallback) so `git pull` updates
the skills in place. Manual alternative:

- **Devin** - copy or symlink each `skills/<name>/` into your Devin skills
  directory (`%APPDATA%\devin\skills` on Windows, `~/.config/devin/skills`
  on Linux/macOS)
- **Claude Code** - drop `skills/` into a plugin/skills directory; the
  frontmatter format is native
- **Other assistants** (Cursor, Copilot, Gemini CLI, ChatGPT) - no
  auto-discovery; paste a SKILL.md into the chat or reference it from the
  tool's rules/instructions file

Cross-references between skills (`../<skill>/SKILL.md`) work wherever the
flat `skills/` layout is preserved.

## Usage

- `/fundamentals-PL <ticker>` - route a GPW request to the right skill
- `/fundamentals-PL <ticker> --deep` - full multi-skill deep dive
  (data -> fundamentals -> filing digest -> moat -> bear-case ->
  catalysts -> fact-check -> validator -> one report)
- `/fundamentals <ticker>` - auto-detect market (`.WA` => PL)
- `/fundamentals-USA <ticker>` - US route
- `/deep-analysis <ticker>` - direct orchestrator (full 10-module pipeline)

Every analysis writes `reports/<GROUP>-<TICKER>-<date>.md` relative to the
working directory (`--output-dir <dir>` to pick a different base directory,
`--output <path>` for a full path override) and replies with a compact
summary + signal box.

## Provenance

- `skills/gpw-*`, `fundamentals-PL`, `fundamentals`, `fundamentals-USA`,
  `deep-analysis`, `founder-check`, `macro-watch`, `economics-analysis`,
  `_shared/` - original work in this repo (MIT, see LICENSE).
- `skills/` US + generic analysis frameworks - adapted from
  [InvestSkill](https://github.com/yennanliu/InvestSkill) (MIT,
  Copyright (c) 2026 yennanliu - see `LICENSE-InvestSkill`). Local
  changes vs upstream: `stockanalysis.com` fast-fetch block,
  `../_shared/report-format.md` output contract, `--deep` router flag,
  sector-lens table, Polish-default output (replaces the zh-TW
  sections), `us-*` renames for the US-only skills, `skills/INDEX.md`,
  `install.sh`.

## Notes

- All skills default to Polish narrative output; `--lang en` switches to
  English. `Data & Sources`, the signal box and the JSON footer always
  stay English for tooling.
- `gpw-data/scripts/` solves stooq's anti-bot challenge:
  `stooq-fetch.ps1` (Windows PowerShell) and `stooq-fetch.sh`
  (Linux/macOS/Git Bash - curl + python3/perl, pure-bash fallback).
  Everything else is plain web fetch.

**Disclaimer:** educational analysis tooling only - not financial advice.
