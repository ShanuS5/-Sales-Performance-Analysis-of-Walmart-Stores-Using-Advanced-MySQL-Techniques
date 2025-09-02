use project;
select * from walmart_dataset;

-- sol 1
select  Branch, sum(Total) as total,
YEAR(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_year, 
MONTH(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_month
from walmart_dataset 
group by Branch, e_year, e_month 
order by Branch, e_year, e_month;

-- final sol 2
with t1 as(select Branch, Product_line, sum(gross_income) as Profit_Margin
from walmart_dataset
group by Branch, Product_line 
order by Branch, Profit_Margin desc),

t2 as(select Branch, Product_line, Profit_Margin,
row_number() over(partition by Branch order by Profit_Margin desc) as row_num
from t1
group by Branch, Product_line 
order by Branch, Profit_Margin desc)

select Branch, Product_line, Profit_Margin, row_num 
from t2
where row_num = 1;


-- final sol 3
with cust_avg as(SELECT CustomerID, SUM(Total) AS total_purchase, 
AVG(Total) AS avg_spending
FROM walmart_dataset
GROUP BY CustomerID order by CustomerID)
    
select CustomerID, total_purchase, avg_spending,
CASE
WHEN avg_spending >= 350  then 'high'
WHEN avg_spending >= 300 then 'medium'
else 'low'
END as average_spending
from cust_avg;

-- final sol 4
select Product_line,sum(Total), avg(Total),
case
when sum(Total) > avg(Total) * 2 then 'High Anomaly'
else 'Normal'
end as Anomaly_type
FROM walmart_dataset
group by Product_line
ORDER BY product_line;

-- final sol 5
with t1 as (select City, Payment, count(Payment) as count_payment 
from walmart_dataset 
group by City, Payment 
order by City, count_payment desc),

t2 as (select City, Payment, count_payment,
row_number() over(partition by City order by count_payment desc) as row_rank
from t1
group by City, Payment 
order by City, count_payment desc
)

select City, Payment, count_payment, row_rank
from t2
where row_rank = 1;

-- final sol 6
select YEAR(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_year, 
MONTH(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_month, 
Gender, sum(Total) as month_sale
from walmart_dataset 
group by e_year, e_month, Gender 
order by e_year, e_month, Gender;

-- final sol 7
with t1 as(select Customer_type, Product_line, Count(Product_line) as count
from walmart_dataset 
group by Customer_type, Product_line 
order by Customer_type, count desc),

t2 as (select Customer_type, Product_line, count,
rank() over(partition by Customer_type order by count desc) as row_rank
from t1 
group by Customer_type, Product_line 
order by Customer_type, count desc)

select Customer_type, Product_line, count, row_rank 
from t2 where row_rank = 1;

select Customer_type, Product_line, Count(Product_line) as count
from walmart_dataset 
group by Customer_type, Product_line 
order by Customer_type, count desc;

-- final sol 8
select CustomerID, 
YEAR(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_year, 
MONTH(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_month,
count(Total) as purchase_count
from walmart_dataset
group by CustomerID, e_year, e_month
order by e_month, purchase_count desc;

-- final sol 9
select CustomerID, sum(Total) as Revenue
from walmart_dataset 
group by CustomerID 
order by Revenue desc limit 5;

-- final sol 10
with t1 as(select Date,
YEAR(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_year, 
month(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_month, 
dayname(STR_TO_DATE(Date, '%d-%m-%Y')) AS e_day, sum(Total) as total
from walmart_dataset
group by Date,e_year,e_month,e_day
order by total)

select e_day, sum(total) as day_total, 
row_number() over(partition by e_day) as row_num
from t1
group by e_day
order by day_total desc 
limit 1;