USE mcneese_bookstore;
GO

IF COL_LENGTH('orders.orders', 'payment_method') IS NULL
BEGIN
    ALTER TABLE orders.orders
    ADD payment_method VARCHAR(50) NULL;
END
GO

IF COL_LENGTH('orders.orders', 'cardholder_name') IS NULL
BEGIN
    ALTER TABLE orders.orders
    ADD cardholder_name VARCHAR(100) NULL;
END
GO

IF COL_LENGTH('orders.orders', 'card_last4') IS NULL
BEGIN
    ALTER TABLE orders.orders
    ADD card_last4 VARCHAR(4) NULL;
END
GO

IF COL_LENGTH('orders.orders', 'expiry_month') IS NULL
BEGIN
    ALTER TABLE orders.orders
    ADD expiry_month VARCHAR(2) NULL;
END
GO

IF COL_LENGTH('orders.orders', 'expiry_year') IS NULL
BEGIN
    ALTER TABLE orders.orders
    ADD expiry_year VARCHAR(4) NULL;
END
