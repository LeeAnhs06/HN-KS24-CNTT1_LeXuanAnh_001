create database if not exists hackathon;
use hackathon;
drop table Patients;
drop table Doctors;
drop table Appointments;
drop table Payment;

-- PHAN 1:Tạo CSDL và các bảng
-- Bảng Patients
create table Patients(
	patient_id varchar(10) primary key,
    full_name VARCHAR(100) not null,
    dob date not null,
    gender enum ('Male', 'Female','Other'),
    phone varchar(15) NOT NULL UNIQUE,
    address VARCHAR(200) NOT NULL
);
-- Bảng Doctors
create table Doctors(
	doctor_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(50) NOT NULL,
    years_of_experience INT CHECK(years_of_experience>= 0),
	consultation_fee DECIMAL(10, 2) NOT NULL CHECK(consultation_fee >=0)
);
-- Bảng Appointments
create table Appointments(
	appointment_id INT PRIMARY KEY,
    patient_id VARCHAR(10) references Patients,
    doctor_id VARCHAR(10) references Doctors,
    appointment_date TIMESTAMP NOT NULL,
    status ENUM ('Scheduled','Completed','Cancelled')
);
-- Bảng Payment
create table Payment(
	payment_id INT PRIMARY KEY,
    appointment_id INT UNIQUE references Appointments,
    payment_method VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10, 2) NOT NULL, CHECK(amount >= 0)
);

-- Thêm dữ liệu Patients
insert into Patients (patient_id,full_name,dob,gender,phone,address)
values
('P001','Nguyen Van An','1995-03-15','Male','0912345678','Hanoi Vietnam'),
('P002','Tran Thi Binh','1998-07-22','Female','0923456789','Ho Chi Minh Vietnam'),
('P003','Le Minh Chau','2000-12-05','Other','0934567890','Da Nang Vietnam'),
('P004','Pham Hoang Duc','1987-09-10','Male','0945678901','Can Tho Vietnam'),
('P005','Vu Thi Hoa','1992-01-28','Female','0956789012','Hai Phong Vietnam');

-- Thêm dữ liệu Doctors
insert into Doctors(doctor_id,full_name,specialization,years_of_experience,consultation_fee)
values 
('D001','Nguyen Van Minh', 'Nội', '10', '500.00'),
('D002','Tran Thi Lan', 'Ngoại', '15','700.00'),
('D003','Le Hoang Nam', 'Nhi', '8','400.00'),
('D004','Pham Quang Huy', 'Tim mạch', '20','900.00'),
('D005','Vu Thi Mai', 'Da liễu', '5','350.00'),
('D006','Nguyen Thanh Tung', 'Thần kinh', '12','800.00'),
('D007','Do Minh Khoa', 'Chấn thương','7','450.00'),
('D008','Bui Ngoc Anh', 'Sản khoa', '18','850.00');

-- Thêm dữ liệu Appointments
insert into Appointments(appointment_id,patient_id,doctor_id,appointment_date,status)
values 
('1','P001' ,'D001', '2025-03-01 08:00:00','Completed'),
('2','P002' ,'D002', '2025-03-01 09:30:00','Completed'),
('3','P003', 'D003', '2025-03-02 10:00:00','Scheduled'),
('4', 'P004','D004','2025-03-02 14:00:00','Completed'),
('5', 'P005','D005','2025-03-03 15:30:00','Cancelled');

-- Thêm dữ liệu Paymant
insert into Payment(payment_id,appointment_id,payment_method,payment_date,amount)
values 
('1','1' ,'Cash', '2025-03-01 08:45:00','500.00'),
('2','2' ,'Credit Card', '2025-03-01 10:00:00','700.00'),
('3','4', 'Bank Transfer', '2025-03-02 15:00:00','900.00'),
('4', '7','Credit Card','2025-03-04 11:00:00','700.00'),
('5', '9','Cash','2025-03-05 14:00:00','850.00');

-- Câu 3: Cập nhật thông tin bệnh nhân, ID:003
update Patients 
set phone = '0999888777'
where patient_id = 'P003';

-- Câu 4: Thay đổi trạng thái bác sĩ.ID:001
update Doctors 
set years_of_experience =years_of_experience + 1 and consultation_fee = consultation_fee * 1.2 
where doctor_id = 'D001';

-- Câu 5: Xóa dữ liệu có điều kiện.
delete from Appointments 
where status = 'Cancelled' and appointment_date > '2025-03-01';

-- PHẦN 2:Truy vấn dữ liệu cơ bản
-- Câu 6:Liệt kê danh sách các bác sĩ
select doctor_id,full_name,specialization,years_of_experience from Doctors
where years_of_experience > 5;

-- Câu 7:Lấy thông tin những bệnh nhân có tên chứa từ khóa "Nguyen".
select patient_id, full_name, phone from Patients
where full_name like '%Nguyen%';

-- Câu 8 :Hiển thị danh sách tất cả các lịch hẹn 
select appointment_id, appointment_date,status from Appointments
order by appointment_date asc;

-- Câu 9:Lấy thông tin 3 bản ghi đầu tiên trong bảng Payments
select payment_id,appointment_id,payment_method,payment_date,amount from Payment
where payment_method = 'Cash'
limit 3;

-- Câu 10: Hiển thị thông tin bác sĩ(bỏ qua 1 bản ghi đầu tiên và lấy 3 bản ghi tiếp theo)
select doctor_id,full_name from Doctors
limit 3 offset 1;

-- PHẦN 3:Truy vấn dữ liệu nâng cao
-- Câu 11: Hiển thị danh sách lịch hẹn có trạng thái 'Completed'
select a.appointment_id,p.full_name as patient_name,d.full_name as doctor_name,a.status from Appointments a
inner join Patients p on a.patient_id = p.patient_id
inner join Doctors d on a.doctor_id = d.doctor_id
where a.status = 'Completed';

-- Câu 12: Liệt kê tất cả bác sĩ bao gồm cả bác sĩ chưa có lịch hẹn
select d.doctor_id,d.full_name,a.appointment_id from Doctors d
left join Appointments a on d.doctor_id = a.doctor_id
order by d.doctor_id;

-- Câu 13:Tính tổng doanh thu theo từng phương thức thanh toán
select payment_method,sum(amount) as Total_Revenue from Payment
group by payment_method;

