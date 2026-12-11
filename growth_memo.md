# PesaPap Growth Memo

## Result
The simplified onboarding screen (Group B) converted **215 of 1,557 users (13.81%)**, compared with **151 of 1,443 (10.46%)** for the current screen (Group A). This is an absolute increase of **3.34 percentage points** and a relative lift of **31.96%**. The two-sided Pearson chi-square test gives **χ² = 7.82, p = 0.0052**. The approximate 95% confidence interval for the B-minus-A conversion difference is **[1.01, 5.67] percentage points**. At the 5% level, reject the null hypothesis of equal conversion rates.

## Impact
If the observed relative lift persisted at the current experiment traffic mix, the simplified flow would produce about **33.4 additional conversions per 1,000 eligible users** compared with the current flow. The dataset contains **3,000 registered users**, **12,000 transactions**, **KES 15,979,309 transaction revenue**, and an average transaction value of **KES 1,332**. These transaction metrics describe the supplied synthetic ledger, not audited financial results.

## Recommendation
**Proceed with a monitored, staged rollout of Group B**, rather than an unguarded full release. The simulated experiment shows a statistically significant positive conversion difference and a positive confidence interval. Roll out to a limited share first, monitor conversion alongside payment success, fraud/abuse, onboarding completion time, support contacts and early retention, and keep a holdout group. Expand only if the guardrail metrics remain healthy.

## Caveats
This is synthetic data generated with seed 77, not a live customer experiment. Group allocation is randomized but uneven (A: 1,443; B: 1,557); county distribution should be reviewed as the notebook's balance check reports. The confidence interval is a normal-approximation interval for the difference in proportions. Statistical significance does not establish long-term retention, revenue or profitability impact. The transaction generator also creates **3,737 of 12,000 transactions (31.14%) dated before the associated user's signup; these are retained in raw ledger KPIs but excluded from RFM and cohort lifecycle calculations.
