---
description: GPW portfolio review - allocation, sector concentration, projected dividend income, valuation context and risk notes for a set of Polish-listed holdings read from a file passed as argument. Trigger on "przegląd portfela", "review mojego portfela GPW", "/gpw-portfolio portfolio.txt". Takes one file path - never scans for portfolio files on its own. Polish output by default, --lang en for English
argument-hint: "<portfolio-file> [--cash N] [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# GPW Portfolio Review

Review of a portfolio of Warsaw-listed holdings. **Isolated tool:** holdings
come only from a file path passed as the argument - the skill reads exactly
that file and nothing else.

## Input

- `/gpw-portfolio portfolio.txt` / `moje.yml` / `positions.csv` → read the
  file, extract `ticker → shares (or weight)` pairs
- Accepted shapes inside the file - parse flexibly:
  - plain lines: `PKO 100`, `PKO: 100`, `PKO,100`
  - yaml: `PKO: 100` or `- ticker: PKO\n  shares: 100`
  - weights: `PKO 40%` (values inferred from weights alone)
  - ignore comments, notes, non-position lines
- `--cash N` adds a PLN cash line to the allocation
- No file arg → ask the user for a path; do not go hunting for portfolio
  files on your own
- Non-GPW tickers in the file (e.g. AAPL) → include them in allocation by
  weight only, flagged `poza GPW - bez pobieranych danych`; PL metrics apply
  to GPW names only

## Step 0 - Data (via gpw-data)

Read `../gpw-data/SKILL.md`. Per GPW
holding fetch: price+date, market cap, stopa dywidendy, payout, sektor/indeks
(`/notowania/<T>`), last dividend + ex-date (`/dywidenda/<T>`). Every figure
sourced+dated; failures → `brak danych`, never estimate.

## Analysis

1. **Alokacja** - waga każdej pozycji, agregacja po sektorach WIG, top-3
   koncentracja
2. **Dochód dywidendowy** - prognozowany roczny dochód na pozycję
   (yield × wartość), kalendarz ex-dat, łączna projekcja roczna i średnia
   miesięczna; flaguj wypłaty jednorazowe/specjalne
3. **Wycena** - C/Z, C/WK, C/P każdej pozycji vs mediana jej sektora WIG
4. **Ryzyko** - koncentracja top-3, nakładanie sektorów (np. 2+ banki =
   jeden bet), małe spółki/niska płynność, cykliczni emitenci z wysokimi
   yieldami
5. **Podatki (PL)** - krótki blok edukacyjny: dywidendy 19% pobierane przez
   maklera, zyski kapitałowe na PIT-38 19% niezależnie od okresu (brak
   preferencji long-term), brak wash-sale → bez tax-loss-harvestingu, IKE/IKZE
   jako otoczka bez podatku w środku. Edukacyjnie, nie porada podatkowa.
6. **Rebalancing ideas** - opisowo: co dominuje, czego brakuje, co by
   zróżnicowało (sektory, profile dywidenda-vs-wzrost) - bez "kup/sprzedaj".

## Output

**Polish default** (`--lang en` for English). Tables: Alokacja | Dochód
dywidendowy (roczna + średnia/mies.) | Wycena vs sektor | Ryzyka | Podatki.
Close with **Portfolio Score 0-10** (rozpiętość, jakość pokrycia dywidend,
koncentracja, jakość danych), then a **Słowniczek** - one plain-Polish line
per abbreviation/metric used (yield, payout, C/WK, PIT-38, IKE/IKZE, ex-date…
only those actually used), then the signal block below - Signal/Action
opisuje portfel jako całość.

**Report output:** follow
`../_shared/report-format.md` - filename (use the
`PORTFOLIO` label), skeleton and the compact-summary chat reply are defined
there.

## Standard Signal Output

In the output, the box below is followed immediately by this machine-readable footer - the same values as the box, filled in (no placeholders, no comments), so tools can read the result without parsing the box:

```json
{"fundamentals": "1", "skill": "gpw-portfolio", "ticker": null, "as_of": "<YYYY-MM-DD>", "signal": "<BULLISH | NEUTRAL | BEARISH>", "confidence": "<HIGH | MEDIUM | LOW>", "horizon": "<SHORT-TERM | MEDIUM-TERM | LONG-TERM>", "score": 0.0, "action": "<BUY | HOLD | SELL>", "conviction": "<STRONG | MODERATE | WEAK>", "retrieval": "<pasted by user | web/tool retrieval | model memory>", "sources": ["<each primary source, dated>"]}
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

**Disclaimer:** Educational analysis only. Not financial advice. Not tax advice.
