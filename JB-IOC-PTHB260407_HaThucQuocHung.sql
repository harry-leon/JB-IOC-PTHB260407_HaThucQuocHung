-- 1. tao bang
CREATE TABLE passengers(
	passenger_id varchar(5) PRIMARY KEY,
	passenger_full_name varchar(100),
	passenger_email varchar(100) UNIQUE,
	passenger_phone varchar(15),
	passenger_cccd varchar(20) UNIQUE
);

CREATE table trains (
	train_id VARCHAR(5) PRIMARY key,
	train_name VARCHAR(100),
	train_type VARCHAR(10),
	total_seats INT check (total_seats > 0)
);

create table tickets (
	ticket_id VARCHAR(5) primary key,
	passenger_id VARCHAR(5) not null,
	train_id VARCHAR(5) not null,
	departure_date DATE,
	seat_number VARCHAR(10),
	ticket_price DECIMAL(10,2) check (ticket_price > 0),
	FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id),
	FOREIGN KEY (train_id) REFERENCES trains(train_id)
);

create table transactions (
	transaction_id VARCHAR(5) primary key,
	ticket_id VARCHAR(5) not null,
	payment_method VARCHAR(50),
	transaction_date DATE,
	amount DECIMAL(10,2) check(amount > 0),
	FOREIGN KEY (ticket_id) REFERENCES tickets(ticket_id)
);

-- 2. chen du lieu
INSERT INTO passengers(passenger_id, passenger_full_name, passenger_email, passenger_phone, passenger_cccd)
VALUES 
	('P001','Nguyen Van An','an.nguyen@example.com', '0912345678', '001234567890'),
	('P002','Tran Thi Binh','binh.tran@example.com', '0923456789', '002345678901'),
	('P003','Le Minh Chau','chau.le@example.com','0934567890','003456789012'),
	('P004','Pham Quoc Dat','dat.pham@example.com','0945678901','004567890123'),
	('P005','Vo Thanh Em','em.vo@example.com','0956789012','005678901234');
	
INSERT INTO trains(train_id,train_name,train_type,total_seats)
VALUES
	('T001', 'Tau Thong Nhat 1', 'SE',500),
	('T002','Tau Thong Nhat 2','TN',450),
	('T003', 'Tau Sai Gon - Hue', 'SE', 400),
	('T004', 'Tau Ha Noi - Lao Cai', 'TN', 350),
	('T005', 'Tau Da Nang Express', 'SE', 300);

INSERT INTO tickets(ticket_id,passenger_id,train_id,departure_date,seat_number,ticket_price)
VALUES
	('TK001', 'P001', 'T001', '2025-06-10', 'A01', 850000),
	('TK002', 'P002', 'T002', '2025-06-11', 'B05', 650000),
	('TK003', 'P003', 'T003', '2025-06-12', 'C10', 720000),
	('TK004', 'P004', 'T004', '2025-06-13', 'D12', 500000),
	('TK005', 'P005', 'T005', '2025-06-14', 'E08', 900000);

INSERT INTO transactions(transaction_id, ticket_id, payment_method, transaction_date, amount)
VALUES 
	('TR001', 'TK001', 'Credit Card', '2025-06-01', 850000),
	('TR002', 'TK002', 'Cash', '2025-06-02', 650000),
	('TR003', 'TK003', 'Bank Transfer', '2025-06-03', 720000),
	('TR004', 'TK004', 'E-Wallet', '2025-06-04', 500000),
	('TR005', 'TK005', 'Credit Card', '2025-06-05', 900000);

-- 3. cap nhat du lieu
UPDATE tickets 
SET ticket_price = ticket_price * 1.15
WHERE departure_date < DATE '2025-05-01';

-- 4. Xoa du lieu
DELETE FROM transactions
WHERE payment_method ILIKE '%E-Wallet%'
AND ticket_id in (SELECT t.ticket_id FROM tickets t
	join transactions tr on t.ticket_id = tr.ticket_id where t.ticket_price < 200 );

-- 5.Lấy thông tin hành khách gồm: mã HK, họ tên, email, SĐT sắp xếp theo họ tên giảm dần
SELECT 
	passenger_id,
	passenger_full_name,
	passenger_email,
	passenger_phone
FROM passengers
ORDER BY passenger_full_name DESC;

-- 6.Lấy danh sách đoàn tàu gồm: mã tàu, tên tàu, tổng số ghế, sắp xếp theo số ghế tăng dần.
SELECT 
	train_id,
	train_name,
	total_seats
FROM trains
ORDER BY total_seats ASC;
	
-- 7.Lấy thông tin vé đã đặt gồm: Họ tên hành khách, Tên tàu, Ngày khởi hành, Số ghế.
SELECT p.passenger_full_name, tr.train_name, t.departure_date, tr.total_seats
FROM passengers p
JOIN tickets t on p.passenger_id = t.passenger_id
JOIN trains tr	on tr.train_id = t.train_id;

-- 8.Lấy danh sách hành khách và tổng tiền đã thanh toán: mã HK, họ tên, 
-- phương thức thanh toán, số tiền thanh toán, sắp xếp theo số tiền tăng dần.
SELECT 
	p.passenger_id,
	p.passenger_full_name,
	tr.payment_method,
	tr.amount
FROM passengers p
JOIN tickets t on p.passenger_id = t.passenger_id
JOIN transactions tr on tr.ticket_id = t.ticket_id
ORDER BY tr.amount ASC;

-- 9.Lấy thông tin hành khách từ vị trí thứ 3 đến thứ 5 trong bảng Passengers sắp xếp theo tên (Z-A).
SELECT * FROM passengers ORDER BY passenger_full_name DESC LIMIT 3 OFFSET 2;

-- 10.Liệt kê các hành khách đã đặt ít nhất 3 vé tàu.
SELECT p.passenger_id, p.passenger_full_name, count(t.passenger_id)
FROM passengers p
JOIN tickets t on t.passenger_id = p.passenger_id
GROUP BY p.passenger_id, p.passenger_full_name
HAVING count(t.passenger_id) >= 3;

-- 11.Liệt kê các đoàn tàu đã có hơn 10 lượt khách đặt vé.
SELECT tr.train_id, tr.train_name, count(t.train_id)
FROM trains tr
JOIN tickets t on t.train_id = tr.train_id
GROUP BY tr.train_id, tr.train_name
HAVING count(t.train_id) > 10;

-- 12.Lấy danh sách hành khách có tổng tiền giao dịch > 2.000.000 VNĐ, gồm: mã HK, họ tên, mã tàu, tổng tiền.
SELECT p.passenger_id, p.passenger_full_name, t.train_id, SUM(tr.amount)
FROM passengers p
JOIN tickets t on t.passenger_id = p.passenger_id
JOIN transactions tr on t.ticket_id = tr.ticket_id
GROUP BY p.passenger_id, p.passenger_full_name, t.train_id
HAVING sum(tr.amount) > 2000000;

-- 13.Lấy danh sách hành khách có tên chứa chữ "Hoàng" hoặc địa chỉ email thuộc miền "@gmail.com". Sắp xếp theo tên tăng dần.
SELECT 
	passenger_id,
	passenger_full_name,
	passenger_email,
	passenger_phone
FROM passengers
WHERE passenger_full_name ILIKE '%Hoàng%' 
	AND passenger_email ILIKE '%@gmail.com'
ORDER BY passenger_full_name ASC;

-- 14.Lấy danh sách đoàn tàu (trang thứ 2, mỗi trang 5 bản ghi) sắp xếp theo số ghế giảm dần.
SELECT *
FROM trains
ORDER BY total_seats DESC
LIMIT 5 OFFSET 5;

-- 15.Tạo view vw_UpcomingTrips hiển thị thông tin tàu và hành khách đã đặt vé với ngày 
-- khởi hành sau ngày 2025-06-01, gồm: Họ tên, Tên tàu, Số ghế, Giá vé, Ngày khởi hành.
CREATE OR REPLACE VIEW vw_UpcomingTrips AS
SELECT p.passenger_full_name, tr.train_name, t.seat_number, t.ticket_price, t.departure_date
FROM passengers p
JOIN tickets t on t.passenger_id = p.passenger_id
JOIN trains tr on tr.train_id = t.train_id
WHERE t.departure_date > DATE '2025-06-01';


-- 16.Tạo view vw_HighValueTickets hiển thị khách hàng đặt vé có giá trị 
-- trên 500.000 VNĐ, gồm: Họ tên, Tên tàu, Số ghế, Giá vé.
CREATE OR REPLACE VIEW vw_HighValueTickets AS
SELECT p.passenger_full_name, tr.train_name, t.seat_number, t.ticket_price
FROM passengers p
JOIN tickets t on t.passenger_id = p.passenger_id
JOIN trains tr on tr.train_id = t.train_id
WHERE t.ticket_price > 500000;

-- 17.Tạo trigger tg_check_ticket_date kiểm tra khi chèn vào bảng Tickets. Nếu ngày khởi
-- hành nhỏ hơn ngày hiện tại thì báo lỗi "Ngày khởi hành không hợp lệ" và hủy thao tác.
CREATE OR REPLACE FUNCTION check_ticket_date()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	IF new.departure_date > CURRENT_DATE THEN
		RAISE EXCEPTION 'Ngày khởi hành không hợp lệ';
	END IF;
	RETURN NEW;
END;
$$;
CREATE TRIGGER tg_check_ticket_date
BEFORE INSERT ON tickets
FOR EACH ROW
EXECUTE FUNCTION check_ticket_date();
-- TEST TRIGGER
-- INSERT INTO tickets(ticket_id,passenger_id,train_id,departure_date,seat_number,ticket_price)
-- VALUES ('TK006', 'P001', 'T001', '2025-06-10', 'A01', 850000);



-- 18.Tạo trigger tg_update_seats tự động giảm total_seats của bảng Trains đi 1 khi có 
-- một bản ghi mới được thêm vào bảng Tickets.
CREATE OR REPLACE FUNCTION update_seats()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
	UPDATE trains SET total_seats = total_seats - 1 WHERE train_id = NEW.train_id;
	RETURN NEW;
END;
$$;
CREATE TRIGGER tg_update_seats
AFTER INSERT ON tickets
FOR EACH ROW
EXECUTE FUNCTION update_seats();
-- TEST TRIGGER
-- INSERT INTO tickets(ticket_id,passenger_id,train_id,departure_date,seat_number,ticket_price)
-- VALUES ('TK007', 'P001', 'T001', '2025-06-10', 'A01', 850000);
-- SELECT * from trains;

-- 19.Viết Procedure sp_add_passenger để thêm mới một hành khách.
CREATE OR REPLACE PROCEDURE sp_add_passenger (
	p_passenger_id VARCHAR,
	p_passenger_full_name VARCHAR,
	p_passenger_email VARCHAR,
	p_passenger_phone VARCHAR,
	p_passenger_cccd VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
	INSERT INTO passengers(passenger_id, passenger_full_name, passenger_email, passenger_phone, passenger_cccd)
	VALUES (p_passenger_id, p_passenger_full_name, p_passenger_email, p_passenger_phone, p_passenger_cccd);
END;
$$;
-- su dung PROCEDURE
-- CALL sp_add_passenger('P006','Ha Thuc Quoc Hung','htquochung.nt@gmail.com', '0981641622', '001234567999');
-- Kiem tra
-- SELECT * from passengers;



-- 20.Viết Procedure sp_cancel_ticket nhận vào p_ticket_id, thực hiện xóa vé trong bảng 
-- Tickets và các giao dịch liên quan trong bảng Transactions.
CREATE OR REPLACE PROCEDURE sp_cancel_ticket (p_ticket_id VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
	DELETE FROM tickets WHERE ticket_id ILIKE p_ticket_id;
END;
$$;
-- su dung PROCEDURE
-- CALL sp_cancel_ticket('TK005');
-- Check du lieu
-- select * from tickets;