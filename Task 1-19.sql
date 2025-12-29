#  LIBRARY MANAGEMENT SYSTEM – TASK 1 to TASK 19 (MySQL)

##  TASK 1: Create Database

CREATE DATABASE library;
USE library;

##  TASK 2: Create Branch Table

CREATE TABLE branch (
    branch_id VARCHAR(10) PRIMARY KEY,
    manager_id VARCHAR(10),
    branch_address VARCHAR(100),
    contact_no VARCHAR(15)
);

##  TASK 3: Create Employees Table

CREATE TABLE employees (
    emp_id VARCHAR(10) PRIMARY KEY,
    emp_name VARCHAR(30),
    position VARCHAR(30),
    salary DECIMAL(10,2),
    branch_id VARCHAR(10),
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

##  TASK 4: Create Members Table

CREATE TABLE members (
    member_id VARCHAR(10) PRIMARY KEY,
    member_name VARCHAR(30),
    member_address VARCHAR(50),
    reg_date DATE
);

##  TASK 5: Create Books Table

CREATE TABLE books (
    isbn VARCHAR(50) PRIMARY KEY,
    book_title VARCHAR(100),
    category VARCHAR(30),
    rental_price DECIMAL(10,2),
    status VARCHAR(10),
    author VARCHAR(40),
    publisher VARCHAR(50)
);

##  TASK 6: Create Issued Status Table

CREATE TABLE issued_status (
    issued_id VARCHAR(10) PRIMARY KEY,
    issued_member_id VARCHAR(10),
    issued_date DATE,
    issued_book_isbn VARCHAR(50),
    issued_emp_id VARCHAR(10),
    FOREIGN KEY (issued_member_id) REFERENCES members(member_id),
    FOREIGN KEY (issued_book_isbn) REFERENCES books(isbn),
    FOREIGN KEY (issued_emp_id) REFERENCES employees(emp_id)
);

##  TASK 7: Create Return Status Table

CREATE TABLE return_status (
    return_id VARCHAR(10) PRIMARY KEY,
    issued_id VARCHAR(10),
    return_date DATE,
    book_quality VARCHAR(15),
    FOREIGN KEY (issued_id) REFERENCES issued_status(issued_id)
);

##  TASK 8: Insert Sample Data

INSERT INTO books VALUES
('978-1-60129-456-2','To Kill a Mockingbird','Classic',6.00,'yes','Harper Lee','J.B. Lippincott');

##  TASK 9: Update Member Address

UPDATE members
SET member_address = 'Mumbai'
WHERE member_id = 'C101';

##  TASK 10: Delete Issued Record

DELETE FROM issued_status
WHERE issued_id = 'IS121';

##  TASK 11: Books Issued by an Employee

SELECT *
FROM issued_status
WHERE issued_emp_id = 'E101';

##  TASK 12: Members Who Issued More Than One Book

SELECT issued_member_id, COUNT(*) AS total_books
FROM issued_status
GROUP BY issued_member_id
HAVING COUNT(*) > 1;

##  TASK 13: Book Issue Count (CTAS)

CREATE TABLE book_issue_count AS
SELECT 
    b.isbn,
    b.book_title,
    COUNT(i.issued_id) AS issued_count
FROM books b
JOIN issued_status i ON b.isbn = i.issued_book_isbn
GROUP BY b.isbn, b.book_title;

##  TASK 14: Total Rental Income by Category

SELECT 
    category,
    SUM(rental_price) AS total_income
FROM books b
JOIN issued_status i ON b.isbn = i.issued_book_isbn
GROUP BY category;

##  TASK 15: Members Registered in Last 6 Months

SELECT *
FROM members
WHERE reg_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH);

##  TASK 16: Books Not Returned

SELECT DISTINCT i.issued_book_isbn
FROM issued_status i
LEFT JOIN return_status r
ON i.issued_id = r.issued_id
WHERE r.issued_id IS NULL;

##  TASK 17: Overdue Books (More Than 30 Days)

SELECT 
    m.member_name,
    b.book_title,
    i.issued_date,
    DATEDIFF(CURDATE(), i.issued_date) AS overdue_days
FROM issued_status i
JOIN members m ON i.issued_member_id = m.member_id
JOIN books b ON i.issued_book_isbn = b.isbn
LEFT JOIN return_status r ON i.issued_id = r.issued_id
WHERE r.issued_id IS NULL
AND DATEDIFF(CURDATE(), i.issued_date) > 30;

##  TASK 18: Branch Performance Report

CREATE TABLE branch_report AS
SELECT 
    b.branch_id,
    COUNT(i.issued_id) AS books_issued,
    COUNT(r.return_id) AS books_returned,
    SUM(bk.rental_price) AS total_revenue
FROM issued_status i
JOIN employees e ON i.issued_emp_id = e.emp_id
JOIN branch b ON e.branch_id = b.branch_id
JOIN books bk ON i.issued_book_isbn = bk.isbn
LEFT JOIN return_status r ON i.issued_id = r.issued_id
GROUP BY b.branch_id;

##  TASK 19: Stored Procedure – Issue Book

DELIMITER $$

CREATE PROCEDURE issue_book(
    IN p_issued_id VARCHAR(10),
    IN p_member_id VARCHAR(10),
    IN p_isbn VARCHAR(50),
    IN p_emp_id VARCHAR(10)
)
BEGIN
    DECLARE v_status VARCHAR(10);

    SELECT status INTO v_status
    FROM books
    WHERE isbn = p_isbn;

    IF v_status = 'yes' THEN
        INSERT INTO issued_status
        VALUES (p_issued_id, p_member_id, CURDATE(), p_isbn, p_emp_id);

        UPDATE books
        SET status = 'no'
        WHERE isbn = p_isbn;

    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Book is not available';
    END IF;
END$$

DELIMITER ;
