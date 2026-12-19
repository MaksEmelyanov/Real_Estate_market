-- Проект: Аналитика рынка недвижимости (СПб и Ленобласть)
-- Период: 2015–2018
-- Цель: Доработка дашборда, анализ времени активности объявлений и сезонности
-- Автор: Емельянов Максим

/*Часть 1. Знакомство с данными*/

/*Временной интервал*/

SELECT 
	MIN(first_day_exposition) AS min_date,
	MAX(first_day_exposition) AS max_date
FROM real_estate.advertisement

/*min_date  |max_date  |
----------+----------+
2014-11-27|2019-05-03|*/

-- Данные представлены с конца ноября 2014 года по начало мая 2019 года.
-- Для изучения годовой динамики нужно будет учитывать это и использовать только полные года.

SELECT
	t.TYPE,
	COUNT(*) AS total_ads,
	ROUND(COUNT(*) / SUM(COUNT(*)) OVER(),2) AS share_type
FROM real_estate.TYPE AS t 
LEFT JOIN real_estate.flats AS f USING (type_id)
LEFT JOIN real_estate.advertisement AS a USING (id)
GROUP BY t."type" 
ORDER BY total_ads DESC


/*type                                     |total_ads|share_type|
-----------------------------------------+---------+----------+
город                                    |    20008|      0.85|
посёлок                                  |     2092|      0.09|
деревня                                  |      945|      0.04|
посёлок городского типа                  |      363|      0.02|
городской посёлок                        |      187|      0.01|
село                                     |       32|      0.00|
посёлок при железнодорожной станции      |       15|      0.00|
садовое товарищество                     |        4|      0.00|
коттеджный посёлок                       |        3|      0.00|
садоводческое некоммерческое товарищество|        1|      0.00|*/


-- Данные содержат информацию о 10 типах населенных пунктах.
-- Большая часть объвлений содержит информацию о недвижимости в городах - 85%.
-- Садаводческое некоммерческое товарищество содержит всего одно объявление.
-- При изучении характеристик недвижимости именно недвижимость городов определит основные статистические показатели.

/*Время активности объявлений*/

SELECT 
	MIN(days_exposition) AS min_day,
	MAX(days_exposition) AS max_day,
	ROUND(AVG(days_exposition)::numeric,2) AS mean_day,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY days_exposition) AS median
FROM real_estate.advertisement

/*min_day|max_day|mean_day|median|
-------+-------+--------+------+
    1.0| 1580.0|  180.75|  95.0|*/

-- Среднее выше медианы, это может говорить о том, что в данных присутствуют высокие значения - выбросы.
-- Результаты показывают, что половину объявлений сняли с публикации в течение 95 дней с момента публикации.


/*Доля снятых с публикации объявлений*/

SELECT 
	ROUND(COUNT(*) FILTER (WHERE days_exposition IS NOT NULL)::NUMERIC * 100 / COUNT(*),2) AS share_rem_ads
FROM real_estate.advertisement

-- Процент объявлений, которые сняли с публикации составляет - 85%.


/*Объявления Санкт-Петербурга. Процент объявлений о продаже квартир в Санкт-Петербурге*/

SELECT 
	ROUND(COUNT(id) FILTER (WHERE c.city = 'Санкт-Петербург')::numeric * 100 / COUNT(*),2) AS share_ads_cpb
FROM real_estate.city AS c
LEFT JOIN real_estate.flats f USING (city_id)
LEFT JOIN real_estate.advertisement AS a USING(id)

-- Процент объявлений составляет - 66.47%. Соотношение объявлений в Санкт-Петербурге и Ленинградкской области примерно 2к1.


/*Стоимость квадратного метра*/

SELECT
	MIN(a.last_price / f.total_area) AS min_price_meter,
	MAX(a.last_price / f.total_area) AS max_price_meter, 
	ROUND(AVG(a.last_price / f.total_area)::numeric,2) AS mean_price_meter,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY a.last_price / f.total_area) AS median
FROM real_estate.advertisement a
JOIN real_estate.flats f USING(id)


/*min_price_meter|max_price_meter|mean_price_meter|median |
---------------+---------------+----------------+-------+
      111.83486|      1907500.0|        99432.25|95000.0|*/

-- По результату видно, что среднее и медиана практически одинаковы.
-- Но это не говорит, что в данных нет выбросов, минимальное значание -  112 и максимальное - 1 907 500 за квадратный метр.
-- Скорее всего аномальные значения есть как в части низких значений и высоких значений.
-- Низкие значения 112 скорее всего представлены не в рублях, а в тысячах. 
-- Максимальное значение 1 907 500 является выбросом, такое значение нужно будет исключить из анализа.


SELECT 
	MIN(total_area) AS min_area,
	MAX(total_area) AS max_area,
	AVG(total_area) AS mean_area,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY total_area) AS median_area,
	PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY total_area) AS percentile_099_area,
	MIN(rooms) AS min_rooms,
	MAX(rooms) AS max_rooms,
	AVG(rooms) AS mean_rooms,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY rooms) AS median_rooms,
	PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY rooms) AS percntile_099_rooms,
	MIN(balcony) AS min_balcony,
	MAX(balcony) AS max_balcony,
	AVG(balcony) AS mean_balcony,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY balcony) AS median_balcony,
	PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY balcony) AS percentile_099_balcony,
	MIN(ceiling_height) AS min_ceiling_height,
	MAX(ceiling_height) AS max_ceiling_height,
	AVG(ceiling_height) AS mean_ceiling_height,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY ceiling_height) AS median_ceiling_height,
	PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY ceiling_height) AS percentile_099_ceiling_height,
	MIN(floor) AS min_floor,
	MAX(floor) AS max_floor,
	AVG(floor) AS mean_floor,
	PERCENTILE_DISC(0.5) WITHIN GROUP (ORDER BY floor) AS median_floor,
	PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY floor) AS percentile_099_floor
FROM real_estate.flats

/*min_area|max_area|mean_area       |median_area|percentile_099_area
--------+--------+----------------+-----------+-------------------
    12.0|   900.0|60.3290693427846|       52.0|              197.9*/


/*min_rooms|max_rooms|mean_rooms        |median_rooms|percntile_099_rooms
---------+---------+------------------+------------+-------------------
        0|       19|2.0701057082452431|           2|                  5*/

/*min_balcony|max_balcony|mean_balcony      |median_balcony|percentile_099_balcony
-----------+-----------+------------------+--------------+----------------------
        0.0|        5.0|1.1530032133146577|           1.0|                   5.0*/


/*min_ceiling_height|max_ceiling_height|mean_ceiling_height|median_ceiling_height|percentile_099_ceiling_height
------------------+------------------+-------------------+---------------------+-----------------------------
               1.0|             100.0| 2.7712870857483605|                 2.65|                         3.83*/

/*min_floor|max_floor|mean_floor        |median_floor|percentile_099_floor
---------+---------+------------------+------------+--------------------
        1|       33|5.8932769556025370|           4|                  23*/


-- Аномально высокие значения есть практически в каждом столбце, кроме этажа квартиры.
-- Это можно проверить если посмотреть на 99 перцентиль и максимальное значание.
-- При исследовании, такие значения нужно отфильтровывать.



/*Часть 2. Решение ad-hoc задач*/


/*Задача 1. Время активности объявлений*/

-- Определим аномальные значения (выбросы) по значению перцентилей:
WITH limits AS (
    SELECT  
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY total_area) AS total_area_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY rooms) AS rooms_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY balcony) AS balcony_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_h,
        PERCENTILE_DISC(0.01) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_l
    FROM real_estate.flats     
),
-- Найдём id объявлений, которые не содержат выбросы:
filtered_id AS(
    SELECT id
    FROM real_estate.flats  
    WHERE 
        total_area < (SELECT total_area_limit FROM limits)
        AND (rooms < (SELECT rooms_limit FROM limits) OR rooms IS NULL)
        AND (balcony < (SELECT balcony_limit FROM limits) OR balcony IS NULL)
        AND ((ceiling_height < (SELECT ceiling_height_limit_h FROM limits)
            AND ceiling_height > (SELECT ceiling_height_limit_l FROM limits)) OR ceiling_height IS NULL)
), category_day AS (
	SELECT
		a.last_price,
		f.total_area,
		f.rooms,
		f.balcony,
		CASE
			WHEN a.days_exposition >= 1 AND a.days_exposition <= 30 THEN '1-30 days'
			WHEN a.days_exposition >= 31 AND a.days_exposition <= 90 THEN '31-90 days'
			WHEN a.days_exposition >= 91 AND a.days_exposition <= 180 THEN '91-180 days'
			WHEN a.days_exposition >= 181 THEN '181+ days'
			WHEN a.days_exposition IS NULL THEN 'non category'
		END AS category,
		CASE
			WHEN c.city_id = '6X8I' THEN 'Санкт-Петербург'
			ELSE 'ЛенОбл'
		END category_city
	FROM real_estate.advertisement a 
	JOIN real_estate.flats f USING (id)
	JOIN real_estate.city c USING(city_id)
	JOIN real_estate.TYPE t USING(type_id)
	WHERE a.id IN (SELECT * FROM filtered_id)
	AND EXTRACT(YEAR FROM a.first_day_exposition) BETWEEN 2015 AND 2018
	AND t.TYPE = 'город'
)
SELECT
	category,
	category_city,
	COUNT(*) AS count_ads,
	ROUND(AVG(last_price / total_area)::numeric,2) AS mean_price_meter,
	ROUND(AVG(total_area)::numeric,2) AS mean_area,
	ROUND(AVG(rooms)::numeric,2) AS mean_rooms,
	ROUND(AVG(balcony)::numeric,2) AS mean_balcony,
	ROUND(COUNT(*)::numeric * 100 / SUM(COUNT(*)) OVER(PARTITION BY category_city),2) AS share_city
FROM category_day 
GROUP BY category_city , category
ORDER BY category_city DESC, count_ads DESC


/*Задача 2. Сезонность объявлений*/


WITH limits AS (
    SELECT  
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY total_area) AS total_area_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY rooms) AS rooms_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY balcony) AS balcony_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_h,
        PERCENTILE_DISC(0.01) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_l
    FROM real_estate.flats     
),
-- Найдём id объявлений, которые не содержат выбросы:
filtered_id AS(
    SELECT id
    FROM real_estate.flats  
    WHERE 
        total_area < (SELECT total_area_limit FROM limits)
        AND (rooms < (SELECT rooms_limit FROM limits) OR rooms IS NULL)
        AND (balcony < (SELECT balcony_limit FROM limits) OR balcony IS NULL)
        AND ((ceiling_height < (SELECT ceiling_height_limit_h FROM limits)
            AND ceiling_height > (SELECT ceiling_height_limit_l FROM limits)) OR ceiling_height IS NULL)
),
month_action AS (
	SELECT
		f.total_area,
		EXTRACT(MONTH FROM a.first_day_exposition) AS month_publication,
		EXTRACT(MONTH FROM a.first_day_exposition + a.days_exposition::integer) AS month_remove,
		a.last_price / f.total_area AS price_meter
	FROM real_estate.advertisement a
	JOIN real_estate.flats f USING(id)
	JOIN real_estate.TYPE t USING(type_id)
	WHERE a.id IN (SELECT * FROM filtered_id)
	AND EXTRACT(YEAR FROM a.first_day_exposition) BETWEEN 2015 AND 2018
	AND t.TYPE = 'город'
	AND a.days_exposition IS NOT NULL 
),
month_agg AS (
	SELECT
		month_publication  AS month,
		'publication' AS action,
		COUNT(*) AS count_ads,
		ROUND(AVG(price_meter)::numeric,2) AS mean_price_meter,
		ROUND(AVG(total_area)::numeric,2) AS mean_area
	FROM month_action 
	GROUP BY MONTH
	UNION ALL 
		SELECT
		month_remove  AS month,
		'remov' AS action,
		COUNT(*) AS count_ads,
		ROUND(AVG(price_meter)::numeric,2) AS mean_price_meter,
		ROUND(AVG(total_area)::numeric,2) AS mean_area
	FROM month_action 
	GROUP BY MONTH
)
SELECT *,
	ROUND(count_ads::numeric / SUM(count_ads) OVER(PARTITION BY action),2) AS share_ads
FROM month_agg
ORDER BY action,month































