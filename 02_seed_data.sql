insert into customers( tz, first_name, last_name, phone, email, club_member_id, amount_of_rentals)
values  (352866482,'אוריאל', 'בלוי','0517906793','orbloy@gmail.com',null,null),
        (354990189,'יובל','זוננפלד','0537362543','Yz05373@gmail.com',125,null),
        (268343905,'מימי','לוריא','0523690850','mimi12@gmail.com',null,null),
        (268590753,'ליאורה','ברים','0504222377','wq34@gmail.com',147,null)

insert into area (name)
values  ('North'),
        ('south'),
		('Central'),
		('Jerusalem')
   
insert into branches(place_rental, area_id)
values ('Yitzhak Rabin',1),
       ('Herzl',4),
	   ('Gat',4),
	   ('King David',3)

insert into car_category(name)
values ('Family Car'),
	   ('Luxury Car'),
	   ('Sports Car'),
       ('4x4')

insert into car_status (name)
values ('Available'),
       ('Taken')

insert into car_details(number_of_seats, price_hour, category, branch, status)
values (5,20,2,2,1),
	   (4,45,4,1,1),
       (7,35,1,2,1),
	   (4,32,1,3,1)

--"הוספת שורה לטבלת "פרטי רכב
 insert into car_details (number_of_seats, price_hour, category, branch, status)
values (5,20,3,3,1)

