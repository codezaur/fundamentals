---
description: Fundamental analysis of a GPW-listed stock - profitability, valuation, cash flow, balance sheet, dividends and forward signals, every ratio compared against WIG-sector peers. Trigger on "analiza fundamentalna X", "fundamenty PKO", "czy KGH jest drogi", "/gpw-fundamentals CDR". Polish output by default, --lang en for English. Not for technical analysis, options, or portfolio review
argument-hint: "<ticker> [--peers T1,T2,T3] [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# GPW Fundamental Analysis

Single-stock fundamental report for a Warsaw-listed company. Every ratio is
shown next to its **WIG-sector peer median** - never absolute, always relative.

## Step 0 - Data Verification (before anything)

Read `../gpw-data/SKILL.md` and pull all
figures through it. Required minimum:

- current price + date, 52w range, market cap, shares outstanding (stooq)
- last annual + last quarterly P&L, balance sheet, cash flow (Biznesradar)
- dividend history (Biznesradar `/dywidenda/`)
- index membership + sector peers (gpw.pl/indeksy)

Open the report with a **Źródła danych** block listing each source + as-of
date. If a fetch fails, mark the field `brak danych` - never estimate from
memory. If core data (price, mcap, P&L) can't be fetched, stop and ask the
user to paste it.

## Framework - six layers

### Warstwa 1 - Rentowność
revenue growth YoY (annual + last quarter), marża brutto / operacyjna / netto,
EPS, EBITDA. Trend over 3-5 years, not just the last print.

### Warstwa 2 - Wycena
C/Z (P/E), C/WK (P/BV), C/P (P/S), EV/EBITDA, C/FCF if computable, stopa
dywidendy. Forward multiples: mark `brak danych` - there is no free analyst
consensus for GPW; do not fabricate one.

### Warstwa 3 - Cash Flow
OCF, capex, FCF, marża FCF, trend over recent quarters. Flag big divergence
between net income and FCF - earnings can be dressed up, FCF cannot.

### Warstwa 4 - Kondycja bilansu
zadłużenie netto / EBITDA, dług/kapitał własny, current ratio, pokrycie
odsetek, ROE i ROA. **Banks & insurers:** skip FCF/leverage layers - evaluate
on C/WK vs ROE, payout ratio and capital adequacy instead; say so explicitly.

### Warstwa 5 - Dywidenda i alokacja kapitału
yield, payout z EPS **i** z FCF (pokaż oba), historia wypłat - regularność,
wzrosty/cięcia, przerwy - buybacki (rzadkie na GPW, odnotuj jeśli są).

### Warstwa 6 - Sygnały naprzód
- Insiderzy: Biznesradar `/transakcje/<T>` (MAR art. 19, agregowane) + ESPI
- KNF short register: current disclosed net short positions
- Rekomendacje: Biznesradar `/rekomendacje-spolki/<T>` + `/prognozy/<T>` -
  brokerage targets exist for liquid names; for the rest `brak danych`,
  never fabricate a consensus
- Calendar: next earnings date, walne zgromadzenie, ex-dividend date

## Peer rule

Default peer set = constituents of the company's WIG sector index
(WIG-BANKI, WIG-SUROWCE, …) from gpw.pl - take the 3-5 closest by market cap.
If index can't be determined, ask the user for 2-4 peers or use `--peers`.
A ratio quoted without its peer median is nearly useless - every layer shows
**spółka vs mediana peerów**.

## Output format

Markdown report, **Polish by default** (`--lang en` for English), sections
numbered Warstwa 1-6, each metric as: wartość | mediana peerów | werdykt.
Close with **Trzy sygnały** - FCF dodatni?, kierunek wzrostu przychodów?,
ROE/pow. kapitału powyżej kosztu kapitału? - one line each. Then a
**Słowniczek** section: every abbreviation/metric used in the report gets one
plain-Polish line - nazwa, wzór, jak czytać - e.g.
`ROE - zysk netto ÷ kapitał własny; ile groszy zysku daje złotówka kapitału`,
`C/Z (P/E) - cena akcji ÷ zysk na akcję; "ile lat zysku płacisz za spółkę"`.
Only terms actually used, short - no essays. Then the signal block below.
Never issue a buy/sell recommendation; describe the profile and let the user
decide.

**Report output:** follow
`../_shared/report-format.md` - filename,
skeleton (Data & Sources + Teza inwestycyjna first, Słowniczek before the
signal block) and the compact-summary chat reply are defined there.

## Standard Signal Output

In the output, the box below is followed immediately by this machine-readable footer - the same values as the box, filled in (no placeholders, no comments), so tools can read the result without parsing the box:

```json
{"fundamentals": "1", "skill": "gpw-fundamentals", "ticker": "<TICKER>", "as_of": "<YYYY-MM-DD>", "signal": "<BULLISH | NEUTRAL | BEARISH>", "confidence": "<HIGH | MEDIUM | LOW>", "horizon": "<SHORT-TERM | MEDIUM-TERM | LONG-TERM>", "score": 0.0, "action": "<BUY | HOLD | SELL>", "conviction": "<STRONG | MODERATE | WEAK>", "retrieval": "<pasted by user | web/tool retrieval | model memory>", "sources": ["<each primary source, dated>"]}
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
