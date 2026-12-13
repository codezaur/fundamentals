---
description: 'Macro backdrop analysis for any market - the country-agnostic core: policy rate path, inflation trend, currency regime, sovereign ratings, activity/demand and cycle position, mapped to what they mean for the position. Resolves the local macro stack (central bank, statistics office, index providers) per market instead of assuming US sources. Use as "/economics-analysis KGH", module 9 of deep-analysis, or before any thesis that is macro-driven. For the full US indicator panel (FRED, Treasury curve, NFP) use us-economics-analysis.'
argument-hint: "<ticker or market> [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# Economics Analysis - macro backdrop for any market

Why this exists: most theses have a macro leg - a bank's margins are the
policy rate, an exporter's revenue is the currency pair, an EM fund's USD
return is a disinflation path. The *method* is universal; the *sources*
are local. This skill resolves the local stack first, then applies the
same analytical spine everywhere. (The US-shaped indicator panel -
FRED, Treasury curve, NFP, ISM - lives in `us-economics-analysis`.)

## Step 0 - Resolve the market's macro stack

Before any numbers, name the institutions for the market in question:

| Role | US example | PL example | Generic rule |
|---|---|---|---|
| Central bank + policy rate | Fed / FOMC | NBP / RPP | whoever sets the local policy rate |
| Statistics office | BLS, BEA | GUS | CPI, GDP, unemployment source |
| Curve / bonds | Treasury yields | SPW yields, WIBOR | sovereign curve if one trades; else interbank rate |
| Activity survey | ISM, NFP | PMI, GUS business survey | local PMI/equivalent or production data |
| External institutions | - | - | IMF Article IV, OECD, ratings agencies - always available globally |

For Polish-market questions the router's source map already resolves
this (`../gpw-data/SKILL.md` - NBP, GUS, WIBOR). For other markets,
identify the local equivalents and say which you used.

## Step 1 - Fetch dated readings

Never quote an indicator from memory - values get revised. For each
reading record value + release date + source. The set:

- **Policy rate + corridor** - current rate, effective funding rate if
  different (repo suspensions, corridor usage), last move + direction,
  forward guidance or expected path
- **Inflation** - latest CPI/headline, trend (3-6 readings), expectations
  survey where one exists
- **Activity/demand** - PMI or local equivalent, production/retail
  momentum, unemployment trend
- **Currency regime** - the pair that matters for this position (see
  Step 3), managed-float vs free-float, reserve/FX-intervention state
- **Sovereign ratings + outlook** - Moody's/S&P/Fitch, last change
- **External balance** (EM especially) - current account, reserves in
  months of imports, external funding needs

Where a local yield curve exists and matters (banks, insurers, rate-
sensitive names): curve shape + direction, not just the policy rate.
Where none trades, say so instead of importing US curve logic.

## Step 2 - Cycle position

Classify the monetary cycle and what it implies for the asset class:

- **Hiking** - discount rates rising, multiples compress; banks gain NIM
- **Pause** - watch for pivot signals; positioning turns anticipatory
- **Cutting** - duration/rate-sensitives benefit, deposit-funded names
  squeeze; exporters watch the FX leg
- **Emergency/reversal** - credibility events (governor sackings, capital
  controls, reserve burns) override the cycle read entirely

## Step 3 - Map it to the position

The analysis only counts once connected:

- **Rate channel** - how does the position's cash flow/discounting move
  with the rate path? (banks positive on hikes, long-duration equity
  negative, highly levered issuers at refinancing risk)
- **FX channel** - in which currency do the cash flows live, and in
  which does the investor measure? Both legs: operations-to-reporting
  and reporting-to-investor
- **Inflation channel** - pricing power vs cost squeeze; regulated
  sectors get squeezed hardest
- **Demand channel** - the position's revenue tied to local activity or
  to exports/global cycle?
- **Credibility channel** - is the macro program institutional or
  personnel-dependent? (orthodox team reversible by one political
  decision is a different risk class than embedded policy)

## Step 4 - Output

Follow `../_shared/report-format.md` - filename `reports/<GROUP>-<LABEL>-<date>.md`
(label `MACRO-<market>` when no single ticker), Data & Sources with every
reading dated, sections:

1. `## Reżim monetarny` - rate path + cycle position + guidance
2. `## Inflacja` - level, trend, expectations
3. `## Waluta` - regime, pair(s) that matter, reserve state
4. `## Aktywność` - demand/PMI/employment read
5. `## Kanały na pozycję` - the Step-3 mapping, one line per channel
6. `## Kluczowe ryzyka` - top macro risks with triggers

## 🌐 Output Language - `--lang en`

Polish is the default for narrative output. Switch to English when the
user writes in English or passes `--lang en`. Always keep in English:
ticker symbols, the `Data & Sources` labels, metric names in brackets
after Polish terms (e.g. `stopa procentowa (policy rate)`), section
headers for invalidation (`Unieważnienie tezy (Thesis Invalidation)`),
the `Skills:` footer, the signal box, and the JSON footer - tools parse
those.

## Thesis Invalidation

After the signal, specify what would reverse it - each trigger with a
threshold drawn from this run's own drivers, e.g.:

- [ ] Policy rate crosses <a level that flips the cycle read>
- [ ] CPI breaks <path bound> on <N> consecutive prints
- [ ] Currency pair breaches <level that resets the FX channel>
- [ ] Ratings action or program-credibility event (personnel change,
  intervention regime shift)

## Standard Signal Output

In the output, the box below is followed immediately by this machine-readable footer - the same values as the box, filled in (no placeholders, no comments), so tools can read the result without parsing the box:

```json
{"fundamentals": "1", "skill": "economics-analysis", "ticker": "<TICKER, or null for a market-wide view>", "as_of": "<YYYY-MM-DD from Data & Sources>", "signal": "<BULLISH | NEUTRAL | BEARISH>", "confidence": "<HIGH | MEDIUM | LOW>", "horizon": "<SHORT-TERM | MEDIUM-TERM | LONG-TERM>", "score": 0.0, "action": "<BUY | HOLD | SELL>", "conviction": "<STRONG | MODERATE | WEAK>", "retrieval": "<pasted by user | web/tool retrieval | model memory>", "sources": ["<each primary source, dated>"]}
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
