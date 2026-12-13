---
description: Route a US-stock analysis request to the right skill - matches the request against skills in USA and GLOBAL by their descriptions, then executes the chosen framework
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

# Router - US stocks

The user asked for analysis of a US company or the US market without naming a specific framework. Pick the right skill and execute it.

**`--deep` flag:** if the request includes `--deep` (or asks for a "deep" analysis), skip skill matching and run `deep-analysis` directly - pass the ticker and any remaining flags (`--skip`, `--only`, `--map-regen`, `--lang`) through.

## Step 1 - Build the menu

Run:

    grep -H "^description" "../*/SKILL.md"

This prints every candidate skill's path + one-line description. Skip router files (anything under `fundamentals*`). A US-specific skill (USA-origin names) beats a generic/global one when both fit the request - e.g. a 10-K question goes to `us-10k-digest`, not the generic evaluator.

**Filesystem rule (hard):** write nothing outside the report output directory - no downloaded pages, dumps or helper folders in the working directory. Working data stays in context or in /tmp. Violating this breaks the run's contract.

## Step 2 - Execute

Fast data path: `stockanalysis.com/stocks/<TICKER>/` (+ `/financials/`, `/forecast/`) - verified fetchable, S&P Global data; SEC EDGAR stays primary for filings.

Read the chosen SKILL.md in full and follow it exactly - including its Data Verification block (fetch live prices, never training-data estimates) and the closing Investment Signal block format. Pass through any ticker or flags the user provided.

If two skills fit equally well, ask one short clarifying question instead of running both. If nothing fits, say so and list the 3 closest options.
