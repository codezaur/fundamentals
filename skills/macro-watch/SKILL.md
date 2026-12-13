---
description: 'Macro-exposure watch for one ticker - finds second-order events a ticker-name news search misses: regulation, elections, index rebalancing, currency, sector policy in every geography the position is exposed to. Maintains a persistent exposure-<TICKER>.md channel map next to the reports and re-derives it every run, so new exposures surface without the user tracking them. Use as "/macro-watch KRU", "check what changed around IKOR", or as the deep-tier module of deep-analysis. Not a standalone trade call - a delta report.'
argument-hint: "<ticker> [--window days] [--map-regen] [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# Macro Watch - second-order exposure delta

Why this exists: a ticker-news check answers "did anyone write KTY
today" but misses everything that moves the position without naming it -
a tariff regime in a country it exports to, a court ruling on its
industry, an index rebalance, the currency pair it settles in. Those
channels are enumerable per position, so this skill fixes them once in a
map file the user can edit, re-derives them every run in case the
landscape moved, and reports only what actually changed - each finding
sourced and dated, "nothing new" stated per channel, unreachable sources
marked instead of silently treated as empty.

## Step 0 - Locate the map

The channel map lives at `<output-dir>/exposure-<TICKER>.md` (same
`--output-dir` contract as reports; default `reports/` relative to CWD).

- Map exists → go to Step 2 (freshness re-derivation)
- Map missing, or `--map-regen` passed → Step 1 (full derivation)

Never treat a missing file as an error - seed it and continue.

## Step 1 - Derive the exposure map

Build the channel list from what the instrument *is*, not from its name.
Gather the profile first: latest filings/annual report, fund factsheet,
index methodology - whichever applies.

### Channel taxonomy - derive each that applies

| Channel | Exists when | What to watch |
|---|---|---|
| `regulation-<geo>` | each country of material revenue/operations/assets | sector law, tax, licensing, court rulings, gazette notices |
| `regulation-<home>` | always | listing jurisdiction: corporate law, disclosure rules, market regulator |
| `politics-<geo>` | each material geography | elections, coalition changes, sanctions, state direction on its sector |
| `macro-<geo>` | each material geography | central bank rate, inflation, credit conditions, sector demand |
| `fx-<pair>` | reporting/listing currency differs from cash-flow currencies, or user's P/L currency differs from either | the pair(s) that translate results into the investor's currency |
| `index` | instrument is index-listed or tracks an index | index provider reviews (MSCI/FTSE/local), methodology changes, add/drop notices |
| `holdings` | fund/ETF | top-position concentration, sector tilt of the underlying, fee/tracking changes |
| `commodity-<name>` | input or output price is a traded commodity | the commodity's price regime, not the ticker |
| `counterparties` | revenue or supply is concentrated (top customer/supplier >20-30%) | the counterparty's own filings and news |
| `funding` | issuer is leveraged or rolls debt | credit spreads, bond market access, refinancing calendar |
| `sector-policy` | always, but name it specifically | the 1-2 regulatory arenas that govern the business model itself |

Not every channel applies every time - a domestic retailer may need only
`regulation-<home>` + `macro-<home>` + `funding`. Derive, don't
copy-paste the whole table.

### Map file format

```markdown
# Exposure map - <TICKER> (<name>)
<!-- This file is the control surface for macro-watch. Edit it freely:
     add channels, delete them, reword queries, tighten a source list.
     Each run re-derives channels from the current profile and appends
     new ones when the exposure landscape changed - your edits and
     deletions are respected. Set `status: off` on a channel to silence
     it without deleting it. -->
generated: <date>
last_derivation: <date>
last_check: <date>

## Channels
### regulation-<geo>
- why: <one line - what this position has at stake here>
- sources: <specific URLs / institutions, not "the news">
- query-en: <search phrase>
- query-local: <search phrase in the local language>
- last_status: <fetched | thin | unreachable> <date>
...
```

Rules for the map:
- Every channel names **concrete sources** - a regulator's bulletin, an
  index provider's review page, a gazette, a named business daily.
  "Search the internet" is not a source.
- Queries exist in English AND the local language - English-indexed
  coverage of primary sources is thinner in most markets.
- The `why` line ties the channel to a mechanism ("exports ~40% of
  revenue there"), not a vibe.

## Step 2 - Freshness re-derivation (every run)

Before checking channels, verify the map still matches reality:

1. Pull the current profile inputs again: latest periodic report's
   geographic/segment split, fund holdings if applicable, index
   membership, any new market entry mentioned in filings or news.
2. Diff against the map:
   - **New exposure appeared** (new country of operations, new index,
     new segment, capital raised in a new currency) → append the
     derived channel(s), flag them `new` in the report, note the map
     was updated
   - **Exposure ended** (divestiture, index drop, delisting) → keep the
     channel but mark `status: dormant` - never delete the user's lines
   - **User-edited channels** → never overwrite; additions merge around
     them
3. Update `last_derivation`. The human never has to know a channel
   should exist - the run finds it.

## Step 3 - Check each channel

For every channel not marked `status: off`:

1. Fetch its sources and run its queries (English first, then local
   language when English coverage looks empty - generate the local
   query yourself; LLMs read the local language natively).
2. Report the delta inside the window (`--window N`, default: days
   since `last_check`, or 7 if unset): dated findings with URLs, or
   `nothing new`.
3. Per-channel status:
   - `fetched` - sources reached; findings or explicit "nothing new"
   - `thin` - partial coverage (say what was reachable and what wasn't)
   - `unreachable` - sources gated or empty; **report the failure and
     list the URLs for the user to paste - never imply silence means
     nothing happened**

### When a source won't render

Escalation ladder, in order:

1. Retry once (transient 403s are common)
2. English arm of the same institution (most regulators and index
   providers publish EN releases; main business dailies have EN
   editions or wire feeds)
3. Local-language search query against aggregators/wires (Reuters,
   Bloomberg, local business press)
4. Structured alternative for the same fact (regulator gazette,
   index-provider PDF, central-bank statistics page)
5. Mark the channel `unreachable` and name the exact URL - the user can
   paste the page and the delta still lands

If a fetch returns an anti-bot challenge or an empty JS shell, that is
`unreachable`, not "no news".

## Step 4 - Delta report

Standalone run → `MACRO-<TICKER>-<YYYY-MM-DD>.md` per
`../_shared/report-format.md`; as a deep-analysis module → one numbered
section in the composite report.

Sections - write them as prose, like every other module section. The
channel names and status tags are bookkeeping, not the narrative:

1. `## Mapa ekspozycji` - map status in one sentence: freshly generated
   (note it needs review) / re-derived (with what changed) / unchanged
2. Findings grouped into **thematic paragraphs** - channels that tell
   one story merge into one paragraph (e.g. index-freeze + regulation +
   fund-integrity may all be the same reform saga). Each paragraph:
   what happened, when, source, and the mechanism that links it to the
   position. Channels with nothing new get one closing line, not a
   paragraph each
3. `## Zmieniło się` - the 1-3 findings that could move the thesis;
   an empty state is a valid answer
4. `## Niedotrzymane` - unreachable/thin channels the user should check
   by hand, with URLs

Never emit a raw channel-by-channel status list as the main content -
the statuses live in the map file (`last_status`), the report explains.

Signal box: `NEUTRAL` by construction - this module surfaces deltas for
the composite verdict; put the strongest finding in the note line.
JSON footer `"skill": "macro-watch"`.

## Thesis Invalidation

- [ ] Any channel findings feed straight into the host analysis' triggers
- [ ] Map `unreachable` on >half the channels - rerun when sources are
  reachable or the user pastes them
- [ ] Freshly generated map - the next run is the first one consuming a
  reviewed map

## Standard Signal Output

In the output, the box below is followed immediately by this machine-readable footer - the same values as the box, filled in (no placeholders, no comments), so tools can read the result without parsing the box:

```json
{"fundamentals": "1", "skill": "macro-watch", "ticker": "<TICKER>", "as_of": "<YYYY-MM-DD>", "signal": "NEUTRAL", "confidence": "<HIGH | MEDIUM | LOW>", "horizon": "MEDIUM-TERM", "score": 5.0, "action": "HOLD", "conviction": "WEAK", "retrieval": "<pasted by user | web/tool retrieval | model memory>", "sources": ["<each channel source, dated>"]}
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
