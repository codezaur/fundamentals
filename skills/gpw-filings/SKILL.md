---
description: Deep-read a GPW periodic filing (raport okresowy EBI - roczny RR, półroczny PSR, kwartalny QS) and output a structured markdown digest - nagłówek, sekcje, kluczowe metryki, źródła. Trigger on "digest raportu PKO", "podsumuj raport roczny", "EBI digest". For an investment call on the filing (quality, red flags, signal), use gpw-fundamentals. Polish output by default, --lang en for English
argument-hint: "<ticker> [roczny|polroczny|kwartalny|ostatni] [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# GPW Filing Digest (EBI)

Deep-read a Polish periodic filing and produce a structured markdown digest -
the `us-10k-digest` counterpart for EBI reports. This is a **digest, not an
investment call** - for statement quality, red flags and a signal, run
`gpw-fundamentals` afterwards (it can read this digest as input).

## Step 0 - Locate the filing

Read `../gpw-data/SKILL.md` first.

1. Find the filing - company IR page ("raporty okresowe" / "sprawozdania
   finansowe") is the primary source; `espiebi.pap.pl` is the EBI distribution
   point; infostrefa works in a browser.
2. Report types: **RR** raport roczny, **PSR** półroczny, **QSr** kwartalny
   skonsolidowany (Qsr jednostkowy), **TRR/TPSR** łączone - prefer the
   consolidated version.
3. Confirm: ticker, okres sprawozdawczy, data publikacji, jednostkowy vs
   skonsolidowany - and put them in the header below.

> ⚠️ If the full filing can't be retrieved, say so and digest only what's
> available (Biznesradar statements + EBI publication summary) - list the
> missing sections explicitly.

**PDF note:** EBI filings are PDFs. Try extracting text (pdftotext or any
available tool); if extraction fails, pull figures from Biznesradar
`/raporty-finansowe-*` pages and ask the user to paste narrative sections -
never summarize a section you didn't read.

## Output structure

Markdown document, **Polish by default** (`--lang en` for English):

```
Data & Sources
  As of:      <data bilansowa, np. 2026-09-30>
  Source:     <EBI filing via <channel>, data publikacji YYYY-MM-DD>
  Retrieval:  <pasted by user | web/tool retrieval | model memory>
  Confidence: <HIGH | MEDIUM | LOW>
```

1. **Nagłówek** - spółka, typ raportu, okres, skonsolidowany/jednostkowy,
   **opinia biegłego**: bez zastrzeżeń / z zastrzeżeniami / odmowa - anything
   but clean is a headline red flag, say it first.
2. **RZiS** - przychody, EBIT, EBITDA, zysk netto + zmiana r/r.
3. **Bilans** - aktywa, kapitał własny, zadłużenie długoterminowe i
   krótkoterminowe.
4. **Przepływy** - OCF, capex, FCF.
5. **Segmenty** - rozkład przychodów/EBIT jeśli raportowany.
6. **Sprawozdanie z działalności** - czynniki wyniku, wypowiedzi zarządu o
   perspektywach.
7. **Wniosek o podział zysku** - proponowana dywidenda / reinwestycja /
   pokrycie straty; ex-date i dzień dywidendy jeśli podane.
8. **Zdarzenia istotne + po dacie bilansowej.**
9. **Governance** - zmiany w zarządzie/radzie, istotny akcjonariat.
10. **Red flags** - kwalifikowana opinia, restatement, zmiana biegłego,
    going-concern, nietypowe pozycje jednorazowe.

Per-section summaries, not a data dump. Cite page/section of the filing for
each metric where extractable. End (before the signal block) with
**Słowniczek**: one plain-Polish line per abbreviation used - RZiS, PSR, MAR,
EBI/ESPI, opinia biegłego, jednostkowy vs skonsolidowany - only terms
actually appearing in the digest.

## Save option / Report output

Output contract: follow `../_shared/report-format.md`
- filename, skeleton (Data & Sources + Teza inwestycyjna first,
Słowniczek before the signal block) and the compact-summary chat reply
are defined there.

## Thesis Invalidation

**Re-run this digest when:**
- [ ] Spółka publikuje kolejny raport okresowy lub korektę (raport zmieniony)
- [ ] ESPI o zmianie biegłego, restatement lub zdarzeniu istotnym
- [ ] 90 dni minęło od publikacji (kwartalny) / 12 miesięcy (roczny)

## Standard Signal Output

In the output, the box below is followed immediately by this machine-readable footer - the same values as the box, filled in (no placeholders, no comments), so tools can read the result without parsing the box:

```json
{"fundamentals": "1", "skill": "gpw-filings", "ticker": "<TICKER>", "as_of": "<YYYY-MM-DD data bilansowa>", "signal": "<BULLISH | NEUTRAL | BEARISH>", "confidence": "<HIGH | MEDIUM | LOW>", "horizon": "<SHORT-TERM | MEDIUM-TERM | LONG-TERM>", "score": 0.0, "action": "<BUY | HOLD | SELL>", "conviction": "<STRONG | MODERATE | WEAK>", "retrieval": "<pasted by user | web/tool retrieval | model memory>", "sources": ["<each primary source, dated>"]}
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
