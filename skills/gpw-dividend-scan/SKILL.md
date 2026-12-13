---
description: GPW dividend scanner and dividend-quality analysis - single-stock dividend deep dive, multi-ticker ranking, or a market-wide screen over GPW / an index's constituents. Trigger on "dywidendy GPW", "najlepsze dywidendowki", "dividend scan", "sprawdź dywidendę PKO". Polish output by default, --lang en for English. Not for full fundamental analysis (gpw-fundamentals) or portfolio review
argument-hint: "[ticker(s)] [--market [index]] [--compare] [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# GPW Dividend Scan

Dividend quality analysis and screening for Warsaw-listed stocks.

## Step 0 - Data Verification (before anything)

Read `../gpw-data/SKILL.md` and pull all
figures through it. Core inputs per ticker:

- current price + date, market cap (`/notowania/<T>`)
- dividend history - all payments + ex-dates (`/dywidenda/<T>`)
- TTM EPS and OCF/capex → FCF (`/raporty-finansowe-*`)
- leverage for the sustainability check (`/wskazniki-zadluzenia/<T>`)

Every figure gets source + as-of date in a **Źródła danych** block. Fetch
failure → `brak danych`, never estimate. If price and dividend history both
fail, stop and ask the user to paste.

## Modes

| Invocation | Mode |
|---|---|
| `/gpw-dividend-scan PKO` | Deep dive on one ticker |
| `/gpw-dividend-scan PKO PZU PEO` or `--compare` | Side-by-side ranking table |
| `/gpw-dividend-scan --market` | Screen all dividend payers on GPW |
| `/gpw-dividend-scan --market WIG20` | Screen an index's constituents |

**Market mode universe:** `biznesradar.pl/gielda/indeks:<INDEX>` gives
constituents; `biznesradar.pl/gielda/akcje_gpw` gives the full GPW list.
For a wide scan, prefilter by `/notowania/` dividend-yield field (skip zero /
brak wypłat) before fetching full data - do not deep-fetch hundreds of pages.
WIGdiv (dywidendowy indeks) is not on Biznesradar - for its constituents go
to gpw.pl/indeksy.

## Dividend metrics (per ticker)

1. **Stopa dywidendy** - TTM yield + last declared; flag if the yield comes
   mostly from a **jednorazowa/specjalna** payment (check history)
2. **Payout** - z EPS **i** z FCF osobno; payout >100% FCF = red flag
3. **Historia** - years of consecutive payments, cuts/suspensions, growth
   trend; PL has no "aristocrat" list - derive streak from `/dywidenda/` raw
4. **Pokrycie** - FCF vs dividend paid; net debt/EBITDA; earnings stability
   (cyclicals with fat yields get flagged)
5. **Kalendarz** - nearest ex-date / payment date; upcoming walne that may
   set next year's dividend

**Banks & insurers:** payout on earnings, C/WK+ROE - not FCF. **NewConnect /
small caps:** note liquidity.

## Scoring (Dividend Score 0-10)

- Yield vs WIG median: up to 3 pts (but cap the benefit above ~10% - likely
  distressed)
- Coverage (payout z EPS i FCF): up to 3 pts
- History regularity & growth: up to 2 pts
- Balance-sheet safety: up to 2 pts

Show the formula's breakdown, not just the number.

## Output format

**Single ticker:** sections per metric above, werdykt per metric, then
Dividend Score + signal block (below).

**Compare / market:** one ranked table - ticker | yield | payout(EPS) |
payout(FCF) | streak | najbliższy ex-date | Dividend Score - sorted by score,
with a short "top 3 + dlaczego" note and a "poza podium" line for notable
cuts/specials. Signal block = the leader.

**Polish output by default** (`--lang en` for English). Never issue a buy/sell
recommendation - describe profile, flag risks, let the user decide.

Before the signal block add **Słowniczek**: one plain-Polish line per
abbreviation/metric used - nazwa, wzór, jak czytać - e.g.
`stopa dywidendy - roczna wypłata ÷ cena akcji`, `payout - % zysku wypłacany
jako dywidenda`, `ex-date - kupno po tej dacie = bez tej wypłaty`. Only terms
actually used.

**Report output:** follow
`../_shared/report-format.md` - filename,
skeleton and the compact-summary chat reply are defined there. Non-ticker
scans use the `MARKET` or index label in the filename.

## Standard Signal Output

In the output, the box below is followed immediately by this machine-readable footer - the same values as the box, filled in (no placeholders, no comments), so tools can read the result without parsing the box:

```json
{"fundamentals": "1", "skill": "gpw-dividend-scan", "ticker": "<TICKER, or leader of the scan>", "as_of": "<YYYY-MM-DD>", "signal": "<BULLISH | NEUTRAL | BEARISH>", "confidence": "<HIGH | MEDIUM | LOW>", "horizon": "<SHORT-TERM | MEDIUM-TERM | LONG-TERM>", "score": 0.0, "action": "<BUY | HOLD | SELL>", "conviction": "<STRONG | MODERATE | WEAK>", "retrieval": "<pasted by user | web/tool retrieval | model memory>", "sources": ["<each primary source, dated>"]}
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
