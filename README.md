# PesaPap Growth Analytics

## Project summary
This project analyses PesaPap's synthetic Kenyan digital-payments dataset to understand transaction performance, customer value, acquisition, retention and a simplified-sign-up A/B experiment. The dataset is generated deterministically with seed `77`.

## Data and database tables
Run `python generate_data.py` to create the three CSV files in the project root. The notebook loads them into `pesapap.db`.

| Table | Grain | Primary key | Foreign keys | Description |
|---|---|---|---|---|
| `users` | One row per registered user | `user_id` | — | Signup date, county and acquisition channel |
| `transactions` | One row per transaction | `txn_id` | `user_id` → `users.user_id` | Transaction date, product and transaction amount |
| `experiment` | One row per experiment participant | `user_id` | `user_id` → `users.user_id` | Randomized group and binary conversion outcome |

The CSV files are generated inputs and are not committed; run the generator before running the notebook.

## How to run
1. Install Python 3.10+.
2. Install dependencies: `pip install -r requirements.txt`.
3. Generate the data: `python generate_data.py`.
4. Open `pesapap_analysis.ipynb` in Jupyter and run all cells from top to bottom.
5. SQL answers are also saved in `sql/queries.sql`. The notebook executes the validation query and all eight business queries using `pd.read_sql`.

## Data-quality decision
Some transaction dates precede the associated user's signup date. The validation query quantifies these records. They are retained in the raw transaction table for transparent reporting, but excluded from user-lifecycle calculations (RFM and cohort retention) because a user cannot transact before registering. Revenue and transaction KPIs describe the supplied transaction ledger and are not silently altered.

## Headline recommendation
The simulated experiment recorded 13.81% conversion in Group B versus 10.46% in Group A (relative lift 31.96%; chi-square p=0.0052; approximate 95% CI for absolute lift [1.01, 5.67] percentage points). The memo recommends a monitored, staged rollout with guardrails; this is synthetic evidence, not a production forecast. The recommendation in `reports/growth_memo.md` is populated from the reproducible analysis.
