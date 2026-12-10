/*==============================================================================
  Script   : 01_oltp_tables.sql
  Author   : Onkar Naik
  Project  : ECom_Enterprise_DW (SQL Server / SSMS)
  Phase    : Phase 1 - OLTP Source Layer (Bronze)
  Purpose  : Idempotent creation of 7 normalized (3NF) OLTP tables with explicit
             named constraints (PK, FK, UQ, CK, DF) for predictable deployments.
==============================================================================*/

USE ECom_Enterprise_DW;
GO

/*------------------------------------------------------------------------------
  TABLE 1 of 7: oltp.customers (Parent Table)
  - Stores core customer master data.
  - Note: email, phone, address_line will be masked via DDM/RBAC in Phase 6.
  - Note: address_line, city, membership_tier drive SCD Type 2/3 in Phase 5.
------------------------------------------------------------------------------*/
IF OBJECT_ID(N'oltp.customers', N'U') IS NULL
BEGIN
    CREATE TABLE [oltp].[customers] (
        [customer_id]     INT           IDENTITY(1,1) NOT NULL,
        [first_name]      NVARCHAR(50)  NOT NULL,
        [last_name]       NVARCHAR(50)  NOT NULL,
        [email]           NVARCHAR(100) NOT NULL,
        [phone]           VARCHAR(15)   NOT NULL,
        [address_line]    NVARCHAR(255) NOT NULL,
        [city]            NVARCHAR(50)  NOT NULL,
        [state]           NVARCHAR(50)  NOT NULL,
        [membership_tier] VARCHAR(20)   NOT NULL
            CONSTRAINT [DF_oltp_customers_membership_tier] DEFAULT ('Silver'),
        [created_at]      DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_customers_created_at]      DEFAULT (SYSDATETIME()),
        [updated_at]      DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_customers_updated_at]      DEFAULT (SYSDATETIME()),

        -- Explicit Named Table-Level Constraints
        CONSTRAINT [PK_oltp_customers]
            PRIMARY KEY CLUSTERED ([customer_id] ASC),
        CONSTRAINT [UQ_oltp_customers_email]
            UNIQUE NONCLUSTERED ([email] ASC),
        CONSTRAINT [CK_oltp_customers_membership_tier]
            CHECK ([membership_tier] IN ('Silver', 'Gold', 'Platinum'))
    );

    PRINT 'Table [oltp].[customers] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [oltp].[customers] already exists. Skipping creation.';
END;
GO


/*------------------------------------------------------------------------------
  TABLE 2 of 7: oltp.products (Parent Table)
  - Stores core product catalog master data.
  - Note: unit_price changes will drive SCD Type 2 price history in Phase 5.
------------------------------------------------------------------------------*/
IF OBJECT_ID(N'oltp.products', N'U') IS NULL
BEGIN
    CREATE TABLE [oltp].[products] (
        [product_id]   INT           IDENTITY(1,1) NOT NULL,
        [product_name] NVARCHAR(150) NOT NULL,
        [category]     NVARCHAR(50)  NOT NULL,
        [sub_category] NVARCHAR(50)  NOT NULL,
        [unit_price]   DECIMAL(10,2) NOT NULL,
        [is_active]    BIT           NOT NULL
            CONSTRAINT [DF_oltp_products_is_active]  DEFAULT (1),
        [created_at]   DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_products_created_at] DEFAULT (SYSDATETIME()),
        [updated_at]   DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_products_updated_at] DEFAULT (SYSDATETIME()),

        -- Explicit Named Table-Level Constraints
        CONSTRAINT [PK_oltp_products]
            PRIMARY KEY CLUSTERED ([product_id] ASC),
        CONSTRAINT [CK_oltp_products_unit_price]
            CHECK ([unit_price] > 0)
    );

    PRINT 'Table [oltp].[products] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [oltp].[products] already exists. Skipping creation.';
END;
GO


/*------------------------------------------------------------------------------
  TABLE 3 of 7: oltp.warehouses (Parent Table)
  - Stores fulfillment center, dark store, and regional hub master data.
------------------------------------------------------------------------------*/
IF OBJECT_ID(N'oltp.warehouses', N'U') IS NULL
BEGIN
    CREATE TABLE [oltp].[warehouses] (
        [warehouse_id]   INT           IDENTITY(1,1) NOT NULL,
        [warehouse_name] NVARCHAR(100) NOT NULL,
        [warehouse_type] VARCHAR(30)   NOT NULL,
        [city]           NVARCHAR(50)  NOT NULL,
        [state]          NVARCHAR(50)  NOT NULL,
        [is_active]      BIT           NOT NULL
            CONSTRAINT [DF_oltp_warehouses_is_active]  DEFAULT (1),
        [created_at]     DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_warehouses_created_at] DEFAULT (SYSDATETIME()),
        [updated_at]     DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_warehouses_updated_at] DEFAULT (SYSDATETIME()),

        -- Explicit Named Table-Level Constraints
        CONSTRAINT [PK_oltp_warehouses]
            PRIMARY KEY CLUSTERED ([warehouse_id] ASC),
        CONSTRAINT [CK_oltp_warehouses_warehouse_type]
            CHECK ([warehouse_type] IN ('Fulfillment Center', 'Dark Store', 'Regional Hub'))
    );

    PRINT 'Table [oltp].[warehouses] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [oltp].[warehouses] already exists. Skipping creation.';
END;
GO



/*------------------------------------------------------------------------------
  TABLE 4 of 7: oltp.orders (Child Table -> oltp.customers)
  - Stores customer order headers, lifecycle status, and order totals.
  - Note: order_status updates will trigger CDC logs in Phase 2.
------------------------------------------------------------------------------*/
IF OBJECT_ID(N'oltp.orders', N'U') IS NULL
BEGIN
    CREATE TABLE [oltp].[orders] (
        [order_id]      INT           IDENTITY(1,1) NOT NULL,
        [customer_id]   INT           NOT NULL,
        [order_date]    DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_orders_order_date]   DEFAULT (SYSDATETIME()),
        [order_status]  VARCHAR(20)   NOT NULL
            CONSTRAINT [DF_oltp_orders_order_status] DEFAULT ('Placed'),
        [shipping_city] NVARCHAR(50)  NOT NULL,
        [total_amount]  DECIMAL(12,2) NOT NULL,
        [updated_at]    DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_orders_updated_at]   DEFAULT (SYSDATETIME()),

        -- Explicit Named Table-Level Constraints
        CONSTRAINT [PK_oltp_orders]
            PRIMARY KEY CLUSTERED ([order_id] ASC),
        CONSTRAINT [FK_oltp_orders_customers]
            FOREIGN KEY ([customer_id]) REFERENCES [oltp].[customers] ([customer_id]),
        CONSTRAINT [CK_oltp_orders_order_status]
            CHECK ([order_status] IN ('Placed', 'Shipped', 'Delivered', 'Cancelled', 'Returned')),
        CONSTRAINT [CK_oltp_orders_total_amount]
            CHECK ([total_amount] >= 0)
    );

    PRINT 'Table [oltp].[orders] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [oltp].[orders] already exists. Skipping creation.';
END;
GO

/*------------------------------------------------------------------------------
  TABLE 5 of 7: oltp.order_items (Child Table -> oltp.orders, oltp.products)
  - Stores line-item grain for every order (primary source for dw.fact_sales).
  - Note: unit_price captures historical price at purchase time.
------------------------------------------------------------------------------*/
IF OBJECT_ID(N'oltp.order_items', N'U') IS NULL
BEGIN
    CREATE TABLE [oltp].[order_items] (
        [order_item_id]   INT           IDENTITY(1,1) NOT NULL,
        [order_id]        INT           NOT NULL,
        [product_id]      INT           NOT NULL,
        [quantity]        INT           NOT NULL,
        [unit_price]      DECIMAL(10,2) NOT NULL,
        [discount_amount] DECIMAL(10,2) NOT NULL
            CONSTRAINT [DF_oltp_order_items_discount_amount] DEFAULT (0.00),

        -- Explicit Named Table-Level Constraints
        CONSTRAINT [PK_oltp_order_items]
            PRIMARY KEY CLUSTERED ([order_item_id] ASC),
        CONSTRAINT [FK_oltp_order_items_orders]
            FOREIGN KEY ([order_id]) REFERENCES [oltp].[orders] ([order_id]),
        CONSTRAINT [FK_oltp_order_items_products]
            FOREIGN KEY ([product_id]) REFERENCES [oltp].[products] ([product_id]),
        CONSTRAINT [CK_oltp_order_items_quantity]
            CHECK ([quantity] > 0),
        CONSTRAINT [CK_oltp_order_items_unit_price]
            CHECK ([unit_price] > 0),
        CONSTRAINT [CK_oltp_order_items_discount_amount]
            CHECK ([discount_amount] >= 0)
    );

    PRINT 'Table [oltp].[order_items] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [oltp].[order_items] already exists. Skipping creation.';
END;
GO

/*------------------------------------------------------------------------------
  TABLE 6 of 7: oltp.payments (Child Table -> oltp.orders)
  - Stores payment transactions, payment gateway modes, and settlement status.
------------------------------------------------------------------------------*/
IF OBJECT_ID(N'oltp.payments', N'U') IS NULL
BEGIN
    CREATE TABLE [oltp].[payments] (
        [payment_id]     INT           IDENTITY(1,1) NOT NULL,
        [order_id]       INT           NOT NULL,
        [payment_mode]   VARCHAR(20)   NOT NULL,
        [payment_status] VARCHAR(20)   NOT NULL
            CONSTRAINT [DF_oltp_payments_payment_status] DEFAULT ('Pending'),
        [paid_amount]    DECIMAL(12,2) NOT NULL,
        [payment_date]   DATETIME2(0)  NOT NULL
            CONSTRAINT [DF_oltp_payments_payment_date]   DEFAULT (SYSDATETIME()),

        -- Explicit Named Table-Level Constraints
        CONSTRAINT [PK_oltp_payments]
            PRIMARY KEY CLUSTERED ([payment_id] ASC),
        CONSTRAINT [FK_oltp_payments_orders]
            FOREIGN KEY ([order_id]) REFERENCES [oltp].[orders] ([order_id]),
        CONSTRAINT [CK_oltp_payments_payment_mode]
            CHECK ([payment_mode] IN ('UPI', 'Card', 'NetBanking', 'COD')),
        CONSTRAINT [CK_oltp_payments_payment_status]
            CHECK ([payment_status] IN ('Pending', 'Success', 'Failed', 'Refunded')),
        CONSTRAINT [CK_oltp_payments_paid_amount]
            CHECK ([paid_amount] >= 0)
    );

    PRINT 'Table [oltp].[payments] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [oltp].[payments] already exists. Skipping creation.';
END;
GO

/*------------------------------------------------------------------------------
  TABLE 7 of 7: oltp.inventory (Child Table -> oltp.products, oltp.warehouses)
  - Tracks current stock per product per warehouse.
  - Note: Composite UNIQUE prevents duplicate (product_id, warehouse_id) pairs.
------------------------------------------------------------------------------*/
IF OBJECT_ID(N'oltp.inventory', N'U') IS NULL
BEGIN
    CREATE TABLE [oltp].[inventory] (
        [inventory_id]   INT          IDENTITY(1,1) NOT NULL,
        [product_id]     INT          NOT NULL,
        [warehouse_id]   INT          NOT NULL,
        [stock_quantity] INT          NOT NULL
            CONSTRAINT [DF_oltp_inventory_stock_quantity] DEFAULT (0),
        [reorder_level]  INT          NOT NULL
            CONSTRAINT [DF_oltp_inventory_reorder_level]  DEFAULT (10),
        [last_updated]   DATETIME2(0) NOT NULL
            CONSTRAINT [DF_oltp_inventory_last_updated]   DEFAULT (SYSDATETIME()),

        -- Explicit Named Table-Level Constraints
        CONSTRAINT [PK_oltp_inventory]
            PRIMARY KEY CLUSTERED ([inventory_id] ASC),
        CONSTRAINT [FK_oltp_inventory_products]
            FOREIGN KEY ([product_id]) REFERENCES [oltp].[products] ([product_id]),
        CONSTRAINT [FK_oltp_inventory_warehouses]
            FOREIGN KEY ([warehouse_id]) REFERENCES [oltp].[warehouses] ([warehouse_id]),
        CONSTRAINT [UQ_oltp_inventory_product_warehouse]
            UNIQUE NONCLUSTERED ([product_id] ASC, [warehouse_id] ASC),
        CONSTRAINT [CK_oltp_inventory_stock_quantity]
            CHECK ([stock_quantity] >= 0),
        CONSTRAINT [CK_oltp_inventory_reorder_level]
            CHECK ([reorder_level] >= 0)
    );

    PRINT 'Table [oltp].[inventory] created successfully.';
END
ELSE
BEGIN
    PRINT 'Table [oltp].[inventory] already exists. Skipping creation.';
END;
GO