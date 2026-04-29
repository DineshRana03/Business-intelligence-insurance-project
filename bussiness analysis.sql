CREATE TABLE policy_sales (
customer_id INT,
vehicle_id INT,
vehicle_value INT,
policy_purchase_date DATE,
policy_tenure INT,
premium INT,
policy_start_date DATE,
policy_end_date DATE
);

CREATE TABLE claims_data (
claim_id INT,
customer_id INT,
vehicle_id VARCHAR(20),
claim_amount INT,
claim_date DATE,
claim_type INT
);

### 1.	Calculate the total premium collected during the year 2024. 

SELECT SUM(premium) AS total_premium_2024
FROM policy_sales
WHERE policy_purchase_date BETWEEN '2024-01-01' AND '2024-12-31';

###2.	Calculate the total claim cost for each year (2025 and 2026) with a monthly breakdown. 

SELECT 
EXTRACT(YEAR FROM claim_date) AS year,
EXTRACT(MONTH FROM claim_date) AS month,
SUM(claim_amount) AS total_claim_cost
FROM claims_data
GROUP BY year, month
ORDER BY year, month;

###3.	Calculate the claim cost to premium ratio for each policy tenure (1, 2, 3, and 4 years). 

SELECT 
p.policy_tenure,
SUM(c.claim_amount) AS total_claims,
SUM(p.premium) AS total_premium,
SUM(c.claim_amount) * 1.0 / SUM(p.premium) AS claim_premium_ratio
FROM policy_sales p
JOIN claims_data c
ON p.customer_id = c.customer_id
AND p.vehicle_id = p.vehicle_id
GROUP BY p.policy_tenure
ORDER BY p.policy_tenure;

###4.	Calculate the claim cost to premium ratio by the monthin which the policy was sold (January–December 2024). 

SELECT 
EXTRACT(MONTH FROM p.policy_purchase_date) AS sale_month,
SUM(c.claim_amount) AS claims,
SUM(p.premium) AS premium,
SUM(c.claim_amount) * 1.0 / SUM(p.premium) AS claim_ratio
FROM policy_sales p
JOIN claims_data c
ON p.customer_ID = c.customer_ID
AND p.vehicle_ID = p.vehicle_ID
GROUP BY sale_month
ORDER BY sale_month;

###5.	If every vehicle that has not yet made a claim eventually files exactly one claim during the remaining policy tenure, estimate the total potential claim liability. 

SELECT 
COUNT(*) * 10000 AS future_claim_liability
FROM policy_sales
WHERE vehicle_id NOT IN (
SELECT vehicle_id :: integer FROM claims_data
);

###6.	Assume daily premium = Total Premium ÷ Total Policy Tenure Days. Based on this: 

SELECT 
customer_id,
vehicle_id,
premium,
policy_start_date,
policy_end_date,
(policy_end_date - policy_start_date) AS tenure_days
FROM policy_sales;

SELECT 
SUM(
LEAST(policy_end_date,
DATE '2026-02-28') - policy_start_date
) * premium AS earned_premium
FROM policy_sales
WHERE policy_start_date <= DATE '2026-02-28';

### bonus query
1.	Identify which policy tenure appears most profitable and explain why. 

SELECT 
DATE_TRUNC('month', claim_date) AS month,
SUM(claim_amount) AS total_claims
FROM claims_data
GROUP BY month
ORDER BY month;


SELECT * FROM policy_sales;

SELECT * FROM claims_data;
