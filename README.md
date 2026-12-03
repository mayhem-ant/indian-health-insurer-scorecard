# Indian Health Insurer Scorecard

Which Indian insurers grew their health business while keeping claims stable relative to premium? This analysis follows 36 insurers across ten fiscal years, from FY2015–16 to FY2024–25. The latest scorecard ranks 24 insurers with enough premium and history to compare. [Explore the ranked insurers](tableau/reference_exports/scorecard.csv).

**[Open the live Tableau dashboard](https://public.tableau.com/app/profile/hemant.yadav4549/viz/IndianHealthInsurerScorecard/MarketOverview)** · [Download the packaged workbook](tableau/health_insurer_scorecard.twbx)

![Market Overview for FY2025 showing premium of ₹97,545 crore, an industry claims ratio of 87.0%, and 31 reporting insurers](tableau/screenshots/market-overview.png)

| Dashboard | What to try |
| --- | --- |
| [Market Overview](tableau/screenshots/market-overview.png) | Change the financial year to compare the headline figures with the ten-year trend. |
| [Insurer Deep-Dive](tableau/screenshots/insurer-deep-dive.png) | Choose an insurer to compare its claims ratio with the industry and follow its premium rank. |
| [Scorecard](tableau/screenshots/scorecard.png) | Move the three weights to see which insurers rise or fall in the ranking. |

## Findings

- Industry net earned premium grew from ₹20,457 crore to ₹97,545 crore. Over the same period, public insurers’ share fell from 67.4% to 40.0%, while standalone health insurers’ share rose from 14.4% to 30.8%. [Annual data](tableau/reference_exports/insurer_year_wide.csv)
- HDFC ERGO General reported 266% premium growth in FY2020–21, following its merger with HDFC ERGO Health. The scorecard combines predecessor and successor premiums when calculating growth so that acquiring an existing book of business does not inflate the growth score. [Insurer events](data/insurer_event.csv)
- Tata AIG leads the FY2024–25 scorecard with 85.7 out of 100 under the default weights. Its three-year average incurred claims ratio was 81.2%, and its five-year annualised premium growth was 35.8%. [Scorecard results](tableau/reference_exports/scorecard.csv)

## How the ranking works

The incurred claims ratio (ICR) is net claims incurred divided by net earned premium. An industry ICR of 87.0% in FY2024–25 means about ₹87 of claims incurred per ₹100 of earned premium.

| Component | Weight | How an insurer earns points |
| --- | ---: | --- |
| ICR fit | 40% | A three-year average ICR of 75–95% earns full marks. The score falls to zero at 60% and 100%. |
| Stability | 30% | Less variation in annual ICR over five years earns a higher percentile score among eligible peers. |
| Growth | 30% | Higher five-year compound annual growth in merger-adjusted premium earns a higher percentile score among eligible peers. |

Eligibility requires at least ₹100 crore of latest-year premium, five consecutive qualifying ICR observations, and a comparable premium history with at least ₹10 crore at the growth baseline. The weights and ICR range are modelling choices. The ranking describes financial experience across each insurer’s health business. Claim settlement speed is available separately for standalone health insurers. [Scoring SQL](sql/06_scoring_views.sql) · [Claims status data](tableau/reference_exports/claims_status.csv)

## Data and reproduction

The source is the *Handbook on Indian Insurance Statistics 2024–25*. Part III, Table 62 supplies premium and claims amounts. Part II, Table 53 supplies claims status. The analysis uses total health business because segment definitions changed in FY2023–24. [IRDAI handbook catalogue](https://irdai.gov.in/handbook-of-indian-insurance)

1. Start with the bundled extracts or use the Python scripts to extract both tables from the original workbooks. The build maps insurer names, flags corporate events, and reconciles annual totals to the Handbook. [Python build](python/build_load_files.py)
2. Load the CSVs into SQL Server, run the reconciliation queries, and create the analysis and scoring views. The main fact table contains 293 insurer-year observations. [Run instructions](HOW_TO_RUN.md)
3. Open the packaged Tableau workbook to inspect its sheets and calculations. To recreate the dashboards, start with the three CSV exports and follow the build guide. [Reference exports](tableau/reference_exports/) · [Tableau build guide](tableau/BUILD_GUIDE.md)
