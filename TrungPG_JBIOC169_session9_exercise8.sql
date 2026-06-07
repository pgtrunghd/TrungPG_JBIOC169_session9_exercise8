CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    total_spent NUMERIC(10, 2) DEFAULT 0.00
);

CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL,
    total_amount NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_orders_customers FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

INSERT INTO
    Customers (name, total_spent)
VALUES
    ('Nguyễn Văn A', 0.00),
    ('Trần Thị B', 0.00);
    
CREATE OR REPLACE PROCEDURE add_order_and_update_customer(
    p_customer_id INT,
    p_amount NUMERIC(10, 2)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_customer_exists BOOLEAN;
BEGIN
    SELECT EXISTS(
        SELECT 1 FROM Customers WHERE customer_id = p_customer_id
    ) INTO v_customer_exists;

    IF NOT v_customer_exists THEN
        RAISE EXCEPTION 'Lỗi: Khách hàng với ID % không tồn tại trong hệ thống.', p_customer_id;
    END IF;

    INSERT INTO Orders (customer_id, total_amount)
    VALUES (p_customer_id, p_amount);

    UPDATE Customers
    SET total_spent = total_spent + p_amount
    WHERE customer_id = p_customer_id;

    RAISE NOTICE 'Thêm đơn hàng thành công và cập nhật tổng chi tiêu cho khách hàng ID %!', p_customer_id;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Quá trình thực thi thất bại! Lỗi chi tiết: %', SQLERRM;
        RAISE;
END;
$$;

DO $$
BEGIN
    CALL add_order_and_update_customer(1, 1500.00);
END $$;

SELECT * FROM Customers; 
SELECT * FROM Orders;