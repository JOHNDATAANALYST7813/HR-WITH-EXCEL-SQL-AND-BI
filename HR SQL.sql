SELECT * FROM hr.`hr_data`
-- TOP 10 HIGHLY PAID ANALYSTS ---

SELECT DISTINCT 
Name,salary,Department,Position 
 FROM hr.`hr_data` 
 WHERE Department ='HR'AND Position='Analyst' 
 ORDER BY salary DESC LIMIT 10;
 
 
SELECT Name,salary,Age,Department,Position 
 FROM hr.`hr_data`
 WHERE Position='Manager'
 
-- What is the average salary by gender?
SELECT 
    Gender,
    AVG(CASE 
            WHEN salary REGEXP '^[0-9]+$' THEN salary 
            ELSE NULL 
        END) AS avg_salary
FROM hr.hr_data
GROUP BY Gender;


-- Which department has the highest average performance score?
SELECT 
    Department,
    AVG(
        CASE `Performance_ Score`
            WHEN 'A' THEN 5
            WHEN 'B' THEN 4
            WHEN 'C' THEN 3
            WHEN 'D' THEN 2
            WHEN 'F' THEN 1
            ELSE NULL
        END
    ) AS avg_perf_score
FROM  hr.`hr_data`
GROUP BY Department
ORDER BY avg_perf_score DESC;


---using ctes---
 
 WITH perf_clean AS (
    SELECT 
        Department,
        CASE `Performance_ Score`
            WHEN 'A' THEN 5
            WHEN 'B' THEN 4
            WHEN 'C' THEN 3
            WHEN 'D' THEN 2
            WHEN 'F' THEN 1
            ELSE NULL
        END AS perf_num
    FROM hr.hr_data
)
SELECT 
    Department,
    AVG(perf_num) AS avg_perf_score
FROM perf_clean
GROUP BY Department
ORDER BY avg_perf_score DESC;


--- windows + partition by----


WITH perf_clean AS (
    SELECT 
        *,
        CASE `Performance_ Score`
            WHEN 'A' THEN 5
            WHEN 'B' THEN 4
            WHEN 'C' THEN 3
            WHEN 'D' THEN 2
            WHEN 'F' THEN 1
            ELSE NULL
        END AS perf_num
    FROM hr.hr_data
),
dept_perf AS (
    SELECT 
        Department,
        perf_num,
        AVG(perf_num) OVER (PARTITION BY Department) AS dept_avg_score
    FROM perf_clean
)
SELECT DISTINCT
    Department,
    dept_avg_score
FROM dept_perf
ORDER BY dept_avg_score DESC;

---windows+rank

WITH perf_clean AS (
    SELECT 
        Department,
        CASE `Performance_ Score`
            WHEN 'A' THEN 5
            WHEN 'B' THEN 4
            WHEN 'C' THEN 3
            WHEN 'D' THEN 2
            WHEN 'F' THEN 1
            ELSE NULL
        END AS perf_num
    FROM hr.hr_data
),
dept_avg AS (
    SELECT 
        Department,
        AVG(perf_num) AS avg_score
    FROM perf_clean
    GROUP BY Department
)
SELECT 
    Department,
    avg_score,
    RANK() OVER (ORDER BY avg_score DESC) AS score_rank
FROM dept_avg
ORDER BY score_rank;


--highest salary by position--
SELECT Position,
       MAX(Salary) AS MaxSalary
FROM hr_data
GROUP BY Position;

--- gender distribution--
SELECT Gender,
       COUNT(*) AS Count
FROM hr_data
GROUP BY Gender;


--- Turnover trends--
SELECT 
    CASE 
        WHEN `Joining Date` IS NULL THEN 'Unknown'
        ELSE CAST(YEAR(`Joining Date`) AS CHAR)
    END AS JoinYear,
    COUNT(*) AS EmployeesJoined
FROM hr_data
GROUP BY JoinYear
ORDER BY JoinYear;


 
