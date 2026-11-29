CREATE DATABASE Pharma_Product_Sales_and_Profitability_Analysis

SELECT * FROM Product_Master
SELECT * FROM Sales_Fact



SELECT COUNT(*) AS TotalProducts
FROM dbo.Product_Master;

SELECT COUNT(*) AS TotalSalesRecords
FROM dbo.Sales_Fact;


-- Prepare a product-wise sales summary showing total quantity sold, gross sales, net sales, cost, and profit. --

SELECT
    p.Product_ID,
    p.Product_Name,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Gross_Sales) AS Total_Gross_Sales,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Total_Net_Sales DESC;

--Identify the products generating the highest total net sales.--

SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    SUM(s.Net_Sales) AS Total_Net_Sales
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Total_Net_Sales DESC;

--Identify the products generating the highest total profit.--

SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Total_Profit DESC;

--Determine the products with the highest sales volume based on total quantity sold.--

SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Total_Quantity_Sold DESC;

-- Calculate the average selling price for each product.--

SELECT
    p.Product_ID,
    p.Product_Name,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    CAST(
        SUM(s.Net_Sales) / NULLIF(SUM(s.Quantity_Sold), 0)
        AS DECIMAL(10,2)
    ) AS Average_Selling_Price
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Average_Selling_Price DESC;


--Compare the MRP and average selling price for each product.--

SELECT
    p.Product_ID,
    p.Product_Name,
    MAX(s.Unit_MRP) AS MRP,
    AVG(s.Unit_Selling_Price) AS Average_Selling_Price,
    CAST(
        MAX(s.Unit_MRP) - AVG(s.Unit_Selling_Price)
        AS DECIMAL(10,2)
    ) AS Price_Difference
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Price_Difference DESC;

--Identify products where the difference between MRP and selling price is relatively high.--

SELECT 
    p.Product_ID,
    p.Product_Name,
    MAX(s.Unit_MRP) AS MRP,
    CAST(AVG(s.Unit_Selling_Price) AS DECIMAL(10,2))
        AS Average_Selling_Price,
    CAST(
        MAX(s.Unit_MRP) - AVG(s.Unit_Selling_Price)
        AS DECIMAL(10,2)
    ) AS Price_Difference,
    CAST(
        100.0 * (
            MAX(s.Unit_MRP) - AVG(s.Unit_Selling_Price)
        ) / NULLIF(MAX(s.Unit_MRP), 0)
        AS DECIMAL(10,2)
    ) AS Price_Difference_Percentage
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
HAVING
    MAX(s.Unit_MRP) > 0
ORDER BY
    Price_Difference_Percentage DESC;

--Determine the contribution of each product to the company's overall net sales. --

WITH ProductSales AS
(
    SELECT
        p.Product_ID,
        p.Product_Name,
        SUM(s.Net_Sales) AS Total_Net_Sales
    FROM dbo.Product_Master AS p
    INNER JOIN dbo.Sales_Fact AS s
        ON p.Product_ID = s.Product_ID
    GROUP BY
        p.Product_ID,
        p.Product_Name
)
SELECT
    Product_ID,
    Product_Name,
    Total_Net_Sales,
    CAST(
        100.0 * Total_Net_Sales
        / NULLIF(SUM(Total_Net_Sales) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS Net_Sales_Contribution_Percentage
FROM ProductSales
ORDER BY
    Net_Sales_Contribution_Percentage DESC;


--Analyze total sales and profit by Brand_ID. --

SELECT
    p.Brand_ID,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Brand_ID
ORDER BY
    Total_Net_Sales DESC;

-- Identify brands having multiple products and compare their total sales performance.--

SELECT
    p.Brand_ID,
    COUNT(DISTINCT p.Product_ID) AS Total_Products,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Gross_Sales) AS Total_Gross_Sales,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Profit_Amount) AS Total_Profit
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Brand_ID
HAVING
    COUNT(DISTINCT p.Product_ID) > 1
ORDER BY
    Total_Net_Sales DESC;

-- Determine which brands generate high sales but comparatively lower profit.--

SELECT
    p.Brand_ID,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Profit_Amount) AS Total_Profit,
    CAST(
        100.0 * SUM(s.Profit_Amount)
        / NULLIF(SUM(s.Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Brand_ID
ORDER BY
    Total_Net_Sales DESC,
	Profit_Margin_Percentage ASC;

-- Identify brands whose products have the highest average selling price.--

SELECT
    p.Brand_ID,
    CAST(
        AVG(s.Unit_Selling_Price) AS DECIMAL(10,2)
    ) AS Average_Selling_Price,
    COUNT(DISTINCT p.Product_ID) AS Total_Products,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Brand_ID
ORDER BY
    Average_Selling_Price DESC;
    

-- Compare product performance based on Product_Type. --

SELECT
    p.Product_Type,
    COUNT(DISTINCT p.Product_ID) AS Total_Products,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Gross_Sales) AS Total_Gross_Sales,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit,
    CAST(
        100.0 * SUM(s.Profit_Amount)
        / NULLIF(SUM(s.Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_Type
ORDER BY
    Total_Net_Sales DESC;

-- Compare sales performance between different Prescription_Category values.--

SELECT
    p.Prescription_Category,
    COUNT(DISTINCT p.Product_ID) AS Total_Products,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Gross_Sales) AS Total_Gross_Sales,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit,
    CAST(
        100.0 * SUM(s.Profit_Amount)
        / NULLIF(SUM(s.Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Prescription_Category
ORDER BY
    Total_Net_Sales DESC;


--Analyze total quantity sold, net sales, cost, and profit by Therapeutic_Area_ID. --

SELECT
    p.Therapeutic_Area_ID,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Therapeutic_Area_ID
ORDER BY
    Total_Net_Sales DESC;

-- Identify the therapeutic areas contributing the highest revenue.--

SELECT
    p.Therapeutic_Area_ID,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Gross_Sales) AS Total_Gross_Sales,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit,
    CAST(
        100.0 * SUM(s.Profit_Amount) /
        NULLIF(SUM(s.Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Therapeutic_Area_ID
ORDER BY
    Total_Net_Sales DESC;

--. Identify the therapeutic areas contributing the highest profit.--

SELECT
    p.Therapeutic_Area_ID,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Cost_Amount) AS Total_Cost,
    SUM(s.Profit_Amount) AS Total_Profit,
    CAST(
        100.0 * SUM(s.Profit_Amount) /
        NULLIF(SUM(s.Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM dbo.Product_Master AS p
INNER JOIN dbo.Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Therapeutic_Area_ID
ORDER BY
    Total_Profit DESC;

--Determine the average revenue generated per product within each therapeutic area.--

WITH ProductRevenue AS (
    SELECT
        P.Therapeutic_Area_ID,
        P.Product_ID,
        SUM(S.Net_Sales) AS Total_Revenue
    FROM Product_Master AS P
    INNER JOIN Sales_Fact AS S
        ON P.Product_ID = S.Product_ID
    GROUP BY
        P.Therapeutic_Area_ID,
        P.Product_ID
)
SELECT
    Therapeutic_Area_ID,
    AVG(Total_Revenue) AS Average_Revenue_Per_Product
FROM ProductRevenue
GROUP BY Therapeutic_Area_ID
ORDER BY Average_Revenue_Per_Product DESC;

-- Identify therapeutic areas where sales volume is high but profitability is comparatively low.--

SELECT
    P.Therapeutic_Area_ID,
    SUM(S.Quantity_Sold) AS Total_Sales_Volume,
    SUM(S.Net_Sales) AS Total_Revenue,
    SUM(S.Profit_Amount) AS Total_Profit,
    CAST(
        SUM(S.Profit_Amount) * 100.0 / NULLIF(SUM(S.Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM Product_Master AS P
INNER JOIN Sales_Fact AS S
    ON P.Product_ID = S.Product_ID
GROUP BY


--. Analyze net sales and profit by region. --

SELECT
    Region,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Profit_Amount) AS Total_Profit
FROM Sales_Fact
GROUP BY
    Region
ORDER BY
    Total_Net_Sales DESC;


--Analyze sales performance by state.--

SELECT
    State,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    SUM(Gross_Sales) AS Total_Gross_Sales,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Cost_Amount) AS Total_Cost,
    SUM(Profit_Amount) AS Total_Profit,
    CAST(
        SUM(Profit_Amount) * 100.0 / NULLIF(SUM(Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM Sales_Fact
GROUP BY
    State
ORDER BY
    Total_Net_Sales DESC;

-- Identify the top-performing cities based on net sales.--

SELECT
    City,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    SUM(Profit_Amount) AS Total_Profit
FROM Sales_Fact
GROUP BY
    City
ORDER BY
    Total_Net_Sales DESC;

-- Compare sales performance across different Sales_Channel values. --

SELECT
    Sales_Channel,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    SUM(Gross_Sales) AS Total_Gross_Sales,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Cost_Amount) AS Total_Cost,
    SUM(Profit_Amount) AS Total_Profit,
    CAST(
        SUM(Profit_Amount) * 100.0 / NULLIF(SUM(Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM Sales_Fact
GROUP BY
    Sales_Channel
ORDER BY
    Total_Net_Sales DESC;


-- Determine which sales channels generate the highest average transaction value.--

SELECT
    Sales_Channel,
    COUNT(Sales_ID) AS Total_Transactions,
    SUM(Net_Sales) AS Total_Net_Sales,
    CAST(
        AVG(Net_Sales) AS DECIMAL(18,2)
    ) AS Average_Transaction_Value
FROM Sales_Fact
GROUP BY
    Sales_Channel
ORDER BY
    Average_Transaction_Value DESC;


-- Compare regional performance across different sales channels.--

SELECT
    Region,
    Sales_Channel,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Profit_Amount) AS Total_Profit,
    CAST(
        SUM(Profit_Amount) * 100.0 / NULLIF(SUM(Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM Sales_Fact
GROUP BY
    Region,
    Sales_Channel
ORDER BY
    Region,
    Total_Net_Sales DESC;



-- Identify products that perform strongly in one region but weakly in another.--

WITH ProductRegionSales AS (
    SELECT
        P.Product_ID,
        P.Product_Name,
        S.Region,
        SUM(S.Net_Sales) AS Net_Sales
    FROM Product_Master P
    INNER JOIN Sales_Fact S
        ON P.Product_ID = S.Product_ID
    GROUP BY P.Product_ID, P.Product_Name, S.Region
),
Performance AS (
    SELECT *,
        CASE
            WHEN Net_Sales > AVG(Net_Sales)
                OVER (PARTITION BY Region)
            THEN 'Strong'
            ELSE 'Weak'
        END AS Status
    FROM ProductRegionSales
)
SELECT *
FROM Performance P
WHERE EXISTS (
    SELECT 1
    FROM Performance X
    WHERE X.Product_ID = P.Product_ID
      AND X.Status <> P.Status
)
ORDER BY Product_ID, Net_Sales DESC;


--Prepare a monthly sales summary showing quantity sold, net sales, cost, and prof.--

SELECT
    YEAR(Sales_Date) AS Sales_Year,
    MONTH(Sales_Date) AS Sales_Month,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Cost_Amount) AS Total_Cost,
    SUM(Profit_Amount) AS Total_Profit
FROM Sales_Fact
GROUP BY
    YEAR(Sales_Date),
    MONTH(Sales_Date)
ORDER BY
    Sales_Year,
    Sales_Month;

-- Analyze monthly sales growth.--

WITH MonthlySales AS (
    SELECT
        YEAR(Sales_Date) AS Sales_Year,
        MONTH(Sales_Date) AS Sales_Month,
        SUM(Net_Sales) AS Total_Net_Sales
    FROM Sales_Fact
    GROUP BY
        YEAR(Sales_Date),
        MONTH(Sales_Date)
),
SalesGrowth AS (
    SELECT *,
        LAG(Total_Net_Sales) OVER (
            ORDER BY Sales_Year, Sales_Month
        ) AS Previous_Month_Sales
    FROM MonthlySales
)
SELECT
    Sales_Year,
    Sales_Month,
    Total_Net_Sales,
    Previous_Month_Sales,
    Total_Net_Sales - Previous_Month_Sales AS Sales_Change,
    CAST(
        (Total_Net_Sales - Previous_Month_Sales) * 100.0
        / NULLIF(Previous_Month_Sales, 0)
        AS DECIMAL(10,2)
    ) AS Growth_Percentage
FROM SalesGrowth
ORDER BY Sales_Year, Sales_Month;


-- Identify the month with the highest net sales.--

SELECT TOP 1
    YEAR(Sales_Date) AS Sales_Year,
    MONTH(Sales_Date) AS Sales_Month,
    DATENAME(MONTH, Sales_Date) AS Month_Name,
    SUM(Net_Sales) AS Total_Net_Sales
FROM Sales_Fact
GROUP BY
    YEAR(Sales_Date),
    MONTH(Sales_Date),
    DATENAME(MONTH, Sales_Date)
ORDER BY
    Total_Net_Sales DESC;


-- Identify the month with the highest profit.--

SELECT TOP 1
    YEAR(Sales_Date) AS Sales_Year,
    MONTH(Sales_Date) AS Sales_Month,
    DATENAME(MONTH, Sales_Date) AS Month_Name,
    SUM(Profit_Amount) AS Total_Profit
FROM Sales_Fact
GROUP BY
    YEAR(Sales_Date),
    MONTH(Sales_Date),
    DATENAME(MONTH, Sales_Date)
ORDER BY
    Total_Profit DESC;

-- Compare monthly performance across different regions.--

SELECT
    YEAR(Sales_Date) AS Sales_Year,
    MONTH(Sales_Date) AS Sales_Month,
    Region,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Cost_Amount) AS Total_Cost,
    SUM(Profit_Amount) AS Total_Profit
FROM Sales_Fact
GROUP BY
    YEAR(Sales_Date),
    MONTH(Sales_Date),
    Region
ORDER BY
    Sales_Year,
    Sales_Month,
    Total_Net_Sales DESC;


-- Analyze the sales trend of individual products over time.--

SELECT
    p.Product_ID,
    p.Product_Name,
    YEAR(s.Sales_Date) AS Sales_Year,
    MONTH(s.Sales_Date) AS Sales_Month,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Profit_Amount) AS Total_Profit
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name,
    YEAR(s.Sales_Date),
    MONTH(s.Sales_Date)
ORDER BY
    p.Product_ID,
    Sales_Year,
    Sales_Month;


-- Identify products showing consistent growth across successive months.--

WITH MonthlySales AS (
    SELECT
        Product_ID,
        YEAR(Sales_Date) * 100 + MONTH(Sales_Date) AS Sales_Month,
        SUM(Net_Sales) AS Monthly_Net_Sales
    FROM Sales_Fact
    GROUP BY
        Product_ID,
        YEAR(Sales_Date),
        MONTH(Sales_Date)
),
SalesTrend AS (
    SELECT
        Product_ID,
        Sales_Month,
        Monthly_Net_Sales,
        LAG(Sales_Month, 1) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Previous_Month,
        LAG(Monthly_Net_Sales, 1) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Previous_Sales,
        LAG(Monthly_Net_Sales, 2) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Two_Months_Ago_Sales,
        LAG(Sales_Month, 2) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Two_Months_Ago
    FROM MonthlySales
)
SELECT
    p.Product_ID,
    p.Product_Name,
    t.Two_Months_Ago_Sales,
    t.Previous_Sales,
    t.Monthly_Net_Sales AS Current_Month_Sales
FROM SalesTrend AS t
INNER JOIN Product_Master AS p
    ON t.Product_ID = p.Product_ID
WHERE
    t.Previous_Month = (
        SELECT MAX(Sales_Month)
        FROM MonthlySales m
        WHERE m.Product_ID = t.Product_ID
          AND m.Sales_Month < t.Sales_Month
    )
    AND t.Two_Months_Ago IS NOT NULL
    AND t.Monthly_Net_Sales > t.Previous_Sales
    AND t.Previous_Sales > t.Two_Months_Ago_Sales
ORDER BY
    p.Product_Name;


--Calculate the average discount amount by product.--

SELECT
    p.Product_ID,
    p.Product_Name,
    AVG(s.Discount_Amount) AS Average_Discount_Amount
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Average_Discount_Amount DESC;

-- Calculate the discount percentage relative to gross sales for each product.--

SELECT
    p.Product_ID,
    p.Product_Name,
    SUM(s.Gross_Sales) AS Total_Gross_Sales,
    SUM(s.Discount_Amount) AS Total_Discount,
    CAST(
        SUM(s.Discount_Amount) * 100.0 /
        NULLIF(SUM(s.Gross_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Discount_Percentage
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Discount_Percentage DESC;


-- Analyze the relationship between discount levels and sales quantity. --

SELECT
    CASE
        WHEN Gross_Sales = 0 THEN '0. Unknown'
        WHEN Discount_Amount * 100.0 / Gross_Sales = 0
            THEN '1. No Discount'
        WHEN Discount_Amount * 100.0 / Gross_Sales <= 5
            THEN '2. 0-5%'
        WHEN Discount_Amount * 100.0 / Gross_Sales <= 10
            THEN '3. 5-10%'
        WHEN Discount_Amount * 100.0 / Gross_Sales <= 20
            THEN '4. 10-20%'
        ELSE '5. Above 20%'
    END AS Discount_Level,
    COUNT(*) AS Total_Transactions,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    AVG(CAST(Quantity_Sold AS DECIMAL(18,2)))
        AS Average_Quantity_Per_Transaction,
    AVG(Net_Sales) AS Average_Net_Sales
FROM Sales_Fact
GROUP BY
    CASE
        WHEN Gross_Sales = 0 THEN '0. Unknown'
        WHEN Discount_Amount * 100.0 / Gross_Sales = 0
            THEN '1. No Discount'
        WHEN Discount_Amount * 100.0 / Gross_Sales <= 5
            THEN '2. 0-5%'
        WHEN Discount_Amount * 100.0 / Gross_Sales <= 10
            THEN '3. 5-10%'
        WHEN Discount_Amount * 100.0 / Gross_Sales <= 20
            THEN '4. 10-20%'
        ELSE '5. Above 20%'
    END
ORDER BY Discount_Level;


-- Identify products with high sales but low profit margins.--

WITH Product_Sales AS (
    SELECT
        Product_ID,
        SUM(Net_Sales) AS Total_Net_Sales,
        SUM(Profit_Amount) AS Total_Profit,
        SUM(Profit_Amount) * 100.0 /
        NULLIF(SUM(Net_Sales), 0) AS Profit_Margin
    FROM Sales_Fact
    GROUP BY Product_ID
)
SELECT
    p.Product_ID,
    p.Product_Name,
    ps.Total_Net_Sales,
    ps.Total_Profit,
    CAST(ps.Profit_Margin AS DECIMAL(10,2)) AS Profit_Margin
FROM Product_Sales AS ps
INNER JOIN Product_Master AS p
    ON ps.Product_ID = p.Product_ID
WHERE
    ps.Total_Net_Sales > (
        SELECT AVG(Total_Net_Sales)
        FROM Product_Sales
    )
    AND ps.Profit_Margin < (
        SELECT AVG(Profit_Margin)
        FROM Product_Sales
    )
ORDER BY ps.Profit_Margin ASC;


-- Identify products with relatively low sales volume but high profit margins.--

WITH Product_Performance AS (
    SELECT
        Product_ID,
        SUM(Quantity_Sold) AS Total_Quantity_Sold,
        SUM(Net_Sales) AS Total_Net_Sales,
        SUM(Profit_Amount) AS Total_Profit,
        SUM(Profit_Amount) * 100.0 /
        NULLIF(SUM(Net_Sales), 0) AS Profit_Margin
    FROM Sales_Fact
    GROUP BY Product_ID
)
SELECT
    p.Product_ID,
    p.Product_Name,
    pp.Total_Quantity_Sold,
    pp.Total_Net_Sales,
    pp.Total_Profit,
    CAST(pp.Profit_Margin AS DECIMAL(10,2))
        AS Profit_Margin
FROM Product_Performance AS pp
INNER JOIN Product_Master AS p
    ON pp.Product_ID = p.Product_ID
WHERE
    pp.Total_Quantity_Sold < (
        SELECT AVG(Total_Quantity_Sold)
        FROM Product_Performance
    )
    AND pp.Profit_Margin > (
        SELECT AVG(Profit_Margin)
        FROM Product_Performance
    )
ORDER BY
    pp.Profit_Margin DESC;


-- Calculate the profit margin for each product.--

SELECT
    p.Product_ID,
    p.Product_Name,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Profit_Amount) AS Total_Profit,
    CAST(
        SUM(s.Profit_Amount) * 100.0 /
        NULLIF(SUM(s.Net_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Profit_Margin_Percentage DESC;


-- Identify the products contributing the largest share of total company profit.--

SELECT
    p.Product_ID,
    p.Product_Name,
    SUM(s.Profit_Amount) AS Total_Product_Profit,
    CAST(
        SUM(s.Profit_Amount) * 100.0 /
        NULLIF(
            (SELECT SUM(Profit_Amount) FROM Sales_Fact), 0
        )
        AS DECIMAL(10,2)
    ) AS Profit_Contribution_Percentage
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Profit_Contribution_Percentage DESC;


--Which products are revenue leaders.--

SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Total_Net_Sales DESC;

--Which products are profit leaders.--

SELECT TOP 10
    p.Product_ID,
    p.Product_Name,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Profit_Amount) AS Total_Profit
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Product_ID,
    p.Product_Name
ORDER BY
    Total_Profit DESC;

--Which therapeutic areas are commercially important.--

SELECT TOP 10
    p.Therapeutic_Area_ID,
    SUM(s.Quantity_Sold) AS Total_Quantity_Sold,
    SUM(s.Net_Sales) AS Total_Net_Sales,
    SUM(s.Profit_Amount) AS Total_Profit
FROM Product_Master AS p
INNER JOIN Sales_Fact AS s
    ON p.Product_ID = s.Product_ID
GROUP BY
    p.Therapeutic_Area_ID
ORDER BY
    Total_Net_Sales DESC;

--Which regions and channels perform strongly.--

SELECT TOP 10
    Region,
    Sales_Channel,
    SUM(Quantity_Sold) AS Total_Quantity_Sold,
    SUM(Net_Sales) AS Total_Net_Sales,
    SUM(Profit_Amount) AS Total_Profit
FROM Sales_Fact
GROUP BY
    Region,
    Sales_Channel
ORDER BY
    Region,
    Total_Net_Sales DESC;



--Where discounting is significant.--

SELECT
    Region,
    Sales_Channel,
    SUM(Discount_Amount) AS Total_Discount,
    SUM(Gross_Sales) AS Total_Gross_Sales,
    CAST(
        SUM(Discount_Amount) * 100.0 /
        NULLIF(SUM(Gross_Sales), 0)
        AS DECIMAL(10,2)
    ) AS Discount_Percentage
FROM Sales_Fact
GROUP BY
    Region,
    Sales_Channel
ORDER BY Discount_Percentage DESC;


--Which products require profitability review .--

WITH Product_Performance AS (
    SELECT
        Product_ID,
        SUM(Net_Sales) AS Total_Net_Sales,
        SUM(Profit_Amount) AS Total_Profit,
        SUM(Profit_Amount) * 100.0 /
        NULLIF(SUM(Net_Sales), 0) AS Profit_Margin
    FROM Sales_Fact
    GROUP BY Product_ID
),
Benchmarks AS (
    SELECT
        AVG(Total_Net_Sales) AS Average_Sales,
        AVG(Profit_Margin) AS Average_Margin
    FROM Product_Performance
)
SELECT
    p.Product_ID,
    p.Product_Name,
    pp.Total_Net_Sales,
    pp.Total_Profit,
    CAST(pp.Profit_Margin AS DECIMAL(10,2))
        AS Profit_Margin,
    CASE
        WHEN pp.Total_Profit < 0
            THEN 'Loss Making'
        WHEN pp.Profit_Margin < 0
            THEN 'Loss Making'
        WHEN pp.Total_Net_Sales > b.Average_Sales
             AND pp.Profit_Margin < b.Average_Margin
            THEN 'High Sales - Low Margin'
        ELSE 'Low Profit Margin'
    END AS Review_Reason
FROM Product_Performance AS pp
INNER JOIN Product_Master AS p
    ON pp.Product_ID = p.Product_ID
CROSS JOIN Benchmarks AS b
WHERE
    pp.Profit_Margin < b.Average_Margin
    OR pp.Total_Profit < 0
ORDER BY
    pp.Profit_Margin ASC;


--Which products show sustained growth .--

WITH Monthly_Sales AS (
    SELECT
        Product_ID,
        DATEFROMPARTS(YEAR(Sales_Date), MONTH(Sales_Date), 1) AS Sales_Month,
        SUM(Net_Sales) AS Monthly_Net_Sales
    FROM Sales_Fact
    GROUP BY
        Product_ID,
        DATEFROMPARTS(YEAR(Sales_Date), MONTH(Sales_Date), 1)
),
Sales_Growth AS (
    SELECT
        Product_ID,
        Sales_Month,
        Monthly_Net_Sales,
        LAG(Monthly_Net_Sales, 1) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Previous_Month_Sales,
        LAG(Monthly_Net_Sales, 2) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Two_Months_Ago_Sales,
        LAG(Sales_Month, 1) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Previous_Month,
        LAG(Sales_Month, 2) OVER (
            PARTITION BY Product_ID ORDER BY Sales_Month
        ) AS Two_Months_Ago
    FROM Monthly_Sales
)
SELECT
    p.Product_ID,
    p.Product_Name,
    sg.Two_Months_Ago AS Starting_Month,
    sg.Previous_Month AS Second_Month,
    sg.Sales_Month AS Latest_Month,
    sg.Two_Months_Ago_Sales,
    sg.Previous_Month_Sales,
    sg.Monthly_Net_Sales AS Latest_Month_Sales
FROM Sales_Growth AS sg
INNER JOIN Product_Master AS p
    ON sg.Product_ID = p.Product_ID
WHERE
    sg.Previous_Month = DATEADD(MONTH, 1, sg.Two_Months_Ago)
    AND sg.Sales_Month = DATEADD(MONTH, 1, sg.Previous_Month)
    AND sg.Monthly_Net_Sales > sg.Previous_Month_Sales
    AND sg.Previous_Month_Sales > sg.Two_Months_Ago_Sales
ORDER BY
    sg.Monthly_Net_Sales DESC;


--Which brands have strong or weak commercial performance.--
