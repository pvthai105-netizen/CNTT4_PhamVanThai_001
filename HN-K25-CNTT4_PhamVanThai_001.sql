create database final;
use final;

create table Shippers(
	Driver_ID  int primary key auto_increment,
    Full_Name varchar(100) not null,
    Phone_Number varchar(20) unique,
    License_Type varchar(2),
    Rating decimal(2,1) check(Rating between 0.0 and 5.0)
);

create table Vehicle_Details(
	Vehicle_ID int primary key auto_increment,
    Driver_ID int,
    License_Plate varchar(20) unique,
    Vehicle_Type varchar(20),
    Max_Payload int check(max_payload > 0),
    foreign key (Driver_ID) references Shippers(Driver_ID)
);

create table Shipments(
	Shipment_ID int primary key auto_increment,
    Product_Name varchar(100),
    Actual_Weight decimal(4,1) check (Actual_Weight > 0),
    Shipment_Value bigint,
    Shipment_Status varchar(20)
);

create table Delivery_Orders(
	Order_ID int primary key auto_increment,
    Shipment_ID int,
    Driver_ID int,
    Vehicle_ID int,
    Assigned_Time datetime default (current_timestamp()),
    Shipping_Fee bigint,
    Order_Status varchar(20),
	foreign key (Shipment_ID) references Shipments(Shipment_ID),
	foreign key (Driver_ID) references Shippers(Driver_ID),
    foreign key (Vehicle_ID) references Vehicle_Details(Vehicle_ID)
);

create table Delivery_Log(
	Log_ID int primary key auto_increment,
    Order_ID int,
    Current_Location varchar(100),
    Log_Time datetime,
    Note varchar(100),
	foreign key (Order_ID) references Delivery_Orders(Order_ID)
);

-- 1.2 Thao tác dữ liệu DML (10 điểm):
insert into Shippers 
values
(1, 'Nguyen Van An', '0901234567', 'C', 4.8),
(2, 'Tran Thi Binh', '0912345678', 'A2', 5.0),
(3, 'Le Hoang Nam', '0983456789', 'FC', 4.2),
(4, 'Pham Minh Duc', '0354567890', 'B2', 4.9),
(5, 'Hoang Quoc Viet', '0775678901', 'C', 4.7);

insert into Vehicle_Details 
values
(101, 1, '29C-123.45', 'Tải', 3500),
(102, 2, '59A-888.88', 'Xe Máy', 500),
(103, 3, '15R-999.99', 'Container', 32000),
(104, 4, '30F-111.22', 'Tải', 1500),
(105, 5, '43C-444.55', 'Tải', 5000);

insert into Shipments 
values
(5001, 'Smart TV Samsung 55 inch', 25.5, 15000000, 'In Transit'),
(5002, 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
(5003, 'Máy nén khí công nghiệp', 450.0, 120000000, 'In Transit'),
(5004, 'Thùng trái cây nhập khẩu',115.0 ,2500000 , 'Returned'),
(5005, 'Máy giặt LG Inverter',70.0 ,9500000 , 'In Transit');

insert into Delivery_Orders 
values 
(9001, 5001, 1, 101, '2024-05-20 08:00:00', 2000000, 'Processing'),
(9002, 5002, 2, 102, '2024-05-20 09:30:00', 3500000, 'Finished'),
(9003, 5003, 3, 103, '2024-05-20 10:15:00', 2500000, 'Processing'),
(9004, 5004, 5, 104, '2024-05-21 07:00:00', 1500000, 'Finished'),
(9005, 5005, 4, 105, '2024-05-21 08:45:00', 2500000, 'Pending');

insert into Delivery_Log 
values
( 1, 9001, 'Kho tổng (Hà Nội)', '2024-05-20 08:15:00', 'Rời kho'),
( 2, 9001, 'Trạm thu phí Phủ Lý', '2024-05-20 10:00:00', 'Đang giao'),
( 3, 9002, 'Quận 1, TP.HCM', '2024-05-20 10:30:00', 'Đã đến điểm đích'),
( 4, 9003, 'Cảng Hải Phòng', '2024-05-21 11:00:00', 'Rời kho'),
( 5, 9004, 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');


-- truy vấn toàn bộ
select * from Shippers;
select * from Vehicle_Details;
select * from Shipments;
select * from Delivery_Orders;
select * from Delivery_Log;

-- Yêu cầu thao tác dữ liệu: 
-- Tăng phí vận chuyển thêm 10% cho tất cả phiếu điều phối:
-- có trạng thái 'Finished'
-- và có trọng lượng hàng hóa lớn hơn 100kg
update Delivery_Orders
set Shipping_Fee = Shipping_Fee * 1.1
where Order_Status = 'Finished' 
and Shipment_ID in (select Shipment_ID from Shipments where Actual_Weight > 100);
-- Xóa các bản ghi trong Delivery_Log có thời điểm ghi nhận trước ngày: 2024-05-21
delete from Delivery_Log where Log_Time < '2024-05-21';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)
-- Câu 1 (5đ): 
select License_Plate, Vehicle_Type, Max_Payload
from Vehicle_Details 
where Max_Payload > 50000 or Vehicle_Type = 'Container';

-- Câu 2 (5đ): 
select 
	  Full_Name,
      Phone_Number
from Shippers
where (Rating between 4.5 and 5.0) and  Phone_Number like '090%';
      
-- Câu 3 (5đ): 
select *
from Shipments
order by Shipment_Value desc
limit 2 offset 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1 (6đ): 
select 
	  sp.Full_Name,
      sm.Shipment_ID,
      sm.Product_Name,
      do.Shipping_Fee,
      do.Assigned_Time
from Shippers sp
join Delivery_Orders do on sp.Driver_ID = do.Driver_ID
join Shipments sm on do.Shipment_ID = sm.Shipment_ID;
      
-- Câu 2 (7đ): 
select 
	  sp.Full_Name,
      sum(do.Shipping_Fee) Total_Shipping_Fee
from Shippers sp
join Delivery_Orders do on sp.Driver_ID = do.Driver_ID
group by sp.Driver_ID, sp.Full_Name
having Total_Shipping_Fee > 3000000;
-- Câu 3 (7đ): Tìm thông tin tài xế có điểm đánh giá cao nhất. 
select * 
from Shippers
where Rating = (select max(Rating) from Shippers);


-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
-- Câu 1 (5đ): 
create index idx_shipment_status_value on Shipments(Shipment_Status, Shipment_Value);
-- Câu 2 (5đ): Tạo một View tên:  vw_driver_performance 
--  Hiển thị: 
-- Họ tên tài xế
-- Tổng số đơn đã nhận
-- Tổng doanh thu phí vận chuyển
-- Không tính các đơn có trạng thái: Cancelled 
create view vw_driver_performance as (
	select 
		sp.Full_Name,
        count(do.Shipment_ID),
        sum(do.Shipping_Fee)
	from Shippers sp
    join Delivery_Orders do on sp.Driver_ID = do.Driver_ID 
    where Shipment_ID not in (select Shipment_ID from Delivery_Orders where Shipment_Status = 'Cancelled')
    group by sp.Driver_ID, sp.Full_Name
);
-- PHẦN 5: TRIGGER (15 ĐIỂM)
-- Câu 1 (10đ):
delimiter //
create trigger trg_after_delivery_finish
after insert on Delivery_Log
for each row 
begin
	update Delivery_Orders
    set  Order_Status = 'Finished'
    where Order_ID = new.Order_ID;
    insert into Delivery_Log (Current_Location, Log_Time, Note ) values('Destination Point', current_date(), 'Delivery Completed Successfully');
end //
delimiter ; 
-- Câu 2 (5đ)
delimiter //
create trigger trg_update_driver_rating
after update on Shippers
for each row
begin
	update Shippers
    set Rating = greatest(Rating + 0.1, 5)
    where Driver_ID = new.Driver_ID;
end //
delimiter ;



