SELECT * FROM vehicles_share;

/*-----------------------
CEHCKING MISSING VALUES
------------------------*/

SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(state) AS state_nulls,
    COUNT(*) - COUNT(electric_ev) AS electric_ev_nulls,
    COUNT(*) - COUNT(plug_in_hybrid_electric_phev) AS plug_in_hybrid_electric_phev_nulls,
    COUNT(*) - COUNT(hybrid_electric_hev) AS hybrid_electric_hev_nulls,
    COUNT(*) - COUNT(biodiesel) AS biodiesel_nulls,
    COUNT(*) - COUNT(ethanol_flex_e85) AS ethanol_flex_e85_nulls,
    COUNT(*) - COUNT(compressed_natural_gas_cng) AS compressed_natural_gas_cng_nulls,
    COUNT(*) - COUNT(propane) AS propane_nulls,
    COUNT(*) - COUNT(hydrogen) AS hydrogen_nulls,
    COUNT(*) - COUNT(methanol) AS methanol_nulls,
    COUNT(*) - COUNT(gasoline) AS gasoline_nulls,
    COUNT(*) - COUNT(diesel) AS diesel_nulls,
    COUNT(*) - COUNT(unknown_fuel) AS unknown_fuel_nulls
FROM vehicles_share;


/*---------------------------------------
CALCULATING TOTAL VEHICLES IN EACH STATE
-----------------------------------------*/

CREATE VIEW "vehicles_total_share" AS 
(SELECT *,
    COALESCE(electric_ev, 0) +
    COALESCE(plug_in_hybrid_electric_phev, 0) +
    COALESCE(hybrid_electric_hev, 0) +
    COALESCE(biodiesel, 0) +
    COALESCE(ethanol_flex_e85, 0) +
    COALESCE(compressed_natural_gas_cng, 0) +
    COALESCE(propane, 0) +
    COALESCE(hydrogen, 0) +
    COALESCE(methanol, 0) +
    COALESCE(gasoline, 0) +
    COALESCE(diesel, 0) +
    COALESCE(unknown_fuel, 0) AS total_vehicles
FROM vehicles_share
ORDER BY total_vehicles DESC)


/*---------------------------------------------------------------------------------
Calculate the percentage of EVs, PHEVs, HEVs, and Gasoline vehicles for each state.
-----------------------------------------------------------------------------------*/

SELECT state,
       CONCAT(ROUND((electric_ev * 100.0) / total_vehicles, 2), '%') AS ev_share,
	   CONCAT(ROUND((plug_in_hybrid_electric_phev * 100.0) / total_vehicles, 2), '%') AS phev_share,
	   CONCAT(ROUND((hybrid_electric_hev * 100.0) / total_vehicles, 2), '%') AS hev_share,
	   CONCAT(ROUND((gasoline * 100.0) / total_vehicles, 2), '%') AS gasoline_share
FROM vehicles_total_share
ORDER BY state;      


/*----------------------------------------------------------
Identify the top 5 states with the highest EV adoption rate
------------------------------------------------------------*/

SELECT state,
       CONCAT(ROUND((electric_ev * 100.0) / total_vehicles, 2), '%') AS ev_adoption_rate
FROM vehicles_total_share
ORDER BY 2 DESC
LIMIT 5;


/*------------------------------------------------------
Compare EV adoption in California vs. other large state
--------------------------------------------------------*/

SELECT state,
       CONCAT(ROUND((electric_ev * 100.0) / total_vehicles, 2), '%') AS ev_adoption_rate
FROM vehicles_total_share
WHERE state in ('California', 'Texas', 'Florida', 'New York', 'Alaska', 'Montana')
ORDER BY 2 DESC


/*--------------------
TRANSPOSING THE TABLE
----------------------*/

CREATE VIEW "vehicles" AS 
(SELECT state, 'electric_ev' AS "fuel_type", electric_ev AS "registered_vehicles" FROM vehicles_total_share
UNION ALL
SELECT state, 'plug_in_hybrid_ev' AS "fuel_type", plug_in_hybrid_electric_phev FROM vehicles_total_share
UNION ALL
SELECT state, 'hybrid_electric_ev' AS "fuel_type", hybrid_electric_hev FROM vehicles_total_share
UNION ALL
SELECT state, 'biodiesel' AS "fuel_type", biodiesel FROM vehicles_total_share
UNION ALL
SELECT state, 'ethanol_flex_e85' AS "fuel_type", ethanol_flex_e85 FROM vehicles_total_share
UNION ALL
SELECT state, 'compressed_natural_gas_cng' AS "fuel_type", compressed_natural_gas_cng FROM vehicles_total_share
UNION ALL
SELECT state, 'propane' AS "fuel_type", propane FROM vehicles_total_share
UNION ALL
SELECT state, 'hydrogen' AS "fuel_type", hydrogen FROM vehicles_total_share
UNION ALL
SELECT state, 'methanol' AS "fuel_type", methanol FROM vehicles_total_share
UNION ALL
SELECT state, 'gasoline' AS "fuel_type", gasoline FROM vehicles_total_share
UNION ALL
SELECT state, 'diesel' AS "fuel_type", diesel FROM vehicles_total_share
UNION ALL
SELECT state, 'unknown_fuel' AS "fuel_type", unknown_fuel FROM vehicles_total_share
UNION ALL
SELECT state, 'all_fuels' AS "fuel_type", total_vehicles FROM vehicles_total_share)


/*---------------
CALCULATING KPIs
-----------------*/

WITH KPIs AS
(SELECT 'states' AS measure_name, COUNT(DISTINCT state) AS measure_value FROM vehicles
UNION ALL
SELECT 'registered_vehicles', SUM(registered_vehicles) FROM vehicles WHERE fuel_type = 'all_fuels'
UNION ALL
SELECT 'fuel_types', COUNT(DISTINCT fuel_type) FROM vehicles WHERE fuel_type <> 'all_fuel'
UNION ALL
SELECT 'registered_ev', SUM(registered_vehicles) FROM vehicles WHERE fuel_type = 'electric_ev'
UNION ALL
SELECT 'ev_share(%)', ROUND((SUM(registered_vehicles) * 100.0)/(SELECT SUM(registered_vehicles) FROM vehicles WHERE fuel_type = 'all_fuels'), 2) FROM vehicles WHERE fuel_type = 'electric_ev')

SELECT * FROM KPIs;