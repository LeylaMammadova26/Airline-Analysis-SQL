use AirlineDB;

select * from Customers;
select* from Departments;
select* from Employees;
select *from Flights;
select*from Sales;
select*from Tickets;

-- 1.Ən çox gelir getiren Top 3 işçinin adı,soyadı, satdığı biletlərin sayi ve toplam qiymət
with CTE_Employees_sales as(
select e.FirstName,
       e.LastName,
       COUNT(s.TicketID) as bilet_sayi,
       sum( s.SaleAmount)as qiymet from Sales s
	   inner join Employees e on s.EmployeeID=e.EmployeeID
	   group by e.FirstName,e.LastName)

select *from (
    select c.*, 
           dense_rank() over(order by c.qiymet desc) as rnk
    from CTE_Employees_sales c) t
                   where t.rnk <=3;


-- 2.Hər departament üzrə ən çox satış edən işçininin id, adı, soyadı, satdığı biletlərin sayı ve toplam qiymət
with CTE_Employees_sales as 
   (select d.DepartmentID,
           d.DepartmentName,
           e.EmployeeID,
           e.FirstName,
           e.LastName,
           COUNT(s.TicketID) as Ticket_count,
           sum(s.SaleAmount) as Price
    from Employees e
        inner join Sales s
            on e.EmployeeID = s.EmployeeID
        inner join Departments d
            on e.DepartmentID = d.DepartmentID
    group by d.DepartmentID,
             d.DepartmentName,
             e.EmployeeID,
             e.FirstName,
             e.LastName)
select *from
(select c.*,
        DENSE_RANK() over (partition by c.DepartmentID order by c.Price desc) as rnk
    from CTE_Employees_sales c) t
                     where t.rnk = 1


--3.Sadiq müştərilər(hansı müştərilər daha çox bilet alırlar)

with CTE_CustumersTicket as 
(select c.CustomerID,
       c.FirstName,
	   c.LastName,
	   count(t.TicketID) as ticket_count from Customers c 
       inner join Tickets t on c.CustomerID=t.CustomerID
	   group by c.CustomerID,
                c.FirstName,
	            c.LastName)
select c.*,dense_rank() over(order by c.ticket_count desc) as rn from CTE_CustumersTicket c order by  rn


--4.Hər uçuşdan ortalama gəlir
select f.FlightID ,
       cast(avg(s.SaleAmount)as int) as total_sales from Flights f
      inner join Tickets t on f.FlightID=t.FlightID
	  inner join Sales s on s.TicketID=t.TicketID
	  group by f.FlightID

--5.Ən çox əməkhaqqı alan 5 işçi(burada eyni maas alanlar varsa onuda gosterecek)
select *from (
     select e.*,DENSE_RANK() over(order by e.Salary desc) as rnk  from Employees e) t
	 where t.rnk<=5

--6.Hər departament üzrə ən az əməkhaqqı alan 3 işçi
with CTE_SALARY as 
(select d.DepartmentName, 
     e.EmployeeID,
      e.FirstName,
	  e.LastName,
	  e.Salary from Employees e 
	  inner join Departments d on e.DepartmentID=d.DepartmentID)

select* from(
select c.*, DENSE_RANK() over(partition by c.DepartmentName order by c.Salary asc) as rn from  CTE_SALARY c ) t
where t.rn<=3

--7.Ən çox gəlir gətirən uçuş
select Top 1
       f.FlightID,
       f.FlightNumber,
	   SUM(s.SaleAmount) as TotalRevenue from Flights f
	   inner join Tickets t on f.FlightID=t.FlightID
	   inner join Sales s on t.TicketID=s.TicketID
	   group by f.FlightID,f.FlightNumber
	   order by TotalRevenue desc

--8.Ən çox hansı növ ödəmə methodundan istifadə olunur
select s.PaymentMethod,
        cast(SUM(s.SaleAmount)as int)as total_revenue from Sales s group by s.PaymentMethod 

--9.Isciler arasinda en yuksek maas alanla en asagi maas alani gostermek
--hell1
select * from 
(select e.*,DENSE_RANK() over(order by salary desc) as rn from Employees e) t
where t.rn=1
union all
select * from 
(select e.*,DENSE_RANK() over(order by salary asc) as rn from Employees e) t
where t.rn=1

--hell2
select * from Employees e  where Salary=(select max(e.Salary) from Employees e)
union all
select * from Employees e  where Salary=(select min(e.Salary) from Employees e)

--10.Hər Departament üzrə işçilərin maaş kateqoriyası (High/Medium/Low) və onların sayının ümumi departamentdəki işçi sayına görə faiz payı
with CTE_Category as
(select d.DepartmentID,
       d.DepartmentName,
	   case 
	      when e.Salary>10000 then 'High'
		  when e.Salary between 5000 and 10000 then 'Medium'
		  else 'Low' 
		  end as Salary_Category,
	   count(*) as Employee_Count from Employees e
		  inner join Departments d on e.DepartmentID=d.DepartmentID
		     group by case 
	              when e.Salary>10000 then 'High'
		          when e.Salary between 5000 and 10000 then 'Medium'
		          else 'Low' 
		          end,d.DepartmentID,d.DepartmentName )

select c.DepartmentID,
       c.DepartmentName,
	   c.Salary_Category,
	   c.Employee_Count,
	   concat(100* c.Employee_Count / SUM(c.Employee_Count) over (partition by c.DepartmentName),'%')  as Percentage
    from CTE_Category c;


		 
--11.Hər il işə qəbul olan işçi sayı

select YEAR(e.HireDate) as year,
     COUNT(*) as employees_count from Employees e group by YEAR(e.HireDate) 

select*from Employees

--11.Gecikən uçuşların Sayı və onların faiz payı
select  f.FlightID,
        f.FlightNumber,
	    f.Status,
	    COUNT(*) as Delays_count,
		concat(cast(100.0*COUNT(*)/ (select COUNT(*) from Flights) as decimal(5,2)),'%') as percentage 
	   	from Flights f
		where f.Status='Delayed'
		group by f.FlightID,
                 f.FlightNumber,
	             f.Status



	  


