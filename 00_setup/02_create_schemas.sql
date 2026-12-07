/*==============================================================================
  Script   : 02_create_schemas.sql
  Author   : Onkar Naik
  Project  : ECom_Enterprise_DW (SQL Server / SSMS)
  Purpose  : Idempotent creation of the 6-layer DW schema architecture aligned
             with Medallion standards (Bronze -> Silver -> Gold -> Governance).
  Usage    : Method 3 is active for production-safe re-runs; Methods 1 & 2 are
             retained as commented architectural reference.
==============================================================================*/

-- Switch context to target Data Warehouse database
USE ECom_Enterprise_DW;
GO

/*------------------------------------------------------------------------------
  METHOD 1: Regular Creation (Non-Idempotent)
  - Fails with Msg 2714 ("There is already an object named...") on re-runs.
  - Note: Separate GO is mandatory after each statement because CREATE SCHEMA
    must be the only/first statement in a query batch.
------------------------------------------------------------------------------*/
-- CREATE SCHEMA oltp;
-- GO
-- CREATE SCHEMA cdc;
-- GO


/*------------------------------------------------------------------------------
  METHOD 2: Idempotent Creation via System Catalog View (sys.schemas)
  - Queries SQL Server's internal metadata view using SELECT 1 existence check.
  - EXEC() is mandatory here because IF precedes CREATE SCHEMA in the batch.
------------------------------------------------------------------------------*/
/*
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = N'oltp'
)
BEGIN
    EXEC(N'CREATE SCHEMA [oltp];');
    PRINT 'Schema [oltp] created successfully (via sys.schemas).';
END
ELSE
BEGIN
    PRINT 'Schema [oltp] already exists. Skipping creation.';
END;
GO
*/


/*------------------------------------------------------------------------------
  METHOD 3: Idempotent Creation via SCHEMA_ID() [ACTIVE - RECOMMENDED]
  - Shortest built-in existence check in T-SQL; safe for CI/CD re-deployments.
  - Architecture Mapping:
      Bronze     : oltp (3NF source), cdc (trigger change logs)
      Silver     : stg  (staging transformations + DQ quarantine)
      Gold       : dw   (Star Schema facts/dims), analytics (views & KPIs)
      Governance : audit (ETL batch/error logs & watermarks)
------------------------------------------------------------------------------*/

-- 1. OLTP Source Layer (Bronze)
IF SCHEMA_ID(N'oltp') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [oltp];');
    PRINT 'Schema [oltp] created successfully.';
END
ELSE
BEGIN
    PRINT 'Schema [oltp] already exists. Skipping creation.';
END;
GO

-- 2. Change Data Capture Layer (Bronze)
IF SCHEMA_ID(N'cdc') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [cdc];');
    PRINT 'Schema [cdc] created successfully.';
END
ELSE
BEGIN
    PRINT 'Schema [cdc] already exists. Skipping creation.';
END;
GO

-- 3. Staging & Quarantine Layer (Silver)
IF SCHEMA_ID(N'stg') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [stg];');
    PRINT 'Schema [stg] created successfully.';
END
ELSE
BEGIN
    PRINT 'Schema [stg] already exists. Skipping creation.';
END;
GO

-- 4. Star Schema Data Warehouse Layer (Gold)
IF SCHEMA_ID(N'dw') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [dw];');
    PRINT 'Schema [dw] created successfully.';
END
ELSE
BEGIN
    PRINT 'Schema [dw] already exists. Skipping creation.';
END;
GO

-- 5. Analytics, Reporting & Consumption Layer (Gold)
IF SCHEMA_ID(N'analytics') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [analytics];');
    PRINT 'Schema [analytics] created successfully.';
END
ELSE
BEGIN
    PRINT 'Schema [analytics] already exists. Skipping creation.';
END;
GO

-- 6. ETL Governance, Logging & Watermark Layer
IF SCHEMA_ID(N'audit') IS NULL
BEGIN
    EXEC(N'CREATE SCHEMA [audit];');
    PRINT 'Schema [audit] created successfully.';
END
ELSE
BEGIN
    PRINT 'Schema [audit] already exists. Skipping creation.';
END;
GO

-- Optional Verification: List all custom schemas created
-- SELECT name AS schema_name, schema_id
-- FROM sys.schemas
-- WHERE name IN (N'oltp', N'cdc', N'stg', N'dw', N'analytics', N'audit');