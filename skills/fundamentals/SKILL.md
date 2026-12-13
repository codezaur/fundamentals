---
description: Route any stock-analysis request to the right skill - scans skills across PL, USA and GLOBAL, detects market from the ticker (.WA / Polish names → PL sources), then executes the chosen framework
argument-hint: "<ticker or question>"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
  - model
---

# Router - any market

The user asked for investment analysis without naming a specific framework. Pick the right skill and execute it.

**`--deep` flag:** if the request includes `--deep` (or asks for a "deep" analysis), skip skill matching and run `deep-analysis` directly - pass the ticker and any remaining flags (`--skip`, `--only`, `--map-regen`, `--lang`) through.

## Step 1 - Detect the market

- Ticker ending in `.WA`, or a Polish company/GPW mention → Polish sources (see Step 3)
- Otherwise → US / global sources: fast path `stockanalysis.com/stocks/<TICKER>/` (+ `/financials/`, `/forecast/` - verified fetchable, S&P Global data); SEC EDGAR stays primary for filings

## Step 2 - Build the menu

Run:

    grep -H "^description" "../*/SKILL.md"

This prints every skill's path + one-line description. Skip router files (anything under `fundamentals*`). Match the request to the closest description. A market-specific skill (gpw-*, or USA-origin names like us-10k-digest, us-insider-trading) beats a generic/global one when both fit.

## Step 3 - Polish data sources (only if PL detected)

- **Quotes / history** - stooq.pl (plain ticker) or Yahoo with `.WA` suffix
- **Fundamentals & ratios** - biznesradar.pl, stockwatch.pl
- **Filings** - ESPI/EBI via company IR; never SEC/EDGAR for Polish issuers
- **Macro / rates** - NBP, GUS, WIBOR - not Fed/FRED
- If live data can't be fetched, say so and ask the user to paste figures - never estimate from memory.

**Full source map + US→PL substitution table:** read `../gpw-data/SKILL.md` before fetching.

**Filesystem rule (hard):** write nothing outside the report output directory - no downloaded pages, dumps or helper folders in the working directory. Working data stays in context or in /tmp. Violating this breaks the run's contract.



Read the chosen SKILL.md in full and follow it exactly - including its Data Verification block and the closing Investment Signal block format. Pass through any ticker or flags the user provided.

If two skills fit equally well, ask one short clarifying question instead of running both. If nothing fits, say so and list the 3 closest options.
