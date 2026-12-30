IF DB_ID('mcneese_bookstore') IS NULL
BEGIN
    CREATE DATABASE mcneese_bookstore;
END
GO

USE mcneese_bookstore;
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'userData')
    EXEC('CREATE SCHEMA userData');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'books')
    EXEC('CREATE SCHEMA books');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'itemInfo')
    EXEC('CREATE SCHEMA itemInfo');
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'orders')
    EXEC('CREATE SCHEMA orders');
GO

IF OBJECT_ID('userData.securityLevel', 'U') IS NULL
BEGIN
    CREATE TABLE userData.securityLevel (
        securityKey INT IDENTITY(1,1) PRIMARY KEY,
        securityClear VARCHAR(50) NOT NULL UNIQUE
    );
END
GO

IF OBJECT_ID('userData.userInfo', 'U') IS NULL
BEGIN
    CREATE TABLE userData.userInfo (
        userID INT IDENTITY(1,1) PRIMARY KEY,
        fullName VARCHAR(100) NOT NULL,
        email VARCHAR(150) NOT NULL UNIQUE,
        userPass VARCHAR(255) NOT NULL,
        userSecurity INT NOT NULL,
        created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        updated_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT fk_user_security_key
            FOREIGN KEY (userSecurity) REFERENCES userData.securityLevel(securityKey)
    );
END
GO

IF OBJECT_ID('books.categories', 'U') IS NULL
BEGIN
    CREATE TABLE books.categories (
        category_id INT IDENTITY(1,1) PRIMARY KEY,
        name NVARCHAR(100) NOT NULL UNIQUE,
        description NVARCHAR(MAX),
        created_at DATETIME2 NOT NULL DEFAULT GETDATE()
    );
END
GO

IF OBJECT_ID('books.subcategories', 'U') IS NULL
BEGIN
    CREATE TABLE books.subcategories (
        subcategory_id INT IDENTITY(1,1) PRIMARY KEY,
        category_id INT NOT NULL,
        name NVARCHAR(100) NOT NULL,
        description NVARCHAR(MAX),
        created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT fk_subcat_category
            FOREIGN KEY (category_id) REFERENCES books.categories(category_id)
            ON UPDATE CASCADE,
        CONSTRAINT uq_subcat_name_per_cat UNIQUE (category_id, name)
    );
END
GO

IF OBJECT_ID('itemInfo.items', 'U') IS NULL
BEGIN
    CREATE TABLE itemInfo.items (
        item_id INT IDENTITY(1,1) PRIMARY KEY,
        subcategory_id INT NOT NULL,
        name NVARCHAR(255) NOT NULL,
        description NVARCHAR(MAX),
        price DECIMAL(10,2) NOT NULL CONSTRAINT chk_price_positive CHECK (price >= 0),
        sku NVARCHAR(100) NOT NULL UNIQUE,
        image_url NVARCHAR(500),
        is_active BIT NOT NULL DEFAULT 1,
        created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        updated_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT fk_item_subcategory
            FOREIGN KEY (subcategory_id) REFERENCES books.subcategories(subcategory_id)
            ON UPDATE CASCADE
    );

    CREATE INDEX idx_item_subcategory ON itemInfo.items(subcategory_id);
    CREATE INDEX idx_item_active ON itemInfo.items(is_active);
    CREATE INDEX idx_item_name ON itemInfo.items(name);
END
GO

IF OBJECT_ID('books.textbook_details', 'U') IS NULL
BEGIN
    CREATE TABLE books.textbook_details (
        item_id INT PRIMARY KEY,
        isbn NVARCHAR(20),
        author NVARCHAR(255) NOT NULL,
        publisher NVARCHAR(255),
        edition NVARCHAR(50),
        course_code NVARCHAR(50),
        department NVARCHAR(100),
        CONSTRAINT fk_textbook_item FOREIGN KEY (item_id)
            REFERENCES itemInfo.items(item_id)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    );
END
GO

IF OBJECT_ID('itemInfo.inventory', 'U') IS NULL
BEGIN
    CREATE TABLE itemInfo.inventory (
        inventory_id INT IDENTITY(1,1) PRIMARY KEY,
        item_id INT NOT NULL UNIQUE,
        quantity_in_stock INT NOT NULL DEFAULT 0 CONSTRAINT chk_qty_positive CHECK (quantity_in_stock >= 0),
        low_stock_threshold INT NOT NULL DEFAULT 5 CONSTRAINT chk_threshold_positive CHECK (low_stock_threshold >= 0),
        last_restocked_at DATETIME2 NULL,
        updated_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT fk_inventory_item
            FOREIGN KEY (item_id) REFERENCES itemInfo.items(item_id)
            ON DELETE CASCADE
            ON UPDATE CASCADE
    );
END
GO

IF OBJECT_ID('orders.orders', 'U') IS NULL
BEGIN
    CREATE TABLE orders.orders (
        order_id INT IDENTITY(1,1) PRIMARY KEY,
        user_id INT NOT NULL,
        total_amount DECIMAL(10,2) NOT NULL,
        order_status VARCHAR(50) NOT NULL DEFAULT 'Placed',
        created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        CONSTRAINT fk_orders_user FOREIGN KEY (user_id)
            REFERENCES userData.userInfo(userID)
    );
END
GO

IF OBJECT_ID('orders.order_items', 'U') IS NULL
BEGIN
    CREATE TABLE orders.order_items (
        order_item_id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL,
        item_id INT NOT NULL,
        quantity INT NOT NULL CHECK (quantity > 0),
        unit_price DECIMAL(10,2) NOT NULL,
        line_total AS (quantity * unit_price),
        CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
            REFERENCES orders.orders(order_id)
            ON DELETE CASCADE,
        CONSTRAINT fk_order_items_item FOREIGN KEY (item_id)
            REFERENCES itemInfo.items(item_id)
    );
END
GO

IF OBJECT_ID('trg_items_updated_at', 'TR') IS NOT NULL
    DROP TRIGGER trg_items_updated_at;
GO

CREATE TRIGGER trg_items_updated_at
ON itemInfo.items
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE i
    SET updated_at = GETDATE()
    FROM itemInfo.items i
    INNER JOIN inserted ins ON i.item_id = ins.item_id;
END
GO

IF OBJECT_ID('trg_users_updated_at', 'TR') IS NOT NULL
    DROP TRIGGER trg_users_updated_at;
GO

CREATE TRIGGER trg_users_updated_at
ON userData.userInfo
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE u
    SET updated_at = GETDATE()
    FROM userData.userInfo u
    INNER JOIN inserted ins ON u.userID = ins.userID;
END
GO