
-- STEP 2: ROW COUNTS FOR ALL 9 TABLES

SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'product_category_name_translation', COUNT(*) FROM product_category_name_translation;


-- STEP 3: SAMPLE ROWS PREVIEW

-- 1. Customers
SELECT * FROM customers LIMIT 20;
-- 2. Geolocation
SELECT * FROM geolocation LIMIT 20;
-- 3. Order Items
SELECT * FROM order_items LIMIT 20;
-- 4. Order Payments
SELECT * FROM order_payments LIMIT 20;
-- 5. Order Reviews
SELECT * FROM order_reviews LIMIT 20;
-- 6. Orders
SELECT * FROM orders LIMIT 20;
-- 7. Product Category Translation
SELECT * FROM product_category_name_translation LIMIT 20;
-- 8. Products
SELECT * FROM products LIMIT 20;
-- 9. Sellers
SELECT * FROM sellers LIMIT 20;



-- STEP 4: PROVE PRIMARY KEYS (Single Column & Composite Keys)


-- 1. orders -> Primary Key: order_id (99,441 = 99,441)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT order_id) AS distinct_keys FROM orders;

-- 2. customers -> Primary Key: customer_id (99,441 = 99,441; customer_unique_id has 96,096 repeat buyers)
SELECT COUNT(*) AS total_rows, 
       COUNT(DISTINCT customer_id) AS distinct_customer_id,
       COUNT(DISTINCT customer_unique_id) AS distinct_person_id
FROM customers;

-- 3. sellers -> Primary Key: seller_id (3,095 = 3,095)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT seller_id) AS distinct_keys FROM sellers;

-- 4. products -> Primary Key: product_id (32,951 = 32,951)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT product_id) AS distinct_keys FROM products;

-- 5. product_category_name_translation -> Primary Key: product_category_name (71 = 71)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT product_category_name) AS distinct_keys FROM product_category_name_translation;

-- 6. order_items -> Composite PK: (order_id, order_item_id) -> 0 duplicates
SELECT order_id, order_item_id, COUNT(*)
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- 7. order_payments -> Composite PK: (order_id, payment_sequential) -> 0 duplicates
SELECT order_id, payment_sequential, COUNT(*)
FROM order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1;

-- 8. order_reviews -> review_id alone has duplicates (99,224 vs 98,410)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT review_id) AS distinct_reviews FROM order_reviews;

-- Composite PK: (review_id, order_id) -> 0 duplicates
SELECT review_id, order_id, COUNT(*)
FROM order_reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1;

-- 9. geolocation -> No unique primary key (1,000,163 rows for ~19,015 zip prefixes)
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT geolocation_zip_code_prefix) AS distinct_zips FROM geolocation;


-- STEP 5: FIND RELATIONSHIPS 


-- 1. orders.customer_id -> customers.customer_id (0 orphans)
SELECT COUNT(*) AS orphan_orders
FROM orders o LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 2. order_items.order_id -> orders.order_id (0 orphans)
SELECT COUNT(*) AS orphan_items_order
FROM order_items oi LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 3. order_items.product_id -> products.product_id (0 orphans)
SELECT COUNT(*) AS orphan_items_product
FROM order_items oi LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- 4. order_items.seller_id -> sellers.seller_id (0 orphans)
SELECT COUNT(*) AS orphan_items_seller
FROM order_items oi LEFT JOIN sellers s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- 5. order_payments.order_id -> orders.order_id (0 orphans)
SELECT COUNT(*) AS orphan_payments
FROM order_payments op LEFT JOIN orders o ON op.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 6. order_reviews.order_id -> orders.order_id (0 orphans)
SELECT COUNT(*) AS orphan_reviews
FROM order_reviews r LEFT JOIN orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- 7. products.product_category_name -> translation (623 unmatched: 610 NULLs + 13 missing translations)
SELECT COUNT(*) AS unmatched_product_categories
FROM products p LEFT JOIN product_category_name_translation t ON p.product_category_name = t.product_category_name
WHERE t.product_category_name IS NULL;
