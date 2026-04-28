-- ==========================================
-- DROP EXISTING TABLES (SAFE RESET)
-- ==========================================
BEGIN
   EXECUTE IMMEDIATE 'DROP TABLE attendance';
   EXECUTE IMMEDIATE 'DROP TABLE equipment';
   EXECUTE IMMEDIATE 'DROP TABLE trainer_assignment';
   EXECUTE IMMEDIATE 'DROP TABLE payments';
   EXECUTE IMMEDIATE 'DROP TABLE memberships';
   EXECUTE IMMEDIATE 'DROP TABLE trainers';
   EXECUTE IMMEDIATE 'DROP TABLE members';
EXCEPTION
   WHEN OTHERS THEN NULL;
END;
/

-- ==========================================
-- MEMBERS TABLE
-- ==========================================
CREATE TABLE members (
    member_id NUMBER PRIMARY KEY,
    name VARCHAR2(50),
    phone VARCHAR2(15),
    address VARCHAR2(100),
    join_date DATE,
    height NUMBER,
    weight NUMBER,
    goal VARCHAR2(50)
);

-- ==========================================
-- TRAINERS TABLE
-- ==========================================
CREATE TABLE trainers (
    trainer_id NUMBER PRIMARY KEY,
    name VARCHAR2(50),
    specialization VARCHAR2(50),
    schedule VARCHAR2(50)
);

-- ==========================================
-- MEMBERSHIP TABLE
-- ==========================================
CREATE TABLE memberships (
    plan_id NUMBER PRIMARY KEY,
    type VARCHAR2(20),
    duration_months NUMBER,
    fee NUMBER
);

-- ==========================================
-- PAYMENTS TABLE
-- ==========================================
CREATE TABLE payments (
    payment_id NUMBER PRIMARY KEY,
    member_id NUMBER,
    amount NUMBER,
    payment_date DATE,
    status VARCHAR2(20),
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

-- ==========================================
-- TRAINER ASSIGNMENT TABLE
-- ==========================================
CREATE TABLE trainer_assignment (
    assign_id NUMBER PRIMARY KEY,
    member_id NUMBER,
    trainer_id NUMBER,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (trainer_id) REFERENCES trainers(trainer_id)
);

-- ==========================================
-- EQUIPMENT TABLE
-- ==========================================
CREATE TABLE equipment (
    item_id NUMBER PRIMARY KEY,
    name VARCHAR2(50),
    status VARCHAR2(20),
    last_maintenance_date DATE
);

-- ==========================================
-- ATTENDANCE TABLE
-- ==========================================
CREATE TABLE attendance (
    attendance_id NUMBER PRIMARY KEY,
    member_id NUMBER,
    check_in_time DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id)
);

-- ==========================================
-- INSERT SAMPLE DATA
-- ==========================================

-- Members
INSERT INTO members VALUES (1, 'John Doe', '01700000001', 'Dhaka', SYSDATE, 170, 70, 'Muscle Gain');
INSERT INTO members VALUES (2, 'Alice Smith', '01700000002', 'Dhaka', SYSDATE, 160, 60, 'Weight Loss');

-- Trainers
INSERT INTO trainers VALUES (1, 'Mike Johnson', 'Strength', 'Morning');
INSERT INTO trainers VALUES (2, 'Sara Khan', 'Yoga', 'Evening');

-- Membership Plans
INSERT INTO memberships VALUES (1, 'Monthly', 1, 2000);
INSERT INTO memberships VALUES (2, 'Quarterly', 3, 5500);
INSERT INTO memberships VALUES (3, 'Yearly', 12, 20000);

-- Payments
INSERT INTO payments VALUES (1, 1, 2000, SYSDATE, 'Paid');
INSERT INTO payments VALUES (2, 2, 5500, SYSDATE, 'Paid');

-- Trainer Assignment
INSERT INTO trainer_assignment VALUES (1, 1, 1);
INSERT INTO trainer_assignment VALUES (2, 2, 2);

-- Equipment
INSERT INTO equipment VALUES (1, 'Treadmill', 'Working', SYSDATE);
INSERT INTO equipment VALUES (2, 'Dumbbell', 'Working', SYSDATE);

-- Attendance
INSERT INTO attendance VALUES (1, 1, SYSDATE);
INSERT INTO attendance VALUES (2, 2, SYSDATE);

COMMIT;

-- ==========================================
-- QUERIES (SYSTEM FEATURES)
-- ==========================================

-- 1. View Members
SELECT * FROM members;

-- 2. Payment Tracking
SELECT m.name, p.amount, p.status
FROM members m
JOIN payments p ON m.member_id = p.member_id;

-- 3. Trainer Assignment
SELECT m.name AS member, t.name AS trainer
FROM members m
JOIN trainer_assignment ta ON m.member_id = ta.member_id
JOIN trainers t ON ta.trainer_id = t.trainer_id;

-- 4. Equipment Status
SELECT * FROM equipment;

-- 5. Attendance Log
SELECT m.name, a.check_in_time
FROM members m
JOIN attendance a ON m.member_id = a.member_id;

-- ==========================================
-- PROCEDURE: ADD NEW MEMBER
-- ==========================================
CREATE OR REPLACE PROCEDURE add_member(
    p_id NUMBER,
    p_name VARCHAR2,
    p_phone VARCHAR2,
    p_address VARCHAR2,
    p_height NUMBER,
    p_weight NUMBER,
    p_goal VARCHAR2
)
IS
BEGIN
    INSERT INTO members 
    VALUES (p_id, p_name, p_phone, p_address, SYSDATE, p_height, p_weight, p_goal);
END;
/

-- Call Procedure
BEGIN
    add_member(3, 'David Lee', '01700000003', 'Dhaka', 175, 75, 'Fitness');
END;
/

-- ==========================================
-- VIEW: MEMBER PAYMENT SUMMARY
-- ==========================================
CREATE VIEW member_payment_summary AS
SELECT m.name, p.amount, p.status
FROM members m
JOIN payments p ON m.member_id = p.member_id;

SELECT * FROM member_payment_summary;

-- ==========================================
-- TRIGGER: AUTO STATUS UPDATE
-- ==========================================
CREATE OR REPLACE TRIGGER payment_status_trigger
BEFORE INSERT ON payments
FOR EACH ROW
BEGIN
    IF :NEW.amount > 0 THEN
        :NEW.status := 'Paid';
    ELSE
        :NEW.status := 'Pending';
    END IF;
END;
/