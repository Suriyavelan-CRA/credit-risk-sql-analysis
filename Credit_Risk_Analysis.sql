CREATE DATABASE credit_portfolio;
USE credit_portfolio;
CREATE TABLE borrowers (
    borrower_id INT AUTO_INCREMENT PRIMARY KEY,
    serious_dlqin2yrs TINYINT,
    revolving_utilization FLOAT,
    age INT, 	
    times_30_59_days_late INT,
    debt_ratio FLOAT,
    monthly_income FLOAT,
    open_credit_lines INT,
    times_90_days_late INT,
    real_estate_loans INT,
    times_60_89_days_late INT,
    dependents INT
);
USE credit_portfolio;
TRUNCATE TABLE borrowers;
USE credit_portfolio;
SELECT COUNT(*) FROM borrowers;
TRUNCATE TABLE borrowers;
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN monthly_income IS NULL THEN 1 ELSE 0 END) AS null_income,
    SUM(CASE WHEN dependents IS NULL THEN 1 ELSE 0 END) AS null_dependents
FROM borrowers;
SET SQL_SAFE_UPDATES = 0;

DELETE FROM borrowers
WHERE age < 18 OR age > 100;

DELETE FROM borrowers
WHERE revolving_utilization > 10;

SET SQL_SAFE_UPDATES = 1;
SELECT COUNT(*) FROM borrowers;
SELECT
    COUNT(*) AS total_borrowers,
    SUM(serious_dlqin2yrs) AS total_defaults,
    ROUND(SUM(serious_dlqin2yrs) * 100.0 / COUNT(*), 2) AS default_rate_pct
FROM borrowers;
SELECT
    CASE
        WHEN age < 30 THEN 'Below 30'
        WHEN age BETWEEN 30 AND 45 THEN '30-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        ELSE 'Above 60'
    END AS age_band,
    COUNT(*) AS borrowers,
    ROUND(AVG(serious_dlqin2yrs) * 100, 2) AS default_rate_pct
FROM borrowers
GROUP BY age_band
ORDER BY default_rate_pct DESC;
SELECT
    CASE
        WHEN debt_ratio < 0.2 THEN 'Low'
        WHEN debt_ratio BETWEEN 0.2 AND 0.5 THEN 'Medium'
        WHEN debt_ratio BETWEEN 0.5 AND 1.0 THEN 'High'
        ELSE 'Very High'
    END AS debt_bucket,
    COUNT(*) AS borrowers,
    ROUND(AVG(serious_dlqin2yrs) * 100, 2) AS default_rate_pct
FROM borrowers
GROUP BY debt_bucket
ORDER BY default_rate_pct DESC;
ALTER TABLE borrowers ADD COLUMN risk_segment VARCHAR(20);
SELECT
    risk_segment,
    COUNT(*) AS borrowers,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM borrowers), 2) AS portfolio_pct,
    ROUND(AVG(debt_ratio), 2) AS avg_debt_ratio,
    ROUND(AVG(monthly_income), 0) AS avg_income,
    ROUND(AVG(serious_dlqin2yrs) * 100, 2) AS default_rate_pct
FROM borrowers
GROUP BY risk_segment
ORDER BY default_rate_pct DESC;
SELECT
    borrower_id,
    age,
    monthly_income,
    debt_ratio,
    revolving_utilization,
    times_30_59_days_late,
    serious_dlqin2yrs
FROM borrowers
WHERE
    times_30_59_days_late >= 2
    AND debt_ratio > 0.5
    AND revolving_utilization > 0.7
    AND serious_dlqin2yrs = 0
ORDER BY debt_ratio DESC
LIMIT 100;
SELECT
    borrower_id,
    risk_segment,
    monthly_income,
    RANK() OVER (PARTITION BY risk_segment ORDER BY monthly_income DESC) AS income_rank
FROM borrowers
LIMIT 100;
SET SQL_SAFE_UPDATES = 0;
UPDATE borrowers
SET risk_segment =
    CASE
        WHEN times_90_days_late >= 2 THEN 'High Risk'
        WHEN times_60_89_days_late >= 2
          OR times_30_59_days_late >= 3 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END;
SET SQL_SAFE_UPDATES = 1;
SELECT risk_segment, COUNT(*) 
FROM borrowers 
GROUP BY risk_segment;
SELECT
    borrower_id,
    risk_segment,
    monthly_income,
    RANK() OVER (PARTITION BY risk_segment ORDER BY monthly_income DESC) AS income_rank
FROM borrowers
LIMIT 100;
SELECT
    age,
    COUNT(*) AS borrowers,
    SUM(serious_dlqin2yrs) AS defaults,
    SUM(SUM(serious_dlqin2yrs)) OVER (ORDER BY age) AS cumulative_defaults
FROM borrowers
GROUP BY age
ORDER BY age;
SELECT COUNT(*) AS at_risk_non_defaulted
FROM borrowers
WHERE debt_ratio > (SELECT AVG(debt_ratio) FROM borrowers)
AND serious_dlqin2yrs = 0
AND times_30_59_days_late > 0;
CREATE VIEW portfolio_summary AS
SELECT
    risk_segment,
    COUNT(*) AS total_borrowers,
    ROUND(AVG(monthly_income), 0) AS avg_income,
    ROUND(AVG(debt_ratio), 3) AS avg_debt_ratio,
    ROUND(AVG(revolving_utilization), 3) AS avg_utilization,
    ROUND(AVG(serious_dlqin2yrs) * 100, 2) AS default_rate_pct
FROM borrowers
GROUP BY risk_segment;
SELECT * FROM portfolio_summary;


