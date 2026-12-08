# Memo: Simplified onboarding screen

**To:** Head of Growth  **Subject:** Roll-out decision for screen B

## Result
Screen B converted **13.81%** of users (215 of 1,557) against **10.46%** for the current screen A (151 of 1,443).
This is **+3.34 percentage points**, a **32.0% relative lift** (chi-square p = 0.0061; 95% CI +1.01 to +5.67 points).
A gap this large would be unlikely if the two screens performed the same.

## Impact
PesaPap's data shows 3,000 signups over 120 days, about 750 a month. If that volume continues and the lift holds:

| Scenario | Extra conversions per month | Per year |
|---|---|---|
| Low end of 95% CI (+1.01 points) | about 8 | about 90 |
| Observed (+3.34 points) | about 25 | about 300 |
| High end of 95% CI (+5.67 points) | about 43 | about 510 |

We have not put a shilling figure on this: the data has no fee revenue, build cost or value of a converted user.

For context, valid activity from 15 January to 13 June was 8,263 transactions worth KES 10.96 million from 2,716 active users.

## Recommendation
**Roll out screen B, in stages.**
1. Release to most new users, keeping a 10% hold-out on screen A for at least four weeks.
2. Track conversion, first transaction within 30 days, drop-off or errors at sign-up, and fraud or identity-check failures.
3. Stop and review if B's conversion falls to A's level or any of the risk measures worsens.
4. Before the release, confirm the definition of "converted" and estimate the cost and the value of a conversion.

## Caveats
- **What "converted" means is not documented,** and there are no exposure dates, test duration or planned sample size.
- **Group sizes are uneven** (1,443 against 1,557; p = 0.037 against a 50/50 split). County, channel and signup month are balanced, but the assignment process should be checked.
- **Quality of conversions is unknown.** More conversions do not guarantee more transactions or retained users.
- **Data quality:** 3,737 transactions (31.1% of count, 31.4% of value) were dated before signup and excluded from activity figures. This needs fixing at source. It does not change the experiment counts, which do not use transaction data.
- **The data is simulated** for this exercise, so conclusions illustrate the method rather than real customer behaviour.
