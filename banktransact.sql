DROP DATABASE IF EXISTS cdac_test;
CREATE DATABASE cdac_test;
USE cdac_test;

CREATE TABLE accounts (
  acc_no INT PRIMARY KEY,
  cust_name VARCHAR(50),
  balance INT
);

CREATE TABLE transaction_history (
  txn_id INT AUTO_INCREMENT PRIMARY KEY,
  from_acc INT,
  to_acc INT,
  amount INT,
  txn_date DATE
);

DELIMITER //

DROP PROCEDURE IF EXISTS transfer_funds;

CREATE PROCEDURE transfer_funds(
  IN p_from_acc INT,
  IN p_to_acc INT,
  IN p_amount INT
)
BEGIN
    DECLARE v_balance INT;

    START TRANSACTION;

    SELECT balance INTO v_balance
    FROM accounts
    WHERE acc_no = p_from_acc;

    IF v_balance < p_amount THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient Balance';
    ELSE

        UPDATE accounts
        SET balance = balance - p_amount
        WHERE acc_no = p_from_acc;

        UPDATE accounts
        SET balance = balance + p_amount
        WHERE acc_no = p_to_acc;

        INSERT INTO transaction_history(from_acc, to_acc, amount, txn_date)
        VALUES (p_from_acc, p_to_acc, p_amount, CURDATE());

        COMMIT;

    END IF;
END //

DELIMITER ;
