DROP TABLE IF EXISTS zepto;

CREATE TABLE zepto(
sku_id SERIAL PRIMARY KEY,
category VARCHAR(150) NOT NULL,
name VARCHAR(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
availableQuantity INTEGER,
discountedSellingPrice NUMERIC(8,2),
weightInGms INTEGER,
outOfStock BOOLEAN,
quantity INTEGER
);

-- DATA EXPLORATION

-- Counting total rows
SELECT COUNT(*) FROM zepto;

-- Sample data
SELECT * FROM zepto
LIMIT 10;

-- Checking null values
SELECT * FROM zepto
WHERE name IS NULL
OR category IS NULL
OR mrp IS NULL
OR discountPercent IS NULL
OR availableQuantity IS NULL
OR discountedSellingPrice IS NULL
OR weightInGms IS NULL
OR outOfStock IS NULL
OR quantity IS NULL;

-- different product category with product count
SELECT category, COUNT(*) AS product_count
FROM zepto
GROUP BY category
ORDER BY product_count DESC;

-- products  in stock Vs out of stock
SELECT outOfStock, COUNT(sku_id)
FROM zepto
GROUP BY outOfStock

-- products name present multiple times
SELECT name, COUNT(sku_id) as "Number of SKUs"
FROM zepto
GROUP BY name
HAVING count(sku_id) > 1
ORDER BY count(Sku_id) DESC;

-- DATA CLEANING

-- products with price = 0
SELECT * FROM zepto
WHERE mrp = 0 OR discountedSellingPrice = 0;

-- verifying changes
DELETE FROM zepto
WHERE mrp = 0 OR discountedSellingPrice = 0;

-- converting paise to rupees
UPDATE zepto
SET mrp = mrp/100,
discountedSellingPrice = discountedSellingPrice/100

-- verifying changes
SELECT mrp, discountedSellingPrice 
FROM zepto;

-- checking if discountedSellingPrice is greater than mrp
SELECT mrp, discountedSellingPrice
FROM zepto
WHERE discountedSellingPrice > mrp;

-- Standardizing category names (trim spaces, lower case for uniformity)
UPDATE zepto
SET category = INITCAP(TRIM(category));

-- ANALYSIS

-- 1) Finding top 10 best value products based on the discount percentage
SELECT name, mrp, discountedSellingPrice,
mrp - discountedSellingPrice AS savings
FROM zepto
ORDER BY savings DESC
LIMIT 10;

-- 2)what are th eproducts with high mrp but out of stocks
SELECT DISTINCT name, mrp
FROM zepto
WHERE outOfStock = TRUE 
AND mrp > (SELECT AVG(mrp) + 100 FROM zepto);

-- 3) Calculating Estimated Revenue for each category
SELECT category,
SUM(discountedSellingPrice * availableQuantity) AS total_revenue
FROM zepto
GROUP BY category
ORDER BY total_revenue;

-- 4) finding all product where mrp is more than 500 and discount is less than 10%
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
WHERE mrp > 500
AND discountPercent < 10.00
ORDER BY mrp DESC, discountPercent DESC;

-- 5)Identifying top 5 categories offering the highest average discount percentage
SELECT category,
ROUND (AVG(discountPercent),2) AS avg_discount
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC
LIMIT 5;

-- 6) finding the price per gram for products above 100g and sort by best value
SELECT DISTINCT name, weightInGms, discountedSellingPrice,
ROUND(discountedSellingPrice/weightInGms,2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram;

-- 7) grouping the products into categories like low, medium, bulk according to their wieght
SELECT DISTINCT name, weightInGms,
CASE WHEN weightInGms < 1000 THEN 'Low'
	 WHEN weightInGms < 5000 THEN 'Medium'
 	 ELSE 'Bulk'
	 END AS Weight_category
FROM zepto;

--  8) total inventory weight per category
SELECT category,
SUM(weightInGms * availableQuantity) AS total_weight
FROM zepto
GROUP BY category
ORDER BY total_weight;