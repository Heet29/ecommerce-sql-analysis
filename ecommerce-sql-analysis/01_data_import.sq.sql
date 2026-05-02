use ecommerce;
truncate payments;
LOAD DATA LOCAL INFILE 'C:/Users/kalal/Downloads/archive (3)/olist_order_payments_dataset.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;



TRUNCATE TABLE customers;
LOAD DATA LOCAL INFILE 'C:/Users/kalal/Downloads/archive (3)/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;



TRUNCATE TABLE orders;
LOAD DATA LOCAL INFILE 'C:/Users/kalal/Downloads/archive (3)/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;



TRUNCATE TABLE order_items;
LOAD DATA LOCAL INFILE 'C:/Users/kalal/Downloads/archive (3)/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;



TRUNCATE TABLE products;
LOAD DATA LOCAL INFILE 'C:/Users/kalal/Downloads/archive (3)/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

