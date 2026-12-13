# Shared report contract - all skills

Every analysis skill writes its report to a markdown file and replies with a
compact summary only. This file is the single source of truth for filenames
and structure - skills reference it instead of repeating the rules.

## Filename

`reports/<GROUP>-<TICKER>-<YYYY-MM-DD>.md`

written relative to the current working directory (create `reports/` if
missing). Two overrides:

- `--output-dir <dir>` - use `<dir>` as the base directory instead of
  `reports/`; the default filename is kept
- `--output <path>` - full file path override (filename included)

- `<GROUP>` - the **ticker's market**, not the skill's folder: `PL` for
  `.WA`/Polish names, `USA` for US listings, `GLOBAL` for everything else.
  For funds/ETFs the group's market is the **underlying exposure**, not
  the listing venue - a US-listed ETF on Turkish equities is `GLOBAL`,
  a UCITS fund on GPW is `PL`
- `<TICKER>` - uppercase ticker; reports without one ticker use a short
  label (`MARKET`, `PORTFOLIO`, `COMPARE-A-B-C`)
- If a file for the same ticker+date already exists from a different
  skill, append `-<skill>` - never overwrite silently

## Filesystem hygiene - HARD RULE, no exceptions

**Forbidden:** creating any file or directory outside the output
directory - no `<ticker>_data/`, no `data/`, no `*.html`, `*.txt`,
`*.csv`, `*.json` dumps in the current working directory or anywhere
else. A run that leaves stray files has violated the contract, even if
the report itself is correct.

**Allowed writes, exactly:** the report file, and for `macro-watch` the
`exposure-<TICKER>.md` map - both inside `--output-dir` (or the
`--output` path). Nothing else.

**Working data stays off-disk:** fetched pages, CSVs and notes are kept
in context. If a tool genuinely requires a file (e.g. a script's cookie
jar), it goes to the system temp dir (`/tmp` in Git Bash, `$TMP`
elsewhere) - never the working directory, never a new folder.

**Accountability:** the closing chat reply must list every file it
created. One run leaves exactly its declared artifacts - a report plus
optionally an exposure map - and nothing else.

## Report skeleton (core, always in this order)

1. `# <Company> (<TICKER>) - <report title>` - one line under it: price,
   date, market cap, market/sector, then a `Yahoo:` line with the quote
   link `https://finance.yahoo.com/quote/<TICKER>` (`<TICKER>.WA` for
   GPW listings, plain ticker for US, exchange suffix otherwise - the
   same suffix Yahoo uses)
2. `Data & Sources` block - always present, always first:

   ```
   As of:      <date the figures represent>
   Source:     <each primary source, dated>
   Skills:     <every skill used in this run, comma-separated in execution
                order - for a single skill just its own name; for
                orchestrators (deep-analysis, full-report) the full module
                list including validators and any `skipped` marks>
   Retrieval:  web/tool retrieval | pasted by user | model memory
   Confidence: HIGH | MEDIUM | LOW   <why - one line>
   ```

3. `## Teza inwestycyjna` - 2-3 sentences: the core bull/bear case and what
   this report establishes
4. The skill's own sections (its framework - Warstwy, tables, metrics)
5. `## Kluczowe ryzyka` - top 3 risks that could invalidate the thesis
6. `## Thesis Invalidation` - concrete numeric triggers that would reverse
   the signal + a re-run checklist
7. `## Słowniczek` - pełne pokrycie, nie wybiórcze. Każdy skrót, wskaźnik,
   wskaźnik AT, instrument i termin specjalistyczny użyty w raporcie (od
   bloku `As of` po `Kluczowe ryzyka`) musi mieć wpis: nazwa, wzór /
   rozwinięcie, jak czytać - e.g.
   `ROE - zysk netto ÷ kapitał własny; ile groszy zysku daje złotówka
   kapitału`.
   Zasady pokrycia:
   - **Terminy finansowe i skróty są obowiązkowe zawsze, gdy występują w
     raporcie** - w szczególności: C/WK, C/P, C/Z, C/ZO, EV, EV/EBITDA,
     EV/S, P/E, P/B, EBITDA, EBIT, OCF/ICF/FCF/CAPEX, ROE, ROA, marża,
     DPS, payout, yield, r/r, k/k, LTM/TTM, YTD, net cash / net debt,
     backlog, TAM, mcap, float, drawdown, lock-up, overhang; ratingi:
     Altman EM-Score, Piotroski F-Score; cele cenowe: CD / cena docelowa /
     TP; wskaźniki AT: AT (analiza techniczna), RSI, MACD, STS, TRIX,
     ROC, FI, Williams %R, ATR, OBV; instrumentarium GPW/rynku: ESPI,
     EBI, MAR, ABB, NWZA, ZWZ, KPO, OFE, TFI, PPK, indeksy (WIG, mWIG40,
     sWIG80, WIGtech).
   - **Terminy domenowe** (kontrakty, programy, produkty, spółki
     powiązane) - gdy są nośne dla tezy.
   - Zwolnione z wpisu: nazwy własne spółek wskazanych tylko jako
     komparaty lub źródła danych, tickery, waluty, jednostki (PLN, EUR,
     mln, tys.).
   **Sweep przed zapisem (obowiązkowy):** po napisaniu raportu zeskanuj
   go pod kątem tokenów ALL-CAPS o długości >=2 oraz skrótów postaci X/Y -
   każdy musi mieć wpis w słowniczku albo należeć do listy zwolnionych.
   Pominięty token = niedomknięty kontrakt - uzupełnij wpis przed
   zapisem pliku.
8. Investment Signal box + JSON footer - always last, nothing after

Situation-specific extras (one-off events, legal wins, activist campaigns,
earnings context) go AFTER the skill's own body sections and before
`## Kluczowe ryzyka`.

## Language & typography

Polish narrative by default; `--lang en` for English. The `Data & Sources`
field labels, the signal box and the JSON footer always stay in English -
tools parse them.

**ASCII dashes only:** use the plain hyphen `-` for all dashes in report
output - never the em-dash (U+2014) or en-dash (U+2013). Write ranges as
`8.0-10.0`, aside clauses as `text - text`. (Unicode allowed only inside the
signal box's own box-drawing characters.)

## Chat reply

Never print the full report. Reply with: signal + score + confidence, 3-5
key findings (one line each) and `✓ saved: <path>`.
