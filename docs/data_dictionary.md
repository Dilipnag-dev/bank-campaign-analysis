# Data dictionary

## `dw.fact_contact` (one row per customer contacted in a campaign)
| Column | Meaning |
|---|---|
| contact_id | Position of the row in the source file |
| month_start | Campaign month (year rebuilt from row order) |
| profile_key | Link to the customer profile (age band, job, marital status, education, loans) |
| channel_key | Mobile or Landline |
| previous_outcome_key | New customer, Said no before, or Said yes before |
| day_of_week | Day of the last call |
| calls_this_campaign | Calls made to this customer in this campaign |
| calls_band | 1 to 9, or 10+ |
| previous_contacts, days_since_previous | Contacts before this campaign; days since the last one (blank = never) |
| call_duration_sec | Length of the last call. Known only after the call: never used to explain sign-ups |
| subscribed | 1 if the customer opened a term deposit |

## Dimensions
- `dim_month`: month, year, label, and the economic indicators for that month (Euribor 3-month rate, employment variation rate, consumer price and confidence indexes, employees).
- `dim_customer_profile`: a junk dimension with one row per distinct combination of age band, job, marital status, education, credit default, housing loan and personal loan.
- `dim_channel`, `dim_previous_outcome`: small lookup tables.
