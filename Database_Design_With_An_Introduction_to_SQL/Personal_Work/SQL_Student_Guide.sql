# This comprehensive guide covers all 12 sections, from schema creation to advanced subqueries and SQL functions. 
# Each query example is presented with clear explanations. The queries in Sections 2–10 are based on the SaleCo database, 
# while the queries in Section 11 are based on the SimpleCo schema created in Section 1.

-- Section 1: Creating a Database Schema (STUDENTGUIDE)
CREATE SCHEMA STUDENTGUIDE; # Creates a new database named STUDENTGUIDE. This initializes a new schema to hold related tables and data.

-- Section 2: Basic SELECT Queries
### SaleCo Database must be used throught sections 2 to 10: ###

# Display All Columns
SELECT *
FROM PRODUCT; # Retrieves all columns and rows from the PRODUCT table.

# Select Specific Columns
SELECT P_CODE, P_DESCRIPT, P_PRICE, P_QOH
FROM PRODUCT; # Displays specific columns rather than all columns in the PRODUCT table.

# Using Column Aliases
SELECT P_CODE, P_DESCRIPT AS DESCRIPTION, P_PRICE AS "UNIT PRICE", P_QOH AS QTY
FROM PRODUCT; # Uses aliases to rename column headings in the output, improving readability.

-- Section 3: Arithmetic and Calculations

# Compute Total Value (Without Alias)
SELECT P_CODE, P_DESCRIPT, P_PRICE, P_QOH * P_PRICE
FROM PRODUCT; # Performs arithmetic multiplication to calculate each product’s total value, without naming the new column.

# Compute Total Value (With Alias)
SELECT P_CODE, P_DESCRIPT, P_PRICE, P_QOH * P_PRICE AS TOTALVALUE 
FROM PRODUCT; # Calculates the total inventory value and labels the new column as TOTALVALUE.

-- Section 4: Date Arithmetic

# Add 90 Days to a Date
SELECT P_CODE, P_INDATE, DATE_ADD(P_INDATE, INTERVAL 90 DAY) AS EXPDATE
FROM PRODUCT; # Adds 90 days to each product’s input date (P_INDATE), often used to determine expiry or review dates.

# Subtract 90 Days from Current Date
SELECT P_CODE, P_INDATE, DATE_SUB(NOW(), INTERVAL 90 DAY) AS CUTOFF
FROM PRODUCT; # Subtracts 90 days from the current date, useful for identifying older entries.

-- Section 5: DISTINCT , Sorting and Limit

# List Unique Vendor Codes
SELECT DISTINCT V_CODE
FROM VENDOR; # Displays each vendor code only once, eliminating duplicates using DISTINCT.

# Sort by Price Ascending
SELECT P_CODE, P_DESCRIPT, P_QOH, P_PRICE
FROM PRODUCT 
ORDER BY P_PRICE; # Orders the results by product price in ascending order (lowest to highest).

# Sort by Price Descending
SELECT P_CODE, P_DESCRIPT, P_QOH, P_PRICE
FROM PRODUCT
ORDER BY P_PRICE DESC; # Orders the results by price from highest to lowest using DESC.

# LIMIT to specify the number of records to return.
SELECT P_CODE, P_DESCRIPT, P-QOH, P_PRICE
FROM PRODUCT LIMIT 3; # Displays first three rows

SELECT P_CODE, P_DESCRIPT, P_QOH, P_PRICE
FROM PRODUCT ORDER BY P_PRICE DESC
LIMIT 5; # LIST 5 PRODUCTS WITH THE HIGHEST PRICE

-- Section 6: Filtering Data

# Filter by Vendor Code
SELECT P_CODE, P_DESCRIPT, P_PRICE, P_QOH, V_CODE
FROM PRODUCT
WHERE V_CODE=21344; # Retrieves products where the vendor code equals 21344.

# Exclude Vendor Code
SELECT P_CODE, P_DESCRIPT, P_PRICE, P_QOH, V_CODE
FROM PRODUCT
WHERE V_CODE<>21344; # Retrieves products from all vendors except the one with code 21344.

# Products Below Price 10
SELECT P_CODE, P_DESCRIPT, P_PRICE, P_QOH, V_CODE
FROM PRODUCT
WHERE P_PRICE <= 10; # Lists all products priced at $10 or less.

# Filter by Date
SELECT P_CODE, P_DESCRIPT, P_PRICE, P_QOH, P_INDATE
FROM PRODUCT
WHERE P_INDATE > '2021-01-20'; # Displays products added after January 20, 2021.

# Using Logical Operators
SELECT *
FROM PRODUCT
WHERE P_PRICE >= 50 AND P_PRICE <= 100; # Uses AND to return products priced between $50 and $100.

# Using BETWEEN Operator
SELECT *
FROM PRODUCT
WHERE P_PRICE BETWEEN 50 AND 100; # BETWEEN performs the same range check as AND but is more readable.

# Using OR Operator
SELECT *
FROM PRODUCT
WHERE V_CODE = 21344 OR V_CODE = 24288; # Retrieves products supplied by either vendor 21344 or 24288.

# Using IN Operator
SELECT *
FROM PRODUCT
WHERE V_CODE IN(21344, 24288); # Selects products from listed vendor codes (21344, 24288)

# Using LIKE Pattern Matching
-- % means zero or more characters.
SELECT V_NAME, V_CONTACT, V_AREACODE
FROM VENDOR
WHERE V_CONTACT LIKE 'SMITH%'; # LIKE 'SMITH%' finds values that begin with SMITH.
# Searches for vendor contacts whose name starts with 'SMITH' 

# LIKE with Underscore
-- _ means exactly one character.
SELECT *
FROM VENDOR 
WHERE V_CONTACT LIKE 'Johns_n'; # The underscore (_) matches any single character. Finds names that start with  Johns,  then one unknown character, then n.

# Checking for NULL Values
SELECT P_CODE, P_DESCRIPT, V_CODE
FROM PRODUCT
WHERE V_CODE IS NULL; # Returns all products that do not have an associated vendor code.

-- Section 7: Joins

# Join Multiple Tables with NATURAL JOIN
SELECT CUS_CODE, CUS_LNAME, INV_NUMBER, INV_DATE
FROM CUSTOMER NATURAL JOIN INVOICE; # Performs a natural join between CUSTOMER and INVOICE tables using common columns automatically.

SELECT INV_NUMBER, P_CODE, P_DESCRIPT, LINE_UNITS, LINE_PRICE
FROM INVOICE NATURAL JOIN LINE NATURAL JOIN PRODUCT; # Combines INVOICE, LINE, and PRODUCT tables using shared column names.

# JOIN USING Example:
SELECT P_CODE, P_DESCRIPT, V_CODE, V_NAME
FROM PRODUCT JOIN VENDOR USING(V_CODE); # Explicitly joins PRODUCT and VENDOR tables using the V_CODE column.

# JOIN ON Example:
SELECT INVOICE.INV_NUMBER, PRODUCT.P_CODE, P_DESCRIPT, LINE_UNITS, LINE_PRICE
FROM INVOICE JOIN LINE ON(INVOICE.INV_NUMBER = LINE.INV_NUMBER) 
JOIN PRODUCT ON (LINE.P_CODE = PRODUCT.P_CODE); # Demonstrates joining multiple tables using specific column relationships.

-- OUTTER JOIN: 
	-- THE LEFT JOIN RETURNS NOT ONLY THE ROWS MATCHING THE JOIN CONDITION (THAT IS, ROWS WITH MATCHING VALUES IN THE COMMON COLIMN) 
    -- BUT ALSO THE ROWS IN THE LEFT TABLE WITH UNMATCHED VALUES IN THE RIGHT TABLE.
    
	-- THE RIGHT JOIN RETURNS NOT ONLY THE ROWS MATCHING THE JOIN CONDITION (THAT IS, ROWS WITH MATCHING VALUES IN THE COMMON COLIMN) 
    -- BUT ALSO THE ROWS IN THE RIGHT TABLE WITH UNMATCHED VALUES IN THE LEFT TABLE.

# LEFT JOIN Example
SELECT P_CODE, VENDOR.V_CODE, V_NAME 
FROM VENDOR LEFT JOIN PRODUCT ON VENDOR.V_CODE = PRODUCT.V_CODE; # LEFT JOIN returns all rows from the left table (VENDOR) and matches from PRODUCT when available.

# RIGHT JOIN Example
SELECT P_CODE, VENDOR.V_CODE, V_NAME 
FROM VENDOR RIGHT JOIN PRODUCT ON VENDOR.V_CODE = PRODUCT.V_CODE; # RIGHT JOIN returns all rows from PRODUCT and matching rows from VENDOR.

# Finding Vendors without Products
SELECT VENDOR.V_CODE, V_NAME, P_CODE 
FROM PRODUCT RIGHT JOIN VENDOR ON PRODUCT.V_CODE = VENDOR.V_CODE = VENDOR.V_CODE
WHERE P_CODE IS NULL; # Shows vendors that are not associated with any product.

# Join with Aliases
SELECT P_DESCRIPT, P_PRICE, V_NAME, V_CONTACT 
FROM PRODUCT AS P JOIN VENDOR AS V ON P.V_CODE = V.V_CODE; # Uses table aliases to simplify table references in joins.

# Recursive (Self) Join: A TABLE ALIAS IS USEFULL WHEN A TABLE MUST BE RECURSIVELY JOIN TO ITSELF.
SELECT E.EMP_NUM, E.EMP_LNAME, E.EMP_MGR, M.EMP_LNAME 
FROM EMP E JOIN EMP M ON E.EMP_MGR = M.EMP_NUM; # List of employees with their managers.

-- Section 8: Aggregation and Grouping

# Count All Products
SELECT COUNT(P_CODE) 
FROM PRODUCT; # Counts the total number of products.

# Count Distinct Vendors
SELECT COUNT(DISTINCT V_CODE)
FROM PRODUCT; # Counts unique vendor codes among products.

# Minimum & Maximum Prices
SELECT MIN(P_PRICE) AS MINPRICE, MAX(P_PRICE) AS MAXPRICE
FROM PRODUCT; # Finds the lowest and highest product prices.

# Sum of Customer Balances
SELECT SUM(CUS_BALANCE) AS TOTALBALANCE
FROM CUSTOMER; # Calculates the total of all customer balances.

# Average Product Price
SELECT AVG(P_PRICE) AS AVGPRICE
FROM PRODUCT; # Computes the average product price.

# Average Price by Vendor
SELECT V_CODE, AVG(P_PRICE) AS AVGPRICE
FROM PRODUCT
GROUP BY V_CODE; # Groups products by vendor and calculates average price per vendor.

# Vendor Product Summary
SELECT VENDOR.V_CODE, V_NAME, COUNT(P_CODE) AS NUMPROD, AVG(P_PRICE) AS AVGPRICE
FROM VENDOR JOIN PRODUCT ON VENDOR.V_CODE = PRODUCT.V_CODE
GROUP BY V_CODE, V_NAME
ORDER BY V_NAME; # Counts products and finds average price for each vendor.

# Using HAVING Clause
SELECT V_CODE, COUNT(P_CODE) AS NUMPRODS
FROM PRODUCT GROUP BY V_CODE
HAVING AVG(P_PRICE) < 10
ORDER BY V_CODE; # Filters grouped results to only vendors whose average product price is below $10.

-- Section 9: Subqueries 

#### Where Subqueries ####

## Subquery Comparing Average Units:
SELECT INV_NUMBER, P_CODE, LINE_UNITS
FROM LINE LS
WHERE LS.LINE_UNITS > (SELECT AVG(LINE_UNITS) FROM LINE LA WHERE LS.P_CODE = LA.P_CODE); 
# Selects invoice lines with above-average quantity per product. 

## Products Above Average Price
SELECT P_CODE, P_PRICE
FROM PRODUCT
WHERE P_PRICE >= (SELECT AVG(P_PRICE) FROM PRODUCT);
# Lists products whose price is equal to or above the average product price.

## Customer Who Bought Specific Product
SELECT DISTINCT CUS_CODE, CUS_LNAME, CUS_FNAME
FROM CUSTOMER JOIN INVOICE USING (CUS_CODE) JOIN LINE USING (INV_NUMBER) JOIN PRODUCT USING (P_CODE)
WHERE P_CODE = (SELECT P_CODE FROM PRODUCT WHERE P_DESCRIPTS = 'CLAW HAMMER');
# Lists all customers who purchased the product 'CLAW HAMMER'.

#### EXISTS Subquery ####
SELECT *
FROM VENDOR
WHERE EXISTS (SELECT * FROM PRODUCT WHERE P_QOH >= P_MIN);
# Uses EXISTS to check for vendors with at least one product meeting the quantity condition.

#### IN Subqueries ####
SELECT DISTINCT CUS_CODE, CUS_LNAME, CUS_FNAME, P_DESCRIPT
FROM CUSTOMER JOIN INVOICE USING (CUS_CODE) JOIN LINE USING (INV_NUMBER) JOIN PRODUCT USING (P_CODE)
WHERE P_CODE IN (SELECT P_CODE FROM PRODUCT WHERE P_DESCRIPT LIKE '%HAMMER%' OR P_DESCRIPT LIKE '%SAW%');
# Finds customers who purchased any product with 'HAMMER' or 'SAW' in its description.

## Vendors Without Products
SELECT V_CODE, V_NAME
FROM VENDOR
WHERE V_CODE NOT IN (SELECT V_CODE FROM PRODUCT WHERE V_CODE IS NOT NULL);
# Finds vendors that do not have any products listed.

#### HAVING Subquery ####
SELECT P_CODE, SUM(LINE_UNITS) AS TOTALUNITS
FROM LINE GROUP BY P_CODE
HAVING SUM(LINE_UNITS) > (SELECT AVG(LINE_UNITS) FROM LINE);
# Displays products whose total quantity sold is greater than the average quantity sold.

#### Attribute List Subquery
SELECT P_CODE, P_PRICE, (SELECT AVG(P_PRICE) FROM PRODUCT) AS AVGPRICE, 
		P_PRICE - (SELECT AVG(P_PRICE) FROM PRODUCT) AS DIFF
FROM PRODUCT; # Shows the price difference between each product and the overall average price.

-- Section 10: SQL Functions

# Extract Year from Date:
SELECT EMP_LNAME, EMP_FNAME, EMP_DOB, YEAR(EMP_DOB) AS YEAR
FROM EMPLOYEE
WHERE YEAR(EMP_DOB) = 1981; -- Extracts and filters employees born in 1981 using YEAR() function.

# Extract Month from Date
SELECT EMP_LNAME, EMP_FNAME, EMP_DOB, MONTH(EMP_DOB) AS MONTH
FROM EMPLOYEE
WHERE MONTH(EMP_DOB) = 11; # Finds employees born in November using MONTH() function.

# Rounding Values
SELECT P_CODE, P_PRICE, ROUND(P_PRICE, 1) AS PRICE1, ROUND(P_PRICE, 0) AS PRICE0
FROM PRODUCT; # Rounds product prices to one decimal or nearest whole number.

# String Length Function
SELECT EMP_LNAME, LENGTH(EMP_LNAME) AS NAMESIZE
FROM EMPLOYEE; # Displays each employee’s last name and its character length.

# Concatenate and Uppercase
SELECT UPPER(CONCAT(CONCAT(EMP_LNAME, ','), EMP_FNAME)) AS NAME
FROM EMPLOYEE; # Combines and capitalizes employee names using CONCAT() and UPPER().

-- Section 11: Data Definition Commands
# Must use the StudentGuide schema

# Creating Table Structures
CREATE TABLE VENDOR (
V_CODE INTEGER NOT NULL UNIQUE,
V_NAME VARCHAR(35) NOT NULL,
V_CONTACT VARCHAR(25) NOT NULL,
V_AREACODE CHAR(3) NOT NULL, V_PHONE CHAR(8) NOT NULL,
V_STATE CHAR(2) NOT NULL,
V_ORDER CHAR(1) NOT NULL,
PRIMARY KEY(V_CODE)); # Defines the structure of the VENDOR table with primary key and constraints.

# Create Product Table
CREATE TABLE PRODUCT (
P_CODE VARCHAR(10) NOT NULL UNIQUE,
P_DESCRIPT VARCHAR(35) NOT NULL,
P_INDATE DATE NOT NULL, P_QOH SMALLINT NOT NULL,
P_MIN SMALLINT NOT NULL,
P_PRICE NUMERIC(8, 2) NOT NULL,
P_DISCOUNT NUMERIC(5, 2) NOT NULL,
V_CODE INTEGER,
PRIMARY KEY(P_CODE), FOREIGN KEY(V_CODE) REFERENCES VENDOR(V_CODE)); # Defines the PRODUCT table with a foreign key referencing the VENDOR table.

### ALTER TABLE ###
	-- Use ALTER TABLE to change the structure of an existing table. You can modify columns, add columns, add constraints, or remove columns.
    
# Modify a Column Data Type
ALTER TABLE PRODUCT
MODIFY P_PRICE NUMERIC(9, 2); # Changes the P_PRICE column in PRODUCT to NUMERIC(9,2), allowing up to 9 digits in total with 2 digits after the decimal point.

# Add a New Column
ALTER TABLE PRODUCT
ADD (P_SALECODE CHAR(1)); # Adds a new column named P_SALECODE to the PRODUCT table. The column stores one character.

# Add a Primary Key
ALTER TABLE PART 
ADD PRIMARY KEY (PART_CODE); # Adds a PRIMARY KEY constraint to PART_CODE so each PART row can be uniquely identified.

# Add a Foreign Key
ALTER TABLE PART 
ADD FOREIGN KEY (V_CODE) REFERENCES VENDOR(V_CODE); # Adds a FOREIGN KEY constraint so V_CODE in PART must match an existing V_CODE in the VENDOR table.

# Add a CHECK Constraint
ALTER TABLE PART 
ADD CHECK (PART_PRICE >= 0); # Adds a CHECK constraint to prevent negative values from being stored in PART_PRICE.

# Add Multiple Constraints at Once
ALTER TABLE PART 
ADD PRIMARY KEY(PART_CODE),
ADD FOREIGN KEY (V_CODE) REFERENCES VENDOR(V_CODE),
ADD CHECK(PART_PRICE >= 0); # Adds the primary key, foreign key, and CHECK constraints to the PART table in one ALTER TABLE statement.

# Drop a Column 
ALTER TABLE VENDOR
DROP COLUMN V_ORDER; # Removes the V_ORDER column from the VENDOR table.

# Drop a Table
DROP TABLE PART; # Deletes the PART table and its structure from the database.

-- Section 12: Data Manipulation Queries

# Insert Data 
INSERT INTO PRODUCT 
VALUES('11QER/31', 'POWER PAINTER', '2021-11-03',8,5,109.99,0.00,21225);
# Inserts a new record into the PRODUCT table.

# Update Data
UPDATE PRODUCT 
SET P_PRICE=17.99, P_MIN=10
WHERE P_CODE='13-Q2/P2'; # Updates price and minimum stock values for a specific product.

# Delete Data
DELETE *
FROM PRODUCT
WHERE P_CODE='13-Q2/P2'; # Deletes a record from the PRODUCT table where the product code matches.












