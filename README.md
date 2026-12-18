# Karma Dog Training | Workforce Planning & Operations Analytics

[**Explore the interactive Tableau dashboard**](https://public.tableau.com/app/profile/rebecca.scharf/viz/KarmaDogTrainingWorkforcePlanningOperationsAnalytics/KarmaWorkforceplanning) · [SQL validation](workforce/validate.sql) · [Synthetic data](workforce/bookings.csv)

**Where should a scheduler investigate cancellations first?** Across 2,500 bookings, the trainer with the highest cancellation rate had 10 cancellations. The trainer with the largest number had 69. The choice of metric changes where a manager starts looking.

This portfolio case uses synthetic data for January 29, 2024 through June 30, 2026. All trainer codes and business figures are simulated. No employer or client records are represented.

![Workforce dashboard showing 2,500 bookings, 388 cancellations, quarterly demand, service volume and the hire-date check](workforce/overview.jpg)

## What the scheduler can do

| Finding | Next decision |
|---|---|
| T001 had 69 cancellations across 489 bookings (14.11%). T012 had 10 across 47 (21.28%). | Start with T001 to investigate the largest volume of canceled appointments. Compare service mix, lead times and cancellation reasons before attributing differences to trainers. |
| Private Training accounted for 984 bookings (39.36%) and 146 cancellations. | Review rebooking and waitlist records for this service before expanding coverage. |
| Canceled appointments represented 332.5 of 2,121 booked hours. | Check which slots were refilled. Estimating unused labor requires attendance, shift and group-class records. |
| Recorded payments totaled $734,600, including $33,110 linked to cancellations. | Reconcile deposits, refunds and credits before estimating earned revenue or financial loss. |

![Trainer rankings by cancellation count and cancellation rate with booking totals available on hover in Tableau](workforce/trainers.jpg)

## Try the filters

Select **Service year → 2026**. The dashboard should show 1,336 bookings, 217 cancellations and a 16.24% cancellation rate across two quarters. Reset the year to **(All)**, then select **City → Austin** for 1,100 bookings and 161 cancellations. Hover over a trainer bar to check the denominator.

The city, service year, service and hire-date controls apply across all ten worksheets. City follows the trainer's assigned location. San Antonio is in the site list but has no matching bookings. An empty selection has no defined cancellation rate.

## Data quality and method

The source model links sessions to payments by session ID, sessions to trainers by trainer ID, and trainers to locations by location ID. Each booking matched one payment with the same client ID in this sample. The [analysis file](workforce/bookings.csv) keeps one row per booking and removes names and client identifiers.

- **Cancellation rate** divides canceled bookings by selected bookings. The overall rate is 388 / 2,500 = 15.52%. A booking without a cancellation flag does not establish attendance.
- **Booked hours** sum scheduled minutes across all bookings and divide by 60. The first quarter of 2024 is partial.
- **Hire-date check** flags 69 service dates earlier than the assigned trainer's hire date. These are separate from T001's 69 cancellations. Excluding the flagged dates leaves 377 cancellations across 2,431 bookings (15.51%). The overall result barely changes, though individual assignments still need review.

## Reproduce the results

From the repository root, run the following with a recent SQLite command-line shell.

```sh
sqlite3 :memory: < workforce/validate.sql
```

The script reads [bookings.csv](workforce/bookings.csv), returns the headline KPIs and grouped results, then compares all 360 filter combinations against [expected.csv](workforce/expected.csv). The final row should show 360 combinations, 113 empty selections and zero missing or unexpected results. These are data checks. The Tableau interface was spot-checked separately.

| CSV field | Definition |
|---|---|
| city, trainer | Assigned city and synthetic trainer code |
| service_date, service | Scheduled date in YYYY-MM-DD format and service category |
| canceled, pre_hire | Binary flags, with 1 indicating cancellation or a service date before hire |
| minutes, payment | Scheduled duration in minutes and recorded payment in USD |

## Project history

The [original operations analysis](archive/operations-efficiency/) and the workforce dashboard use the same 2,500 synthetic bookings. The current dashboard focuses on scheduling and cancellations. The earlier work also examines trainer workload, service payments and outcome scores.

- [Original workbook](archive/operations-efficiency/Karma%20Dog%20Training%20Operations%20Efficiency%20Dashboard.twbx) · [Dashboard preview](archive/operations-efficiency/dashboard_overview.jpg)
- [Exploratory SQL](archive/operations-efficiency/operations_analysis_queries.sql) · [Query results](archive/operations-efficiency/sql-screenshots/)

The referral analysis uses a separate client table. The earlier workbook averages scores across all bookings, while some SQL queries exclude cancellations. Use the [current validation script](workforce/validate.sql) for the published workforce metrics.
