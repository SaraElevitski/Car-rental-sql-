 select * from [dbo].[area]
select * from [dbo].[branches]
select * from [dbo].[car_category]
select * from [dbo].[car_status]
select * from [dbo].[customers]
select * from [dbo].[rentals]
select * from [dbo].[car_details]
select*from v_car_details


 --פונקציה שמקבלת תאריך לקיחה,תאריך החזרה ו 
 --של הרכב ומחשבת מה הסכום שיצא id
go
alter function dbo.sumPrice (@pickup_date datetime,@return_date datetime,@car_id int)
returns int
as
begin
declare @sumHour int
--מספר השעות של ההשכרה
set @sumHour=DATEDIFF(SECOND,convert(datetime,@pickup_date,120),convert(datetime,@return_date,120))/3600
declare @price_hour int
--מחיר הרכב מהטבלה
set @price_hour=(select cd.price_hour from car_details cd where cd.id=@car_id)
--מחיר כולל
declare @total int
--יותר מכ-חודש
if @sumHour>=600
begin
set @total= (@sumHour*@price_hour)/5
end
else
begin
set @total=@sumHour*@price_hour
end
return @total
end
go

select  dbo.sumPrice('2025-02-27 19:47:00','2025-02-28 20:47:00',1)


--פרוצדורה שמבצעת השכרה של רכב
--פונקציה בתוך פרוצדורה
go
alter procedure PR_rentals @customer_tz bigint,@car_id int,@return_date datetime
as
begin
declare @pickup_date datetime
set @pickup_date=GETDATE()

if (select c.status from car_details c where id=@car_id)=1 
begin
insert into rentals(customer_tz,car_id,pickup_date,return_date,price,returned)
values(@customer_tz,@car_id,@pickup_date,@return_date,dbo.sumPrice(@pickup_date,@return_date,@car_id ),0)
update car_details
set status=2
where id=@car_id
select 'ההזמנה בוצעה'      
end
else
begin
select 'הרכב לא זמין,נסה רכב אחר'
end
end


exec PR_rentals @customer_tz=268343905,@car_id=3,@return_date='2026-06-27 20:41:00'
exec PR_rentals @customer_tz=268590753,@car_id=1,@return_date='2025-03-27 23:41:00'
exec PR_rentals @customer_tz=268590753,@car_id=3,@return_date='2020-03-27 23:41:00'
exec PR_rentals @customer_tz=354990189,@car_id=2,@return_date='2025-03-01 20:00:00'
exec PR_rentals @customer_tz=352866482,@car_id=1,@return_date='2025-03-31 17:20:00'
exec PR_rentals @customer_tz=354990189,@car_id=1,@return_date='2025-04-03 02:40:00'


--פרוצדורה שבודקת האם הרכב הוחזר בזמן או לא
go
alter procedure PR_returnCar_OUTPUT @car_id int,@pickup_date datetime, @dateR varchar(20) output
as
begin
declare @pickup_date1 datetime
set @pickup_date1=(select return_date from rentals where car_id=@car_id and pickup_date=@pickup_date)
set @dateR =DATEDIFF(SECOND,convert(datetime,GETDATE(),120),convert(datetime,@pickup_date1,120))/3600
set @dateR =case when @dateR>0 then 'בזמן' else ' לא בזמן' end
end
go

-- car_id כאשר אדם מחזיר את הרכב מכניס 
-- ואז מתעדכן מצב הרכב לפנוי,שולח לפרוצדורה נוספת 
-- שבודקת ,אם החזיר אחרי תאריך ההחזרה יש לו קנס
--פרוצדורה שמדפיסה האם הרכב הוחזר בזמן ואם לא מודיעה ומוסיפה לסכום 150-קנס
--transaction
alter procedure PR_uptStatus @car_id int,@pickup_date datetime
as
begin

update car_details 
set status=1
where id=@car_id

update rentals
set returned=1
where car_id=@car_id and pickup_date=@pickup_date


declare @car_status varchar(20)
exec PR_returnCar_OUTPUT @car_id ,@pickup_date ,@car_status output
begin transaction
if @car_status='בזמן'
begin 
print 'תודה ולהתראות'
end
else
begin
update rentals
set price=price+150
where car_id=@car_id and pickup_date= @pickup_date
print 'איחרת את התאריך, נגבו 150 ש"ח נוספים'
commit transaction
end
end


exec PR_uptStatus @car_id=2,@pickup_date='2025-02-28 02:09:10.163'
exec PR_uptStatus @car_id=1,@pickup_date='2025-02-27 22:38:56.837'
exec PR_uptStatus @car_id=3,@pickup_date='2026-04-26 01:01:58.150'
exec PR_uptStatus @car_id=1,@pickup_date='2025-03-04 02:10:26.290'

--try catch
begin try
exec PR_uptStatus @car_id='שלוש',@pickup_date='2025-02-27 22:38:56.837'
end try
begin catch
select 'הפורמט לא תקין נא הכנס במספר בלבד  :car_id'
end catch


--פונקציה שמקבלת מספר ילדים ומחזירה טבלה של הרכבים המתאימים
alter function dbo.typeCar(@numChildren int)
returns table
as
return(select * from v_car_details 
	   where number_of_seats=(@numChildren+2))

select * from dbo.typeCar(3)



--except
--פרטי רכב שלא הושכר
select v.* from car_details cd
join(select cd.id from car_details cd
join car_category cc on cc.id=cd.category
except
select r.car_id from rentals r
group by r.car_id)z on z.id=cd.id
join v_car_details v on v.id=cd.id



--הצגה של כל הלקוחות ואת ההשכרה הזולה ביותר של כל אחד 
select c.tz,c.first_name,c.last_name,c.phone,c.email,d.price from customers c
outer apply(select top 1 * from rentals r
where c.tz=r.customer_tz
order by price 
)d 


--מחזיר את הלקוחות ואת קוד הרכב שעדיין לא החזירו את הרכב 
select c.tz,c.first_name,c.last_name,c.phone,x.car_id from ( 
select  row_number()over(partition by r.[car_id] order by r.pickup_date desc)rn,*
from rentals r )x
join car_details cd on cd.id=x.car_id
join customers c on c.tz=x.customer_tz
where status=2 and x.rn=1


--הצגה של השכרות מי שלא חבר מועדון
select c.first_name,c.last_name,r.* from rentals r
left join customers c on c.tz=r.customer_tz
where c.club_member_id is null


--הצגה של כל ההשכרות ,ופרטים רק של רכבים מקטגוריה מסוימת
declare @CategoryID int=1
declare @select nvarchar(max)
set @select='
select r.customer_tz,r.car_id,cd.branch,cd.category,cd.number_of_seats,cd.price_hour from rentals r
left join car_details cd on cd.id=r.car_id and cd.category='+cast(@CategoryID as nvarchar)+'order by category desc'
exec sp_executesql @select


-- של השכרה, ת"ז של מי שהזמין ואת סכום ההשכרה  id מציג
--SELECTפונקציה ב,while
declare @num_row int=1
declare @max_row int=(select count(*) from rentals)
while @num_row<=@max_row
begin
select w.customer_tz,w.id,w.price_rental,@num_row  as הזמנה
from( select ROW_NUMBER() over(order by id) as num_row,r.id,r.customer_tz,dbo.sumPrice(pickup_date,return_date,car_id) as price_rental
from rentals r )w
where w.num_row=@num_row
set @num_row=@num_row+1
end




