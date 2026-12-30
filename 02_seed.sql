USE mcneese_bookstore;
GO

IF NOT EXISTS (SELECT 1 FROM userData.securityLevel WHERE securityClear = 'Administrator')
    INSERT INTO userData.securityLevel (securityClear) VALUES ('Administrator');

IF NOT EXISTS (SELECT 1 FROM userData.securityLevel WHERE securityClear = 'Student')
    INSERT INTO userData.securityLevel (securityClear) VALUES ('Student');
GO

IF NOT EXISTS (SELECT 1 FROM books.categories WHERE name = 'Books')
BEGIN
    INSERT INTO books.categories (name, description)
    VALUES
        ('Books', 'Physical and academic books'),
        ('Office Supplies', 'Stationery and office essentials');
END
GO

IF NOT EXISTS (SELECT 1 FROM books.subcategories)
BEGIN
    INSERT INTO books.subcategories (category_id, name, description)
    VALUES
        (1, 'Programming', 'Programming books and coding texts'),
        (1, 'Science', 'Science textbooks'),
        (1, 'Business', 'Business books'),
        (2, 'Notebooks', 'Notebooks and writing pads'),
        (2, 'Pens & Pencils', 'Writing tools'),
        (2, 'Calculators', 'Student calculators');
END
GO

IF NOT EXISTS (SELECT 1 FROM itemInfo.items)
BEGIN
    INSERT INTO itemInfo.items (subcategory_id, name, description, price, sku, image_url)
    VALUES
        (1, 'JavaScript Basics', 'Beginner-friendly JavaScript guide.', 39.99, 'BK-JS-001', 'https://picsum.photos/seed/jsbook/500/700'),
        (2, 'College Physics', 'Physics textbook for first-year students.', 89.99, 'BK-SCI-001', 'https://picsum.photos/seed/physics/500/700'),
        (3, 'Intro to Business', 'Business fundamentals for students.', 59.99, 'BK-BUS-001', 'https://picsum.photos/seed/business/500/700'),
        (4, 'College Notebook', '200-page ruled notebook.', 4.99, 'SUP-NB-001', 'https://picsum.photos/seed/notebook/500/700'),
        (5, 'Blue Pen Pack', 'Pack of 10 blue pens.', 6.49, 'SUP-PEN-001', 'https://picsum.photos/seed/pens/500/700'),
        (6, 'Scientific Calculator', 'Student scientific calculator.', 24.99, 'SUP-CAL-001', 'https://picsum.photos/seed/calculator/500/700');
END
GO

IF NOT EXISTS (SELECT 1 FROM books.textbook_details)
BEGIN
    INSERT INTO books.textbook_details (item_id, isbn, author, publisher, edition, course_code, department)
    VALUES
        (1, '9780000000001', 'John Carter', 'McNeese Press', '1st', 'CSCI101', 'Computer Science'),
        (2, '9780000000002', 'Sarah Adams', 'Campus Academic', '3rd', 'PHYS201', 'Physics'),
        (3, '9780000000003', 'Michael Green', 'University House', '2nd', 'BUS101', 'Business');
END
GO

IF NOT EXISTS (SELECT 1 FROM itemInfo.inventory)
BEGIN
    INSERT INTO itemInfo.inventory (item_id, quantity_in_stock, low_stock_threshold, last_restocked_at)
    VALUES
        (1, 20, 5, GETDATE()),
        (2, 12, 5, GETDATE()),
        (3, 9, 5, GETDATE()),
        (4, 100, 10, GETDATE()),
        (5, 80, 10, GETDATE()),
        (6, 15, 3, GETDATE());
END
GO