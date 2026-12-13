# Skills index

Flat layout on disk (required so `../<skill>/` cross-references resolve
identically in the repo and after install) - grouped here for humans.
Pick a router and it filters the list for you; this file is the map.

## Entry points (routers)

| Skill | Use |
|---|---|
| `fundamentals` | auto-detects market (.WA/Polish → PL sources), routes anywhere |
| `fundamentals-PL` | Polish stocks - PL + Global skills, Polish data sources |
| `fundamentals-USA` | US stocks - US + Global skills |

## PL-specific (`gpw-*`)

| Skill | What it does |
|---|---|
| `gpw-data` | GPW data layer - stooq/biznesradar/ESPI fetch rules + anti-bot scripts |
| `gpw-fundamentals` | Fundamental analysis of a GPW stock |
| `gpw-filings` | Deep-read a Polish periodic filing (EBI raport okresowy) |
| `gpw-dividend-scan` | GPW dividend scan + dividend quality |
| `gpw-portfolio` | GPW portfolio review - allocation, concentration, projected dividends |

## US-oriented

| Skill | What it does |
|---|---|
| `us-10k-digest` | Structured digest of a 10-K |
| `us-financial-report-analyst` | 10-K/10-Q analysis and extraction |
| `us-earnings-call-analysis` | Post-earnings transcript analysis |
| `us-earnings-preview` | Pre-earnings - consensus vs whisper, beat rate |
| `us-insider-trading` | SEC Form 4 insider activity |
| `us-institutional-ownership` | 13F-style institutional holdings changes |
| `us-credit-check` | Solvency, debt wall, refinancing risk |
| `us-forensic-accounting` | Earnings quality - Beneish, Altman Z, Sloan accruals |
| `us-options-analysis` | Greeks, IV, strategy selection |
| `us-short-interest` | Short interest and squeeze potential |
| `us-tax-lens` | US tax mechanics incl. treaty notes for foreign investors |
| `us-economics-analysis` | US macro indicators → market impact |
| `us-sector-analysis` | US sectors and rotation |

## Global / market-agnostic

| Skill | What it does |
|---|---|
| `deep-analysis` | Orchestrator - full 10-module pipeline + validators (`/… --deep`) |
| `stock-eval` | Core fundamental + valuation evaluation |
| `etf-analysis` | ETF due diligence - ER, tracking, holdings |
| `compare` | 2-5 stocks head-to-head |
| `stock-valuation` | Multi-method valuation (DCF, comps…) (`dcf-valuation` → alias) |
| `stock-screener` | Screen and rank a list of tickers |
| `dividend-analysis` | Capital allocation - dividends, buybacks, M&A |
| `competitor-analysis` | Moat and market position |
| `industry-map` | Supply/value-chain map |
| `catalyst-calendar` | Forward catalysts, ~90-day horizon |
| `economics-analysis` | Macro backdrop - rate path, inflation, FX, ratings (any market) |
| `bear-case` | Deliberate red-team of a long thesis |
| `founder-check` | Founder/family presence flag - verified/inferred |
| `macro-watch` | Second-order exposure delta; maintains `exposure-<T>.md` |
| `technical-analysis` | Charts, trend, indicators |
| `risk-stress-test` | Position/portfolio risk report |
| `position-ladder` | Staged entry/exit plan |
| `portfolio-review` | Portfolio performance + allocation |
| `thesis-tracker` | Save and re-check a thesis (KPIs, triggers) |
| `trade-postmortem` | Closed-trade review |
| `fact-check` | Claim-level verification of a report |
| `result-validator` | Composite verdict confidence scoring |
| `learning-coach` | Explains any output in plain words |

## Output tools

| Skill | What it does |
|---|---|
| `full-report` | Multi-module report compiled to HTML/PDF |
| `basket-report` | 2-5 stock basket as one linked deliverable |
| `chart-master` | Financial charts (Mermaid/ASCII/HTML) |
| `report-generator` | Report rendering + branding |

## Deprecated / aliases

| Skill | Status |
|---|---|
| `research-bundle` | deprecated → use `full-report` |
| `dcf-valuation` | alias → `stock-valuation` |
