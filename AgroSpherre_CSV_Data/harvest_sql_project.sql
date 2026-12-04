create database unique_project;
use unique_project;

CREATE TABLE Farms (
    farm_id INT PRIMARY KEY,
    farm_name VARCHAR(150) NOT NULL,
    location VARCHAR(100) NOT NULL,
    owner VARCHAR(120) NOT NULL,
    size_acres DECIMAL(12,2),
    carbon_footprint_tons DECIMAL(12,2)
);


CREATE TABLE Crops (
    crop_id INT PRIMARY KEY,
    crop_name VARCHAR(100) NOT NULL,
    growth_days INT,
    season VARCHAR(50),
    predicted_price_per_ton DECIMAL(12,2),
    profit_estimate DECIMAL(14,2)
);


CREATE TABLE Fields (
    field_id INT PRIMARY KEY,
    farm_id INT NOT NULL,
    field_name VARCHAR(100),
    area_acres DECIMAL(12,2),
    soil_type VARCHAR(60),

    FOREIGN KEY (farm_id)
    REFERENCES Farms(farm_id)
);


CREATE TABLE Crop_Plantings (
    planting_id INT PRIMARY KEY,
    field_id INT NOT NULL,
    crop_id INT NOT NULL,
    planting_date DATE,
    expected_harvest_date DATE,
    predicted_yield_tons DECIMAL(12,2),

    FOREIGN KEY (field_id)
    REFERENCES Fields(field_id),

    FOREIGN KEY (crop_id)
    REFERENCES Crops(crop_id)
);


CREATE TABLE Harvests (
    harvest_id INT PRIMARY KEY,
    planting_id INT NOT NULL,
    `date` DATE,
    yield_tons DECIMAL(12,2),
    planned_date DATE,
    logistics_note VARCHAR(255),

    FOREIGN KEY (planting_id)
    REFERENCES Crop_Plantings(planting_id)
);


CREATE TABLE Soil_Samples (
    sample_id INT PRIMARY KEY,
    field_id INT NOT NULL,
    `date` DATE,
    ph_level DECIMAL(4,2),
    nitrogen_ppm DECIMAL(10,2),
    health_score INT,
    recommendation_text VARCHAR(255),

    FOREIGN KEY (field_id)
    REFERENCES Fields(field_id)
);

CREATE TABLE Weather_Readings (
    reading_id INT PRIMARY KEY,
    farm_id INT NOT NULL,
    `date` DATE,
    temperature_f DECIMAL(6,2),
    precipitation_in DECIMAL(8,2),

    FOREIGN KEY (farm_id)
    REFERENCES Farms(farm_id)
);

CREATE TABLE Irrigation_Systems (
    system_id INT PRIMARY KEY,
    field_id INT NOT NULL,
    `type` VARCHAR(80),
    install_date DATE,
    water_usage_gallons DECIMAL(14,2),
    optimization_tip VARCHAR(255),

    FOREIGN KEY (field_id)
    REFERENCES Fields(field_id)
);

CREATE TABLE Pesticide_Applications (
    application_id INT PRIMARY KEY,
    field_id INT NOT NULL,
    pesticide_name VARCHAR(120),
    `date` DATE,
    amount_lbs DECIMAL(10,2),
    pest_type VARCHAR(100),
    severity_level INT,

    FOREIGN KEY (field_id)
    REFERENCES Fields(field_id)
);

CREATE TABLE Livestock (
    livestock_id INT PRIMARY KEY,
    farm_id INT NOT NULL,
    animal_type VARCHAR(80),
    `count` INT,
    birth_date DATE,

    FOREIGN KEY (farm_id)
    REFERENCES Farms(farm_id)
);

CREATE TABLE Storage_Facilities (
    facility_id INT PRIMARY KEY,
    farm_id INT NOT NULL,
    capacity_tons DECIMAL(12,2),
    location VARCHAR(100),

    FOREIGN KEY (farm_id)
    REFERENCES Farms(farm_id)
);

CREATE TABLE Processing_Plants (
    plant_id INT PRIMARY KEY,
    name VARCHAR(150),
    location VARCHAR(100),
    capacity_tons_per_day DECIMAL(12,2),
    certification_type VARCHAR(100),
    cert_expiry_date DATE,
    facility_id INT NOT NULL,

    FOREIGN KEY (facility_id)
    REFERENCES Storage_Facilities(facility_id)
);

CREATE TABLE Distribution_Centers (
    center_id INT PRIMARY KEY,
    name VARCHAR(150),
    location VARCHAR(100),
    capacity_units INT
);

CREATE TABLE Retail_Outlets (
    outlet_id INT PRIMARY KEY,
    name VARCHAR(150),
    location VARCHAR(120),
    `type` VARCHAR(80),
    certification_type VARCHAR(100),
    cert_expiry_date DATE,
    center_id INT NOT NULL,

    FOREIGN KEY (center_id)
    REFERENCES Distribution_Centers(center_id)
);

CREATE TABLE Product_Shipments (
    shipment_id INT PRIMARY KEY,
    harvest_id INT NOT NULL,
    destination_id INT NOT NULL,
    `date` DATE,
    weight_tons DECIMAL(12,2),
    traceability_code VARCHAR(50),

    FOREIGN KEY (harvest_id)
    REFERENCES Harvests(harvest_id),

    FOREIGN KEY (destination_id)
    REFERENCES Distribution_Centers(center_id)
);


show tables;


# 1. Farm Analysis

# Write a query to display the farm name, location, owner, and size of all farms.
#- Sort the results by farm size in descending order.
#- Display only the top 10 farms.
select *from farms;

select farm_name,location,owner,size_acres from farms order by size_acres desc limit 10;


#2. Crop Analysis
#Find the crops that have a growth period greater than 100 days.
#- Crop name
#- Growth days
#- Season
#- Predicted price per ton
#Sort by growth days in descending order

select *from crops where growth_days>100 order by growth_days desc;

#3. Soil Health Analysis

#Find the average soil health score for each field.
select *from soil_samples;

select field_id,avg(health_score) from soil_samples group by field_id,health_score;

#Find the total number of fields and total cultivated area for each farm. Include farms even if they have no fields.

SELECT
    f.farm_id,
    f.farm_name,
    COUNT(fi.field_id) AS total_fields,
    COALESCE(SUM(fi.area_acres), 0) AS total_area_acres
FROM Farms f
LEFT JOIN Fields fi
    ON f.farm_id = fi.farm_id
GROUP BY
    f.farm_id,
    f.farm_name
ORDER BY total_area_acres DESC;

#Question 5: Crop Production Analysis
#Find the total actual harvest yield for each crop.

SELECT
    c.crop_name,
    COALESCE(SUM(h.yield_tons), 0) AS total_harvest_yield,
    COUNT(h.harvest_id) AS total_harvest_records,
    COALESCE(AVG(h.yield_tons), 0) AS average_harvest_yield
FROM Crops c
LEFT JOIN Crop_Plantings cp
    ON c.crop_id = cp.crop_id
LEFT JOIN Harvests h
    ON cp.planting_id = h.planting_id
GROUP BY
    c.crop_id,
    c.crop_name
ORDER BY total_harvest_yield DESC;

#Question 6: Weather Analysis
#Find the average temperature and total precipitation for each farm. Display farms whose average temperature is above 65°F.
SELECT
    f.farm_name,
    ROUND(AVG(w.temperature_f), 2) AS avg_temperature,
    MAX(w.temperature_f) AS max_temperature,
    SUM(w.precipitation_in) AS total_precipitation
FROM Farms f
JOIN Weather_Readings w
    ON f.farm_id = w.farm_id
GROUP BY
    f.farm_id,
    f.farm_name
HAVING AVG(w.temperature_f) > 65
ORDER BY avg_temperature DESC;

#Question 7: Irrigation Analysis  --Find the total water usage for each farm.
SELECT
    f.farm_name,
    COUNT(DISTINCT i.system_id) AS total_irrigation_systems,
    COALESCE(SUM(i.water_usage_gallons), 0) AS total_water_usage
FROM Farms f
LEFT JOIN Fields fi
    ON f.farm_id = fi.farm_id
LEFT JOIN Irrigation_Systems i
    ON fi.field_id = i.field_id
GROUP BY
    f.farm_id,
    f.farm_name
ORDER BY total_water_usage DESC;

#Question 8: Pesticide Usage Analysis ----Find the top 5 fields with the highest total pesticide usage.

SELECT
    fi.field_id,
    fi.field_name,
    f.farm_name,
    SUM(p.amount_lbs) AS total_pesticide_amount,
    COUNT(p.application_id) AS total_applications
FROM Fields fi
JOIN Farms f
    ON fi.farm_id = f.farm_id
JOIN Pesticide_Applications p
    ON fi.field_id = p.field_id
GROUP BY
    fi.field_id,
    fi.field_name,
    f.farm_name
ORDER BY total_pesticide_amount DESC
LIMIT 5;

#Question 9: Harvest Performance Analysis------Compare predicted crop yield with actual harvest yield.

WITH harvest_cte AS
(
    SELECT
        planting_id,
        SUM(yield_tons) AS actual_yield
    FROM Harvests
    GROUP BY planting_id
)

SELECT
    c.crop_name,
    SUM(cp.predicted_yield_tons) AS total_predicted_yield,
    SUM(COALESCE(hc.actual_yield, 0)) AS total_actual_yield,
    SUM(COALESCE(hc.actual_yield, 0))
        - SUM(cp.predicted_yield_tons) AS yield_difference
FROM Crop_Plantings cp
JOIN Crops c
    ON cp.crop_id = c.crop_id
LEFT JOIN harvest_cte hc
    ON cp.planting_id = hc.planting_id
GROUP BY
    c.crop_id,
    c.crop_name
ORDER BY yield_difference DESC;


#Question 10: Distribution and Shipment Analysis
#Find the total shipment weight received by each distribution center. Include centers without shipments.

SELECT
    dc.center_id,
    dc.name AS distribution_center,
    dc.location,
    COUNT(ps.shipment_id) AS total_shipments,
    COALESCE(SUM(ps.weight_tons), 0) AS total_shipment_weight,
    COALESCE(AVG(ps.weight_tons), 0) AS average_shipment_weight
FROM Distribution_Centers dc
LEFT JOIN Product_Shipments ps
    ON dc.center_id = ps.destination_id
GROUP BY
    dc.center_id,
    dc.name,
    dc.location
ORDER BY total_shipment_weight DESC;

#11.Find the farm with the highest total field area.
SELECT
    f.farm_id,
    f.farm_name,
    SUM(fi.area_acres) AS total_area
FROM Farms f
JOIN Fields fi
    ON f.farm_id = fi.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING SUM(fi.area_acres) = (
    SELECT MAX(total_area)
    FROM (
        SELECT SUM(area_acres) AS total_area
        FROM Fields
        GROUP BY farm_id
    ) AS temp
);

#12.Display farms that have more fields than the average number of fields per farm.
SELECT
    f.farm_id,
    f.farm_name,
    COUNT(fi.field_id) AS total_fields
FROM Farms f
LEFT JOIN Fields fi
    ON f.farm_id = fi.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING COUNT(fi.field_id) > (
    SELECT AVG(field_count)
    FROM (
        SELECT COUNT(fi2.field_id) AS field_count
        FROM Farms f2
        LEFT JOIN Fields fi2
            ON f2.farm_id = fi2.farm_id
        GROUP BY f2.farm_id
    ) AS temp
);

#cte
with subcte as
(
SELECT
    f.farm_id,
    f.farm_name,
    COUNT(fi.field_id) AS total_fields
FROM Farms f
LEFT JOIN Fields fi
    ON f.farm_id = fi.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING COUNT(fi.field_id) > (
    SELECT AVG(field_count)
    FROM (
        SELECT COUNT(fi2.field_id) AS field_count
        FROM Farms f2
        LEFT JOIN Fields fi2
            ON f2.farm_id = fi2.farm_id
        GROUP BY f2.farm_id
    ) AS temp) )
    select *from subcte;
    
    #view
create view SubView as
SELECT
    f.farm_id,
    f.farm_name,
    COUNT(fi.field_id) AS total_fields
FROM Farms f
LEFT JOIN Fields fi
    ON f.farm_id = fi.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING COUNT(fi.field_id) > (
    SELECT AVG(field_count)
    FROM (
        SELECT COUNT(fi2.field_id) AS field_count
        FROM Farms f2
        LEFT JOIN Fields fi2
            ON f2.farm_id = fi2.farm_id
        GROUP BY f2.farm_id
    ) AS temp
);

select *from SubView;

#sp
delimiter //
create procedure subprod()
begin
SELECT
    f.farm_id,
    f.farm_name,
    COUNT(fi.field_id) AS total_fields
FROM Farms f
LEFT JOIN Fields fi
    ON f.farm_id = fi.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING COUNT(fi.field_id) > (
    SELECT AVG(field_count)
    FROM (
        SELECT COUNT(fi2.field_id) AS field_count
        FROM Farms f2
        LEFT JOIN Fields fi2
            ON f2.farm_id = fi2.farm_id
        GROUP BY f2.farm_id
    ) AS temp);
end //
delimiter ;

call subprod;

#13 .

SELECT
    c.crop_id,
    c.crop_name,
    SUM(h.yield_tons) AS total_actual_yield
FROM Crops c
JOIN Crop_Plantings cp
    ON c.crop_id = cp.crop_id
JOIN Harvests h
    ON cp.planting_id = h.planting_id
GROUP BY c.crop_id, c.crop_name
HAVING SUM(h.yield_tons) > (
    SELECT AVG(yield_tons)
    FROM Harvests
);

#cte 
with cte_subb as
(SELECT
    c.crop_id,
    c.crop_name,
    SUM(h.yield_tons) AS total_actual_yield
FROM Crops c
JOIN Crop_Plantings cp
    ON c.crop_id = cp.crop_id
JOIN Harvests h
    ON cp.planting_id = h.planting_id
GROUP BY c.crop_id, c.crop_name
HAVING SUM(h.yield_tons) > (
    SELECT AVG(yield_tons)
    FROM Harvests
) ) select *from cte_subb;

#sp
delimiter //
create procedure proc()
begin
SELECT
    c.crop_id,
    c.crop_name,
    SUM(h.yield_tons) AS total_actual_yield
FROM Crops c
JOIN Crop_Plantings cp
    ON c.crop_id = cp.crop_id
JOIN Harvests h
    ON cp.planting_id = h.planting_id
GROUP BY c.crop_id, c.crop_name
HAVING SUM(h.yield_tons) > (
    SELECT AVG(yield_tons)
    FROM Harvests
);
end //
delimiter ;

call proc();

#view
create view sub__viw as
SELECT
    c.crop_id,
    c.crop_name,
    SUM(h.yield_tons) AS total_actual_yield
FROM Crops c
JOIN Crop_Plantings cp
    ON c.crop_id = cp.crop_id
JOIN Harvests h
    ON cp.planting_id = h.planting_id
GROUP BY c.crop_id, c.crop_name
HAVING SUM(h.yield_tons) > (
    SELECT AVG(yield_tons)
    FROM Harvests
);
select *from sub__viw;

#14.Display fields that have more pesticide applications than the average number of applications per field.
SELECT
    f.field_id,
    f.field_name,
    COUNT(p.application_id) AS total_applications
FROM Fields f
LEFT JOIN Pesticide_Applications p
    ON f.field_id = p.field_id
GROUP BY f.field_id, f.field_name
HAVING COUNT(p.application_id) > (
    SELECT AVG(application_count)
    FROM (
        SELECT COUNT(p2.application_id) AS application_count
        FROM Fields f2
        LEFT JOIN Pesticide_Applications p2
            ON f2.field_id = p2.field_id
        GROUP BY f2.field_id
    ) AS temp
);

#cte 
with cttt as
(
SELECT
    f.field_id,
    f.field_name,
    COUNT(p.application_id) AS total_applications
FROM Fields f
LEFT JOIN Pesticide_Applications p
    ON f.field_id = p.field_id
GROUP BY f.field_id, f.field_name
HAVING COUNT(p.application_id) > (
    SELECT AVG(application_count)
    FROM (
        SELECT COUNT(p2.application_id) AS application_count
        FROM Fields f2
        LEFT JOIN Pesticide_Applications p2
            ON f2.field_id = p2.field_id
        GROUP BY f2.field_id
    ) AS temp
)) select *from cttt;

#sp
delimiter //
create procedure prrr()
begin
SELECT
    f.field_id,
    f.field_name,
    COUNT(p.application_id) AS total_applications
FROM Fields f
LEFT JOIN Pesticide_Applications p
    ON f.field_id = p.field_id
GROUP BY f.field_id, f.field_name
HAVING COUNT(p.application_id) > (
    SELECT AVG(application_count)
    FROM (
        SELECT COUNT(p2.application_id) AS application_count
        FROM Fields f2
        LEFT JOIN Pesticide_Applications p2
            ON f2.field_id = p2.field_id
        GROUP BY f2.field_id
    ) AS temp
);
end //
delimiter ;

call prrr();

#view
create view vw_nmm as
SELECT
    f.field_id,
    f.field_name,
    COUNT(p.application_id) AS total_applications
FROM Fields f
LEFT JOIN Pesticide_Applications p
    ON f.field_id = p.field_id
GROUP BY f.field_id, f.field_name
HAVING COUNT(p.application_id) > (
    SELECT AVG(application_count)
    FROM (
        SELECT COUNT(p2.application_id) AS application_count
        FROM Fields f2
        LEFT JOIN Pesticide_Applications p2
            ON f2.field_id = p2.field_id
        GROUP BY f2.field_id
    ) AS temp
);

select *from vw_nmm;

#15.Find farms whose total livestock count is greater than the average livestock count per farm.
SELECT
    f.farm_id,
    f.farm_name,
    SUM(l.`count`) AS total_livestock
FROM Farms f
JOIN Livestock l
    ON f.farm_id = l.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING SUM(l.`count`) > (
    SELECT AVG(livestock_count)
    FROM (
        SELECT
            f2.farm_id,
            COALESCE(SUM(l2.`count`), 0) AS livestock_count
        FROM Farms f2
        LEFT JOIN Livestock l2
            ON f2.farm_id = l2.farm_id
        GROUP BY f2.farm_id
    ) AS temp
);

#cte
with cteSUB as
(SELECT
    f.farm_id,
    f.farm_name,
    SUM(l.`count`) AS total_livestock
FROM Farms f
JOIN Livestock l
    ON f.farm_id = l.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING SUM(l.`count`) > (
    SELECT AVG(livestock_count)
    FROM (
        SELECT
            f2.farm_id,
            COALESCE(SUM(l2.`count`), 0) AS livestock_count
        FROM Farms f2
        LEFT JOIN Livestock l2
            ON f2.farm_id = l2.farm_id
        GROUP BY f2.farm_id
    ) AS temp
)) select *from cteSUB;

# sp
delimiter //
create procedure pr_name()
begin
SELECT
    f.farm_id,
    f.farm_name,
    SUM(l.`count`) AS total_livestock
FROM Farms f
JOIN Livestock l
    ON f.farm_id = l.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING SUM(l.`count`) > (
    SELECT AVG(livestock_count)
    FROM (
        SELECT
            f2.farm_id,
            COALESCE(SUM(l2.`count`), 0) AS livestock_count
        FROM Farms f2
        LEFT JOIN Livestock l2
            ON f2.farm_id = l2.farm_id
        GROUP BY f2.farm_id
    ) AS temp
);
end //
delimiter ;

call pr_name();

#view
create view vwnamee as
SELECT
    f.farm_id,
    f.farm_name,
    SUM(l.`count`) AS total_livestock
FROM Farms f
JOIN Livestock l
    ON f.farm_id = l.farm_id
GROUP BY f.farm_id, f.farm_name
HAVING SUM(l.`count`) > (
    SELECT AVG(livestock_count)
    FROM (
        SELECT
            f2.farm_id,
            COALESCE(SUM(l2.`count`), 0) AS livestock_count
        FROM Farms f2
        LEFT JOIN Livestock l2
            ON f2.farm_id = l2.farm_id
        GROUP BY f2.farm_id
    ) AS temp
);

select *from vwnamee;

#16.Find farms located in a specific location
SELECT *
FROM Farms
WHERE farm_id IN (
    SELECT farm_id
    FROM Farms
    WHERE location = 'California'
);

#view
create view calfor as
SELECT *
FROM Farms
WHERE farm_id IN (
    SELECT farm_id
    FROM Farms
    WHERE location = 'California'
);

select *from calfor;

#sp
delimiter //
create procedure calfor_pr()
begin
SELECT *
FROM Farms
WHERE farm_id IN (
    SELECT farm_id
    FROM Farms
    WHERE location = 'California'
);
end //
delimiter ;

call calfor_pr();

#17.Find crops with a predicted price greater than the average predicted price

SELECT
    crop_id,
    crop_name,
    predicted_price_per_ton
FROM Crops
WHERE predicted_price_per_ton > (
    SELECT AVG(predicted_price_per_ton)
    FROM Crops
);

#cte
with avg_crops as
(SELECT
    crop_id,
    crop_name,
    predicted_price_per_ton
FROM Crops
WHERE predicted_price_per_ton > (
    SELECT AVG(predicted_price_per_ton)
    FROM Crops
))select *from avg_crops;

#view
create view vw_avg as
SELECT
    crop_id,
    crop_name,
    predicted_price_per_ton
FROM Crops
WHERE predicted_price_per_ton > (
    SELECT AVG(predicted_price_per_ton)
    FROM Crops
);

select *from vw_avg;

#sp
delimiter //
create procedure pr_avg()
begin
SELECT
    crop_id,
    crop_name,
    predicted_price_per_ton
FROM Crops
WHERE predicted_price_per_ton > (
    SELECT AVG(predicted_price_per_ton)
    FROM Crops
);
end //
delimiter ;

#18.Rank farms based on total harvest yield
WITH farm_yield AS (
    SELECT
        f.farm_id,
        f.farm_name,
        SUM(h.yield_tons) AS total_yield
    FROM Farms f
    JOIN Fields fi
        ON f.farm_id = fi.farm_id
    JOIN Crop_Plantings cp
        ON fi.field_id = cp.field_id
    JOIN Harvests h
        ON cp.planting_id = h.planting_id
    GROUP BY f.farm_id, f.farm_name
)
SELECT
    farm_name,
    total_yield,
    DENSE_RANK() OVER (
        ORDER BY total_yield DESC
    ) AS farm_rank
FROM farm_yield;

#view
create view vwRank as
WITH farm_yield AS (
    SELECT
        f.farm_id,
        f.farm_name,
        SUM(h.yield_tons) AS total_yield
    FROM Farms f
    JOIN Fields fi
        ON f.farm_id = fi.farm_id
    JOIN Crop_Plantings cp
        ON fi.field_id = cp.field_id
    JOIN Harvests h
        ON cp.planting_id = h.planting_id
    GROUP BY f.farm_id, f.farm_name
)
SELECT
    farm_name,
    total_yield,
    DENSE_RANK() OVER (
        ORDER BY total_yield DESC
    ) AS farm_rank
FROM farm_yield;

select *from vwRank;