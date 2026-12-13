---
description: 'Founder-presence check for one ticker - is the company still run or influenced by its founder or founder family? Resolves the founder name, compares it with the current board, supervisory board and shareholder list, and returns a 4-level flag (founder-CEO / founder-in-board / founder-shareholder / professional management) with verified/inferred confidence. Use as a governance-quality input: "/founder-check KTY", "czy Kruk jest founder-led". Not a standalone buy/sell signal - feeds deep-analysis and thesis-tracker.'
argument-hint: "<ticker> [--output file.md] [--output-dir dir] [--lang en]"
allowed-tools:
  - exec
  - read
  - grep
  - glob
triggers:
  - user
---

# Founder Check - who really runs the company

Why this exists: meta-studies (Bain "Founder-Led Companies", Credit Suisse
"Family 1000") show founder-led firms outperform by roughly 3-4 pp a year -
but the effect concentrates where the founder still runs the company AND
holds a meaningful stake. A surname in the board list alone proves nothing.
This skill turns "is it founder-led?" into a sourced, four-level flag.

## Step 1 - Identify the founder(s)

Find who founded the company and when, in this source order:

1. Company Wikipedia page / `biznesradar.pl` company profile "Historia"
2. Company IR page - "O firmie" / "Historia" sections
3. IPO prospectus / first annual report (ESPI archive)
4. Press interviews - founders are often named when the origin story is told

Record: founder name(s), founding year, and whether the company was
state-created (privatization) - a privatized plant has no founder to track.

## Step 2 - Get current governance

- **Board + supervisory board**: ESPI/EBI current report composition,
  biznesradar `/akcjonariat` + company IR "Władze" page; for US: latest
  DEF 14A proxy
- **Shareholders**: biznesradar `/akcjonariat`, ESPI stake-crossing
  notices, MAR; for US: proxy + 13D/13G
- Flag entities that look like founder vehicles: family holdings,
  "-owski/-ska" surnames matching the founder, holding companies named
  after the founder

## Step 3 - Match and classify

For each board/shareholder surname equal to the founder's: is the
relationship **documented** ("son of the founder", prospectus family
notes, press) or just a **same-surname match**? Same surnames are weak
evidence - never claim kinship without a source.

Classify into exactly one flag:

| Flag | Meaning | Evidence needed |
|---|---|---|
| `founder-CEO` | Founder (or documented descendant) is CEO/chair OR controls >50% of votes | role + stake sourced |
| `founder-in-board` | Founder/descendant sits on the board or supervisory board, without control | seat + relation sourced |
| `founder-shareholder` | No seat, but founder/family holds a >5-10% block | stake sourced |
| `professional` | Founder fully exited (dead, sold out, no board presence, <5%) | absence checked - not assumed |

## Step 4 - Confidence and verdict

- `verified` - a source states the relationship or role directly
- `inferred` - surname match + stake pattern, no explicit relation source
- `no data` - founder name or board composition not found (say so -
  never guess a surname)

Output the flag + the evidence lines (who, where, % stake, source) + a
one-line "how to read": founder-led + large stake + long track = quality
modifier upward; founder-shareholder only or inferred = note, don't
weight it; professional = neutral, never a minus by itself.

## Report output

Follow `../_shared/report-format.md` - filename, `Data & Sources` block
(list the founder source, board source and shareholder source separately),
sections: `## Flaga` (the 4-level flag + confidence), `## Dowody`
(evidence table), `## Jak czytać`, then risks/invalidation per contract.
The signal box reports `NEUTRAL` with the flag in the note - this module
informs other analyses; it does not issue a standalone trade call.
