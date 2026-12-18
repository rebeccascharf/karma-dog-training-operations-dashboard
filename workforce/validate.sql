-- SQLite CLI. Run from the repository root with sqlite3 :memory: < workforce/validate.sql
.bail on
.mode csv
CREATE TABLE bookings(city TEXT,service_date TEXT,service TEXT,trainer TEXT,
 canceled INTEGER CHECK(canceled IN(0,1)),minutes INTEGER CHECK(minutes>0),
 payment INTEGER,pre_hire INTEGER CHECK(pre_hire IN(0,1)));
.import --skip 1 workforce/bookings.csv bookings
.headers on
.mode column

-- One row per scheduled booking. The date is the scheduled service date.
SELECT count(*) AS bookings, sum(canceled) AS canceled,
 round(100.0*avg(canceled),2) AS rate_pct, sum(minutes)/60.0 AS booked_hours,
 sum(minutes*canceled)/60.0 AS canceled_hours, sum(payment) AS payments_usd,
 sum(payment*canceled) AS canceled_usd, sum(pre_hire) AS before_hire
FROM bookings;

SELECT trainer, count(*) AS bookings, sum(canceled) AS cancellations,
 round(100.0*avg(canceled),2) AS rate_pct
FROM bookings GROUP BY trainer ORDER BY cancellations DESC, trainer;

SELECT substr(service_date,1,4) AS year, (cast(substr(service_date,6,2) AS INTEGER)+2)/3 AS quarter,
 count(*) AS bookings, sum(canceled) AS cancellations
FROM bookings GROUP BY year,quarter ORDER BY year,quarter;

SELECT service, count(*) AS bookings, sum(canceled) AS cancellations
FROM bookings GROUP BY service ORDER BY bookings DESC;

-- Provide the complete selector domains so zero-row combinations remain visible.
CREATE VIEW checks AS
WITH cities(c) AS (SELECT DISTINCT city FROM bookings UNION SELECT 'San Antonio' UNION SELECT 'All'),
 years(y) AS (SELECT DISTINCT substr(service_date,1,4) FROM bookings UNION SELECT 'All'),
 services(s) AS (SELECT DISTINCT service FROM bookings UNION SELECT 'All'),
 flags(f) AS (VALUES('All'),('Before hire'),('On or after hire'))
SELECT c,y,s,f,count(b.service_date) AS bookings,count(b.service_date)-coalesce(sum(canceled),0) AS kept,
 coalesce(sum(canceled),0) AS cancellations,round(100.0*avg(canceled),2) AS rate_pct,
 coalesce(sum(minutes),0)/60.0 AS hours,coalesce(sum(minutes*canceled),0)/60.0 AS canceled_hours,
 coalesce(sum(payment),0) AS payments,coalesce(sum(payment*canceled),0) AS canceled_payments,
 coalesce(sum(pre_hire),0) AS before_hire
FROM cities CROSS JOIN years CROSS JOIN services CROSS JOIN flags
LEFT JOIN bookings b ON (c='All' OR c=city) AND (y='All' OR y=substr(service_date,1,4))
 AND (s='All' OR s=service) AND (f='All' OR pre_hire=(f='Before hire'))
GROUP BY c,y,s,f;

CREATE TABLE expected(c TEXT,y TEXT,s TEXT,f TEXT,bookings INTEGER,kept INTEGER,cancellations INTEGER,
 rate_pct REAL,hours REAL,canceled_hours REAL,payments INTEGER,canceled_payments INTEGER,before_hire INTEGER);
.mode csv
.import --skip 1 workforce/expected.csv expected
UPDATE expected SET rate_pct=NULL WHERE rate_pct='';
.mode column
WITH missing AS (SELECT * FROM expected EXCEPT SELECT * FROM checks),
 unexpected AS (SELECT * FROM checks EXCEPT SELECT * FROM expected)
SELECT (SELECT count(*) FROM checks) AS combinations,
 (SELECT count(*) FROM checks WHERE bookings=0) AS empty_selections,
 (SELECT count(*) FROM missing) AS missing_results,
 (SELECT count(*) FROM unexpected) AS unexpected_results;
