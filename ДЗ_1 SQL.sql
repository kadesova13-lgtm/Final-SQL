CREATE DATABASE final;

-- Отключаем защиту
SET SQL_SAFE_UPDATES = 0;

UPDATE customers SET Gender = NULL WHERE Gender='';

UPDATE customers SET Age = NULL WHERE Age='';

ALTER TABLE customers MODIFY Age INT NULL;

SELECT * FROM customers;

CREATE TABLE transactions
(date_new DATE,
Id_check INT,
ID_client INT,
Count_products DECIMAL(10,3),
Sum_payment DECIMAL(10,2));


LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 8.0\\Uploads\\transactions.csv"
INTO TABLE transactions
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW VARIABLES LIKE 'secure_file_priv';

SELECT * FROM transactions;

-- Включить защиту
SET SQL_SAFE_UPDATES = 1;

-- ВЫПОЛНЕНИЕ ЗАДАНИЙ:

-- Клиенты с непрерывной историей за год
SELECT 
    ID_client,
    COUNT(Id_check) AS total_operations,
    SUM(Sum_payment) / COUNT(Id_check) AS avg_check,
    SUM(Sum_payment) / 12 AS avg_monthly_payment
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY ID_client
HAVING COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 12;

-- Информация в разрезе месяцев
SELECT 
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    AVG(Sum_payment) AS avg_check_monthly, -- Средний чек
    COUNT(Id_check) / COUNT(DISTINCT ID_client) AS avg_ops_per_client, -- Частота покупок
    COUNT(DISTINCT ID_client) AS active_clients, -- Активная база
    
    -- Доля операций за месяц от общего числа операций за ВЕСЬ период в таблице
    COUNT(Id_check) / SUM(COUNT(Id_check)) OVER() * 100 AS share_ops_pct,
    
    -- Доля выручки за месяц от общей выручки за ВЕСЬ период в таблице
    SUM(Sum_payment) / SUM(SUM(Sum_payment)) OVER() * 100 AS share_sum_pct
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY month;

-- Соотношение по полу (M/F/NA) и затраты
SELECT 
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    IFNULL(c.Gender, 'NA') AS gender,
    COUNT(t.Id_check) / SUM(COUNT(t.Id_check)) OVER(PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')) * 100 AS gender_pct,
    SUM(t.Sum_payment) / SUM(SUM(t.Sum_payment)) OVER(PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')) * 100 AS spending_share_pct
FROM transactions t
LEFT JOIN customers c ON t.ID_client = c.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01'
GROUP BY month, gender;

-- Возрастные группы (шаг 10 лет)
SELECT 
    CASE 
        WHEN Age IS NULL THEN 'NA' 
        ELSE CONCAT(FLOOR(Age / 10) * 10, '-', FLOOR(Age / 10) * 10 + 9) 
    END AS age_group, 
    
    -- Показатели за весь период 
    SUM(t.Sum_payment) AS total_sum, 
    COUNT(t.Id_check) AS total_ops, 
    
    -- Доля группы в общих показателях за год, % 
    SUM(t.Sum_payment) / SUM(SUM(t.Sum_payment)) OVER() * 100 AS sum_pct, 
    COUNT(t.Id_check) / SUM(COUNT(t.Id_check)) OVER() * 100 AS ops_pct, 
    
    -- Средние показатели в расчете на один квартал 
    SUM(t.Sum_payment) / 4 AS avg_quarter_sum, 
    COUNT(t.Id_check) / 4 AS avg_quarter_ops 
FROM transactions t 
LEFT JOIN customers c ON t.ID_client = c.ID_client 
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-06-01' 
GROUP BY age_group;



