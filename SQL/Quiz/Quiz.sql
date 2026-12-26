--Q1. Days 1–2: Filtering, Sorting, Joins, Views
--Create a view vw_CustomerInvoices showing the customer’s full name (as Customer), Country, InvoiceDate and Total. Then use it to list invoices of customers from Pakistan, highest Total first (earlier date first on ties).
--Answer:
create view vw_CustomerInvoices as
select
    c.FirstName + ' ' + c.LastName as Customer,
    c.Country,
    i.InvoiceDate,
    i.Total
from Invoice i
inner join Customer c
    on i.CustomerId = c.CustomerId;
go
select Customer, Country, InvoiceDate, Total
from vw_CustomerInvoices
where Country = 'Pakistan'
order by Total desc, InvoiceDate asc;

--Q2. Day 3: GROUP BY and Subqueries
--Find the genres whose revenue is above the average revenue per genre. Show Genre and Revenue, highest first.
--Answer:
with GenreRevenue as (
    select g.Name AS Genre,
        SUM(il.UnitPrice * il.Quantity) as Revenue
    from Genre g
    inner join Track t
        on g.GenreId = t.GenreId
    inner join InvoiceLine il
        on t.TrackId = il.TrackId
    group by g.GenreId, g.Name
)select Genre,Revenue
from GenreRevenue
where Revenue > (select AVG(Revenue) from GenreRevenue)
order by Revenue desc;

--Q3. Day 4: DDL, DML and Constraints
--Add a LoyaltyTier column to Customer that is required, defaults to 'Regular' and allows only 'Regular' or 'Gold'.
--Answer:
alter table Customer
add LoyaltyTier varchar(10) NOT NULL
    constraint DF_Customer_LoyaltyTier default 'Regular',
    constraint CK_Customer_LoyaltyTier check (LoyaltyTier in ('Regular', 'Gold'));

--Q4. Day 5: CTE and Window Functions
--Using a CTE and a window function, find the top-spending customer in each country (include ties). Show Country, Customer and Spent, highest first.
--Answer:
with CustomerSpend as (
    select
 c.Country,c.FirstName + ' ' + c.LastName as Customer, sum(i.Total) as Spent
    from Customer c
    inner join Invoice i on c.CustomerId = i.CustomerId
    group by c.CustomerId, c.Country, c.FirstName, c.LastName
),RankedSpend as (select Country, Customer, Spent,
        rank() over (partition  by  Country order by Spent DESC) AS SpendRank
    from CustomerSpend)
select Country,Customer, Spent
from RankedSpend
where SpendRank = 1
order by Spent desc, Country asc;
--Q5. Day 6: Indexes and Stored Procedures
--Create a stored procedure usp_CustomerInvoices that takes @CustomerId and returns InvoiceId, InvoiceDate and Total, newest first. Create an index that supports it, then run it for customer 1.
--Answer:
create nonclustered index Indx_Invoices_CustomerId_InvoiceDate
on Invoice (CustomerId, InvoiceDate desc)
include (Total);
go
create procedure usp_CustomerInvoices
    @CustomerId int
as 
begin 
    set nocount on;
select InvoiceId, InvoiceDate, Total
    from Invoice
    where CustomerId = @CustomerId
    order by InvoiceDate desc;
end;
go
exec usp_CustomerInvoices @CustomerId = 1;
