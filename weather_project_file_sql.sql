
# create a database for your project.
create database weather_project;

# use the database
use  weather_project;

# now create table which is same as the dataset has with same column names and datatypes.
CREATE TABLE weather_data ( 
id INT AUTO_INCREMENT PRIMARY KEY ,
Location VARCHAR(50),
Date_Time DATETIME,
Temperature_C FLOAT, 
Humidity_pct INT, 
Precipitation_mm FLOAT,
Wind_Speed_kmh FLOAT 
);


# checking the table 
select * from weather_data;

# checking rows in dataset 
select count(*) from weather_data;

# to check the table format 
describe weather_data;

SHOW VARIABLES LIKE 'secure_file_priv';

LOAD DATA LOCAL INFILE 'C:/Users/Priyanka/weather_clean.csv'
INTO TABLE weather_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Location, Date_Time, Temperature_C, Humidity_pct, Precipitation_mm, Wind_Speed_kmh);

/* 
1. The local_infile system variable controls whether the MySQL server permits or 
refuses LOAD DATA LOCAL INFILE statements from client programs.
2. ON (or 1, TRUE): If local_infile is set to ON, the server will allow clients 
to use LOAD DATA LOCAL INFILE to load data from files located on the client's 
machine into a MySQL table.
3. OFF (or 0, FALSE): If local_infile is set to OFF (which is the default in newer
 MySQL versions for security reasons), the server will refuse 
*/

SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;

## Now will start with project 

## Data validation and cleaning 

# we will verify the Data in MySQL 

# checking schema and datatypes:  
DESCRIBE weather_data;

# counting all rows from dataset 
SELECT COUNT(*) FROM weather_data;   # 1000000

SELECT * FROM weather_data LIMIT 10;

## to spot missing values 

SELECT * FROM weather_data WHERE Temperature_C IS NULL;

SELECT * FROM weather_data WHERE Temperature_C IS NULL OR Humidity_pct IS NULL;

SELECT * FROM weather_data WHERE Precipitation_mm IS NULL;

SELECT * FROM weather_data WHERE Wind_Speed_kmh IS NULL;

SELECT * FROM weather_data WHERE Location IS NULL;

SELECT * FROM weather_data WHERE Date_Time IS NULL;

## so as i had already done data cleaning hence validated that there is no Null values in dataset. 

## creating index on date 

CREATE INDEX idx_date ON weather_data(Date_Time);

## createing index on location 
# before creatibg index on location  
SELECT AVG(Temperature_C) 
FROM weather_data
WHERE Location='San Diego';    #----------------------  0.735sec

#after index on location 
CREATE INDEX idx_location ON weather_data(Location);
SELECT AVG(Temperature_C) 
FROM weather_data
WHERE Location='San Diego'; # ------------------------  2.906


## queries that summarize data ----it gives location ,day  and avg_temp 
SELECT Location, date(Date_Time) AS day, AVG(Temperature_c) AS avg_temp 
FROM weather_data 
GROUP BY Location, date(Date_Time);

select * from weather_data;

### Monthly rainfall totals 
SELECT Location, YEAR(Date_Time) AS year, MONTH(Date_Time) AS month,SUM(precipitation_mm) AS total_rainfall 
from weather_data 
GROUP BY Location, YEAR(Date_time), MONTH(Date_Time);

## cretae reusable views

CREATE VIEW vw_temp_trends AS 
SELECT Location, DATE(DAte_Time) AS day , AVG(Temperature_C) AS avg_temp 
FROM weather_data 
GROUP BY  Location, DATE(Date_Time);

## to view vw_temp_trends 
SELECT * FROM vw_temp_trends LIMIT 10;


# to comfirm view table present in database
SHOW FULL TABLES IN weather_project WHERE TABLE_TYPE LIKE 'VIEW';


## this query gives recent daily avgages in 'SAN Antonio'
SELECT * FROM vw_temp_trends 
WHERE location = 'San Antonio'
ORDER BY day DESC;

## to drop view table 
# DROP VIEW vw_temp_trends;

## feature engineering in SQL 

## creating a railfall category 
ALTER TABLE weather_data ADD COLUMN rainfall_category VARCHAR(20);

UPDATE weather_data
SET rainfall_category = CASE
  WHEN precipitation_mm = 0 THEN 'No Rain'
  WHEN precipitation_mm < 10 THEN 'Light Rain'
  WHEN precipitation_mm < 50 THEN 'Moderate Rain'
  ELSE 'Heavy Rain'
END;

select max(precipitation_mm) from weather_data;

select precipitation_mm ,rainfall_category from weather_data 
where rainfall_category ='Heavy Rain';
