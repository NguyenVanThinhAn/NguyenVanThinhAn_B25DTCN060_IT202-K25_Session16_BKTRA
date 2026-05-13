SET SQL_SAFE_UPDATES = false;
DROP DATABASE IF EXISTS test;
CREATE DATABASE test;

USE test;

CREATE TABLE Vehicles(
	vehicle_id varchar(6) primary key,
    vehicle_name varchar(255) not null,
    vehicle_type varchar(50) check(vehicle_type IN('Sedan', 'SUV', 'Van', 'Hatchback')) not null,
    daily_rate decimal(10,2) check(daily_rate > 0) not null,
    status varchar(50) check(status IN('Available', 'Rented', 'Maintenance')) default 'Available' not null
);

CREATE TABLE Clients(
	client_id varchar(6) primary key,
    full_name varchar(255) not null,
    citizen_id INT unique not null,
    phone_number INT unique,
    register_date DATE default (current_date)
);

CREATE TABLE Rentals(
	rental_id varchar(6) primary key,
    client_id varchar(6),
    vehicle_id varchar(6),
    start_date DATE not null,
    expected_return_date DATE not null,
    total_amount decimal(10,2) check(total_amount > 0) not null,
    status varchar(50) check(status IN('Active', 'Completed', 'Cancelled')) default "Active" not null,
    FOREIGN KEY(client_id) REFERENCES Clients(client_id),
    FOREIGN KEY(vehicle_id) REFERENCES Vehicles(vehicle_id)
);

CREATE TABLE Payments(
	payment_id varchar(6) primary key,
    rental_id varchar(6),
    payment_date DATE not null,
    amount decimal(10,2) check(amount > 0) not null,
    method varchar(50) check(method IN('Cash', 'Card', 'Transfer')) not null,
    FOREIGN KEY(rental_id) REFERENCES Rentals(rental_id)
);

CREATE TABLE Maintenance_Logs(
	log_id INT primary key auto_increment,
    vehicle_id varchar(6),
    description TEXT,
    maintenance_date DATE,
    cost decimal(10,2) check(cost > 0) not null,
    FOREIGN KEY(vehicle_id) REFERENCES Vehicles(vehicle_id)
);

INSERT INTO Vehicles
VALUES
('V001','Toyota Vio','Sedan',700000,'Available'),
('V002','Hyundai Tucson','SUV',1200000,'Rented'),
('V003','Ford Transit','Van',1800000,'Available'),
('V004','Mazda CX5','SUV',1300000,'Maintenance'),
('V005','Kia Morning','Hatchback',500000,'Available');

INSERT INTO Clients
VALUES
("C001","Nguyen Van An",001199900001,0901112223,"2024-01-15"),
("C002","Tran Thi Bich",001198800002,0988877766,"2024-06-20"),
("C003","Le Hoang Nam",001200000003,0903334445,"2025-03-10"),
("C004","Nguyen Minh Duc",001199500004,0355556667,"2023-12-05"),
("C005","Pham Thu Ha",001200100005,0779998881,"2026-01-01");

INSERT INTO Rentals
VALUES
("R001","C001","V002","2025-01-10","2025-01-15",6000000,"Active"),
("R002","C002","V001","2025-02-05","2025-02-08",2100000,"Completed"),
("R003","C003","V003","2025-03-12","2025-03-15",5400000,"Completed"),
("R004","C004","V005","2024-12-20","2024-12-22",1000000,"Completed"),
("R005","C005","V004","2026-01-05","2026-01-10",6500000,"Cancelled"),
("R006","C005","V004","2026-01-05","2026-01-11",7500000,"Completed"),
("R007","C005","V004","2026-01-05","2026-01-11",8500000,"Completed");

INSERT INTO Payments
VALUES
("P001","R002","2025-02-08",2100000,"Cash"),
("P002","R003","2025-03-15",5400000,"Transfer"),
("P003","R004","2024-12-22",1000000,"Cash"),
("P004","R001","2025-01-10",3000000,"Transfer"),
("P005","R005","2026-01-05",2000000,"Cash");

INSERT INTO Maintenance_Logs
VALUES
(1,"V004","Bao duong dong co","2025-12-01",1500000),
(2,"V001","Thay dau may","2023-11-15",300000),
(3,"V003","Kiem tra phanh","2024-05-20",700000),
(4,"V005","Ve sinh noi that","2023-10-10",200000),
(5,"V002","Sua dieu hoa","2025-01-05",900000);

-- update
UPDATE Vehicles
SET daily_rate = daily_rate * 1.1
WHERE vehicle_type = "SUV";

-- delete
DELETE FROM Maintenance_Logs
WHERE (cost < 500000) and (maintenance_date < "2024-01-01");

-- p2, truy vấn

-- c1
SELECT * FROM Rentals
WHERE (start_date >= "2025-01-01") and (start_date <= "2025-03-31");

-- c2
SELECT full_name,phone_number FROM Clients WHERE full_name LIKE("Nguyen%") and year(register_date) < "2025";

-- c3
SELECT *
FROM Payments
ORDER BY amount DESC
LIMIT 4
OFFSET 2;

-- p3 truy vấn nâng cao

-- c1
SELECT veh.vehicle_name,veh.vehicle_type,ren.start_date,ren.total_amount
FROM Vehicles veh
LEFT JOIN Rentals ren ON ren.vehicle_id = veh.vehicle_id;

-- c2
SELECT cli.full_name, SUM(pay.amount)
FROM Clients cli
JOIN Rentals ren ON cli.client_id = ren.client_id
JOIN Payments pay ON pay.rental_id = ren.rental_id
GROUP BY cli.client_id;

-- c3
SELECT veh.vehicle_type as "Loại xe", COUNT(ren.rental_id) as "Số lần được thuê"
FROM Vehicles veh
JOIN Rentals ren ON ren.vehicle_id = veh.vehicle_id
WHERE ren.status <> "Cancelled"
GROUP BY veh.vehicle_id;

-- p4

-- c1
CREATE INDEX idx_rental_dates ON Rentals(start_date,expected_return_date);

-- c2
CREATE VIEW vw_vehicle_status_summary AS
SELECT veh.vehicle_name as "Tên xe",veh.vehicle_type as "Loại xe", COUNT(ren.rental_id) as "Số lần được thuê",SUM(pay.amount) as "Tổng doanh thu"
FROM Vehicles veh
JOIN Rentals ren ON ren.vehicle_id = veh.vehicle_id
JOIN Payments pay ON pay.rental_id = ren.rental_id
WHERE ren.status <> "Cancelled"
GROUP BY veh.vehicle_id;

SELECT * FROM vw_vehicle_status_summary;

-- p5
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT
ON Payments
FOR EACH ROW

BEGIN
	UPDATE Rentals
    SET status = "Completed"
    WHERE rental_id = new.rental_id;

    UPDATE Vehicles veh
    JOIN Rentals ren ON veh.vehicle_id = ren.vehicle_id
    SET veh.status = "Available"
    WHERE ren.rental_id = new.rental_id;
END //
DELIMITER ;

-- INSERT INTO Payments
-- VALUES("P006","R001",(current_date),10,"Cash");

-- c2
DELIMITER //
CREATE TRIGGER trg_prevent_delete_active_client
BEFORE DELETE
ON Clients
FOR EACH ROW

BEGIN
	IF (SELECT 1 FROM Rentals WHERE (Rentals.client_id = old.client_id) and status = "Active") THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = "Không thể xóa người dùng khi họ vẫn đang thuê";
    END IF;
END //
DELIMITER ;

-- DELETE FROM Clients WHERE client_id = "C001";

-- c1
DELIMITER //
CREATE PROCEDURE sp_get_vehicle_availability(IN p_vehicle_id VARCHAR(10),OUT p_message VARCHAR(50))
BEGIN
	DECLARE isMissingData bool;
    DECLARE isBusy bool;
    
    SET isMissingData = isMissingData OR (p_vehicle_id NOT IN (SELECT vehicle_id FROM Vehicles WHERE vehicle_id = p_vehicle_id));
    IF isMissingData THEN
		SET p_message = "Vehicle not found";
	ELSE
		SELECT 1
        INTO isBusy
        FROM Rentals
        WHERE status = "Active"
        LIMIT 1;
        
        IF isBusy THEN
			SET p_message = "Busy";
		ELSE
			SET p_message = "Ready";
        END IF;
    END IF;
END //
DELIMITER ;

CALL sp_get_vehicle_availability("V002",@mss123);
SELECT @mss123;
-- c2
SET autocommit = 0;
DELIMITER //
CREATE PROCEDURE sp_create_rental_transaction(
IN p_client_id VARCHAR(10),
IN p_vehicle_id VARCHAR(10),
IN p_rental_days INT,
OUT p_message VARCHAR(100)
)
BEGIN
	DECLARE v_total_amount DECIMAL(10,2);
    DECLARE v_daily_rate DECIMAL(10,2);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
		ROLLBACK;
        
        IF p_message IS NULL THEN
			SET p_message = "Failed";
        END IF;
    END;
    
	START TRANSACTION;
    
    IF p_rental_days <= 0 THEN
		SET p_message = "Invalid rental days";
        
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = "Có lỗi xảy ra";
    END IF;
    
    IF (p_client_id NOT IN (SELECT client_id FROM Clients WHERE client_id = p_client_id)) THEN
		SET p_message = "Client not found";
        
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = "Có lỗi xảy ra";
    END IF;
    
    IF (p_vehicle_id NOT IN (SELECT vehicle_id FROM Vehicles WHERE vehicle_id = p_vehicle_id)) THEN
		SET p_message = "Vehicle not found";
        
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = "Có lỗi xảy ra";
    END IF;
    
    IF (SELECT status FROM Vehicles WHERE vehicle_id = p_vehicle_id) <> "Available" THEN
		SET p_message = "Vehicle not available";
        
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = "Có lỗi xảy ra";
    END IF;
    
    SELECT daily_rate
    INTO v_daily_rate
    FROM Vehicles
    WHERE vehicle_id = p_vehicle_id;
    
    SET v_total_amount = v_daily_rate * p_rental_days;
    
    INSERT INTO Rentals
    VALUES(
		"R008",
		p_client_id,
		p_vehicle_id,
		CURRENT_DATE,
		DATE_ADD(CURRENT_DATE,INTERVAL p_rental_days DAY),
		v_total_amount,
		"Active"
    );
    
    UPDATE Vehicles
    SET status = "Rented"
    WHERE vehicle_id = p_vehicle_id;
    
    COMMIT;
    
    SET p_message = "Success";
END //
DELIMITER ;

CALL sp_create_rental_transaction("C001","V001",5,@msg);
SELECT @msg;