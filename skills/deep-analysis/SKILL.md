---
description: 'Deep multi-skill analysis of one ticker - chains data fetch, core evaluation, evidence modules (filing digest, competitor/moat, catalysts), a deliberate bear-case red-team, then fact-check and result-validator into one sourced report. Use when a single-skill report feels shallow: "/deep-analysis PKO", "deep dive on NVDA", "dokładna analiza KGH". Market-agnostic - detects .WA and swaps in PL sources and modules automatically. Not for portfolio review or quick screens.'
argument-hint: "<ticker> [--skip <module>] [--only <list>] [--map-regen] [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# Deep Analysis - chained multi-skill deep dive

One ticker, many lenses. This orchestrator runs a fixed pipeline of existing
skills, folds their findings into **one report** and ends with mandatory
verification. Use it when a single-skill report (`stock-eval`,
`gpw-fundamentals`) is too thin - each module answers a question the others
can't.

## Step 0 - Market detection and module table

- Ticker ending in `.WA` or a Polish company → **PL path**
- Otherwise → **US/global path**

Read every module's SKILL.md in full and execute its instructions - never
improvise the module's method. Modules that can't fetch their data are
recorded as `skipped - brak danych` (never fabricated); the run continues.

### Module table - 10 modules + 2 validators, always in order

| # | Question it answers | PL path (.WA) | US/global path |
|---|---|---|---|
| 1 | What are the verified numbers? | `gpw-data` → data sheet | stockanalysis.com fetch (Quick data fetch block) |
| 2 | What do the fundamentals say? | `gpw-fundamentals` | `stock-eval` |
| 3 | What does the primary document add? | `gpw-filings` - last periodic report | `us-financial-report-analyst` - latest 10-K/10-Q (or `us-10k-digest`) |
| 4 | Fosa konkurencyjna (moat) i pozycja? | `competitor-analysis` | `competitor-analysis` |
| 5 | Why might this FAIL? | `bear-case` - mandatory red-team | `bear-case` |
| 6 | What changes it next 90 days? | `catalyst-calendar` | `catalyst-calendar` |
| 7 | Who runs it - founder presence? | `founder-check` | `founder-check` |
| 8 | Does it pay / are insiders moving? | `gpw-dividend-scan` if the stock pays; else `us-insider-trading` if filings show unusual insider activity; skip with reason if neither applies | `dividend-analysis` if it pays; `us-insider-trading` |
| 9 | Is the thesis macro-driven? | `economics-analysis` only if the thesis is macro-driven (banks, commodities, exporters); else skip with reason | same - `us-economics-analysis` is the deeper US-shaped alternative when the issuer is American |
| 10 | What second-order exposure shifted? | `macro-watch` - regulation, politics, FX, index, sector policy; seeds and re-derives `exposure-<T>.md` next to the report | same |
| V1 | Every figure checkable? | `fact-check` | `fact-check` |
| V2 | Composite verdict holds? | `result-validator` | `result-validator` |

### Sector lens - module 2 swaps its metric set when the issuer is:

- **Bank / insurer / financial institution:** use the bank-adapted lens
  (ROE vs P/B, ROA, NII trajectory, fee income, cost/income, capital
  adequacy / CET1 if disclosed, dividend payout) and mark balance-sheet
  leverage metrics (NetDebt/EBITDA, DTAR, current ratio) as `n.a. -
  deposits are operating liabilities`. Piotroski/Altman become optional.
- **Debt-purchasing / collections company** (e.g. KRU, BEST): interpret
  OCF carefully - portfolio purchases sit in operating cash flow, so
  negative OCF can be growth investment, not distress. Cost of sales is
  mostly portfolio amortization; watch collections-vs-plan above all.
- **ETF / fund:** module 2 becomes `etf-analysis` instead of
  gpw-fundamentals/stock-eval; skip module 4 unless holdings are
  concentrated enough to analyse the top positions as peers.
- **REIT / developer:** prefer FFO/AFFO/NAV-style framing over P/E where
  disclosed; note if only standard metrics are available.

Mark the applied lens in the report's `Skills:` line (e.g.
`gpw-fundamentals (bank-adapted)`).

`--skip <module>` removes modules; `--only <list>` runs a subset.
`--map-regen` forces module 10 to rebuild `exposure-<T>.md` from scratch
instead of merging into the existing map.

## Execution rules

0. **Filesystem (hard rule, no exceptions).** The run writes exactly two
   things inside the output directory: the report and `exposure-<T>.md`.
   Never create files or folders in the working directory - no downloaded
   pages, no `<ticker>_data/`, no `*.html`/`*.csv`/`*.txt` dumps. Working
   data lives in context or `/tmp`. Modules inherit this rule - do not
   let a module's fetch leave debris.
1. **One deliverable.** All modules write into a single report - sections
   numbered 1-N (e.g. "## 5 - Argumenty Niedźwiedzia"), each prefixed with the skill that produced it and its
   own mini-verdict. In Polish reports use Polish section labels (e.g.
   "Fosa konkurencyjna", never the bare English "Moat"). No per-module
   files.
2. **Contradictions are findings.** When modules disagree (e.g. fundamentals
   bullish vs technicals bearish), surface it in the thesis - don't average
   it away.
3. **The bear-case is not decoration.** Its 3 strongest arguments get their
   own section; each gets a one-line rebuttal or acknowledgment.
4. **Validation is mandatory.** `fact-check` verifies figures against
   sources; `result-validator` scores the composite. Their verdicts go into
   the report footer *before* the signal block - the reader sees the audit,
   not just the analysis.
5. **Signal is composite.** The final Signal/Score reflects all modules,
   weighted to fundamentals and the bear-case outcome - say in one line how
   each module moved the score.

## Output

Follow `../_shared/report-format.md` for the
filename, skeleton and chat reply. Skeleton applied to this report:

1. Title line (price, date, mcap, market) + `Yahoo:` quote link for the
   ticker (per report-format.md)
2. `Data & Sources` - the full contract block: `As of` / `Source` /
   `Skills` (all modules in execution order incl. `skipped`/`partial`
   marks) / `Retrieval` / `Confidence`, then a dated table of every
   source each module used
3. `## Teza inwestycyjna` - 3-5 sentences; state where modules agree and
   disagree
4. `## N - <name>` sections, one per module in execution order (module
   verdict + key evidence, not raw dumps). Module 5's section IS the
   bear case: title it `## 5 - Argumenty Niedźwiedzia` with its 3 strongest
   arguments + one-line rebuttals - do NOT repeat bear content in a
   second section later
5. `## Kluczowe ryzyka` - consolidated top 5 across modules
6. `## Thesis Invalidation` - merged triggers + re-run checklist
7. `## Weryfikacja` - fact-check ledger summary + result-validator score
8. `## Słowniczek`
9. Signal box + JSON footer (`"skill": "deep-analysis"`)

Chat reply: composite signal + score, one line per module verdict, then
`✓ saved: <path>`.

## Thesis Invalidation

Re-run when any module's own invalidation fires, or:

- [ ] Next earnings / raport okresowy published
- [ ] Price ±15% from analysis date
- [ ] Any module was skipped - rerun once its data exists

## Standard Signal Output

In the output, the box below is followed immediately by this machine-readable footer - the same values as the box, filled in (no placeholders, no comments), so tools can read the result without parsing the box:

```json
{"fundamentals": "1", "skill": "deep-analysis", "ticker": "<TICKER>", "as_of": "<YYYY-MM-DD>", "signal": "<BULLISH | NEUTRAL | BEARISH>", "confidence": "<HIGH | MEDIUM | LOW>", "horizon": "<SHORT-TERM | MEDIUM-TERM | LONG-TERM>", "score": 0.0, "action": "<BUY | HOLD | SELL>", "conviction": "<STRONG | MODERATE | WEAK>", "retrieval": "<pasted by user | web/tool retrieval | model memory>", "sources": ["<each primary source, dated>"]}
```

```
╔══════════════════════════════════════════════╗
║              INVESTMENT SIGNAL               ║
╠══════════════════════════════════════════════╣
║ Signal:      BULLISH / NEUTRAL / BEARISH     ║
║ Confidence:  HIGH / MEDIUM / LOW             ║
║ Horizon:     SHORT / MEDIUM / LONG-TERM      ║
║ Score:       X.X / 10                        ║
╠══════════════════════════════════════════════╣
║ Action:      BUY / HOLD / SELL               ║
║ Conviction:  STRONG / MODERATE / WEAK        ║
╚══════════════════════════════════════════════╝
```

Score Guide: 8.0-10.0 Strongly Bullish | 6.0-7.9 Moderately Bullish | 4.0-5.9 Neutral | 2.0-3.9 Moderately Bearish | 0.0-1.9 Strongly Bearish
Confidence: HIGH (strong data, clear signals) | MEDIUM (mixed signals) | LOW (limited data, conflicting signals)
Horizon: SHORT-TERM (1 week-3 months) | MEDIUM-TERM (3 months-1 year) | LONG-TERM (1+ years)

**Disclaimer:** Educational analysis only. Not financial advice.
