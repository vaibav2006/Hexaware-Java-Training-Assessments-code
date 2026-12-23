USE retail_inventory;

INSERT INTO categories (category_name) VALUES
('Electronics'),
('Grocery'),
('Clothing'),
('Furniture'),
('Stationery'),
('Home Appliances'),
('Sports'),
('Footwear'),
('Personal Care'),
('Kitchenware');

INSERT INTO suppliers (supplier_name, supplier_phone) VALUES
('Tech Supplies', '9000000001'),
('Fresh Foods', '9000000002'),
('Style Traders', '9000000003'),
('Wood Works', '9000000004'),
('Paper Mart', '9000000005'),
('Home Devices', '9000000006'),
('Sport Zone', '9000000007'),
('Footwear Hub', '9000000008'),
('Care Products', '9000000009'),
('Kitchen Traders', '9000000010');

INSERT INTO warehouses (warehouse_name) VALUES
('Chennai Central'),
('Madurai Main'),
('Coimbatore West'),
('Trichy North'),
('Salem Depot'),
('Erode Storage'),
('Tirunelveli Hub'),
('Vellore Depot'),
('Dindigul Store'),
('Thanjavur Warehouse');

INSERT INTO products
(sku, product_name, category_id, supplier_id, reorder_level)
VALUES
('SKU001', 'Wireless Mouse', 1, 1, 15),
('SKU002', 'Rice Bag', 2, 2, 20),
('SKU003', 'Cotton Shirt', 3, 3, 10),
('SKU004', 'Wooden Chair', 4, 4, 5),
('SKU005', 'Notebook', 5, 5, 25),
('SKU006', 'Electric Kettle', 6, 6, 8),
('SKU007', 'Football', 7, 7, 10),
('SKU008', 'Running Shoes', 8, 8, 12),
('SKU009', 'Hand Wash', 9, 9, 20),
('SKU010', 'Steel Pan', 10, 10, 10);

INSERT INTO inventory (sku, warehouse_id, quantity) VALUES
('SKU001', 1, 50),
('SKU002', 2, 100),
('SKU003', 3, 35),
('SKU004', 4, 12),
('SKU005', 5, 80),
('SKU006', 6, 6),
('SKU007', 7, 30),
('SKU008', 8, 25),
('SKU009', 9, 60),
('SKU010', 10, 18),
('SKU001', 2, 22),
('SKU005', 1, 40);