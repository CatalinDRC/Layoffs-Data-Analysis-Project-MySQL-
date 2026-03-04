-- Data Cleansing
#Objective
-- 1 Delete duplicates
-- 2. Standardize data
-- 3.Dealing with null and blank
-- 4. remove extra column

Create Table layoffs    
like layoffs_raw;

select * from layoffs;

insert into layoffs
	select *
	from layoffs_raw;

select * from layoffs;

-- Finding duplicates
Select *, 
Row_number() over(partition by company,location,industry,total_laid_off,percentage_laid_off,`date`) as row_num    #checking for duplicates and how many times a record appears 
from layoffs;

with CTE_duplicates as(  
Select *, 
Row_number() over(partition by company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) as row_num  
from layoffs

)

select *
from CTE_duplicates
where row_num>1;

select *                           -- aditional check
from layoffs
where company = 'Casper';

# to delete the duplicates we will create a new table layoffs 2 where we will actually have row_num collumn so we can delete based on that

CREATE TABLE `layoffs_2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` int 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO layoffs_2
Select *, 
Row_number() over(partition by company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) as row_num  
from layoffs;

Select *
from layoffs_2     #another check before delete
where row_num>1;

SET SQL_SAFE_UPDATES = 0; #safe mode dissabled

Delete 
from layoffs_2
where row_num>1;

Select *
from layoffs_2     #check after delete
where row_num>1;

# at this point we are duplicate free

#Standardize data  
Select company, trim(company)
from layoffs_2;

update layoffs_2
set company=trim(company);    #remove the spaces

Select Distinct industry
from layoffs_2
order by 1;   #notice an isue with Crypto and Crypto currency, in my oppinion they should share one category

Update layoffs_2
Set industry='Crypto'
where industry like 'Crypto%';

select distinct country
from layoffs_2                    #observed that some records with United States, where like this "United States." we need to remove the point
order by 1;

update layoffs_2
set country='United States'
where country like "%tes.";

#the date is on text format right now wich is wrong, it can be change when i loaded the table but i leave it like this for the sake of example

SELECT @@autocommit;  #check if autocomitt is on
Select `date`
from layoffs_2;

update layoffs_2
set date=str_to_date(`date` , '%m/%d/%Y');

#Changing the data type
Alter table layoffs_2
Modify Column `date` date;

#Working with null and blank values

select distinct industry
from layoffs_2;

select * 
from layoffs_2
where industry is NUll or 
industry='';

Select *
from layoffs_2
where company='Bally\'s Interactive';


update layoffs_2
set industry=null            #changed the blank industy to null to fix an error at the next update
where industry='';
#where the company has the same name and of the company is null, it copies the industry from the one where data exists
update layoffs_2 as t1
join layoffs_2 as t2
	on t1.company=t2.company
set t1.industry=t2.industry
where t1.industry is null and t2.industry is not null;

select *
from layoffs_2
where total_laid_off is null and percentage_laid_off is Null;

delete 
from layoffs_2                                                              #we delete the data where columns total and percentage there are not sufficient data so we can use them
where total_laid_off is null and percentage_laid_off is Null;

select*                                  #visualization of the final cleaning form
from layoffs_2;

alter table layoffs_2
drop column row_num

























