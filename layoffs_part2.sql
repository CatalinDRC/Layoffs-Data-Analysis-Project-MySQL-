call view();  #stored procedure to see the full table

select max(total_laid_off),max(percentage_laid_off)
from layoffs_2;

update layoffs_2
set percentage_laid_off=round(percentage_laid_off * 100);    #use it to change the procent from format (0.06-6)

UPDATE layoffs_2
SET percentage_laid_off = percentage_laid_off / 100          #made a mistake and rerun the query above twice, this is used to solve it
WHERE percentage_laid_off > 100;

SELECT *
FROM layoffs_2                                                 #companies with 100% laid off
WHERE  percentage_laid_off = 100;   
          

select company, sum(total_laid_off), min(`date`), max(`date`)
from layoffs_2
group by company                              					 #sum of the total laid off per company from date to date
order by 2 desc;

select industry, sum(total_laid_off), min(`date`), max(`date`)
from layoffs_2
group by industry                              					 #sum of the total laid off per industry from date to date
order by 2 desc;

select country, sum(total_laid_off), min(`date`), max(`date`)
from layoffs_2
group by country                              					 #sum of the total laid off per industry from date to date
order by 2 desc;

SELECT SUBSTRING(date,1,7) as dates, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY dates
ORDER BY dates ASC;

-- rolling sum per month so we can see the evolution of payoffs
WITH DATE_CTE AS 
(
SELECT SUBSTRING(date,1,7) as dates, SUM(total_laid_off) AS total_laid_off
FROM layoffs_2
GROUP BY dates
ORDER BY dates ASC
)
SELECT dates, total_laid_off, SUM(total_laid_off) OVER (ORDER BY dates ASC) as rolling_total_layoffs
FROM DATE_CTE
where dates is not null
ORDER BY dates ASC;





call view()