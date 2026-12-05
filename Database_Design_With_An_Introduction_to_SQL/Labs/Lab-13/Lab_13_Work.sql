-- You are managing a library database with two tables:
-- 1.	books: Contains the details of books and their availability.
-- 2.	reservations: Tracks reservations made by members.
-- You will write a stored procedure that processes reservations using a cursor to iterate over multiple book IDs. 
-- It will check the availability of each book and update the books table accordingly. A simple trigger will call this procedure when new reservations are made.

CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100),
    available_copies INT
);

CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT,
    member_name VARCHAR(50),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

####  ASSIGNMENT INSTRUCTIONS ####
-- 1.	Insert Initial Data:

INSERT INTO books (title, available_copies)
VALUES
('The Great Gatsby', 3),
('1984', 2),
('To Kill a Mockingbird', 5);
select * from books;

-- 2.	Create a Procedure with a Cursor:
-- Create a stored procedure process_reservations that:
-- •	Uses a cursor to fetch all the reservations from the reservations table.
-- •	For each reservation, checks if the book has available copies.
-- •	Updates the books table to reduce the number of available copies by 1.

DROP PROCEDURE IF EXISTS process_reservations;
DELIMITER $$
CREATE PROCEDURE PROCESS_RESERVATIONS()
BEGIN
    DECLARE RES_BOOK_ID INT;
    DECLARE AVAILABLE_STOCK INT;
    DECLARE NOTFOUND INT DEFAULT 0;
    DECLARE RESERVATION_CURSOR CURSOR FOR SELECT BOOK_ID FROM RESERVATIONS;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET NOTFOUND = 1;
    
    -- Opening Cursor
	OPEN RESERVATION_CURSOR;
    RESERVATION_LOOP: LOOP
		FETCH RESERVATION_CURSOR INTO RES_BOOK_ID;
        IF NOTFOUND = 1 THEN
			LEAVE RESERVATION_LOOP;
		END IF;
        
        SELECT AVAILABLE_COPIES INTO AVAILABLE_STOCK
        FROM BOOKS
        WHERE BOOK_ID = RES_BOOK_ID;
        
        -- If no copies are available, print a message.
        IF AVAILABLE_STOCK > 1 THEN
			-- Update the available copies
            UPDATE BOOKS
            SET AVAILABLE_COPIES = AVAILABLE_COPIES - 1
            WHERE BOOK_ID = RES_BOOK_ID;
		END IF;     
	END LOOP;
    CLOSE RESERVATION_CURSOR;
END;
$$
DELIMITER ;

-- 3.	Create a Trigger to Call the Procedure:
-- Write a trigger that automatically calls the process_reservations procedure after a new reservation is added to the reservations table.

DROP TRIGGER IF EXISTS TRIGGER_RESERVATIONS;
DELIMITER $$
CREATE TRIGGER TRIGGER_RESERVATIONS
AFTER INSERT ON RESERVATIONS
FOR EACH ROW
BEGIN 
	CALL PROCESS_RESERVATIONS(); 
END; 
$$ DELIMITER ;

-- 4.	 Test the System:
-- •	Add a few reservations and check if the books table updates correctly.
-- •	Try reserving a book with no available copies to confirm it’s handled properly.

START TRANSACTION;

-- Check the starting inventory
SELECT BOOK_ID, TITLE, AVAILABLE_COPIES
FROM BOOKS
ORDER BY BOOK_ID;

-- Adding reservations
INSERT INTO RESERVATIONS (BOOK_ID, MEMBER_NAME)
VALUES (1, 'Member A'), (2, 'Member B'), (1, 'Member C');

-- Check the resevations and resulting inventory
SELECT *
FROM RESERVATIONS
ORDER BY RESERVATION_ID;

-- After everything...
SELECT BOOK_ID, TITLE, AVAILABLE_COPIES
FROM BOOKS
ORDER BY BOOK_ID;

ROLLBACK;




