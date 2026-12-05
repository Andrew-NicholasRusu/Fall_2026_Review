-- Continue using Procedural_Practice
USE Procedural_Practice;

-- Topics Covered:
    -- 7. Temporary tables
    -- 8. Cursors: Process a query row by row 
    -- 9. Triggers 
    
############################################################################################################
/* 7. Temporary Tables */

# 7.1: Return a result per iteration without temporary table
-- A SELECT inside a loop returns a result set each time it executes. 
DROP PROCEDURE IF EXISTS TEMP_PROC1;
DELIMITER $$
CREATE PROCEDURE TEMP_PROC1()
BEGIN
	DECLARE NYNUM INT DEFAULT 1;
    WHILE MYNUM < 20 DO
		SET MYNUM=MYNUM+1;
        SELECT CONCAT('THE CURRENT VALUE IS: ', MYNUM) AS RESULT;
	END WHILE;
END;
$$
DELIMITER ;
CALL TEMP_PROC1(); -- Expected result : 19 separate result sets, showing values 2 through 20. The last result will be THE CURRENT VALUE IS: 20.

# 7.2: Temporary Tables 
-- A temporary table can hold many rows produced during a stored procedure so that the procedure returns one result set. 

-- Example 1:
DROP PROCEDURE IF EXISTS TABLE_PROC;
DELIMITER $$
CREATE PROCEDURE TABLE_PROC()
BEGIN
	DECLARE MYNUM INT DEFAULT 1;
-- Create a session-local table.
	CREATE TEMPORARY TABLE MYTAB (RESULT VARCHAR(100));
    WHILE MYNUM < 5 DO
		INSERT INTO MYTAB VALUES(CONCAT('THE CURRENT VALUE IS ', MYNUM));
        SET MYNUM = MYNUM + 1;
	END WHILE;
-- Return all collected rows.
	SELECT * FROM MYTAB;
-- Clean up after the report.
	DROP TEMPORARY TABLE MYTAB;
    END;
    $$
DELIMITER ;
CALL TABLE_PROC(); -- Expected result : Four rows: THE CURRENT VALUE IS 1 through 4. 

-- Example 2:
# SELECT COUNT(...) INTO stores a query result in a local variable. 
# The temporary table collects a report of counts by price range. 
DROP PROCEDURE IF EXISTS TEMP_PROC;
DELIMITER $$
CREATE PROCEDURE TEMP_PROC()
BEGIN
	DECLARE W_P1 INT DEFAULT 0;
    DECLARE W_P2 INT DEFAULT 10;
    DECLARE W_NUM INT DEFAULT 0;
    CREATE TEMPORARY TABLE MYTAB (RESULT VARCHAR(100));
    WHILE W_P2 < 300 DO
	-- Store the count rather than returning a result set
		SELECT COUNT(P_CODE) INTO W_NUM FROM PRODUCT
        WHERE P_PRICE BETWEEN W_P1 AND W_P2;
        INSERT INTO MYTAB VALUES(CONCAT('THERE ARE ', W_NUM, ' PRODUCTS WITH A PRICE BETWEEN ',
			W_P1, ' AND ', W_P2));
        SET W_P1 = W_P2 + 1;
        SET W_P2 = W_P2 + 50;
	END WHILE;
    SELECT * FROM MYTAB;
    DROP TEMPORARY TABLE MYTAB;
    END;
    $$
DELIMITER ;
CALL TEMP_PROC(); -- Expected result: Six rows for ranges 0–10, 11–60, 61–110, 111–160, 161–210 and 211–260.

# Important limitation: P_PRICE may contain decimals. These original integer-based ranges omit prices such as 
#10.50. A continuous range design could use P_PRICE >= lower_bound AND P_PRICE < upper_bound with 
# adjacent boundaries. The original loop also excludes prices above 260.

############################################################################################################
/* 8. Cursor: Process a query row by row */
-- A cursor lets a procedure fetch one row at a time.

# Example: This example lists products whose stock exceeds the average stock.
DROP PROCEDURE IF EXISTS CURSOR_PROC;
DELIMITER $$
CREATE PROCEDURE CURSOR_PROC()
BEGIN
	DECLARE W_P_CODE VARCHAR(15);
    DECLARE W_P_DESCRIPT VARCHAR(50);
    DECLARE W_TOT INT DEFAULT 0;
    DECLARE NOTFOUND INT DEFAULT 0;
-- Define the query to process.
	DECLARE PROD_CURSOR CURSOR FOR SELECT P_CODE, P_DESCRIPT
									FROM PRODUCT
                                    WHERE P_QOH > (SELECT AVG(P_QOH)
													FROM PRODUCT);
-- Set the flag when no more rows are available.
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET NOTFOUND = 1;
    DROP TEMPORARY TABLE IF EXISTS MYTAB;
    CREATE TEMPORARY TABLE MYTAB(RESULT VARCHAR(100));
    INSERT INTO MYTAB VALUES('==============');
-- Execute/open the cursor.
	OPEN PROD_CURSOR;
    GET_PRODCUTS: LOOP
-- Read the next row into local variables.
		FETCH PROD_CURSOR INTO W_P_CODE, W_P_DESCRIPT;
-- Exit before processing as unsuccessful fetch.
		IF NOTFOUND = 1 THEN
			LEAVE GET_PRODUCTS;
		END IF;
		INSERT INTO MYTAB VALUES(CONCAT(W_P_CODE,': ', W_P_DESCRIPT)); 
        SET W_TOT=W_TOT+1;
	END LOOP;
-- Release the cursor.
	CLOSE PROD_CURSOR;
    INSERT INTO MYTAB VALUES('============'); 
	INSERT INTO MYTAB VALUES(CONCAT('TOTAL PRODUCTS PROCESSED: ', W_TOT));
	SELECT RESULT AS 'PRODUCTS WITH P_QOH > AVG(P_QOH)' FROM MYTAB;
	DROP TEMPORARY TABLE MYTAB;
END;
$$
DELIMITER ;
CALL CURSOR_PROC(); -- Expected result : A report of qualifying product codes/descriptions and a count. Exact values depend on the database.

# Declaration order: local variables, cursor, then handler. OPEN → FETCH → test end flag → process → CLOSE. 
# A regular SELECT is preferable when no row-by-row processing is needed. 


############################################################################################################
/* 9. Triggers */

# 9.1: Trigger timing and events
-- A stored procedure is executed explicitly using CALL; a trigger executes automatically once for each affected row (FOR EACH ROW). 

-- Timing: BEFORE runs before the row operation; AFTER runs after the row operation succeeds. AFTER does not 
-- mean after the transaction commits. 

-- Event: INSERT adds a row, UPDATE modifies a row, and DELETE removes a row. Each event can be combined 
-- with either timing. 

# General syntax (choose one timing and one event):
-- DROP TRIGGER IF EXISTS TRIGGER_NAME; 
-- DELIMITER $$
-- CREATE TRIGGER TRIGGER_NAME
-- 		{BEFORE | AFTER} {INSERT | UPDATE | DELETE}
--     	ON TABLE_NAME FOR EACH ROW
-- BEGIN
-- 		-- SQL statements go here.
-- END;
-- $$
-- DELIMITER ; 
# NEW values can be assigned in a BEFORE INSERT or BEFORE UPDATE trigger. In AFTER triggers, NEW values cannot be changed. OLD values are read-only.

# 9.2: BEFORE triggers: UPDATE examples
-- BEFORE triggers can validate data. In these UPDATE examples, they also change NEW values before the row is saved.

-- Example 1: Automatically set a discount
DROP TRIGGER IF EXISTS TGR_PRODUCT_REORDER;
DELIMITER $$
CREATE TRIGGER TGR_PRODUCT_REORDER
-- Run before each affected product row is saved.
BEFORE UPDATE ON PRODUCT
FOR EACH ROW
BEGIN
-- Compare the proposed values.
	IF NEW.P_QOH <= NEW.P_MIN THEN
		SET NEW.P_DISCOUNT = 0.05;
	ELSE 
		SET NEW.P_DISCOUNT = 0.01;
	END IF;
END;
$$
DELIMITER ;
UPDATE PRODCUT SET P_QOH = 3 WHERE P_CODE='13-Q2/P2';
SELECT * FROM PRODUCT;
UPDATE PRODUCT SET P_MIN=16 WHERE P_CODE='14-Q1/L3';
-- Expected result: If quantity is at or below minimum, discount becomes 0.05; otherwise 0.01.


-- Example 2:
-- Add a flag column (P_REORDER). The trigger sets it to 1 when stock is at or below the minimum and 0 otherwise.
ALTER TABLE PRODUCT
ADD COLUMN P_REORDER INT DEFAULT 0;
DROP TRIGGER IF EXISTS TRG_PRODUCT_REORDER_AGAIN;
DELIMITER $$
CREATE TRIGGER TRG_PRODUCT_REORDER_AGAIN
BEFORE UPDATE ON PRODUCT
FOR EACH ROW
BEGIN
	IF NEW.P_QOH <= NEW.P_MIN THEN
		SET NEW.P_REORDER = 1;
	ELSE
		SET NEW.P_REORDER = 0;
	END IF;
END;
$$
DELIMITER ;
UPDATE PRODUCT SET P_QOH=4 WHERE P_CODE='13-Q2/P2';
SELECT * FROM PRODUCT;
UPDATE PRODCUT SET P_MIN=2 WHERE P_CODE='13-Q2/P2';
SELECT * FROM PRODUCT;
-- Expected result : The flag reflects the new quantity and minimum for each updated row.

# 9.3: AFTER triggers: INSERT examples
-- AFTER triggers can update related tables or log changes. These examples use INSERT.

# Example 1: Reduce product stock
-- When a LINE row is inserted, the trigger subtracts the purchased quantity from the matching PRODUCT row.
DROP TRIGGER IF EXISTS TRG_LINE_PROD;
DELIMITER $$
CREATE TRIGGER TRG_LINE_PROD
-- Run after a new invoice line is inserted. 
AFTER INSERT ON LINE
FOR EACH ROW
BEGIN
	UPDATE PRODUCT
-- Subtract the quantity sold.
	SET P_QOH = P_QOH - NEW.LINE_UNITS
-- Update only the matching product.
	WHERE PRODUCT.P_CODE = NEW.P_CODE;
END;
$$
DELIMITER ;
INSERT INTO LINE VALUES (1008, 5, '14-Q1/L3', 5, 10);
SELECT * FROM PRODUCT;
SELECT * FROM LINE WHERE INV_NUMBER = 1008;
--  Expected result: Stock for 14-Q1/L3 decreases by 5 if the insert succeeds. Any active PRODUCT update triggers also run. 

# Example 2: Update customer balance 
-- Find the customer associated with the invoice, calculate the line amount, and add it to the customer balance. 
DROP TRIGGER IF EXISTS TRG_LINE_CUS;
DELIMITER $$
CREATE TRIGGER TRG_LINE_CUS
AFTER INSERT ON LINE
FOR EACH ROW
BEGIN 
	DECLARE W_CUS CHAR(5);
    DECLARE W_TOT DECIMAL(10, 2) DEFAULT 0;
    -- 1) GET THE CUS_CODE
    SELECT CUS_CODE INTO W_CUS
    FROM INVOICE
    WHERE INVOICE.INV_NUMBER = NEW.INV_NUMBER;
    -- 2) COMPUTE THE TOTAL FOR CURRENT LINE
	SET W_TOT = NEW.LINE_PRICE * NEW.LINE_UNITS;
    -- 3) UPDATE THE CUS_BALANCE IN CUSTOMER
    UPDATE CUSTOMER
    SET CUS_BALANCE = CUS_BALANCE + W_TOT
    WHERE CUS_CODE = W_CUS;
END;
$$
DELIMITER ;
-- 

	
    
















