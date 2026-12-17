-- OVERALL SALES PERFORMANCE --
CREATE DATABASE sales_performance_analysis;

CREATE TABLE sales_data;

USE sales_performance_analysis;

-- 1. Total number of Orders
SELECT COUNT(*) AS total_orders
FROM sales_data;

-- 2. Order Status Breakdown
SELECT
    `Order Status`,
    COUNT(*) AS total_orders
FROM sales_data
GROUP BY `Order Status`;

-- 3. Overall Sales Summary
SELECT 
	SUM(`Gross Sales`) AS total_gross_sales,
	SUM(`Discount Amount`) AS total_discount,
    SUM(`Net Revenue`) AS total_net_revenue,
    SUM(`Gross Profit`) AS total_gross_profit
FROM sales_data;


-- REVENUE AND PROFITABILITY ANALYSIS --

-- 4. Revenue and profitability Summary
SELECT
	ROUND(SUM(`Gross Sales`), 2) AS gross_sales,
    ROUND(SUM(`Discount Amount`), 2) AS total_discount,
	ROUND(SUM(`Net Revenue`), 2) AS net_revenue,
    ROUND(SUM(`Total Cost`), 2) AS total_cost,
    ROUND(SUM(`Gross Profit`), 2) AS gross_profit
FROM sales_data;

-- 5. Overall Profit Margin
SELECT
    ROUND(
        SUM(`Gross Profit`) / NULLIF(SUM(`Net Revenue`), 0) * 100,
        2
    ) AS overall_profit_margin_pct
FROM sales_data;

-- 6. Revenue and Profit by Order Status
SELECT
	`Order Status`,
    ROUND(SUM(`Net Revenue`), 2) AS net_revenue,
    ROUND(SUM(`Gross Profit`), 2) AS gross_profit
FROM sales_data
GROUP BY `Order Status`;

-- 7. Discount Impact
SELECT
    ROUND(SUM(`Discount Amount`), 2) AS total_discount,
    ROUND(
        SUM(`Discount Amount`) / NULLIF(SUM(`Gross Sales`), 0) * 100,
        2
    ) AS discount_percentage
FROM sales_data;


-- REGIONAL PERFORMANCE ANALYSIS --

-- 8. Revenue and Profit By Region
SELECT
	`Region`,
    ROUND(SUM(`Net Revenue`), 2) AS net_revenue,
    ROUND(SUM(`Gross Profit`), 2) AS gross_profit
FROM sales_data
GROUP BY `Region`;

-- 9. Order Count by Region
SELECT 
	`Region`,
    COUNT(*) AS total_orders
FROM sales_data
GROUP BY `Region`
ORDER BY total_orders DESC;

-- 10. Cancellation Count and Rate by Region
SELECT
    Region,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN `Order Status` = 'Cancelled' THEN 1 ELSE 0 END)
        AS cancelled_orders,
    ROUND(
        SUM(CASE WHEN `Order Status` = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS cancellation_rate_pct
FROM sales_data
GROUP BY Region
ORDER BY cancellation_rate_pct DESC;

-- 11. Profit Margin By Region
SELECT
    Region,
    ROUND(
        SUM(`Gross Profit`) / NULLIF(SUM(`Net Revenue`), 0) * 100,
        2
    ) AS profit_margin_pct
FROM sales_data
GROUP BY Region
ORDER BY profit_margin_pct DESC;


-- PRODUCT PERFORMANCE ANALYSIS

-- 12. Revenue and profit by product
SELECT
    `Product`,
    ROUND(SUM(`Net Revenue`), 2) AS net_revenue,
    ROUND(SUM(`Gross Profit`), 2) AS gross_profit
FROM sales_data
GROUP BY `Product`
ORDER BY net_revenue DESC;

-- 13. Quantity sold by product
SELECT
    `Product`,
    SUM(`Quantity`) AS total_quantity_sold
FROM sales_data
WHERE `Order Status` = 'Completed'
GROUP BY `Product`
ORDER BY total_quantity_sold DESC;

-- 14. Product-wise order count
SELECT
    `Product`,
    COUNT(*) AS total_orders
FROM sales_data
GROUP BY `Product`
ORDER BY total_orders DESC;

-- 15. Product-wise cancellation analysis
SELECT
    `Product`,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN `Order Status` = 'Cancelled' THEN 1 ELSE 0 END)
        AS cancelled_orders,
    ROUND(
        SUM(CASE WHEN `Order Status` = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS cancellation_rate_pct
FROM sales_data
GROUP BY `Product`
ORDER BY cancellation_rate_pct DESC;


-- SALES REPRESENTATIVE PERFORMANCE

-- 16. Revenue and Profit by Sales Representative
SELECT
	`Sales Rep`,
    ROUND(SUM(`Net Revenue`), 2) AS net_revenue,
    ROUND(SUM(`Gross Profit`), 2) AS gross_profit
FROM sales_data
GROUP BY `Sales Rep`
ORDER BY net_revenue DESC;
 
 -- 17. Sales Representative Order Count
SELECT
    `Sales Rep`,
    COUNT(*) AS total_orders
FROM sales_data
GROUP BY `Sales Rep`
ORDER BY total_orders DESC;

-- 18. Corrected sales target achievement
SELECT
    `Sales Rep`,
    ROUND(SUM(monthly_revenue), 2) AS net_revenue,
    ROUND(SUM(monthly_target), 2) AS total_target,
    ROUND(
        SUM(monthly_revenue) /
        NULLIF(SUM(monthly_target), 0) * 100,
        2
    ) AS target_achievement_pct
FROM (
    SELECT
        `Sales Rep`,
        `Month`,
        SUM(
            CASE
                WHEN `Order Status` = 'Completed'
                THEN `Net Revenue`
                ELSE 0
            END
        ) AS monthly_revenue,
        MAX(`Monthly Target (Rep)`) AS monthly_target
    FROM sales_data
    GROUP BY `Sales Rep`, `Month`
) AS monthly_summary
GROUP BY `Sales Rep`
ORDER BY target_achievement_pct DESC;

-- 19. Sales representative cancellation analysis
SELECT
    `Sales Rep`,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN `Order Status` = 'Cancelled' THEN 1 ELSE 0 END)
        AS cancelled_orders,
    ROUND(
        SUM(CASE WHEN `Order Status` = 'Cancelled' THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
        2
    ) AS cancellation_rate_pct
FROM sales_data
GROUP BY `Sales Rep`
ORDER BY cancellation_rate_pct DESC;


-- CANCELLATION AND REVENUE LEAKAGE ANALYSIS

-- 20. Financial impact of cancelled orders
SELECT
    COUNT(*) AS cancelled_orders,
    ROUND(SUM(`Gross Sales`), 2) AS cancelled_gross_sales,
    ROUND(SUM(`Discount Amount`), 2) AS cancelled_discounts,
    ROUND(
        SUM(`Gross Sales` - `Discount Amount`), 2
    ) AS estimated_cancelled_sales_value
FROM sales_data
WHERE `Order Status` = 'Cancelled';

-- 21. Returned order distribution
SELECT
    `Returned?`,
    COUNT(*) AS total_orders
FROM sales_data
GROUP BY `Returned?`;

-- 22. Revenue and profit by return status
SELECT
    `Returned?`,
    COUNT(*) AS total_orders,
    ROUND(SUM(`Net Revenue`), 2) AS net_revenue,
    ROUND(SUM(`Gross Profit`), 2) AS gross_profit
FROM sales_data
WHERE `Order Status` = 'Completed'
GROUP BY `Returned?`;

-- 23. Return rate among completed orders
SELECT
    COUNT(*) AS completed_orders,
    SUM(
        CASE WHEN `Returned?` = 'Yes' THEN 1 ELSE 0 END
    ) AS returned_orders,
    ROUND(
        SUM(CASE WHEN `Returned?` = 'Yes' THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
        2
    ) AS return_rate_pct
FROM sales_data
WHERE `Order Status` = 'Completed';


