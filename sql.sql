CREATE OR REPLACE DATABASE CRYPTO_DB;
USE DATABASE CRYPTO_DB;

CREATE OR REPLACE SCHEMA CRYPTO_SCHEMA;
USE SCHEMA CRYPTO_SCHEMA;

=============================================================================

-- Creating Raw Table
CREATE OR REPLACE TABLE RAW_CRYPTO
(
    LOAD_TS TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
    RAW_DATA VARIANT
);


-- verify 
DESC TABLE RAW_CRYPTO;

SELECT COUNT(*) FROM RAW_CRYPTO;
==========================================================================

-- Run python crypto_api.py
-- Data Loaded Successfully

=================================================================================================

--- Verifying in Snowflake 

SELECT * FROM RAW_CRYPTO;


SELECT RAW_DATA FROM RAW_CRYPTO
LIMIT 1;

~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- Inspecting JSON 
------ >>>>  1 identifying columns

SELECT
    VALUE
FROM RAW_CRYPTO,
LATERAL FLATTEN(INPUT => RAW_DATA)
LIMIT 1;


------- >>>> 2 identifying datatype
SELECT
    TYPEOF(VALUE:id) AS ID_TYPE,
    TYPEOF(VALUE:name) AS NAME_TYPE,
    TYPEOF(VALUE:current_price) AS PRICE_TYPE
FROM RAW_CRYPTO,
LATERAL FLATTEN(INPUT => RAW_DATA)
LIMIT 1;

-------- >>>>  3 identifying keys

SELECT
    OBJECT_KEYS(VALUE)
FROM RAW_CRYPTO,
LATERAL FLATTEN(INPUT => RAW_DATA)
LIMIT 1;
============================================================================

--- Curated Table Design 
CREATE OR REPLACE TABLE CRYPTO_CURATED
(
    LOAD_TS TIMESTAMP,
    COIN_ID STRING,
    SYMBOL STRING,
    COIN_NAME STRING,
    CURRENT_PRICE FLOAT,
    MARKET_CAP NUMBER,
    MARKET_CAP_RANK NUMBER,
    TOTAL_VOLUME NUMBER,
    PRICE_CHANGE_24H FLOAT,
    PRICE_CHANGE_PCT_24H FLOAT,
    LAST_UPDATED TIMESTAMP
);


=====================================================================
-- selecting test  --> Verify data --> insert
SELECT
    LOAD_TS,
    VALUE:id::STRING,
    VALUE:symbol::STRING,
    VALUE:name::STRING,
    VALUE:current_price::FLOAT,
    VALUE:market_cap::NUMBER,
    VALUE:market_cap_rank::NUMBER,
    VALUE:total_volume::NUMBER,
    VALUE:price_change_24h::FLOAT,
    VALUE:price_change_percentage_24h::FLOAT,
    VALUE:last_updated::TIMESTAMP
FROM RAW_CRYPTO,
LATERAL FLATTEN(INPUT => RAW_DATA)
LIMIT 20;


======================================================================================

-- Inserting 
INSERT INTO CRYPTO_CURATED
SELECT
    LOAD_TS,
    VALUE:id::STRING,
    VALUE:symbol::STRING,
    VALUE:name::STRING,
    VALUE:current_price::FLOAT,
    VALUE:market_cap::NUMBER,
    VALUE:market_cap_rank::NUMBER,
    VALUE:total_volume::NUMBER,
    VALUE:price_change_24h::FLOAT,
    VALUE:price_change_percentage_24h::FLOAT,
    VALUE:last_updated::TIMESTAMP
FROM RAW_CRYPTO,
LATERAL FLATTEN(INPUT => RAW_DATA);


--------------------------------------
--- Verifying the Curated Table
SELECT COUNT(*) FROM CRYPTO_CURATED;

--------------------------------------
SELECT * FROM CRYPTO_CURATED
LIMIT 20;

==========================================================================================

--- Creating Stream

CREATE OR REPLACE STREAM CRYPTO_STREAM
ON TABLE RAW_CRYPTO;


SHOW STREAMS;   -- Verifying Stream


SELECT * FROM CRYPTO_STREAM;


~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

--- Stream Columns
SELECT
    METADATA$ACTION,
    METADATA$ISUPDATE,
    LOAD_TS
FROM CRYPTO_STREAM;


~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

--- Create History Table 
CREATE OR REPLACE TABLE CRYPTO_HISTORY
(
    ACTION STRING,
    LOAD_TS TIMESTAMP,
    RAW_DATA VARIANT
);


~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--- Load Stream Data 
INSERT INTO CRYPTO_HISTORY
SELECT
    METADATA$ACTION,
    LOAD_TS,
    RAW_DATA
FROM CRYPTO_STREAM;

~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
-- Verifying 
SELECT * FROM CRYPTO_HISTORY;


--- Count 
SELECT COUNT(*) FROM CRYPTO_HISTORY;
================================================================================

-- Warehouse Resume 
ALTER WAREHOUSE COMPUTE_WH RESUME;
 

-- Creating Task 

CREATE OR REPLACE TASK CRYPTO_TASK
WAREHOUSE = COMPUTE_WH
SCHEDULE = '5 MINUTE'
WHEN SYSTEM$STREAM_HAS_DATA('CRYPTO_STREAM')
AS
INSERT INTO CRYPTO_HISTORY
SELECT
    METADATA$ACTION,
    LOAD_TS,
    RAW_DATA
FROM CRYPTO_STREAM;


---- Start Taskkk
ALTER TASK CRYPTO_TASK RESUME;

--- verify Task 
SHOW TASKS;

-- Run python scripts 
python crypto_api.py

--- wait 5 minutes then check
-- run this -- incerease
SELECT COUNT(*) FROM CRYPTO_HISTORY;

===============================================================================

--- Python Script RUN in VS Code for Fresh Snapshot 
python crypto_api.py


===========================================================================

-- Curated stream
CREATE OR REPLACE STREAM CRYPTO_CURATED_STREAM
ON TABLE RAW_CRYPTO;


--- Create curated task 
CREATE OR REPLACE TASK CRYPTO_CURATED_TASK
WAREHOUSE = COMPUTE_WH
WHEN SYSTEM$STREAM_HAS_DATA('CRYPTO_CURATED_STREAM')
AS
INSERT INTO CRYPTO_CURATED
SELECT
    LOAD_TS,
    VALUE:id::STRING,
    VALUE:symbol::STRING,
    VALUE:name::STRING,
    VALUE:current_price::FLOAT,
    VALUE:market_cap::NUMBER,
    VALUE:market_cap_rank::NUMBER,
    VALUE:total_volume::NUMBER,
    VALUE:price_change_24h::FLOAT,
    VALUE:price_change_percentage_24h::FLOAT,
    VALUE:last_updated::TIMESTAMP
FROM CRYPTO_CURATED_STREAM,
LATERAL FLATTEN(INPUT => RAW_DATA);


-- Start the task 
ALTER TASK CRYPTO_CURATED_TASK RESUME;

-- Run python scripts 
python crypto_api.py

--- wait 2 minutes
-- then run this 
SELECT COUNT(*)
FROM CRYPTO_CURATED;


=========================================================

--- Top 10 Coins
SELECT
COIN_NAME,
CURRENT_PRICE,
MARKET_CAP_RANK
FROM CRYPTO_CURATED
ORDER BY MARKET_CAP_RANK
LIMIT 10;


~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--- Highets Volume 
SELECT
COIN_NAME,
TOTAL_VOLUME
FROM CRYPTO_CURATED
ORDER BY TOTAL_VOLUME DESC
LIMIT 10;

~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

-- Latest Bitcoin price  
SELECT *
FROM CRYPTO_CURATED
WHERE COIN_NAME='Bitcoin'
ORDER BY LOAD_TS DESC
LIMIT 1;









====================================================================================================================================================================================================================================================================================================================================================================
-- Suspending Tasks

ALTER TASK CRYPTO_TASK SUSPEND;

ALTER TASK CRYPTO_CURATED_TASK SUSPEND;


--- after Check 
SHOW TASKS;

Show streams;
~~~~~~~~~~~~~~~~~~~~~~~~~

-- Warehouse Suspend 
ALTER WAREHOUSE COMPUTE_WH SUSPEND;

--- checking 
SHOW WAREHOUSES;

~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

-- Streams Suspend 


===============================================================================

---- If i want to run the project

ALTER WAREHOUSE COMPUTE_WH RESUME;

ALTER TASK CRYPTO_TASK RESUME;

ALTER TASK CRYPTO_CURATED_TASK RESUME;


