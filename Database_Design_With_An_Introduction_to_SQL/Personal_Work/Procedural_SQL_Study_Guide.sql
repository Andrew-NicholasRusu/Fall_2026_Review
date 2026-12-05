CREATE SCHEMA Procedural_Practice;
USE Procedural_Practice;

-- Topics Covered:
	-- 1. Views
    -- 2. Procedures
    -- 3. Variables and Arithmetic
    -- 4. Conditional statements
    -- 5. Repetition: LOOP & WHILE
    -- 6. IN parameters

/* 1. Views */
# A view is a named SELECT query. It normally stores the query definition rather than a separate copy of its rows. 

-- Example 1: List the producers with a price greater than 50. 

-- Define a reusable query.
CREATE VIEW PRICEGT50 AS 
	SELECT P_DESCRIPT, P_QOH, P_PRICE
    FROM PRODUCT
    WHERE P_PRICE > 50;
-- Query the view like a table.
SELECT * FROM PRICEGT50; -- Expected result : Only products priced above 50 appear, with the three selected columns. 

-- Example 2: GROUP BY produces one row per vendor code. SUM calculates total inventory value; 
# MAX, MIN and AVG describe quantities on hand.

-- Define the vendor inventory summary
CREATE VIEW PROD_STATS AS
	SELECT V_CODE, SUM(P_QOH * P_PRICE) AS TOTCOST, MAX(P_QOH)
    AS MAXQTY, MIN(P_QOH) AS MINQTY, AVG(P_QOH) AS AVGQTY
    FROM PRODUCT
    GROUP BY V_CODE;
SELECT * FROM PROD_STATS; -- Expected result: One row per V_CODE group; TOTCOST is the sum of quantity multiplied by unit price. 

############################################################################################################
/* 2. Procedures */
# A stored procedure is a named set of SQL statements stored in the database. CREATE defines it; CALL executes it. 
# DELIMITER is a client command (for example, in MySQL Workbench) that lets internal semicolons remain part of the procedure.

-- Remove the previous definition if it exists.
DROP PROCEDURE IF EXISTS TEMP_PROC;
-- Use $$ to end the entire CREATE statement.
DELIMITER $$
CREATE PROCEDURE TEMP_PROC()
BEGIN
	INSERT INTO VENDOR VALUES (26764, 'MICROSOFT', 'BILL GATES', '765', '546-8684', 'WA', 'N');
    SELECT 'NEW VENDOR ADDED!' AS RESULT;
END;
$$ 
DELIMITER ;
-- Execute the stores procedure
CALL TEMP_PROC(); -- Expected result: A vendor is inserted and a confirmation message appears. 
# Calling again with the same key can fail.

############################################################################################################
/* 3. Variables and arithmetic */
# DECLARE creates local variables inside BEGIN/END. DEFAULT initializes a variable. SET assigns a value.  

DROP PROCEDURE IF EXISTS MUL_PORC;
DELIMITER $$
CREATE PROCEDURE MUL_PORC()
BEGIN 
	DECLARE MYNUM1 NUMERIC(1) DEFAULT 5;
    DECLARE MYNUM2 NUMERIC(1);
    DECLARE TOTAL INT;
    DECLARE MESSAGE VARCHAR(15) DEFAULT 'TOTAL IS: ';
-- Assign the second operand
	SET MYNUM2=6;
-- Multiple the two operands
	SET TOTAL= MYNUM1 * MYNUM2;
-- Return the formatted result.
	SELECT CONCAT(MESSAGE, TOTAL) AS 'RESULT';
END;
$$
DELIMITER ;
CALL MUL_PORC(); -- Expected result : TOTAL IS: 30 
# Local variables without DEFAULT initially contain NULL. Declare variables before executable statements.

############################################################################################################
/* 4. Conditional statements */

# 4.1 : IF / ELSE
-- The condition determines which branch executes. Exactly one branch is selected here.
DROP PROCEDURE IF EXISTS MUL_PORC;
DELIMITER $$
CREATE PROCEDURE MUL_PORC()
BEGIN
	DECLARE MYNUM1 INT DEFAULT 5;
    DECLARE MYNUM2 INT DEFAULT 60;
    DECLARE TOTAL INT;
    DECLARE MESSAGE VARCHAR(50);
    SET TOTAL = MYNUM1 * MYNUM2;
-- Compare the calculated value with the threshold.
	IF TOTAL < 100 THEN 
		SET MESSAGE = 'TOTAL IS SMALL: ';
	ELSE 
		SET MESSAGE='TOTAL IS LARGE: ';
	END IF;
    SELECT CONCAT(MESSAGE, TOTAL) AS 'RESULT';
END;
$$
DELIMITER ;
CALL MUL_PORC(); -- Expected result: TOTAL IS LARGE: 300

# 4.2 IF / ELSEIF / ELSE
-- Conditions are evaluated from top to bottom. The first true branch runs.
DROP PROCEDURE IF EXISTS MUL_PROCIFELSE;
DELIMITER $$
CREATE PROCEDURE MUL_PROCIFELSE()
BEGIN
	DECLARE NUM1 INT DEFAULT 5;
    DECLARE NUM2 INT DEFAULT 60;
    DECLARE TOTAL INT;
    DECLARE MESSAGE VARCHAR(50);
	SET TOTAL = NUM1 * NUM2;
-- Check the smallest range first.
	IF TOTAL < 100 THEN
		SET MESSAGE='THE TOTAL IS SMALL ';
	ELSEIF TOTAL >= 100 AND TOTAL <= 500 THEN
		SET MESSAGE='TJE TOTAL IS MEDIUM ';
	ELSEIF TOTAL > 500 AND TOTAL <= 1000 THEN
		SET MESSAGE='THE TOTAL IS BIG ';
	ELSE
		SET MESSAGE='THE NUMBER HUGE ';
	END IF;
	SELECT CONCAT(MESSAGE, TOTAL) AS 'RESULT';
END;
$$
DELIMITER ;
CALL MUL_PROCIFELSE(); -- Expected result : THE TOTAL IS MEDIUM 300. The boundary 500 belongs to MEDIUM because the condition includes TOTAL <= 500. 

############################################################################################################
/* 5. Repetition: LOOP and WHILE */

# 5.1: LOOP with LEAVE
-- LOOP repeats until an explicit exit. COUNTER is a label for the loop; LEAVE exits the labeled loop.
DROP PROCEDURE IF EXISTS LOOP_PORC;
DELIMITER $$
CREATE PROCEDURE LOOP_PORC()
BEGIN
	DECLARE NYNUM INT DEFAULT 1;
    DECLARE RESULT VARCHAR(100) DEFAULT MYNUM;
-- Start the labeled loop.
	COUNTER: LOOP
    SET MYNUM=MYNUM+1;
-- Stop before appending 21.
	IF MYNUM>20 THEN
		LEAVE COUNTER;
	END IF;
-- Append the enxt number.
	SET RESULT=CONCAT(RESULT, ', ', MYNUM);
    END LOOP;
    SELECT RESULT;
END;
$$
DELIMITER ;
CALL LOOP_PORC(); -- Expected result: A single string containing 1, 2, ..., 20. 

# 5.2: WHILE
-- WHILE tests its condition before each iteration. Here the counter increases until it reaches 20.
DROP PROCEDURE IF EXISTS WHILE_PORC;
DELIMITER $$
CREATE PROCEDURE WHILE_PROC()
BEGIN
	DECLARE MYNUM INT DEFAULT 1;
    DECLARE RESULT VARCHAR(100) DEFAULT MYNUM;
-- Repeat while the condition is true.
	WHILE MYNUM < 20 DO
		SET MYNUM=MYNUM+1;
        SET RESULT=CONCAT(RESULT, ', ', MYNUM);
	END WHILE;
    SELECT RESULT;
END;
$$
DELIMITER ;
CALL WHILE_PROC(); -- Expected result: A single string containing 1, 2, ..., 20.

############################################################################################################
/* 6. IN Parameters */

# 6.1: Fixed discount increase
-- The WHERE clause selects products with at least twice their minimum stock. The procedure increases the current discount by 0.05.
DROP PROCEDURE IF EXISTS PRC_PROD_DISCOUNT;
DELIMITER $$
CREATE PROCEDURE PRC_PROD_DISCOUNT()
BEGIN
	UPDATE PRODUCT
    SET P_DISCOUNT = P_DISCOUNT + 0.05
    WHERE P_QOH >= P_MIN * 2;
    SELECT '** UPDATE FINISHED.';
END;
$$
DELIMITER ;
CALL PRC_PROD_DISCOUNT();
SELECT P_CODE, P_DESCRIPT, P_QOH, P_MIN, P_DISCOUNT FROM PRODUCT; -- Expected result: The discount increases by five percentage points for qualifying rows.

# 6.2: Parameterized discount 
-- An IN parameter passes a value into the procedure. 
DROP PROCEDURE IF EXISTS PRC_PROC_DISCOUNT1;
DELIMITER $$
CREATE PROCEDURE PRC_PROD_DISCOUNT1(IN WPI DECIMAL (2,2))
BEGIN 
	UPDATE PRODUCT
-- Add the input parameter to the current discount.
	SET P_DISCOUNT = P_DISCOUNT + WPI
    WHERE P_QOH >= P_MIN * 2;
    SELECT '** UPDATE FINISHED.';
END;
$$
DELIMITER ;
-- Call the procedure with an argument.
CALL PRC_PROD_DISCOUNT1(0.33);
SELECT P_CODE, P_DESCRIPT, P_QOH, P_MIN, P_DISCOUNT FROM PRODUCT; -- Expected result: The supplied 0.33 is added to qualifying discounts. 
-- This is an increase, not a replacement. 

# Note: Each call adds to the existing discount. 
# Repeated calls can exceed the allowed discount range; run on fresh practice data.

