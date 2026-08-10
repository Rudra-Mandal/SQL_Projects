-- Auto-decrement stock when a new row is inserted into order_items.

DELIMITER //
CREATE TRIGGER auto_dec_stock
    AFTER INSERT ON order_items
    FOR EACH ROW
    BEGIN
        UPDATE products
            SET stock_quantity = stock_quantity - NEW.quantity
        WHERE product_id = NEW.product_id;
    end //

DELIMITER ;

-- Extend order_item logic to reject inserts exceeding available stock, preventing negative stock levels.
DELIMITER //

CREATE TRIGGER IF NOT EXISTS check_stk
    BEFORE INSERT ON order_items
    FOR EACH ROW
    BEGIN
        DECLARE avl_stk INT;

        SELECT
            products.stock_quantity INTO avl_stk
        FROM products
            WHERE products.product_id = NEW.product_id;

        IF NEW.quantity IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT  = 'Product is not exists.';

        ELSEIF NEW.quantity > avl_stk THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient stock for this product.';

            END IF;
    end //

DELIMITER ;

-- DEMO: Check Triggers.
SELECT stock_quantity FROM products WHERE product_id = 5;  -- e.g., 6 left

INSERT INTO order_items (order_id, product_id, quantity, unit_price_at_purchase)
VALUES (1, 5, 1, 2199.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price_at_purchase)
VALUES (1, 5, 999, 2199.00);

INSERT INTO order_items (order_id, product_id, quantity, unit_price_at_purchase)
VALUES (1, 5, 10, 2199.00);


-- Log product price changes in product_price_history, recording old and new prices with timestamps.
DELIMITER //
CREATE TRIGGER unit_prc_hist
    AFTER UPDATE ON products
    FOR EACH ROW
    BEGIN
        IF NOT (NEW.unit_price <=> OLD.unit_price) THEN
            INSERT INTO product_price_history (product_id, old_price, new_price)
                VALUES (OLD.product_id, OLD.unit_price, NEW.unit_price);
        end if ;
    end //
DELIMITER ;


-- Log salary changes in audit_log for compliance purposes.
DELIMITER //
CREATE TRIGGER salary_log
    AFTER UPDATE ON employees
    FOR EACH ROW
    BEGIN
        IF NOT (NEW.salary <=> OLD.salary) THEN
            INSERT INTO audit_log(TABLE_NAME, OPERATION,record_id, OLD_DATA, NEW_DATA,changed_at)
                VALUES('employees','UPDATE',NEW.employee_id,JSON_OBJECT('salary',OLD.salary), JSON_OBJECT('salary',NEW.salary),CURRENT_TIMESTAMP);
        end if ;
    end //
DELIMITER ;

-- --- Demo ---
UPDATE employees SET salary = salary * 1.05 WHERE employee_id = 9;  -- Liam Brennan gets a raise
SELECT * FROM audit_log WHERE table_name = 'employees' ORDER BY changed_at DESC;


-- Flag payments over 3000 for manual fraud review.
DELIMITER //
CREATE TRIGGER big_order_flag
    AFTER INSERT ON payments
    FOR EACH ROW
    BEGIN
        IF(NEW.amount > 3000) THEN
            INSERT INTO audit_log(table_name, operation, record_id, changed_by, new_data)
                VALUES ('payments', 'INSERT', NEW.payment_id,CURRENT_USER, JSON_OBJECT('orderId',NEW.order_id,'amount',NEW.amount, 'note','Flagged for manual fraud review: amount exceeds $3000'));
        end if ;
    end //
DELIMITER ;

-- DEMO --
INSERT INTO payments (order_id, payment_date, amount, payment_method, payment_status)
VALUES (1, CURRENT_DATE, 4599.00, 'CreditCard', 'Completed');
SELECT * FROM audit_log WHERE table_name = 'payments' ORDER BY changed_at DESC;


-- Preserve terminated employee history by logging a snapshot of the employee row into audit_log before deletion.
DELIMITER //
CREATE TRIGGER employee_delete
    AFTER DELETE ON employees
    FOR EACH ROW
    BEGIN
        INSERT INTO audit_log (table_name, operation, record_id, old_data, new_data)
            VALUES ('employees','DELETE',OLD.employee_id,

                    JSON_OBJECT(
                                                          'employee_id', OLD.employee_id,
                                                          'full_name',OLD.full_name,
                                                          'email',OLD.email,
                                                          'job_title',OLD.job_title,
                                                          'department',OLD.department,
                                                          'manager_id',OLD.manager_id,
                                                          'hire_date',OLD.hire_date,
                                                          'salary',OLD.salary
                                         ),
                    NULL

                   );
    end //
DELIMITER ;

-- DEMO --
DELETE FROM employees WHERE employee_id = 14;
