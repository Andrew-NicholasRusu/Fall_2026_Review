-- 1.	Create a trigger named trg_updatebalance to update the CUS_BALANCE in the CUSTOMER table when a new invoice record is entered (Assume that the sale is  a credit sale).
-- Whatever value appears in the INC_AMOUNT column of the new invoice should be added to customer’s balance. Test the trigger using following new INVOICE
-- 8005, 1001,’2002-04-27’, 225.40.
DROP TRIGGER IF EXISTS TRG_UPDATEBALANCE;
DELIMITER $$
CREATE TRIGGER TRG_UPDATEBALANCE
AFTER INSERT ON INVOICE
FOR EACH ROW 
BEGIN 
	UPDATE CUSTOMER
    SET CUS_BALANCE = CUS_BALANCE + NEW.INV_SUBTOTAL
    WHERE CUS_CODE = NEW.CUS_CODE;
END;
$$
DELIMITER ;
START TRANSACTION;

INSERT INTO INVOICE (INV_NUMBER, CUS_CODE, INV_DATE, INV_SUBTOTAL)
VALUES (8005, 1001, '2002-04-27', 225.40);

SELECT * 
FROM CUSTOMER
WHERE CUS_CODE = 1001;

SELECT *
FROM INVOICE 
WHERE INV_NUMBER = 8005;
    
-- 2.	Write a procedure named PRC_CUST_ADD to add a new customer to CUSTOMER table. Use the following values in the new record:
-- 1002, ‘Rauthor’, ‘peter’, 0.00
-- ( You should execute the procedure and verify that the new customer was added to ensure your code is correct)
DROP PROCEDURE IF EXISTS PRC_CUST_ADD;
DELIMITER $$
CREATE PROCEDURE PRC_CUST_ADD()
BEGIN
	INSERT INTO CUSTOMER (CUS_CODE, CUS_LNAME, CUS_FNAME, CUS_BALANCE)
    VALUES (1002, 'Rauthor', 'peter', 0.00);
END;
$$
DELIMITER ;
CALL PRC_CUST_ADD;

SELECT *
FROM CUSTOMER
WHERE CUS_CODE = 1002;

-- 3.	Write a procedure named PRC_INVOICE_ADD to add a new invoice record to INVOICE table. Use the following values in the new record:
-- 8006, 1000, ‘2024-04-30’, 301.72
-- ( You should execute the procedure and verify that the new invoice was added to ensure your code is correct)
DROP PROCEDURE IF EXISTS PRC_INVOICE_ADD
DELIMITER $$
CREATE PROCEDURE PRC_INVOICE_ADD()
BEGIN
	INSERT INTO INVOICE (INV_NUMBER, CUS_CODE, INV_DATE, INV_SUBTOTAL)
    VALUES (8006, 1000, '2024-04-30', 301.72);
END;
$$
DELIMITER ;
CALL PRC_INVOICE_ADD;

SELECT *
FROM INVOICE
WHERE INV_NUMBER = 8006;

SELECT *
FROM CUSTOMER 
WHERE CUS_CODE = 1000;

-- 4.	Write a trigger to update the customer balance when an invoice is deleted. Name the trigger trg_updatecustomerbalance2.
DROP TRIGGER IF EXISTS TRG_UPDATECUSTOMERBALANCE2;
DELIMITER $$
CREATE TRIGGER TRG_UPDATECUSTOMERBALANCE2
AFTER DELETE ON INVOICE
FOR EACH ROW 
BEGIN 
	UPDATE CUSTOMER
    SET CUS_BALANCE = CUS_BALANCE - OLD.INV_SUBTOTAL
    WHERE CUS_CODE = OLD.CUS_CODE;
END;
$$
DELIMITER ;
START TRANSACTION;

SELECT * 
FROM CUSTOMER;

-- 5.	Write a procedure to delete an invoice, giving the invoice number as a parameter. Name the procedure PRC_INV_DELETE. Test the procedure by deleting invoices 8005 and 8006.

DROP PROCEDURE IF EXISTS PRC_INV_DELETE;
DELIMITER $$
CREATE PROCEDURE PRC_INV_DELETE()
BEGIN
	DELETE from invoice
    WHERE INV_NUMBER = 8005 OR INV_NUMBER = 8006;
END;
$$
DELIMITER ;
CALL PRC_INV_DELETE;

SELECT *
FROM INVOICE;






