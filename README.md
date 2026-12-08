# PesaPap Growth Analytics

SQL, KPI, customer and experiment analysis for PesaPap, a fictional Kenyan digital-payments start-up. The data is simulated (seed 77).

## Headline recommendation
**Roll out the simplified sign-up screen (B) in stages, with a 10% hold-out.**
Conversion was 13.81% for B against 10.46% for A: +3.34 points, 32.0% relative lift, p = 0.0061, 95% CI +1.01 to +5.67 points.

## Data quality finding
3,737 of 12,000 transactions (31.1%) are dated before the user's signup date. They are excluded through the SQL view `valid_txns`; raw tables are unchanged.

## Tables

| Table | Rows | Columns | Primary key | Foreign key |
|---|---|---|---|---|
| `users` | 3,000 | user_id, signup_date, county, acquisition_channel | `user_id` | none |
| `transactions` | 12,000 | txn_id, user_id, txn_date, product, amount | `txn_id` | `user_id` → `users.user_id` |
| `experiment` | 3,000 | user_id, group, converted | `user_id` | `user_id` → `users.user_id` |

These are logical keys. The tables are loaded with `pandas.to_sql`, which does not enforce constraints in SQLite.

## How to run
```bash
pip install -r requirements.txt
pip install jupyter
jupyter notebook pesapap_analysis.ipynb
```
Then choose **Restart Kernel and Run All Cells**. The notebook runs `generate_data.py`, builds `pesapap.db` and runs the queries.

## Files
- `generate_data.py`: dataset generator
- `sql/queries.sql`: validation query and questions a–h
- `pesapap_analysis.ipynb`: analysis with outputs
- `reports/growth_memo.md`: one-page recommendation

## Assumptions
- Questions a–h are the Lab 5.1 tasks applied to PesaPap data: county replaces branch and transaction value replaces revenue. The product threshold is 2,000 transactions, because every product exceeds 200.
- RFM and cohort retention follow the course method (Section 5.8), applied to valid transactions only.
- Amounts are transaction value in KES, not company revenue.
