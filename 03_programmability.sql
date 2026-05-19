use master
go
create database car_rentals collate hebrew_100_ci_as

use car_rentals
go

create table customers(
tz bigint not null,
first_name varchar(20)not null,
last_name varchar(20)not null,
phone char(9) null,
email varchar(20) null,
club_member_id int null,
amount_of_rentals int null
)

create table area(
id int identity not null,
name varchar(15) not null
constraint PK_area#id primary key (id)
)

create table car_category(
id int identity not null,
name varchar(15) not null
constraint PK_car_category#id primary key (id)
)

create table car_status(
id int identity not null,
name varchar(15) not null
constraint PK_car_status#id primary key (id)
)

create table branches(
id int identity not null,
place_rental varchar(15) not null,
area_id int null
constraint PK_branches#id primary key (id)
constraint FK_branches#area_id foreign key(area_id)
references area(id)
)

create table car_details(
id int identity not null,
number_of_seats int not null,
price_hour int not null,
category int not null,
branch int not null,
status int not null
constraint PK_car_details#id primary key (id)
constraint FK_car_details#status foreign key(status)
references car_status(id)
)

create table rentals(
id int identity not null,
customer_tz bigint not null,
car_id int not null,
pickup_date date not null,
return_date date not null,
price int null
constraint FK_rentals#car_id foreign key (car_id)
references car_details(id)
)

alter table customers
add constraint PK_customers#tz primary key (tz)

alter table car_details
add constraint FK_car_details#category foreign key(category)
references car_category(id)

alter table car_details
add constraint FK_car_details#branch foreign key(branch)
references branches(id)

alter table rentals
add constraint FK_rentals#customer_tz foreign key(customer_tz)
references customers(tz)

alter table customers
alter column [phone] char(10)

alter table rentals
alter column [pickup_date] datetime

alter table rentals
alter column [return_date] datetime

go
--trigger + cte
alter trigger TR_ins_del_rentals
on rentals 
for insert,delete,update
as
begin
;with cte as(
select r.customer_tz,count(r.customer_tz) count1
from rentals r
join customers c on c.tz=r.customer_tz
group by r.customer_tz,c.amount_of_rentals
)
update  c
set c.amount_of_rentals=cte.count1
from customers c
left join cte on c.tz=cte.customer_tz
end


--טריגר שמוריד 120 לחבר מועדון בעת ביצוע השכרה
go
alter trigger TR_club_member
on rentals 
for insert
as
begin 
declare @tz bigint
set @tz=(select i.customer_tz from inserted i)
if(select c.club_member_id from customers c where c.tz=@tz) is not null 
begin
update rentals
set price=price-120
where customer_tz=@tz
end
end

--בדיקה שלא מכניסים רכב עם 2 מקומות ומטה
alter table [car_details]
add constraint CHK_seats check([number_of_seats]>2)

--view
go
create view v_car_details
as
select cd.id,cc.name as category ,cd.number_of_seats,cd.price_hour,cs.name as status,b.place_rental,a.name as area from car_details cd
join car_category cc on cc.id=cd.category
join branches b on b.id=cd.branch
join car_status cs on cs.id=cd.status
join branches br on br.id=cd.branch
join area a on a.id=b.area_id
go

alter table [rentals]
add  returned int