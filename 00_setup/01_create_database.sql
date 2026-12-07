/*==============================================================================
  Script   : 01_create_database.sql
  Author   : Onkar Naik
  Project  : ECom_Enterprise_DW (SQL Server / SSMS)
  Purpose  : Safe database initialization demonstrating Regular vs. Idempotent
             approaches (sys.databases catalog view & DB_ID built-in function).
  Usage    : Method 3 is active for production-safe re-runs; Methods 1 & 2 are
             retained as commented architectural reference.
==============================================================================*/

-- Always switch to [master] before executing server/database-level DDL.
-- Prevents context lock issues if your session is already inside the target DB.
USE master;
GO

/*------------------------------------------------------------------------------
  METHOD 1: Regular Creation (Non-Idempotent)
  - Direct syntax; suitable only for one-time local experiments.
  - Fails with Msg 1801 ("Database already exists") on re-execution in CI/CD.
------------------------------------------------------------------------------*/
-- CREATE DATABASE ECom_Enterprise_DW;
-- GO


/*------------------------------------------------------------------------------
  METHOD 2: Idempotent Creation via System Catalog View (sys.databases)
  - Re-runnable and explicit; queries SQL Server's internal metadata view.
  - Uses SELECT 1 (existence check only — avoids reading unused columns).
  - Ideal when extra metadata checks are needed (e.g., state_desc = 'ONLINE').
------------------------------------------------------------------------------*/
/*
IF NOT EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = N'ECom_Enterprise_DW'
)
BEGIN
    CREATE DATABASE ECom_Enterprise_DW;
    PRINT 'Database [ECom_Enterprise_DW] created successfully (via sys.databases).';
END
ELSE
BEGIN
    PRINT 'Database [ECom_Enterprise_DW] already exists. Skipping creation.';
END;
GO
*/


/*------------------------------------------------------------------------------
  METHOD 3: Idempotent Creation via DB_ID() [ACTIVE - RECOMMENDED]
  - Shortest and cleanest built-in existence check in T-SQL.
  - N'...' prefix matches SQL Server's internal NVARCHAR (sysname) datatype.
  - Safe for repeated deployments and automated ETL/release pipelines.
------------------------------------------------------------------------------*/
IF DB_ID(N'ECom_Enterprise_DW') IS NULL
BEGIN
    CREATE DATABASE ECom_Enterprise_DW;
    PRINT 'Database [ECom_Enterprise_DW] created successfully.';
END
ELSE
BEGIN
    PRINT 'Database [ECom_Enterprise_DW] already exists. Skipping creation.';
END;
GO