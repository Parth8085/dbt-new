Drop table IF EXISTS products;
Create TABLE products( 
product_id INT PRIMARY KEY,
product_name Varchar(50),
price INT,
Stock INT
);
Drop table IF EXISTS orders;
Create TABLE orders(
order_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT,
product_id INT,
qty INT,
total_price INT,
order_date DATE
);
DELIMITER //
DROP PROCEDURE IF EXISTS place_order;
create procedure place_order(
in p_customer_id INT,
in p_product_id INT,
p_qty INT
)
BEGIN
	DECLARE v_stock INT;
	DECLARE v_price INT;
	DECLARE v_total INT;
	
	SELECT stock, price
	INTO v_stock,v_price
	from products 
	WHERE product_id=p_product_id;
	
	IF v_stock<p_qty THEN
	SIGNAL SQLSTATE '45000'
	SET MESSAGE_TEXT= 'Stock Not available';
	ELSE
		SET v_total =(v_price*p_qty)+((v_price*p_qty)*0.18);
		
		UPDATE products
		SET stock=stock-p_qty
		where product_id=p_product_id;
		Insert into orders(customer_id,product_id,qty,total_price,order_date)
		Values (p_customer_id,p_product_id,p_qty,v_total,CURRENT_DATE());
		END IF;
		
		END //
		
		DELIMITER ;
	