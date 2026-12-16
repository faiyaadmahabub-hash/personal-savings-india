# Personal savings goals in India

**What should a budgeting app suggest when someone sets a monthly savings goal?** Start with income and expenses, then suggest a fixed amount the person can adjust. In our sample, a target expressed in money tracked estimated savings more closely than a target expressed as a percentage of income.

I led a four-person data management project in 2025. I prepared the sample in SAS, calculated expenses and estimated savings, analysed their relationship and explored how regression could support personalised budgets. The goal and demographic comparisons below are team findings.

## What the numbers tell us

| Comparison | Original SAS report, 3,000 records | Full file check, 20,000 records |
|---|---:|---:|
| Correlation of estimated savings with a monthly target amount | 0.905 | 0.906 |
| Correlation with a target percentage | 0.702 | 0.681 |
| Variation in estimated savings explained by city tier alone | 5.12% | 4.25% |
| Variation explained by occupation alone | 0.03% | 0.01% |

The full file includes the original sample. This check asks whether the same patterns hold when all rows are included. It is not an independent validation set.

**City tier gives a clue, but most variation remains unexplained.** In the team report, city tier explained more than age group or occupation. A budgeting tool could ask people to confirm their actual rent and other costs before suggesting a target. Assigning everyone in a city the same savings rate would ignore most of the differences we saw.

**Savings are estimates.** We subtracted 11 monthly expense categories from income. That calculation measures the amount left over. It cannot show what people actually deposited or whether changing a goal would change their behaviour. Both the amount target and the amount left over depend on income, which can strengthen the correlation.

## How the analysis works

1. Draw a 15% simple random sample from the 20,000 rows with SAS `PROC SURVEYSELECT` and seed 123.
2. Add housing, loan repayments, insurance, groceries, transport, eating out, entertainment, utilities, healthcare, education and miscellaneous costs. Subtract the total from income before rounding to two decimals.
3. Inspect missing values and the distribution. Keep negative balances in the comparisons. The full file contains 112 such records.
4. Compare the two targets with Pearson correlations. Use separate one-way analyses of variance to compare groups.

The source is [Indian Personal Finance and Spending Habits on Kaggle](https://www.kaggle.com/datasets/shriyashjagtap/indian-personal-finance-and-spending-habits). Download and extract `data.csv` locally. The repository contains no individual financial records.

## Run the analysis

[analysis.sas](analysis.sas) adapts my sampling, preparation and exploratory code and reconstructs the team comparisons. Set `csv_path` before running it in SAS with SAS/STAT. The sample figures above come from the original coursework report (figures 2.13 and 2.20). The portable script has not been rerun in SAS. The age-group cutoffs are omitted because they could not be confirmed.

[check.py](check.py) runs a separate calculation on all rows using Python 3.10 or later and the standard library.

```sh
python check.py path/to/data.csv
```

The script prints the input hash, record count, correlations, shares of variation and number of negative balances. [See the saved output](full-file-check.txt).
