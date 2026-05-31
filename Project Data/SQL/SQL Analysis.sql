create database supply_chain_db;

-- ============================================================================
-- COMPLETE SUPPLY CHAIN SQL ANALYSIS
-- Database: supply_chain_db
-- Run this script in MySQL Workbench after exporting from Python.
-- ============================================================================


USE supply_chain_db;

-- ============================================================================
-- 1. DATA VERIFICATION — Confirm all tables were imported correctly
-- ============================================================================

-- 1.1 Check all tables exist
SHOW TABLES;


-- 1.2 Row counts for every table
select 'calendar' as TableName, count(*) as RowCount from calendar
union all
select 'customer', count(*) from customer
union all
select 'product', count(*) from product
union all
select 'store' , count(*) from store
union all
select 'inventory', count(*) from inventory
union all
select'sales', count(*) from sales
union all
select'pos' , count(*) from pos ;

-- 1.3 Check structure of each table
DESCRIBE calendar;
DESCRIBE customer;
DESCRIBE product;
DESCRIBE store;
DESCRIBE inventory;
DESCRIBE sales;
DESCRIBE pos;


-- ============================================================================
-- 2. DATA EXPLORATION — Understanding the data through SQL
-- ============================================================================

-- 2.1 Preview each table (first 5 rows)
select * from calendar limit 5 ; 
select *from customer limit 5;
select *from product limit 5;
select *from store limit 5;
select *from inventory limit 5;
select *from sales limit 5;
select *from pos limit 5;






-- 2.2 Date range covered in Sales
select
	min(date) as Earliest_Transaction,
    max(date) as Latest_Transaction,
    datediff(max(date), min(date)) as Total_Day_Covered
from sales;


-- 2.3 Unique values in key categorical columns
select distinct Transaction_Type from sales;
select distinct Purchase_Method from sales;
select distinct Store_Region from store;
select distinct Product_Family from product;
select distinct Cust_Type from customer;
select distinct Age_Group from customer;




-- 2.4 Null checks across all tables
select
	sum(case when Online_Ordering is null then 1  else 0 end) as Null_Online_Ordering 
from store;


-- ============================================================================
-- 2.5 PERFORMANCE OPTIMIZATION (INDEXING)
-- Run these once after Python import to prevent timeout errors (Error Code 2013)
-- ============================================================================
ALTER TABLE pos ADD INDEX idx_pos_order (ORDER_NUMBER);
ALTER TABLE pos ADD INDEX idx_pos_product (PRODUCT_KEY);
ALTER TABLE sales ADD INDEX idx_sales_order (ORDER_NUMBER(50));
ALTER TABLE sales ADD INDEX idx_sales_transaction (TRANSACTION_TYPE(50));
ALTER TABLE sales ADD INDEX idx_sales_store (STORE_KEY);
ALTER TABLE sales ADD INDEX idx_sales_cust (CUST_KEY);
ALTER TABLE product ADD INDEX idx_product_key (PRODUCT_KEY);
ALTER TABLE store ADD INDEX idx_store_key (STORE_KEY);
ALTER TABLE customer ADD INDEX idx_cust_key (CUST_KEY);



-- ============================================================================
-- 3. SALES ANALYSIS
-- ============================================================================

-- 3.1 Total Transactions by Type (Purchase vs Return)
select 
	Transaction_Type,
    format(count(*),0) as Transaction_Count,
    round(count(*)* 100.0/ (select count(*) from sales),2) as percentage
from sales
group by Transaction_Type;


-- 3.2 Transactions by Purchase Method
select 
	Purchase_Method,
    format(count(*),0) as Transaction_Count,
    round(count(*)*100.0/ (select count(*) from sales),2) as percentage
from sales
group by Purchase_Method
order by count(*) desc;


-- 3.3 Transactions by Day of Week
select
	Day_Of_Week,
    format(count(*),0) as Transaction_Count
from sales
group by Day_Of_Week
order by field(Day_Of_Week, 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday');



-- 3.4 Monthly Transaction Volume
select
	year,
    month,
    format(count(*),0) as Transaction_Count
from sales
group by year, month
order by field(Month, 'January','February','March','April','May','June', 'July','August','September','October','November','December');



-- 3.5 Yearly Transaction Summary
select
	year,
    format(count(*),0) as Total_Transaction,
    format(sum(case when Transaction_Type= 'Purchase' then 1 else 0 end),0) as Purchase,
    format(sum(case when Transaction_Type = 'Return' then 1 else 0 end),0) as Returns
from sales
group by year
order by year;



-- ============================================================================
-- 4. KPI ANALYSIS — Business Key Performance Indicators
-- ============================================================================

-- ────────────────────────────────────────────────────────────────────────────
-- KPI 1: Total Revenue, Total Cost, Gross Profit, and Overall Margin
-- ────────────────────────────────────────────────────────────────────────────
select 
	format(sum(p.Sales_Amount),2) as Total_Revenue,
    format(sum(p.Cost_Amount),2) as Total_Cost,
    format(sum(p.Sales_Amount - p.Cost_Amount),2) as Gross_Profit,
    round(sum(p.Sales_Amount - p.Cost_Amount)/sum(p.Sales_Amount)*100,2) as Profit_Margin_pct
from pos p
join sales s on p.order_number = s.order_number
where s.Transaction_Type = 'Purchase';

-- ────────────────────────────────────────────────────────────────────────────
-- KPI 2: Return Rate
-- ────────────────────────────────────────────────────────────────────────────
select 	
	sum(case when Transaction_Type= 'Purchsase' then 1 else 0 end) as Total_Purchase,
    sum(case when Transaction_Type = 'Return' then 1 else 0 end) as Total_Returns,
    round(	
			sum(case when 	Transaction_Type = 'Return' then 1 else 0 end) * 100.0/
            sum( case when Transaction_Type = 'Purchase' then 1 else 0 end),2
		)as Return_Rate_pct
from sales;


-- ────────────────────────────────────────────────────────────────────────────
-- KPI 3: Revenue by Store Region
-- ────────────────────────────────────────────────────────────────────────────
select
	st.Store_Region,
    format(sum(p.sales_amount),2) as Total_Revenue,
    format(sum(p.sales_amount - p.cost_amount),2) as  Gross_Profit,
    round(sum(p.sales_amount =p.cost_amount) / sum(p.sales_amount) *100, 2) as Marging_pct
from pos p
join sales s on  p. order_number =  s.order_number
join store st on s.store_key = st.store_key
where s.transaction_type = 'Purchase'
group by st.store_region
order by sum(p.sales_amount) desc;


-- ────────────────────────────────────────────────────────────────────────────
-- KPI 4: Revenue by Product Family
-- ────────────────────────────────────────────────────────────────────────────
select
	pr.product_family,
    format(sum(p.sales_amount),2) as Total_Revenue,
    format(sum(p.sales_amount - p.cost_amount),2) as Gross_Profit,
    round(sum(p.sales_amount - p.cost_amount)/ sum(p.sales_amount)*100.0,2) as Margin_pct
from pos p
join product pr on p.product_key = pr.product_key
join sales s on p.order_number = s.order_number
where s.transaction_type = 'Purchase'
group by pr.product_family
order by sum(p.sales_amount) desc;


-- ────────────────────────────────────────────────────────────────────────────
-- KPI 5: Loyalty vs Non-Loyalty Customer Revenue
-- ────────────────────────────────────────────────────────────────────────────
select
	case when c.`LOYALTY_PROGRAM` = 1 then 'Loyality Member'  else 'Non-Member' end as Customer_Segment,
    format(count(*), 0)        as Total_Transactions,
    format(sum(p.SALES_AMOUNT),2) as Total_Revenue,
    format(avg(p.SALES_AMOUNT),2) as Avg_Order_Value
from pos p
join sales s on  p.order_number = s.order_number
join customer c on s.cust_key = c.cust_key
where s.transaction_type ='Purchase'
group by  c.`LOYALTY_PROGRAM`;
    
    
-- ────────────────────────────────────────────────────────────────────────────
-- KPI 6: Monthly Revenue Trend (Year-over-Year)
-- ────────────────────────────────────────────────────────────────────────────
select
		s.year,
        month(s.date) as Month_num,
        s.month as Month_name,
        format(sum(p.sales_amount),2) as Monthly_Revenue
from pos p
join sales  s on  p.order_number = s.order_number
where s.Transaction_Type = 'Purchase'
group by s.year, month(s.date), s.month
order by  s.year, month(s.date);


-- ────────────────────────────────────────────────────────────────────────────
-- KPI 7: Top 10 Products by Revenue
-- ────────────────────────────────────────────────────────────────────────────
select
	pr.product_name,
    pr.product_family,
    format(sum(p.sales_amount),2)  as Total_Revenue,
    format(sum(p.sales_quantity),0) as Unit_Sold,
    format(sum(p.sales_amount-p.cost_amount),2) as Gross_profit
from pos p
join product pr on p.product_key = pr.product_key
join sales s on p.order_number = s.order_number
where s.transaction_type = 'Purchase'
group by pr.product_key, pr.product_name, pr.product_family
order by sum(p.sales_amount) desc
limit 10;
	
        
-- ────────────────────────────────────────────────────────────────────────────
-- KPI 8: Bottom 10 Products by Revenue (Underperformers)
-- ────────────────────────────────────────────────────────────────────────────
select
	pr.product_name,
    pr.product_family,
    format(sum(p.sales_amount),2)  as Total_Revenue,
    format(sum(p.sales_quantity),0) as Unit_Sold
from pos p
join product pr on p.product_key = pr.product_key
join sales s on p.order_number = s.order_number
where s.transaction_type = 'Purchase'
group by pr.product_key, pr.product_name, pr.product_family
order by sum(p.sales_amount) asc
limit 10;
	


-- ────────────────────────────────────────────────────────────────────────────
-- KPI 9: Inventory Health — Stock-to-Sales Ratio
-- ────────────────────────────────────────────────────────────────────────────
select 
	inv.product_name,
    inv.product_family,
    inv.quantity_on_hand,
    ifnull(sold.Units_Sold,0)  As Units_Sold,
    case 	
		when ifnull(sold.Units_Sold,0) = 0 then 'No Sales'
        else round(inv.quantity_on_hand / sold.Units_Sold,4)
	end           as Stock_to_Sales_Ratio
from inventory inv
left join(
	select
		p.product_key,
        sum(p.sales_quantity) as Units_Sold
	from pos p
    join sales s on p.order_number = s.order_number
    where s.transaction_type = 'Purchase'
    group by p.product_key
) sold on inv.product_key = sold.product_key
order by inv.quantity_on_hand desc,
units_sold asc limit 15;
    


-- ────────────────────────────────────────────────────────────────────────────
-- KPI 10: Revenue per Employee (Store Efficiency)
-- ────────────────────────────────────────────────────────────────────────────
select
	st.store_name,
    st.store_region,
    st.number_of_employees,
    format(sum(p.sales_amount),2) as Total_Revenue,
    format(round(sum(p.sales_amount) / st.number_of_employees,2),2) as Revenue_per_employee
from pos p
join sales s on p.order_number = s.order_number
join store st on s.store_key = st.store_key
where s.transaction_type ='Purchase'
group by st.store_key, st.store_name, st.store_region, st.number_of_employees
order by sum(p.sales_amount) / st.number_of_employees desc
limit 10;




-- ────────────────────────────────────────────────────────────────────────────
-- KPI 11: Customer Segment Analysis (by Type and Age Group)
-- ────────────────────────────────────────────────────────────────────────────
-- By Customer Type
select
	c.cust_type,
    format(count(distinct s.cust_key), 0) as Unique_Customers,
    format(count(*),0)  as Total_Transactions,
    format(sum(p.sales_amount),2) as Total_revenue,
    format(avg(p.sales_amount),2) as Avg_Order_Value
from pos p
join sales s on p.order_number = s.order_number
join customer c on s.cust_key = c.cust_key
where s.transaction_type = 'Purchase'
group by c.cust_type
order by sum(p.sales_amount) desc;


-- By Age Group
select
	c.age_group,
    format(count(distinct s.cust_key), 0) as Unique_Customers,
    format(count(*),0) as Total_Transactions,
    format(sum(p.sales_amount),2 ) as Total_Revenue,
    format(avg(p.sales_amount),2) as Avg_Order_Value
from pos p
join sales s on p.order_number = s.order_number
join customer c on s.cust_key = c.cust_key
where s.transaction_type = 'Purchase'
group by c.age_group
order by sum(p.sales_amount) desc;




-- ============================================================================
-- 5. ADVANCED ANALYSIS
-- ============================================================================
-- 5.1 Weekend vs Weekday Revenue
Select
	case 
		when s.day_of_week in ('Saturday','Sunday') then 'Weekend'
        else 'Weekday'
	end  as Day_Type,
    format(count(*),0) as Transactions,
    format(sum(p.sales_amount),2) as Total_Revenue,
    format(avg(p.sales_amount),2) as Avg_Order_Value
from pos p
join sales s on p.order_number = s.order_number
where s.transaction_type = 'Purchase'
group by day_type;



-- 5.2 Top 5 Customers by Total Spend
select
	 c.cust_name,
     c.cust_region,
     c.cust_type,
     case when c.Loyalty_program = 1 then 'Yes' else 'No' end as Loyality_Member,
     format(sum(p.sales_amount),2) as Total_spend,
     count(*) as Total_Orders
	from pos p
    join sales s on p.order_number = s.order_number
    join customer c on s.cust_key = c.cust_key
    where s.transaction_type = 'Purchase'
    group by c.cust_key, c.cust_name, c.cust_region, c.cust_type, c.loyalty_program
    order by sum(p	.sales_amount) desc
    limit 5;
    
    
    
-- 5.3 Store Performance Ranking
 select
	st.store_name,
    st.store_region,
    st.store_size,
    format(sum(p.sales_amount),2) as Total_Revenue,
    format(sum(p.sales_amount -p.cost_amount),2) as gross_profit,
    rank() over (order by sum(p.sales_amount)desc) as revenue_Rank
from pos p
join sales s on p.order_number = s.order_number
join store st on s.store_key = st.store_key
where s.transaction_type = 'Purchase'
group by st.store_key, st.store_name, st.store_region, st.store_size
order by revenue_rank
limit 10;




-- 5.4 Product Profitability Analysis (Highest Margin Products)
select 
	pr.product_name,
    pr.product_family,
    format(sum(p.sales_amount),2) as revenue,
    format(sum(p.cost_amount),2) as cost,
    format(sum(p.sales_amount - p.cost_amount),2) as profit,
	round(sum(p.sales_amount - p.cost_amount) / sum(p.sales_amount) *100,2) as Margin_Pct
    
from pos p
join product pr on p.product_key = pr.product_key
join sales s on p.order_number = s.order_number
where s.transaction_type = 'Purchase'
group by pr.product_key, pr.product_name, pr.product_family
having sum(p.sales_amount) >1000
order by Margin_Pct desc
limit 10;




-- 5.5 Year-over-Year Revenue Growth
select
	curr.year as current_year,
    format(curr.revenue,2) as Current_Revenue,
    format(prev.revenue,2) as Previous_Revenue,
    round((curr.revenue - prev.revenue) / prev.revenue *100,2) as Yoy_Growth_Pct
from (
	select s.year, sum(p.sales_amount) as revenue
    from pos p join sales s on p.order_number = s.order_number
    where s.transaction_type = 'Purchase'
    group by s.year
) curr
left join (
	select s.year, sum(p.sales_amount)  as Revenue
    from pos p join sales s on p.order_number = s.order_number
    where s.transaction_type = 'Purchase'
    group by s.year
) prev on curr.year = prev.year + 1
order by curr.year;


-- ============================================================================
-- END OF SQL ANALYSIS
-- Open this database in Power BI using: MySQL Connector → supply_chain_db
-- ============================================================================

