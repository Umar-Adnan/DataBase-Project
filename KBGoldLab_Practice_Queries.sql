-- ============================================================
--  KB Gold Test Laboratory - Practice SQL Queries (SSMS)
--  Run KBGoldLab_Database.sql first
--  Student: Muhammad Umar Adnan, Saboor Arif & Nauman Naseer 
--  Roll No  F2024266564         ,F2024266553 & F2024266574
-- ============================================================

USE KBGoldLabDB;
GO

-- Q1: All customers
SELECT customer_id, full_name, phone, address FROM Customer;

-- Q2: Completed tests
SELECT test_id, customer_id, weight_grams, purity_percent, karat_calculated, test_date
FROM GoldTest WHERE status = 'Completed';

-- Q3: Active gold rate
SELECT rate_id, rate_per_gram_pkr, source, effective_from
FROM GoldRate WHERE is_active = 1;

-- Q4: Customer with completed tests (INNER JOIN)
SELECT c.full_name, c.phone, gt.test_id, gt.weight_grams, gt.purity_percent, gt.test_date
FROM GoldTest gt INNER JOIN Customer c ON gt.customer_id = c.customer_id
WHERE gt.status = 'Completed';

-- Q5: Invoice with customer and operator
SELECT i.invoice_id, c.full_name AS customer_name, u.full_name AS operator_name,
       gt.weight_grams, i.total_amount, i.generated_at
FROM Invoice i
INNER JOIN GoldTest gt ON i.test_id = gt.test_id
INNER JOIN Customer c ON gt.customer_id = c.customer_id
INNER JOIN Users u ON gt.operator_id = u.user_id;

-- Q6: WhatsApp delivery per invoice
SELECT i.invoice_id, c.full_name, w.phone_number, w.status, w.sent_at
FROM WhatsAppDeliveryLog w
INNER JOIN Invoice i ON w.invoice_id = i.invoice_id
INNER JOIN GoldTest gt ON i.test_id = gt.test_id
INNER JOIN Customer c ON gt.customer_id = c.customer_id;

-- Q7: Users with roles
SELECT u.full_name, u.email, r.role_name
FROM Users u INNER JOIN Role r ON u.role_id = r.role_id;

-- Q8: Role permissions
SELECT r.role_name, p.permission_name
FROM Role r
INNER JOIN RolePermission rp ON r.role_id = rp.role_id
INNER JOIN Permission p ON rp.permission_id = p.permission_id
ORDER BY r.role_name, p.permission_name;

-- Q9: Total revenue
SELECT SUM(total_amount) AS total_revenue FROM Invoice;

-- Q10: Tests per operator
SELECT u.full_name AS operator_name, COUNT(gt.test_id) AS total_tests
FROM GoldTest gt INNER JOIN Users u ON gt.operator_id = u.user_id
GROUP BY u.full_name;

-- Q11: Average purity per customer
SELECT c.full_name, AVG(gt.purity_percent) AS avg_purity
FROM GoldTest gt INNER JOIN Customer c ON gt.customer_id = c.customer_id
WHERE gt.status = 'Completed' GROUP BY c.full_name;

-- Q12: Monthly revenue
SELECT YEAR(generated_at) AS yr, MONTH(generated_at) AS mn,
       COUNT(*) AS invoice_count, SUM(total_amount) AS monthly_revenue
FROM Invoice GROUP BY YEAR(generated_at), MONTH(generated_at)
ORDER BY yr, mn;

-- Q13: Customers with more than one test (subquery)
SELECT full_name, phone FROM Customer
WHERE customer_id IN (
    SELECT customer_id FROM GoldTest GROUP BY customer_id HAVING COUNT(*) > 1);

-- Q14: Invoices above average total
SELECT gt.test_id, i.total_amount FROM GoldTest gt
INNER JOIN Invoice i ON gt.test_id = i.test_id
WHERE i.total_amount > (SELECT AVG(total_amount) FROM Invoice);

-- Q15: Operators who generated invoices
SELECT DISTINCT u.full_name FROM Users u
WHERE u.user_id IN (SELECT generated_by FROM Invoice);

-- Q16: View - daily test summary
CREATE OR ALTER VIEW vw_DailyTestSummary AS
SELECT CAST(test_date AS DATE) AS test_day, COUNT(*) AS tests_count,
       SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_count
FROM GoldTest GROUP BY CAST(test_date AS DATE);
SELECT * FROM vw_DailyTestSummary;

-- Q17: View - operator performance
CREATE OR ALTER VIEW vw_OperatorPerformance AS
SELECT u.full_name AS operator_name, COUNT(gt.test_id) AS tests_done,
       SUM(i.total_amount) AS revenue_generated
FROM Users u INNER JOIN GoldTest gt ON u.user_id = gt.operator_id
LEFT JOIN Invoice i ON gt.test_id = i.test_id GROUP BY u.full_name;
SELECT * FROM vw_OperatorPerformance;

-- Q18: Latest test date per customer
SELECT c.full_name, MAX(gt.test_date) AS latest_test_date
FROM Customer c INNER JOIN GoldTest gt ON c.customer_id = gt.customer_id
GROUP BY c.full_name;

-- Q19: Failed WhatsApp deliveries
SELECT c.full_name, c.phone, w.status, w.sent_at
FROM WhatsAppDeliveryLog w
INNER JOIN Invoice i ON w.invoice_id = i.invoice_id
INNER JOIN GoldTest gt ON i.test_id = gt.test_id
INNER JOIN Customer c ON gt.customer_id = c.customer_id
WHERE w.status = 'Failed';

-- Q20: Audit log with user names
SELECT u.full_name, a.action, a.table_name, a.record_id, a.logged_at
FROM AuditLog a INNER JOIN Users u ON a.user_id = u.user_id
ORDER BY a.logged_at DESC;
GO
