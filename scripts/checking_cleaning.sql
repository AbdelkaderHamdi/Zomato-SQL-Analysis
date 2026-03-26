-- Checking for null values in each table
-- Example for customers table
SELECT COUNT(*) 
FROM customers 
WHERE customer_name IS NULL OR reg_date IS NULL;

-- For orders table
SELECT COUNT(*) 
FROM orders 
WHERE order_item IS NULL OR order_date IS NULL OR order_time IS NULL OR order_status IS NULL OR total_amount IS NULL;

-- If nulls are found, you can delete them
-- DELETE FROM orders WHERE order_item IS NULL;