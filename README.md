McNeese Bookstore

An online campus bookstore where students can search for textbooks and supplies, add them to a cart and place an order.

We built it as a team. It's a student project, not an official McNeese State University site.

Features
Search by title, author, ISBN or category
Filter by category, price and stock
Create an account and log in
Add items to a cart and place an order
Stock is checked and updated with every order
Tech stack
Front end: HTML, CSS, JavaScript
Back end: Node.js, Express
Database: Microsoft SQL Server
Login: JWT, with passwords hashed by bcrypt
How to run it

You'll need Windows, Node.js and SQL Server.

In SQL Server Management Studio, run database/01_schema.sql, then database/02_seed.sql.
In the server folder, copy .env.example, name the copy .env, and fill in your settings.
Open a terminal in the project folder and run:
bash
cd server
npm install
npm start
Go to http://localhost:3000
