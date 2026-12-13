---
description: Polish market data layer - where and how to fetch GPW quotes, history, fundamentals, filings, dividends, insider trades, short interest and macro (Biznesradar, stooq, ESPI/EBI, KNF, NBP, GUS). Read this before any .WA / Polish-stock analysis; or run /gpw-data <ticker> to produce a sourced raw-data sheet
argument-hint: "<ticker> [--output file.md] [--output-dir dir]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# GPW Data Layer

This skill is a **reference + fetch layer**, not an analysis framework. Other
skills (GLOBAL frameworks, `fundamentals-PL` router) read it to know where to get
Polish data instead of SEC/EDGAR/FINRA sources. Invoked directly
(`/gpw-data PKO`) it produces a raw data sheet - every figure with source and
as-of date.

## Ticker mapping

| Format | Used by | Example (Orlen) |
|---|---|---|
| GPW ticker, uppercase | Biznesradar, ESPI, company IR | `PKN` |
| lowercase | stooq.pl | `pkn` |
| `TICKER.WA` | Yahoo Finance | `PKN.WA` |

Most GPW tickers map 1:1. Odd/multi-word tickers may differ on stooq - verify
on the quote page before trusting data.

## Verified fetch behaviour (tested 2026-12)

- **Biznesradar.pl - fully fetchable** by plain HTTP GET with a browser
  user-agent. No anti-bot. This is the **primary automated source**.
- **stooq.pl - behind anti-bot proof-of-work** (SHA-256 challenge). Plain GET
  and webfetch get the challenge page, not content. Use
  `scripts/stooq-fetch.ps1` (Windows PowerShell) or `scripts/stooq-fetch.sh`
  (Linux/macOS/Git Bash: curl + python3 or perl, pure-bash fallback) which
  solves the challenge in a session. HTML pages
  work after verification; the **CSV endpoint `/q/d/l/` is now account-gated**
  ("Odmowa dostępu" even after verify) - for price history use Biznesradar
  `/notowania-historyczne/` instead.
- **Yahoo `.WA`** - rate-limited easily (429); usable as occasional fallback
  for price/mcap only, not bulk.
- **infostrefa** - blocked plain curl at TLS; browser works. Secondary source.

## Filesystem rule (hard)

This skill is a fetch layer - and the most likely place to leak files.
Rule: **downloads never land in the working directory.** Read fetched
pages in-context (`curl | parse`, webfetch); if a tool needs a file on
disk (cookie jar, PoW session), use `/tmp` or `$TMP` and clean up. The
only on-disk outputs a caller may produce are the report and
`exposure-<T>.md` inside `--output-dir` - never `<ticker>_data/`,
`data/`, or `*.html`/`*.csv`/`*.txt` next to the user's files.

## Source map - Biznesradar (primary)

All paths verified. `<T>` = uppercase GPW ticker, e.g. `PKO`.

| What | Path | Contents |
|---|---|---|
| Quote + key ratios snapshot | `/notowania/<T>` | price, mcap, C/Z, C/WK, C/P, ROE, dywidenda |
| OHLC price history | `/notowania-historyczne/<T>` | daily OHLC tables, paginated (`<T>,2`…) |
| Valuation ratios | `/wskazniki-wyceny/<T>` | C/Z, C/WK, C/P, EV/EBITDA, cena docelowa |
| Market-value ratios | `/wskazniki-wartosci-rynkowej/<T>` | market-cap based metrics |
| Profitability | `/wskazniki-rentownosci/<T>` | ROE, ROA, marże |
| Debt ratios | `/wskazniki-zadluzenia/<T>` | leverage, coverage |
| Activity / cash ratios | `/wskazniki-aktywnosci/<T>`, `/wskazniki-przeplywow-pienieznych/<T>` | |
| P&L history | `/raporty-finansowe-rachunek-zyskow-i-strat/<T>` | annual + quarterly |
| Balance sheet | `/raporty-finansowe-bilans/<T>` | |
| Cash flow | `/raporty-finansowe-przeplywy-pieniezne/<T>` | |
| Dividend history | `/dywidenda/<T>` | all payments + ex-dates |
| **Insider transactions** | `/transakcje/<T>` | "Transakcje insiderów" - MAR art. 19, aggregated |
| **Shareholder structure** | `/akcjonariat/<T>` | major holders - partial 13F substitute |
| **Brokerage recommendations** | `/rekomendacje-spolki/<T>` + `/prognozy/<T>` | Polish DM recs + target prices for liquid names |
| News | `/wiadomosci/<T>` | |
| TA helpers | `/analiza-techniczna-sygnaly/<T>` etc. | for technical-analysis skill |

**Biznesradar table anatomy** (verified): financial tables are one row per
`data-field` attribute; each cell is `<td class="h">` and the **last cell has
`class="h newest"` - the most recent period** (quarterly columns, oldest →
newest). Values sit in `<span class="value"><span class="pv"><span>N</span>`
in **tys. PLN**; `r/r` = YoY and `k/k` = QoQ change cells, `~branża` = sector
median comparison. Field-name traps on the balance sheet:
`BalanceCapital` = **kapitał własny całkowity** (use this for C/WK),
`BalanceReserve` = only kapitał zapasowy - not equity.

## Source map - stooq (secondary, via script)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File <skill-dir>/scripts/stooq-fetch.ps1 -Path '/q/?s=pkn'
```

```bash
<skill-dir>/scripts/stooq-fetch.sh '/q/?s=pkn'
```

- `/q/?s=<symbol>` - quote page (HTML, parse it); indices `?s=^wig`, `^wig20`,
  `^mwig40`, `^swig80`
- CSV `/q/d/l/` - **account-gated, do not rely on it**

## Filings & disclosures

| What | Where |
|---|---|
| Periodic reports (EBI) | Company IR page first; aggregators: `espiebi.pap.pl`, infostrefa (browser) |
| Current reports (ESPI - inside info, MAR) | same; insider trades also on Biznesradar `/transakcje/` |
| Index membership & constituents | `https://www.gpw.pl/indeksy` → index page |
| Sector peers | WIG sector indices (WIG-BANKI, WIG-SUROWCE, WIG-ENERGIA, WIG-TELKOM…) |

## Short interest & macro

| What | Where |
|---|---|
| Short positions register | `https://rssknf.knf.gov.pl/` - KNF register (net short ≥0.5%) |
| Interest rates / RPP | `https://www.nbp.pl` |
| WIBOR | `https://gpwbenchmark.pl` |
| CPI, GDP, labour | `https://stat.gov.pl` (GUS) |

## Substituting US-regime sources (for GLOBAL skills)

| US source the skill expects | PL equivalent |
|---|---|
| SEC 10-K/10-Q, EDGAR | EBI periodic reports via company IR |
| Form 4 insider trades | Biznesradar `/transakcje/` (MAR art. 19) or ESPI notifications |
| 13F institutional holdings | **Partial:** Biznesradar `/akcjonariat/` (major holders only) |
| FINRA short interest | KNF short register (≥0.5% threshold - partial picture) |
| FRED / Fed | NBP rates, WIBOR, GUS CPI/GDP |
| S&P 500 GICS sectors | WIG sector indices |
| Options chains / implied move | **Market effectively absent** - mark not applicable |
| Wash-sale / TLH rules | **Does not exist in PL tax law** - 19% PIT-38 flat, skip |
| Analyst consensus / whisper | **Partial:** `/rekomendacje-spolki` + `/prognozy` for liquid names; `brak danych` for the rest |

## Data hygiene (same contract as the shared Data Verification)

1. Every figure carries **source URL + as-of date**. No undated numbers.
2. Prefer primary source (EBI filing, company IR) over aggregator. On conflict
   show both values with dates, say which you used.
3. **Never estimate from memory.** If a fetch fails, mark `brak danych` and
   ask the user to paste the figure.
4. Prices lag: Biznesradar/stooq near-EOD; Yahoo `.WA` ~15 min. Fundamentals
   lag one reporting period (PL quarterly reports land ~45-70 days after).
5. Small/NewConnect caps: coverage thinner - missing cells are missing data,
   not zeros.

## Direct invocation output

When run as `/gpw-data <ticker>`, produce a compact data sheet: name, ticker in
all three formats, last price + date, 52w range, mcap, key ratios (C/Z, C/WK,
C/P, EV/EBITDA, ROE, zadłużenie), last dividend + ex-date, index membership,
insider activity summary and links to its ESPI/EBI feed + Biznesradar pages.
End with a "fetched vs. brak danych" list - the hand-off to the analysis
skill - then a short **Słowniczek** (one plain-Polish line per ratio shown:
C/Z, C/WK, C/P, EV/EBITDA, ROE, zadłużenie netto…).

**Report output:** follow
`../_shared/report-format.md` - filename,
skeleton and the compact-summary chat reply are defined there (the data
sheet fills the skill's body slot).
