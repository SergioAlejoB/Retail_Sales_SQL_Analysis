--SQL RETAILS SALES ANALYSIS 

--Creando la BDs
CREATE DATABASE sql_project_1
GO

USE sql_project_1
GO

--Creando la tabla de ventas a partir de la estructura del CSV
DROP TABLE IF EXISTS retail_sales;

CREATE TABLE retail_sales(
	transactions_id	INT PRIMARY KEY,
	sale_date DATE, 
	sale_time TIME, 
	customer_id	INT,
	gender	VARCHAR(15),
	age	INT,
	category VARCHAR(15),	
	quantity INT,
	price_per_unit FLOAT,	
	cogs FLOAT,
	total_sale FLOAT
)

--SE IMPORTO EL CSV A LA TABLA CREADA mediante el asistente de importacion 

--VERIFICAR TABLA 
SELECT * 
FROM retail_sales

SELECT count(1) 
FROM dbo.retail_sales

--Convertir 0 y ' ' a NULLs 
UPDATE retail_sales
SET 
    gender = NULLIF(gender, ''),
    age = NULLIF(age, 0),
    category = NULLIF(category, ''),
    quantity = NULLIF(quantity, 0),
    price_per_unit = NULLIF(price_per_unit, 0),
    cogs = NULLIF(cogs, 0),
    total_sale = NULLIF(total_sale, 0);

--VERIFICAR REGISTROS NULOS
SELECT * FROM retail_sales
WHERE 
	transactions_id is null
	or
	sale_date is null
	or 
	sale_time is null
	or 
	customer_id is null 
	or 
	gender is null
	or
	age is null
	or 
	category is null
	or 
	quantity is null
	or 
	price_per_unit is null
	or 
	cogs is null
	or 
	total_sale is null

--Eliminamos registros NULL donde no se concretaron ventas (campo clave: total_sale)
DELETE FROM retail_sales
WHERE total_sale IS null


--EXPLORACION DE DATA 

--# VENTAS
SELECT COUNT(1) AS TOTAL_VENTAS 
FROM retail_sales

--# CLIENTES UNICOS 
SELECT COUNT(DISTINCT customer_id) as Customers
FROM retail_sales

--CATEGORIAS DE VENTA UNICAS  
SELECT COUNT(DISTINCT category) as Categories
FROM retail_sales

--DATA ANALYSIS & FINDINGS

--Ventas realizadas el 2022-11-05
SELECT * 
FROM retail_sales
WHERE sale_date='20221105' 

--Ventas realizadas de la categoria CLOTHING con cantidad>=4 en noviembre del 2022
SELECT *
FROM retail_sales
WHERE category='clothing' 
	   AND quantity>=4 
	   AND DATEPART(MONTH,sale_date)=11 
	   AND DATEPART(YEAR, sale_date)=2022

---Ventas totales por categoria 
SELECT category, sum(total_sale) AS VentaTotal
FROM retail_sales
GROUP BY category

--Edad promedio de los clientes que compran productos de la categoria BEAUTY
SELECT CAST(AVG(age * 1.0) AS DECIMAL(10, 2)) AS Prom_Beauty
FROM retail_sales
WHERE category='Beauty'

--Ventas totales mayor a 1000
SELECT * 
FROM retail_sales
WHERE total_sale>1000

--Numero de ventas por genero y categoria
SELECT category, gender, count(1) AS Nventas
FROM retail_sales
GROUP BY category, gender

--EN QUE MES se dio el mayor promedio de venta por AÑO   
SELECT YEAR, 
	   MONTH AS Better_month, 
	   FORMAT(PROM,'N2') AS PROMEDIO
FROM 
	(
		SELECT YEAR(sale_date) AS YEAR, 
			   DATEPART(MONTH,sale_date) AS MONTH, 
			   AVG(total_sale) AS PROM,
			   ROW_NUMBER() OVER(PARTITION BY YEAR(sale_date) ORDER BY AVG(total_sale) DESC) AS ORDEN
		FROM retail_sales
		GROUP BY YEAR(sale_date), 
				 DATEPART(MONTH,sale_date)
	) AS T1 
WHERE ORDEN=1;

--Top 5 clientes con mayores ventas
SELECT TOP 5 customer_id, SUM(total_sale) AS VentasTotales
FROM retail_sales
GROUP BY customer_id
ORDER BY 2 DESC

--# Clientes unicos que compraron articulos por categoria
SELECT category, COUNT (DISTINCT customer_id) AS Qantity
FROM retail_sales
GROUP BY category;

--# Ventas por turno horario (MORNING, AFTERNOON, EVENING)
--MORNING (H < 12)
--AFTERNOON (H entre 12 y 17)
--EVENING (H>17)

WITH VENTAS_TURNO AS (
	SELECT 
			CASE
				WHEN DATEPART(HOUR, sale_time)<12 THEN 'MORNING'
				WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'AFTERNOON'
				ELSE 'EVENING'
			END AS Turno
	FROM retail_sales
)
SELECT Turno, count (*) AS Ventas_Realizadas
FROM VENTAS_TURNO
GROUP BY Turno

