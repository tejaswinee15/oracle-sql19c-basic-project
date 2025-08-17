-- Oracle 19c Project: Employee & Sales Management System --


--- SECTION A: Create project user (run as SYSDBA) ---

-- Connect as SYSDBA in your terminal, then run the script (@file.sql will execute this file):
-- Windows/Linux example to start SQL*Plus as SYSDBA:
--   sqlplus / as sysdba

-- Create a clean project user 'sales_user' with a simple password.
-- Note: change the password if you prefer something else.
-- If the user already exists, this CREATE will fail — if that happens, either DROP the user first
-- (as SYSDBA: DROP USER sales_user CASCADE;) or connect manually to sales_user and skip this block.

--CREATING USER AND GRANT PERMISSION TO THE USER TO EXECUTE QUERIES --
CREATE USER sales_user IDENTIFIED BY Sales123
  
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE TRIGGER, CREATE PROCEDURE, UNLIMITED TABLESPACE TO sales_user;

-- If by creating user it will not allow you to execute quries then run the following command to give full permission to the created user --
--You need to give the user a quota on the USERS tablespace.--
ALTER USER sales_user QUOTA UNLIMITED ON USERS;


-- Connect into the schema we just created so the following CREATE TABLE statements run in sales_user.
CONNECT sales_user/Sales123

 --- Connected as SALES_USER. Now creating tables and inserting sample data ---

/* ==================================================================
   SECTION B: Create tables
   ================================================================== */

CREATE TABLE departments (
  dept_id   NUMBER PRIMARY KEY,
  dept_name VARCHAR2(50) NOT NULL,
  location  VARCHAR2(50)
);

CREATE TABLE employees (
  emp_id     NUMBER PRIMARY KEY,
  first_name VARCHAR2(30),
  last_name  VARCHAR2(30),
  email      VARCHAR2(100) UNIQUE,
  phone      VARCHAR2(20),
  hire_date  DATE DEFAULT SYSDATE,
  job_title  VARCHAR2(50),
  salary     NUMBER(10,2) CHECK (salary >= 0),
  dept_id    NUMBER,
  manager_id NUMBER,
  CONSTRAINT fk_emp_dept FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
  CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);

CREATE TABLE customers (
  cust_id   NUMBER PRIMARY KEY,
  cust_name VARCHAR2(80) NOT NULL,
  email     VARCHAR2(100),
  phone     VARCHAR2(20),
  city      VARCHAR2(50)
);

CREATE TABLE products (
  prod_id   NUMBER PRIMARY KEY,
  prod_name VARCHAR2(100) NOT NULL,
  category  VARCHAR2(50),
  price     NUMBER(10,2) CHECK (price >= 0)
);

CREATE TABLE sales (
  sale_id   NUMBER PRIMARY KEY,
  cust_id   NUMBER,
  prod_id   NUMBER,
  emp_id    NUMBER,
  sale_date DATE DEFAULT SYSDATE,
  quantity  NUMBER CHECK (quantity > 0),
  CONSTRAINT fk_sale_cust FOREIGN KEY (cust_id) REFERENCES customers(cust_id),
  CONSTRAINT fk_sale_prod FOREIGN KEY (prod_id) REFERENCES products(prod_id),
  CONSTRAINT fk_sale_emp FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

COMMIT;

/* ==================================================================
   SECTION C: Insert sample data (note explicit IDs so you see how FK values map)
   We carefully insert manager rows first so manager_id foreign keys succeed.
   ================================================================== */

-- Departments
INSERT INTO departments (dept_id, dept_name, location) VALUES (1, 'Sales', 'Mumbai');
INSERT INTO departments (dept_id, dept_name, location) VALUES (2, 'HR', 'Delhi');
INSERT INTO departments (dept_id, dept_name, location) VALUES (3, 'IT', 'Bengaluru');

-- Employees: insert managers first (1,3,5) then their reports
INSERT INTO employees (emp_id, first_name, last_name, email, phone, hire_date, job_title, salary, dept_id, manager_id)
VALUES (1, 'Amit', 'Shah', 'amit.shah@example.com', '9123456780', DATE '2019-02-15', 'Sales Manager', 90000, 1, NULL);

INSERT INTO employees (emp_id, first_name, last_name, email, phone, hire_date, job_title, salary, dept_id, manager_id)
VALUES (3, 'Vikram', 'Patel', 'vikram.patel@example.com', '9123456782', DATE '2018-11-20', 'HR Manager', 85000, 2, NULL);

INSERT INTO employees (emp_id, first_name, last_name, email, phone, hire_date, job_title, salary, dept_id, manager_id)
VALUES (5, 'Karan', 'Singh', 'karan.singh@example.com', '9123456784', DATE '2017-07-11', 'IT Manager', 95000, 3, NULL);

-- Reports (references manager ids above)
INSERT INTO employees (emp_id, first_name, last_name, email, phone, hire_date, job_title, salary, dept_id, manager_id)
VALUES (2, 'Riya', 'Khan', 'riya.khan@example.com', '9123456781', DATE '2020-06-01', 'Sales Executive', 50000, 1, 1);

INSERT INTO employees (emp_id, first_name, last_name, email, phone, hire_date, job_title, salary, dept_id, manager_id)
VALUES (4, 'Sana', 'Rao', 'sana.rao@example.com', '9123456783', DATE '2021-01-05', 'HR Executive', 45000, 2, 3);

INSERT INTO employees (emp_id, first_name, last_name, email, phone, hire_date, job_title, salary, dept_id, manager_id)
VALUES (6, 'Meera', 'Das', 'meera.das@example.com', '9123456785', DATE '2022-03-22', 'Developer', 60000, 3, 5);

-- Customers
INSERT INTO customers (cust_id, cust_name, email, phone, city) VALUES (1, 'Blue Retailers', 'contact@blueretail.com', '9810012345', 'Mumbai');
INSERT INTO customers (cust_id, cust_name, email, phone, city) VALUES (2, 'Green Stores', 'info@greenstores.com', '9810012346', 'Delhi');
INSERT INTO customers (cust_id, cust_name, email, phone, city) VALUES (3, 'Red Distributors', 'sales@reddist.com', '9810012347', 'Bengaluru');

-- Products
INSERT INTO products (prod_id, prod_name, category, price) VALUES (1, 'Laptop Pro 14', 'Electronics', 120000);
INSERT INTO products (prod_id, prod_name, category, price) VALUES (2, 'Office Chair', 'Furniture', 8000);
INSERT INTO products (prod_id, prod_name, category, price) VALUES (3, 'Noise Cancelling Headphones', 'Electronics', 15000);
INSERT INTO products (prod_id, prod_name, category, price) VALUES (4, 'Ergonomic Keyboard', 'Electronics', 2500);

-- Sales (explicit sale_id so it's clear)
INSERT INTO sales (sale_id, cust_id, prod_id, emp_id, sale_date, quantity) VALUES (1, 1, 1, 2, DATE '2023-06-10', 2);
INSERT INTO sales (sale_id, cust_id, prod_id, emp_id, sale_date, quantity) VALUES (2, 2, 2, 2, DATE '2023-06-12', 5);
INSERT INTO sales (sale_id, cust_id, prod_id, emp_id, sale_date, quantity) VALUES (3, 3, 3, 6, DATE '2023-07-01', 3);
INSERT INTO sales (sale_id, cust_id, prod_id, emp_id, sale_date, quantity) VALUES (4, 1, 4, 2, DATE '2023-07-20', 10);

COMMIT;

/* ==================================================================
   SECTION D: Example queries
   ================================================================== */

-- 1) Show all employees
SELECT * FROM employees;

-- 2) Employees with salary > 60000
SELECT first_name, last_name, salary FROM employees WHERE salary > 60000;

-- 3) Join employees with departments
SELECT e.first_name, e.last_name, d.dept_name
FROM employees e JOIN departments d ON e.dept_id = d.dept_id;

-- 4) Sales details (join sales, customers, products, employees)
SELECT s.sale_id, c.cust_name, p.prod_name, e.first_name || ' ' || e.last_name AS sold_by, s.quantity, s.sale_date
FROM sales s
JOIN customers c ON s.cust_id = c.cust_id
JOIN products p ON s.prod_id = p.prod_id
JOIN employees e ON s.emp_id = e.emp_id;

-- 5) Total revenue per customer (price * quantity)
SELECT c.cust_name, SUM(p.price * s.quantity) total_revenue
FROM sales s
JOIN customers c ON s.cust_id = c.cust_id
JOIN products p ON s.prod_id = p.prod_id
GROUP BY c.cust_name;

-- 6) How to check which user i've logged in as?
SHOW USER; OR
SELECT USER FROM dual;

-- 7). Show all rows and columns from each table
SELECT * FROM departments;
SELECT * FROM employees;

-- 8). Retrieve specific columns
SELECT first_name, last_name FROM employees;

-- 9). Apply a simple filter
SELECT * FROM employees WHERE salary > 60000;

-- 10). Multiple conditions (AND/OR)
SELECT * FROM employees
WHERE dept_id = 1 AND salary > 50000;

-- 11) Sort by salary (descending)
SELECT first_name, last_name, salary
FROM employees
ORDER BY salary DESC;

-- 12) Show employee name as single column
SELECT first_name || ' ' || last_name AS full_name
FROM employees;

-- 13) Sort by multiple columns
SELECT * FROM employees
ORDER BY dept_id, salary DESC;

-- 14) Employees with their department names
SELECT e.first_name, e.last_name, d.dept_name
FROM employees e
JOIN departments d ON e.dept_id = d.dept_id;

-- 15) Sales with product and customer info
SELECT s.sale_id, c.cust_name, p.prod_name, s.quantity
FROM sales s
JOIN customers c ON s.cust_id = c.cust_id
JOIN products p ON s.prod_id = p.prod_id;

-- 16) Who sold which product?
SELECT s.sale_id, e.first_name || ' ' || e.last_name AS sold_by, p.prod_name
FROM sales s
JOIN employees e ON s.emp_id = e.emp_id
JOIN products p ON s.prod_id = p.prod_id;

-- 17) Total sales revenue
SELECT SUM(p.price * s.quantity) AS total_revenue
FROM sales s
JOIN products p ON s.prod_id = p.prod_id;

-- 18) Total revenue per customer
SELECT c.cust_name, SUM(p.price * s.quantity) AS revenue
FROM sales s
JOIN customers c ON s.cust_id = c.cust_id
JOIN products p ON s.prod_id = p.prod_id
GROUP BY c.cust_name;

-- 19) Number of employees in each department
SELECT dept_id, COUNT(*) AS emp_count
FROM employees
GROUP BY dept_id;

-- 20) Add a new product
INSERT INTO products (prod_id, prod_name, category, price)
VALUES (5, 'Gaming Mouse', 'Electronics', 3500);

-- 21) Update prices
UPDATE products
SET price = price * 1.05
WHERE category = 'Electronics';

-- 22) Remove a customer
DELETE FROM customers
WHERE cust_id = 3;

-- 23) Check existing constraints
SELECT constraint_name, table_name, constraint_type
FROM user_constraints;

-- 24) Test transaction control
UPDATE employees SET salary = salary + 1000 WHERE dept_id = 1;
ROLLBACK; -- Undo the change
COMMIT;   -- Save changes

-- 25) Query to find second highest salary from employees.
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- 26) Query to find second highest salary from employees with their first and lastname.
SELECT first_name, last_name, salary
FROM employees
WHERE salary = (
    SELECT MAX(salary)
    FROM employees
    WHERE salary < (
        SELECT MAX(salary)
        FROM employees
    )
);

-- 27) Query to create Index on table column
-- (to speed up lookups on the last_name column of employees table:)
CREATE INDEX idx_employees_lastname
ON employees (last_name);

-- 28) query shows all indexes created in a schema:
SELECT index_name, table_name
FROM user_indexes;

-- 29) Query to drop Index 
DROP INDEX idx_employees_lastname;

-- 30) DELETE and Truncate 
DELETE FROM table_name WHERE (condition);
-- (DELETE CAN BE ROLLBACKED USING ROLLBACK)

ROLLBACK;
(This will undo the delete query and whatever data was deleted will be back)

--TRUNCATE
TRUNCATE TABLE TABLE_NAME;
--(This will delete the entire table and there's no undo for TRUNCATE command)

EXIT
