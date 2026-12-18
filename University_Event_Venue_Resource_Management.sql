
DROP DATABASE IF EXISTS event_venue_management;
CREATE DATABASE event_venue_management;
USE event_venue_management;

CREATE TABLE ATTENDEE (
 Attendee_ID INT PRIMARY KEY, First_Name VARCHAR(50) NOT NULL,
 Last_Name VARCHAR(50) NOT NULL, Email VARCHAR(120) NOT NULL UNIQUE,
 Phone VARCHAR(20), Department VARCHAR(80),
 Status VARCHAR(15) NOT NULL DEFAULT 'Active',
 CHECK (Status IN ('Active','Blocked'))
);
CREATE TABLE ORGANIZER (
 Organizer_ID INT PRIMARY KEY, Organizer_Name VARCHAR(100) NOT NULL,
 Type VARCHAR(20) NOT NULL, Contact_Email VARCHAR(120) NOT NULL,
 Status VARCHAR(15) NOT NULL DEFAULT 'Active',
 CHECK (Type IN ('Club','Department','Individual'))
);
CREATE TABLE VENUE (
 Venue_ID INT PRIMARY KEY, Venue_Name VARCHAR(100) NOT NULL,
 Building VARCHAR(80) NOT NULL, Floor VARCHAR(20),
 Capacity INT NOT NULL CHECK (Capacity > 0),
 Venue_Type VARCHAR(40) NOT NULL, Status VARCHAR(20) NOT NULL
);
CREATE TABLE EVENT (
 Event_ID INT PRIMARY KEY, Organizer_ID INT NOT NULL,
 Title VARCHAR(150) NOT NULL, Description TEXT, Event_Type VARCHAR(50) NOT NULL,
 Start_DateTime DATETIME NOT NULL, End_DateTime DATETIME NOT NULL,
 Capacity INT NOT NULL CHECK (Capacity > 0), Status VARCHAR(20) NOT NULL,
 FOREIGN KEY (Organizer_ID) REFERENCES ORGANIZER(Organizer_ID),
 CHECK (End_DateTime > Start_DateTime),
 CHECK (Status IN ('Draft','Published','Closed','Cancelled','Completed'))
);
CREATE TABLE EVENT_SLOT (
 Event_ID INT NOT NULL, Slot_No INT NOT NULL CHECK (Slot_No > 0),
 Venue_ID INT NOT NULL, Start_Time DATETIME NOT NULL, End_Time DATETIME NOT NULL,
 Slot_Status VARCHAR(20) NOT NULL, PRIMARY KEY (Event_ID, Slot_No),
 FOREIGN KEY (Event_ID) REFERENCES EVENT(Event_ID),
 FOREIGN KEY (Venue_ID) REFERENCES VENUE(Venue_ID),
 CHECK (End_Time > Start_Time)
);
CREATE TABLE TICKET_TYPE (
 Ticket_Type_ID INT PRIMARY KEY, Event_ID INT NOT NULL,
 Name VARCHAR(60) NOT NULL, Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
 Quota INT NOT NULL CHECK (Quota > 0), Sale_Start DATETIME NOT NULL,
 Sale_End DATETIME NOT NULL, Status VARCHAR(20) NOT NULL,
 FOREIGN KEY (Event_ID) REFERENCES EVENT(Event_ID),
 CHECK (Sale_End > Sale_Start)
);
CREATE TABLE REGISTRATION (
 Registration_ID INT PRIMARY KEY, Attendee_ID INT NOT NULL, Event_ID INT NOT NULL,
 Ticket_Type_ID INT NOT NULL, Registered_At DATETIME NOT NULL,
 Quantity INT NOT NULL CHECK (Quantity > 0), Status VARCHAR(20) NOT NULL,
 QR_Code VARCHAR(100) NOT NULL UNIQUE,
 FOREIGN KEY (Attendee_ID) REFERENCES ATTENDEE(Attendee_ID),
 FOREIGN KEY (Event_ID) REFERENCES EVENT(Event_ID),
 FOREIGN KEY (Ticket_Type_ID) REFERENCES TICKET_TYPE(Ticket_Type_ID),
 CHECK (Status IN ('Pending','Confirmed','Cancelled','Checked_In'))
);
CREATE TABLE PAYMENT (
 Payment_ID INT PRIMARY KEY, Registration_ID INT NOT NULL UNIQUE,
 Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0), Paid_At DATETIME NULL,
 Method VARCHAR(30) NOT NULL, Transaction_Ref VARCHAR(100) UNIQUE,
 Status VARCHAR(20) NOT NULL,
 FOREIGN KEY (Registration_ID) REFERENCES REGISTRATION(Registration_ID),
 CHECK (Status IN ('Pending','Successful','Failed','Refunded'))
);
CREATE TABLE RESOURCE (
 Resource_ID INT PRIMARY KEY, Resource_Name VARCHAR(100) NOT NULL,
 Resource_Type VARCHAR(50) NOT NULL,
 Quantity_Available INT NOT NULL CHECK (Quantity_Available >= 0),
 Status VARCHAR(20) NOT NULL
);
CREATE TABLE EVENT_RESOURCE (
 Allocation_ID INT PRIMARY KEY, Event_ID INT NOT NULL, Resource_ID INT NOT NULL,
 Quantity_Allocated INT NOT NULL CHECK (Quantity_Allocated > 0),
 Allocation_Status VARCHAR(20) NOT NULL,
 FOREIGN KEY (Event_ID) REFERENCES EVENT(Event_ID),
 FOREIGN KEY (Resource_ID) REFERENCES RESOURCE(Resource_ID)
);
CREATE TABLE SPONSOR (
 Sponsor_ID INT PRIMARY KEY, Sponsor_Name VARCHAR(120) NOT NULL UNIQUE,
 Contact_Email VARCHAR(120), Sponsor_Type VARCHAR(50) NOT NULL,
 Status VARCHAR(15) NOT NULL
);
CREATE TABLE EVENT_SPONSOR (
 Event_Sponsor_ID INT PRIMARY KEY, Event_ID INT NOT NULL, Sponsor_ID INT NOT NULL,
 Sponsorship_Amount DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Sponsorship_Amount >= 0),
 Agreement_Date DATE NOT NULL, Status VARCHAR(20) NOT NULL,
 FOREIGN KEY (Event_ID) REFERENCES EVENT(Event_ID),
 FOREIGN KEY (Sponsor_ID) REFERENCES SPONSOR(Sponsor_ID)
);
CREATE TABLE FEEDBACK (
 Feedback_ID INT PRIMARY KEY, Registration_ID INT NOT NULL UNIQUE,
 Attendee_ID INT NOT NULL, Event_ID INT NOT NULL,
 Rating TINYINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
 Comment TEXT, Submitted_At DATETIME NOT NULL, Status VARCHAR(20) NOT NULL,
 FOREIGN KEY (Registration_ID) REFERENCES REGISTRATION(Registration_ID),
 FOREIGN KEY (Attendee_ID) REFERENCES ATTENDEE(Attendee_ID),
 FOREIGN KEY (Event_ID) REFERENCES EVENT(Event_ID)
);

INSERT INTO ATTENDEE VALUES
(1,'Aarav','Sharma','aarav@example.edu','9876500001','CSE','Active'),
(2,'Meera','Kaur','meera@example.edu','9876500002','Management','Active');
INSERT INTO ORGANIZER VALUES (10,'Tech Club','Club','techclub@example.edu','Active');
INSERT INTO VENUE VALUES (20,'Auditorium A','Main Block','Ground',500,'Auditorium','Available');
INSERT INTO EVENT VALUES
(100,10,'Tech Fest 2026','Annual university technology festival','Technical',
 '2026-12-05 09:00:00','2026-12-05 18:00:00',400,'Published');
INSERT INTO EVENT_SLOT VALUES (100,1,20,'2026-12-05 09:00:00','2026-12-05 13:00:00','Scheduled');
INSERT INTO TICKET_TYPE VALUES
(200,100,'Student Pass',150.00,300,'2026-11-01 00:00:00','2026-12-04 23:59:00','Active');
INSERT INTO REGISTRATION VALUES
(300,1,100,200,'2026-11-10 10:30:00',1,'Checked_In','QR-TECH-300'),
(301,2,100,200,'2026-11-10 11:00:00',1,'Confirmed','QR-TECH-301');
INSERT INTO PAYMENT VALUES
(400,300,150.00,'2026-11-10 10:35:00','UPI','TXN-TECH-400','Successful'),
(401,301,150.00,'2026-11-10 11:05:00','Card','TXN-TECH-401','Successful');
INSERT INTO RESOURCE VALUES (500,'Projector','Audio Visual',5,'Available');
INSERT INTO EVENT_RESOURCE VALUES (600,100,500,2,'Allocated');
INSERT INTO SPONSOR VALUES (700,'Innovate Labs','contact@innovatelabs.example','Corporate','Active');
INSERT INTO EVENT_SPONSOR VALUES (800,100,700,25000.00,'2026-10-20','Confirmed');
INSERT INTO FEEDBACK VALUES (900,300,1,100,5,'Well organised event.','2026-12-05 18:30:00','Submitted');


SHOW TABLES;
SELECT e.Event_ID,e.Title,o.Organizer_Name,v.Venue_Name,s.Start_Time,s.End_Time
FROM EVENT e JOIN ORGANIZER o ON e.Organizer_ID=o.Organizer_ID
JOIN EVENT_SLOT s ON s.Event_ID=e.Event_ID JOIN VENUE v ON s.Venue_ID=v.Venue_ID;
SELECT r.Registration_ID,a.First_Name,a.Last_Name,e.Title,t.Name AS Ticket,r.Status
FROM REGISTRATION r JOIN ATTENDEE a ON r.Attendee_ID=a.Attendee_ID
JOIN EVENT e ON r.Event_ID=e.Event_ID JOIN TICKET_TYPE t ON r.Ticket_Type_ID=t.Ticket_Type_ID;
SELECT r.Registration_ID,a.Email,p.Amount,p.Method,p.Status AS Payment_Status
FROM PAYMENT p JOIN REGISTRATION r ON p.Registration_ID=r.Registration_ID
JOIN ATTENDEE a ON r.Attendee_ID=a.Attendee_ID;
SELECT e.Title,rs.Resource_Name,er.Quantity_Allocated,er.Allocation_Status
FROM EVENT_RESOURCE er JOIN EVENT e ON er.Event_ID=e.Event_ID
JOIN RESOURCE rs ON er.Resource_ID=rs.Resource_ID;
SELECT e.Title,s.Sponsor_Name,es.Sponsorship_Amount,es.Agreement_Date
FROM EVENT_SPONSOR es JOIN EVENT e ON es.Event_ID=e.Event_ID JOIN SPONSOR s ON es.Sponsor_ID=s.Sponsor_ID;
SELECT f.Feedback_ID,a.First_Name,e.Title,f.Rating,f.Comment
FROM FEEDBACK f JOIN ATTENDEE a ON f.Attendee_ID=a.Attendee_ID JOIN EVENT e ON f.Event_ID=e.Event_ID;

-- Phase 4 cursor 1: registrations for one event
DROP PROCEDURE IF EXISTS event_registration_list;
DELIMITER $$
CREATE PROCEDURE event_registration_list(IN p_event_id INT)
BEGIN
 DECLARE done INT DEFAULT FALSE;
 DECLARE v_id INT; DECLARE v_name VARCHAR(110);
 DECLARE v_status VARCHAR(20); DECLARE v_qty INT;
 DECLARE v_line VARCHAR(250); DECLARE v_report TEXT DEFAULT '';
 DECLARE cur CURSOR FOR
  SELECT r.Registration_ID, CONCAT(a.First_Name,' ',a.Last_Name),r.Status,r.Quantity
  FROM REGISTRATION r JOIN ATTENDEE a ON a.Attendee_ID=r.Attendee_ID
  WHERE r.Event_ID=p_event_id ORDER BY r.Registration_ID;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=TRUE;
 OPEN cur;
 read_loop: LOOP
  FETCH cur INTO v_id,v_name,v_status,v_qty;
  IF done THEN LEAVE read_loop; END IF;
  SET v_line=CONCAT('Registration ',v_id,': ',v_name,' | ',v_status,' | Quantity: ',v_qty);
  SET v_report=CONCAT(v_report,IF(v_report='','',CHAR(10)),v_line);
 END LOOP;
 CLOSE cur;
 IF v_report='' THEN SELECT 'No registrations found.' AS Report;
 ELSE SELECT v_report AS Registration_Report; END IF;
END$$
DELIMITER ;

-- Phase 4 cursor 2: feedback for one event
DROP PROCEDURE IF EXISTS event_feedback_report;
DELIMITER $$
CREATE PROCEDURE event_feedback_report(IN p_event_id INT)
BEGIN
 DECLARE done INT DEFAULT FALSE;
 DECLARE v_name VARCHAR(110); DECLARE v_rating INT;
 DECLARE v_comment VARCHAR(300); DECLARE v_line TEXT;
 DECLARE v_report TEXT DEFAULT '';
 DECLARE cur CURSOR FOR
  SELECT CONCAT(a.First_Name,' ',a.Last_Name),f.Rating,COALESCE(f.Comment,'(no comment)')
  FROM FEEDBACK f JOIN ATTENDEE a ON a.Attendee_ID=f.Attendee_ID
  WHERE f.Event_ID=p_event_id ORDER BY f.Feedback_ID;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=TRUE;
 OPEN cur;
 feedback_loop: LOOP
  FETCH cur INTO v_name,v_rating,v_comment;
  IF done THEN LEAVE feedback_loop; END IF;
  SET v_line=CONCAT(v_name,' | Rating: ',v_rating,'/5 | ',v_comment);
  SET v_report=CONCAT(v_report,IF(v_report='','',CHAR(10)),v_line);
 END LOOP;
 CLOSE cur;
 IF v_report='' THEN SELECT 'No feedback found.' AS Report;
 ELSE SELECT v_report AS Feedback_Report; END IF;
END$$
DELIMITER ;

-- Stored procedure 1: registration summary
DROP PROCEDURE IF EXISTS registration_summary;
DELIMITER $$
CREATE PROCEDURE registration_summary(IN p_event_id INT)
BEGIN
 DECLARE v_records INT DEFAULT 0; DECLARE v_seats INT DEFAULT 0;
 DECLARE v_active INT DEFAULT 0; DECLARE v_cancelled INT DEFAULT 0;
 SELECT COUNT(*),COALESCE(SUM(Quantity),0),
 COALESCE(SUM(Status IN ('Confirmed','Checked_In')),0),COALESCE(SUM(Status='Cancelled'),0)
 INTO v_records,v_seats,v_active,v_cancelled
 FROM REGISTRATION WHERE Event_ID=p_event_id;
 SELECT p_event_id AS Event_ID,v_records AS Registration_Records,
 v_seats AS Total_Seats,v_active AS Confirmed_or_Checked_In,v_cancelled AS Cancelled_Records;
END$$
DELIMITER ;

-- Stored procedure 2: allocate stock safely
DROP PROCEDURE IF EXISTS allocate_event_resource;
DELIMITER $$
CREATE PROCEDURE allocate_event_resource(IN p_allocation_id INT,IN p_event_id INT,
 IN p_resource_id INT,IN p_quantity INT)
BEGIN
 DECLARE v_available INT DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF p_quantity<=0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Quantity must be positive'; END IF;
 SELECT Quantity_Available INTO v_available FROM RESOURCE WHERE Resource_ID=p_resource_id FOR UPDATE;
 IF v_available IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Resource ID does not exist'; END IF;
 IF p_quantity>v_available THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Requested quantity exceeds stock'; END IF;
 INSERT INTO EVENT_RESOURCE (Allocation_ID,Event_ID,Resource_ID,Quantity_Allocated,Allocation_Status)
 VALUES (p_allocation_id,p_event_id,p_resource_id,p_quantity,'Allocated');
 UPDATE RESOURCE SET Quantity_Available=Quantity_Available-p_quantity WHERE Resource_ID=p_resource_id;
 COMMIT;
 SELECT 'Resource allocated successfully.' AS Result;
END$$
DELIMITER ;

-- Function 1: ticket charge
DROP FUNCTION IF EXISTS registration_charge;
DELIMITER $$
CREATE FUNCTION registration_charge(p_ticket_type_id INT,p_quantity INT)
RETURNS DECIMAL(10,2) READS SQL DATA
BEGIN
 DECLARE v_price DECIMAL(10,2) DEFAULT NULL;
 IF p_quantity<=0 THEN RETURN NULL; END IF;
 SELECT Price INTO v_price FROM TICKET_TYPE WHERE Ticket_Type_ID=p_ticket_type_id;
 IF v_price IS NULL THEN RETURN NULL; END IF;
 RETURN v_price*p_quantity;
END$$
DELIMITER ;

-- Function 2: average event feedback rating
DROP FUNCTION IF EXISTS event_average_rating;
DELIMITER $$
CREATE FUNCTION event_average_rating(p_event_id INT)
RETURNS DECIMAL(4,2) READS SQL DATA
BEGIN
 DECLARE v_average DECIMAL(4,2) DEFAULT NULL;
 SELECT ROUND(AVG(Rating),2) INTO v_average FROM FEEDBACK WHERE Event_ID=p_event_id;
 RETURN v_average;
END$$
DELIMITER ;

-- Trigger 1: feedback only after check-in
DROP TRIGGER IF EXISTS trg_feedback_checkin;
DELIMITER $$
CREATE TRIGGER trg_feedback_checkin BEFORE INSERT ON FEEDBACK FOR EACH ROW
BEGIN
 DECLARE v_status VARCHAR(20) DEFAULT NULL;
 SELECT Status INTO v_status FROM REGISTRATION WHERE Registration_ID=NEW.Registration_ID;
 IF v_status IS NULL OR v_status<>'Checked_In' THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Feedback requires attendee check-in';
 END IF;
END$$
DELIMITER ;

-- Trigger 2: validate available resource stock
DROP TRIGGER IF EXISTS trg_resource_stock_check;
DELIMITER $$
CREATE TRIGGER trg_resource_stock_check BEFORE INSERT ON EVENT_RESOURCE FOR EACH ROW
BEGIN
 DECLARE v_available INT DEFAULT NULL;
 SELECT Quantity_Available INTO v_available FROM RESOURCE WHERE Resource_ID=NEW.Resource_ID;
 IF v_available IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Resource ID does not exist';
 ELSEIF NEW.Quantity_Allocated<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocated quantity must be positive';
 ELSEIF NEW.Quantity_Allocated>v_available THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Allocation exceeds available stock';
 END IF;
END$$
DELIMITER ;

-- Phase 4 execution commands: run separately after creation blocks
CALL event_registration_list(100);
CALL event_feedback_report(100);
CALL registration_summary(100);
SELECT registration_charge(200,2) AS Total_Charge;
SELECT event_average_rating(100) AS Average_Rating;
-- For allocation, use a fresh allocation ID and run only once:
-- CALL allocate_event_resource(601,100,500,1);
-- Verify result after allocation:
-- SELECT * FROM EVENT_RESOURCE WHERE Allocation_ID=601;
-- SELECT Resource_ID,Quantity_Available FROM RESOURCE WHERE Resource_ID=500;
