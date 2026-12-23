-- A. Duplicate primary key
INSERT INTO products
(sku, product_name, category_id, supplier_id)
VALUES ('SKU001', 'Keyboard', 1, 1);
-- Error Code: 1062. Duplicate entry 'SKU001' for key 'products.PRIMARY'

-- B. Missing parent record
INSERT INTO inventory (sku, warehouse_id, quantity)
VALUES ('SKU999', 1, 20);
-- Error Code: 1452. Cannot add or update a child row: a foreign key constraint fails (`retail_inventory`.`inventory`, CONSTRAINT `fk_inventory_product` FOREIGN KEY (`sku`) REFERENCES `products` (`sku`) ON DELETE RESTRICT ON UPDATE CASCADE)

-- C. Negative quantity
INSERT INTO inventory (sku, warehouse_id, quantity)
VALUES ('SKU002', 1, -10);
-- Error Code: 3819. Check constraint 'chk_quantity' is violated.

-- D. NULL in a mandatory column
INSERT INTO suppliers (supplier_name, supplier_phone)
VALUES (NULL, '9000000011');
-- Error Code: 1048. Column 'supplier_name' cannot be null
