/*
    Base de datos: VisionsSAC
    Sistema: Gestion agroexportadora Visions S.A.C. - Canete, Lima, Peru
    Motor: Microsoft SQL Server

    Criterios principales:
    - Llaves primarias IDENTITY.
    - FKs explicitas sin borrado en cascada para proteger informacion historica.
    - Soft delete en entidades principales.
    - Checks para dominios, cantidades, precios, fechas y estados de negocio.
    - Indices para busquedas frecuentes y crecimiento sostenido.
    - Semillas basicas de roles, permisos y estados.

    Nota operacional:
    - Las fechas se guardan en UTC con SYSUTCDATETIME().
    - La aplicacion debe enviar password_hash ya calculado; nunca passwords planos.
*/

IF DB_ID(N'VisionsSAC') IS NULL
BEGIN
    CREATE DATABASE VisionsSAC;
END;
GO

USE VisionsSAC;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
GO

/* ============================================================
   Catalogos base
   ============================================================ */

IF OBJECT_ID(N'dbo.UBIGEO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.UBIGEO
    (
        ubigeo_id INT IDENTITY(1,1) NOT NULL,
        department NVARCHAR(100) NOT NULL,
        province NVARCHAR(100) NOT NULL,
        district NVARCHAR(100) NOT NULL,
        code VARCHAR(6) NOT NULL,
        CONSTRAINT PK_UBIGEO PRIMARY KEY CLUSTERED (ubigeo_id),
        CONSTRAINT UQ_UBIGEO_Code UNIQUE (code),
        CONSTRAINT CK_UBIGEO_Code CHECK (code NOT LIKE '%[^0-9]%' AND LEN(code) = 6)
    );
END;
GO

IF OBJECT_ID(N'dbo.ORDER_STATUS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ORDER_STATUS
    (
        order_status_id INT IDENTITY(1,1) NOT NULL,
        status_code VARCHAR(30) NOT NULL,
        status_name NVARCHAR(80) NOT NULL,
        description NVARCHAR(250) NULL,
        CONSTRAINT PK_ORDER_STATUS PRIMARY KEY CLUSTERED (order_status_id),
        CONSTRAINT UQ_ORDER_STATUS_Code UNIQUE (status_code),
        CONSTRAINT CK_ORDER_STATUS_Code CHECK (status_code = UPPER(status_code) AND status_code NOT LIKE '% %')
    );
END;
GO

IF OBJECT_ID(N'dbo.PAYMENT_STATUS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PAYMENT_STATUS
    (
        payment_status_id INT IDENTITY(1,1) NOT NULL,
        status_code VARCHAR(30) NOT NULL,
        status_name NVARCHAR(80) NOT NULL,
        description NVARCHAR(250) NULL,
        CONSTRAINT PK_PAYMENT_STATUS PRIMARY KEY CLUSTERED (payment_status_id),
        CONSTRAINT UQ_PAYMENT_STATUS_Code UNIQUE (status_code),
        CONSTRAINT CK_PAYMENT_STATUS_Code CHECK (status_code = UPPER(status_code) AND status_code NOT LIKE '% %')
    );
END;
GO

IF OBJECT_ID(N'dbo.PURCHASE_STATUS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PURCHASE_STATUS
    (
        purchase_status_id INT IDENTITY(1,1) NOT NULL,
        status_code VARCHAR(30) NOT NULL,
        status_name NVARCHAR(80) NOT NULL,
        description NVARCHAR(250) NULL,
        CONSTRAINT PK_PURCHASE_STATUS PRIMARY KEY CLUSTERED (purchase_status_id),
        CONSTRAINT UQ_PURCHASE_STATUS_Code UNIQUE (status_code),
        CONSTRAINT CK_PURCHASE_STATUS_Code CHECK (status_code = UPPER(status_code) AND status_code NOT LIKE '% %')
    );
END;
GO

IF OBJECT_ID(N'dbo.REQUEST_STATUS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.REQUEST_STATUS
    (
        request_status_id INT IDENTITY(1,1) NOT NULL,
        status_code VARCHAR(30) NOT NULL,
        status_name NVARCHAR(80) NOT NULL,
        description NVARCHAR(250) NULL,
        CONSTRAINT PK_REQUEST_STATUS PRIMARY KEY CLUSTERED (request_status_id),
        CONSTRAINT UQ_REQUEST_STATUS_Code UNIQUE (status_code),
        CONSTRAINT CK_REQUEST_STATUS_Code CHECK (status_code = UPPER(status_code) AND status_code NOT LIKE '% %')
    );
END;
GO

IF OBJECT_ID(N'dbo.BATCH_STATUS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BATCH_STATUS
    (
        batch_status_id INT IDENTITY(1,1) NOT NULL,
        status_code VARCHAR(30) NOT NULL,
        status_name NVARCHAR(80) NOT NULL,
        description NVARCHAR(250) NULL,
        CONSTRAINT PK_BATCH_STATUS PRIMARY KEY CLUSTERED (batch_status_id),
        CONSTRAINT UQ_BATCH_STATUS_Code UNIQUE (status_code),
        CONSTRAINT CK_BATCH_STATUS_Code CHECK (status_code = UPPER(status_code) AND status_code NOT LIKE '% %')
    );
END;
GO

/* ============================================================
   Seguridad, usuarios y personas
   ============================================================ */

IF OBJECT_ID(N'dbo.ROLES', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ROLES
    (
        role_id INT IDENTITY(1,1) NOT NULL,
        role_name VARCHAR(50) NOT NULL,
        description NVARCHAR(250) NULL,
        is_active BIT NOT NULL CONSTRAINT DF_ROLES_IsActive DEFAULT (1),
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_ROLES_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_ROLES_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_ROLES PRIMARY KEY CLUSTERED (role_id),
        CONSTRAINT UQ_ROLES_RoleName UNIQUE (role_name),
        CONSTRAINT CK_ROLES_RoleName CHECK (role_name = UPPER(role_name) AND role_name NOT LIKE '% %')
    );
END;
GO

IF OBJECT_ID(N'dbo.PERMISSIONS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PERMISSIONS
    (
        permission_id INT IDENTITY(1,1) NOT NULL,
        permission_code VARCHAR(80) NOT NULL,
        permission_name NVARCHAR(120) NOT NULL,
        description NVARCHAR(250) NULL,
        is_active BIT NOT NULL CONSTRAINT DF_PERMISSIONS_IsActive DEFAULT (1),
        CONSTRAINT PK_PERMISSIONS PRIMARY KEY CLUSTERED (permission_id),
        CONSTRAINT UQ_PERMISSIONS_Code UNIQUE (permission_code),
        CONSTRAINT CK_PERMISSIONS_Code CHECK (permission_code = UPPER(permission_code) AND permission_code NOT LIKE '% %')
    );
END;
GO

IF OBJECT_ID(N'dbo.ROLE_PERMISSIONS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ROLE_PERMISSIONS
    (
        role_permission_id INT IDENTITY(1,1) NOT NULL,
        role_id INT NOT NULL,
        permission_id INT NOT NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_ROLE_PERMISSIONS_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_ROLE_PERMISSIONS PRIMARY KEY CLUSTERED (role_permission_id),
        CONSTRAINT UQ_ROLE_PERMISSIONS_RolePermission UNIQUE (role_id, permission_id),
        CONSTRAINT FK_ROLE_PERMISSIONS_Role FOREIGN KEY (role_id) REFERENCES dbo.ROLES(role_id),
        CONSTRAINT FK_ROLE_PERMISSIONS_Permission FOREIGN KEY (permission_id) REFERENCES dbo.PERMISSIONS(permission_id)
    );
END;
GO

IF OBJECT_ID(N'dbo.WORKERS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.WORKERS
    (
        worker_id INT IDENTITY(1,1) NOT NULL,
        document_type VARCHAR(20) NOT NULL,
        document_number VARCHAR(20) NOT NULL,
        first_name NVARCHAR(100) NOT NULL,
        last_name NVARCHAR(100) NOT NULL,
        email NVARCHAR(255) NULL,
        phone VARCHAR(30) NULL,
        position NVARCHAR(100) NULL,
        address NVARCHAR(250) NULL,
        ubigeo_id INT NULL,
        hire_date DATE NOT NULL,
        is_active BIT NOT NULL CONSTRAINT DF_WORKERS_IsActive DEFAULT (1),
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_WORKERS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_WORKERS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_WORKERS PRIMARY KEY CLUSTERED (worker_id),
        CONSTRAINT FK_WORKERS_Ubigeo FOREIGN KEY (ubigeo_id) REFERENCES dbo.UBIGEO(ubigeo_id),
        CONSTRAINT CK_WORKERS_DocumentType CHECK (document_type IN ('DNI','RUC','CE','PASSPORT','OTHER')),
        CONSTRAINT CK_WORKERS_DocumentNumber CHECK (LEN(document_number) BETWEEN 6 AND 20),
        CONSTRAINT CK_WORKERS_Email CHECK (email IS NULL OR email LIKE '%_@_%._%'),
        CONSTRAINT CK_WORKERS_SoftDelete CHECK (deleted_at IS NULL OR is_active = 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.CLIENTS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CLIENTS
    (
        client_id INT IDENTITY(1,1) NOT NULL,
        client_type VARCHAR(20) NOT NULL,
        document_type VARCHAR(20) NOT NULL,
        document_number VARCHAR(20) NOT NULL,
        business_name NVARCHAR(180) NOT NULL,
        contact_name NVARCHAR(150) NULL,
        email NVARCHAR(255) NULL,
        phone VARCHAR(30) NULL,
        address NVARCHAR(250) NULL,
        ubigeo_id INT NULL,
        credit_limit DECIMAL(18,2) NOT NULL CONSTRAINT DF_CLIENTS_CreditLimit DEFAULT (0),
        is_active BIT NOT NULL CONSTRAINT DF_CLIENTS_IsActive DEFAULT (1),
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_CLIENTS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_CLIENTS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_CLIENTS PRIMARY KEY CLUSTERED (client_id),
        CONSTRAINT FK_CLIENTS_Ubigeo FOREIGN KEY (ubigeo_id) REFERENCES dbo.UBIGEO(ubigeo_id),
        CONSTRAINT CK_CLIENTS_ClientType CHECK (client_type IN ('PERSON','COMPANY','PARTNER')),
        CONSTRAINT CK_CLIENTS_DocumentType CHECK (document_type IN ('DNI','RUC','CE','PASSPORT','OTHER')),
        CONSTRAINT CK_CLIENTS_DocumentNumber CHECK (LEN(document_number) BETWEEN 6 AND 20),
        CONSTRAINT CK_CLIENTS_Email CHECK (email IS NULL OR email LIKE '%_@_%._%'),
        CONSTRAINT CK_CLIENTS_CreditLimit CHECK (credit_limit >= 0),
        CONSTRAINT CK_CLIENTS_SoftDelete CHECK (deleted_at IS NULL OR is_active = 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.USERS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.USERS
    (
        user_id INT IDENTITY(1,1) NOT NULL,
        username VARCHAR(80) NOT NULL,
        email NVARCHAR(255) NOT NULL,
        password_hash NVARCHAR(255) NOT NULL,
        user_type VARCHAR(20) NOT NULL,
        worker_id INT NULL,
        client_id INT NULL,
        failed_attempts INT NOT NULL CONSTRAINT DF_USERS_FailedAttempts DEFAULT (0),
        locked_until DATETIME2(3) NULL,
        last_login DATETIME2(3) NULL,
        last_password_change DATETIME2(3) NULL,
        is_active BIT NOT NULL CONSTRAINT DF_USERS_IsActive DEFAULT (1),
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_USERS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_USERS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_USERS PRIMARY KEY CLUSTERED (user_id),
        CONSTRAINT FK_USERS_Worker FOREIGN KEY (worker_id) REFERENCES dbo.WORKERS(worker_id),
        CONSTRAINT FK_USERS_Client FOREIGN KEY (client_id) REFERENCES dbo.CLIENTS(client_id),
        CONSTRAINT CK_USERS_Email CHECK (email LIKE '%_@_%._%'),
        CONSTRAINT CK_USERS_PasswordHash CHECK (LEN(password_hash) >= 60),
        CONSTRAINT CK_USERS_UserType CHECK (user_type IN ('ADMIN','WORKER','CLIENT')),
        CONSTRAINT CK_USERS_FailedAttempts CHECK (failed_attempts >= 0),
        CONSTRAINT CK_USERS_LinkedPerson CHECK
        (
            (user_type = 'CLIENT' AND client_id IS NOT NULL AND worker_id IS NULL)
            OR (user_type = 'WORKER' AND worker_id IS NOT NULL AND client_id IS NULL)
            OR (user_type = 'ADMIN' AND client_id IS NULL)
        ),
        CONSTRAINT CK_USERS_SoftDelete CHECK (deleted_at IS NULL OR is_active = 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.USER_ROLES', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.USER_ROLES
    (
        user_role_id INT IDENTITY(1,1) NOT NULL,
        user_id INT NOT NULL,
        role_id INT NOT NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_USER_ROLES_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_USER_ROLES PRIMARY KEY CLUSTERED (user_role_id),
        CONSTRAINT UQ_USER_ROLES_UserRole UNIQUE (user_id, role_id),
        CONSTRAINT FK_USER_ROLES_User FOREIGN KEY (user_id) REFERENCES dbo.USERS(user_id),
        CONSTRAINT FK_USER_ROLES_Role FOREIGN KEY (role_id) REFERENCES dbo.ROLES(role_id)
    );
END;
GO

IF OBJECT_ID(N'dbo.CLIENT_REQUESTS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CLIENT_REQUESTS
    (
        request_id INT IDENTITY(1,1) NOT NULL,
        client_type VARCHAR(20) NOT NULL,
        document_type VARCHAR(20) NOT NULL,
        document_number VARCHAR(20) NOT NULL,
        business_name NVARCHAR(180) NOT NULL,
        contact_name NVARCHAR(150) NULL,
        email NVARCHAR(255) NOT NULL,
        phone VARCHAR(30) NULL,
        address NVARCHAR(250) NULL,
        ubigeo_id INT NULL,
        message NVARCHAR(1000) NULL,
        request_status_id INT NOT NULL,
        reviewed_by INT NULL,
        reviewed_at DATETIME2(3) NULL,
        rejection_reason NVARCHAR(500) NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_CLIENT_REQUESTS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_CLIENT_REQUESTS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_CLIENT_REQUESTS PRIMARY KEY CLUSTERED (request_id),
        CONSTRAINT FK_CLIENT_REQUESTS_Ubigeo FOREIGN KEY (ubigeo_id) REFERENCES dbo.UBIGEO(ubigeo_id),
        CONSTRAINT FK_CLIENT_REQUESTS_Status FOREIGN KEY (request_status_id) REFERENCES dbo.REQUEST_STATUS(request_status_id),
        CONSTRAINT FK_CLIENT_REQUESTS_ReviewedBy FOREIGN KEY (reviewed_by) REFERENCES dbo.USERS(user_id),
        CONSTRAINT CK_CLIENT_REQUESTS_ClientType CHECK (client_type IN ('PERSON','COMPANY','PARTNER')),
        CONSTRAINT CK_CLIENT_REQUESTS_DocumentType CHECK (document_type IN ('DNI','RUC','CE','PASSPORT','OTHER')),
        CONSTRAINT CK_CLIENT_REQUESTS_DocumentNumber CHECK (LEN(document_number) BETWEEN 6 AND 20),
        CONSTRAINT CK_CLIENT_REQUESTS_Email CHECK (email LIKE '%_@_%._%'),
        CONSTRAINT CK_CLIENT_REQUESTS_Review CHECK
        (
            (reviewed_by IS NULL AND reviewed_at IS NULL)
            OR (reviewed_by IS NOT NULL AND reviewed_at IS NOT NULL)
        )
    );
END;
GO

/* ============================================================
   Productos, proveedores, compras e inventario
   ============================================================ */

IF OBJECT_ID(N'dbo.CATEGORIES', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CATEGORIES
    (
        category_id INT IDENTITY(1,1) NOT NULL,
        category_name NVARCHAR(120) NOT NULL,
        description NVARCHAR(250) NULL,
        is_active BIT NOT NULL CONSTRAINT DF_CATEGORIES_IsActive DEFAULT (1),
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_CATEGORIES_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_CATEGORIES_UpdatedAt DEFAULT SYSUTCDATETIME(),
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_CATEGORIES PRIMARY KEY CLUSTERED (category_id),
        CONSTRAINT CK_CATEGORIES_SoftDelete CHECK (deleted_at IS NULL OR is_active = 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.PRODUCTS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PRODUCTS
    (
        product_id INT IDENTITY(1,1) NOT NULL,
        category_id INT NOT NULL,
        product_code VARCHAR(40) NOT NULL,
        product_name NVARCHAR(150) NOT NULL,
        description NVARCHAR(500) NULL,
        unit_measure VARCHAR(20) NOT NULL CONSTRAINT DF_PRODUCTS_UnitMeasure DEFAULT ('KG'),
        base_price DECIMAL(18,2) NOT NULL,
        min_stock_kg DECIMAL(18,3) NOT NULL CONSTRAINT DF_PRODUCTS_MinStock DEFAULT (0),
        image_url NVARCHAR(500) NULL,
        is_active BIT NOT NULL CONSTRAINT DF_PRODUCTS_IsActive DEFAULT (1),
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_PRODUCTS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_PRODUCTS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_PRODUCTS PRIMARY KEY CLUSTERED (product_id),
        CONSTRAINT UQ_PRODUCTS_ProductCode UNIQUE (product_code),
        CONSTRAINT FK_PRODUCTS_Category FOREIGN KEY (category_id) REFERENCES dbo.CATEGORIES(category_id),
        CONSTRAINT CK_PRODUCTS_ProductCode CHECK (product_code = UPPER(product_code) AND product_code NOT LIKE '% %'),
        CONSTRAINT CK_PRODUCTS_UnitMeasure CHECK (unit_measure IN ('KG','BOX','UNIT')),
        CONSTRAINT CK_PRODUCTS_BasePrice CHECK (base_price >= 0),
        CONSTRAINT CK_PRODUCTS_MinStock CHECK (min_stock_kg >= 0),
        CONSTRAINT CK_PRODUCTS_ImageUrl CHECK (image_url IS NULL OR image_url LIKE 'http%'),
        CONSTRAINT CK_PRODUCTS_SoftDelete CHECK (deleted_at IS NULL OR is_active = 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.PROVIDERS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PROVIDERS
    (
        provider_id INT IDENTITY(1,1) NOT NULL,
        document_type VARCHAR(20) NOT NULL,
        document_number VARCHAR(20) NOT NULL,
        business_name NVARCHAR(180) NOT NULL,
        contact_name NVARCHAR(150) NULL,
        contact_email NVARCHAR(255) NULL,
        phone VARCHAR(30) NULL,
        address NVARCHAR(250) NULL,
        ubigeo_id INT NULL,
        is_active BIT NOT NULL CONSTRAINT DF_PROVIDERS_IsActive DEFAULT (1),
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_PROVIDERS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_PROVIDERS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_PROVIDERS PRIMARY KEY CLUSTERED (provider_id),
        CONSTRAINT FK_PROVIDERS_Ubigeo FOREIGN KEY (ubigeo_id) REFERENCES dbo.UBIGEO(ubigeo_id),
        CONSTRAINT CK_PROVIDERS_DocumentType CHECK (document_type IN ('DNI','RUC','CE','PASSPORT','OTHER')),
        CONSTRAINT CK_PROVIDERS_DocumentNumber CHECK (LEN(document_number) BETWEEN 6 AND 20),
        CONSTRAINT CK_PROVIDERS_Email CHECK (contact_email IS NULL OR contact_email LIKE '%_@_%._%'),
        CONSTRAINT CK_PROVIDERS_SoftDelete CHECK (deleted_at IS NULL OR is_active = 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.PURCHASES', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PURCHASES
    (
        purchase_id INT IDENTITY(1,1) NOT NULL,
        provider_id INT NOT NULL,
        purchase_code VARCHAR(40) NOT NULL,
        purchase_date DATE NOT NULL,
        purchase_status_id INT NOT NULL,
        total_amount DECIMAL(18,2) NOT NULL CONSTRAINT DF_PURCHASES_Total DEFAULT (0),
        created_by INT NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_PURCHASES_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_PURCHASES_UpdatedAt DEFAULT SYSUTCDATETIME(),
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_PURCHASES PRIMARY KEY CLUSTERED (purchase_id),
        CONSTRAINT UQ_PURCHASES_Code UNIQUE (purchase_code),
        CONSTRAINT FK_PURCHASES_Provider FOREIGN KEY (provider_id) REFERENCES dbo.PROVIDERS(provider_id),
        CONSTRAINT FK_PURCHASES_Status FOREIGN KEY (purchase_status_id) REFERENCES dbo.PURCHASE_STATUS(purchase_status_id),
        CONSTRAINT FK_PURCHASES_CreatedBy FOREIGN KEY (created_by) REFERENCES dbo.USERS(user_id),
        CONSTRAINT CK_PURCHASES_Code CHECK (purchase_code = UPPER(purchase_code) AND purchase_code NOT LIKE '% %'),
        CONSTRAINT CK_PURCHASES_Total CHECK (total_amount >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.PURCHASE_DETAILS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PURCHASE_DETAILS
    (
        purchase_detail_id INT IDENTITY(1,1) NOT NULL,
        purchase_id INT NOT NULL,
        product_id INT NOT NULL,
        quantity_kg DECIMAL(18,3) NOT NULL,
        unit_price DECIMAL(18,2) NOT NULL,
        subtotal AS CAST(ROUND(quantity_kg * unit_price, 2) AS DECIMAL(18,2)) PERSISTED,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_PURCHASE_DETAILS_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_PURCHASE_DETAILS PRIMARY KEY CLUSTERED (purchase_detail_id),
        CONSTRAINT FK_PURCHASE_DETAILS_Purchase FOREIGN KEY (purchase_id) REFERENCES dbo.PURCHASES(purchase_id),
        CONSTRAINT FK_PURCHASE_DETAILS_Product FOREIGN KEY (product_id) REFERENCES dbo.PRODUCTS(product_id),
        CONSTRAINT CK_PURCHASE_DETAILS_Quantity CHECK (quantity_kg > 0),
        CONSTRAINT CK_PURCHASE_DETAILS_UnitPrice CHECK (unit_price >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.BATCHES', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.BATCHES
    (
        batch_id INT IDENTITY(1,1) NOT NULL,
        product_id INT NOT NULL,
        batch_code VARCHAR(50) NOT NULL,
        production_date DATE NOT NULL,
        expiration_date DATE NULL,
        initial_quantity_kg DECIMAL(18,3) NOT NULL,
        current_quantity_kg DECIMAL(18,3) NOT NULL,
        batch_status_id INT NOT NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_BATCHES_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_BATCHES_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_BATCHES PRIMARY KEY CLUSTERED (batch_id),
        CONSTRAINT UQ_BATCHES_Code UNIQUE (batch_code),
        CONSTRAINT FK_BATCHES_Product FOREIGN KEY (product_id) REFERENCES dbo.PRODUCTS(product_id),
        CONSTRAINT FK_BATCHES_Status FOREIGN KEY (batch_status_id) REFERENCES dbo.BATCH_STATUS(batch_status_id),
        CONSTRAINT CK_BATCHES_Code CHECK (batch_code = UPPER(batch_code) AND batch_code NOT LIKE '% %'),
        CONSTRAINT CK_BATCHES_Quantities CHECK (initial_quantity_kg > 0 AND current_quantity_kg >= 0 AND current_quantity_kg <= initial_quantity_kg),
        CONSTRAINT CK_BATCHES_Dates CHECK (expiration_date IS NULL OR expiration_date > production_date)
    );
END;
GO

IF OBJECT_ID(N'dbo.CURRENT_INVENTORY', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CURRENT_INVENTORY
    (
        inventory_id INT IDENTITY(1,1) NOT NULL,
        product_id INT NOT NULL,
        total_stock_kg DECIMAL(18,3) NOT NULL CONSTRAINT DF_CURRENT_INVENTORY_Total DEFAULT (0),
        reserved_stock_kg DECIMAL(18,3) NOT NULL CONSTRAINT DF_CURRENT_INVENTORY_Reserved DEFAULT (0),
        available_stock_kg AS CAST(total_stock_kg - reserved_stock_kg AS DECIMAL(18,3)) PERSISTED,
        last_movement_at DATETIME2(3) NULL,
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_CURRENT_INVENTORY_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_CURRENT_INVENTORY PRIMARY KEY CLUSTERED (inventory_id),
        CONSTRAINT UQ_CURRENT_INVENTORY_Product UNIQUE (product_id),
        CONSTRAINT FK_CURRENT_INVENTORY_Product FOREIGN KEY (product_id) REFERENCES dbo.PRODUCTS(product_id),
        CONSTRAINT CK_CURRENT_INVENTORY_Stock CHECK
        (
            total_stock_kg >= 0
            AND reserved_stock_kg >= 0
            AND reserved_stock_kg <= total_stock_kg
        )
    );
END;
GO

IF OBJECT_ID(N'dbo.INVENTORY_MOVEMENTS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.INVENTORY_MOVEMENTS
    (
        movement_id INT IDENTITY(1,1) NOT NULL,
        product_id INT NOT NULL,
        batch_id INT NULL,
        movement_type VARCHAR(20) NOT NULL,
        quantity_kg DECIMAL(18,3) NOT NULL,
        previous_stock_kg DECIMAL(18,3) NOT NULL,
        new_stock_kg DECIMAL(18,3) NOT NULL,
        reference_type VARCHAR(30) NULL,
        reference_id INT NULL,
        reason NVARCHAR(500) NULL,
        created_by INT NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_INVENTORY_MOVEMENTS_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_INVENTORY_MOVEMENTS PRIMARY KEY CLUSTERED (movement_id),
        CONSTRAINT FK_INVENTORY_MOVEMENTS_Product FOREIGN KEY (product_id) REFERENCES dbo.PRODUCTS(product_id),
        CONSTRAINT FK_INVENTORY_MOVEMENTS_Batch FOREIGN KEY (batch_id) REFERENCES dbo.BATCHES(batch_id),
        CONSTRAINT FK_INVENTORY_MOVEMENTS_CreatedBy FOREIGN KEY (created_by) REFERENCES dbo.USERS(user_id),
        CONSTRAINT CK_INVENTORY_MOVEMENTS_Type CHECK (movement_type IN ('IN','OUT','RESERVED','RELEASED','ADJUSTMENT')),
        CONSTRAINT CK_INVENTORY_MOVEMENTS_Quantity CHECK (quantity_kg > 0),
        CONSTRAINT CK_INVENTORY_MOVEMENTS_Stock CHECK (previous_stock_kg >= 0 AND new_stock_kg >= 0),
        CONSTRAINT CK_INVENTORY_MOVEMENTS_Reference CHECK (reference_type IS NULL OR reference_type IN ('PURCHASE','ORDER','ADJUSTMENT','BATCH','MANUAL'))
    );
END;
GO

/* ============================================================
   Pedidos, pagos y seguimiento
   ============================================================ */

IF OBJECT_ID(N'dbo.ORDERS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ORDERS
    (
        order_id INT IDENTITY(1,1) NOT NULL,
        client_id INT NOT NULL,
        order_code VARCHAR(40) NOT NULL,
        order_date DATE NOT NULL,
        required_delivery_date DATE NULL,
        order_status_id INT NOT NULL,
        payment_status_id INT NOT NULL,
        incoterm VARCHAR(10) NULL,
        shipping_address NVARCHAR(300) NULL,
        notes NVARCHAR(1000) NULL,
        total_amount DECIMAL(18,2) NOT NULL CONSTRAINT DF_ORDERS_Total DEFAULT (0),
        created_by INT NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_ORDERS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_ORDERS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        cancelled_at DATETIME2(3) NULL,
        deleted_at DATETIME2(3) NULL,
        restored_at DATETIME2(3) NULL,
        CONSTRAINT PK_ORDERS PRIMARY KEY CLUSTERED (order_id),
        CONSTRAINT UQ_ORDERS_Code UNIQUE (order_code),
        CONSTRAINT FK_ORDERS_Client FOREIGN KEY (client_id) REFERENCES dbo.CLIENTS(client_id),
        CONSTRAINT FK_ORDERS_OrderStatus FOREIGN KEY (order_status_id) REFERENCES dbo.ORDER_STATUS(order_status_id),
        CONSTRAINT FK_ORDERS_PaymentStatus FOREIGN KEY (payment_status_id) REFERENCES dbo.PAYMENT_STATUS(payment_status_id),
        CONSTRAINT FK_ORDERS_CreatedBy FOREIGN KEY (created_by) REFERENCES dbo.USERS(user_id),
        CONSTRAINT CK_ORDERS_Code CHECK (order_code = UPPER(order_code) AND order_code NOT LIKE '% %'),
        CONSTRAINT CK_ORDERS_Incoterm CHECK (incoterm IS NULL OR incoterm IN ('EXW','FCA','FAS','FOB','CFR','CIF','CPT','CIP','DAP','DPU','DDP')),
        CONSTRAINT CK_ORDERS_Total CHECK (total_amount >= 0),
        CONSTRAINT CK_ORDERS_DeliveryDate CHECK (required_delivery_date IS NULL OR required_delivery_date >= order_date)
    );
END;
GO

IF OBJECT_ID(N'dbo.ORDER_DETAILS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ORDER_DETAILS
    (
        order_detail_id INT IDENTITY(1,1) NOT NULL,
        order_id INT NOT NULL,
        product_id INT NOT NULL,
        batch_id INT NULL,
        quantity_kg DECIMAL(18,3) NOT NULL,
        unit_price DECIMAL(18,2) NOT NULL,
        subtotal AS CAST(ROUND(quantity_kg * unit_price, 2) AS DECIMAL(18,2)) PERSISTED,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_ORDER_DETAILS_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_ORDER_DETAILS PRIMARY KEY CLUSTERED (order_detail_id),
        CONSTRAINT FK_ORDER_DETAILS_Order FOREIGN KEY (order_id) REFERENCES dbo.ORDERS(order_id),
        CONSTRAINT FK_ORDER_DETAILS_Product FOREIGN KEY (product_id) REFERENCES dbo.PRODUCTS(product_id),
        CONSTRAINT FK_ORDER_DETAILS_Batch FOREIGN KEY (batch_id) REFERENCES dbo.BATCHES(batch_id),
        CONSTRAINT CK_ORDER_DETAILS_Quantity CHECK (quantity_kg > 0),
        CONSTRAINT CK_ORDER_DETAILS_UnitPrice CHECK (unit_price >= 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.ORDER_TRACKING', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ORDER_TRACKING
    (
        tracking_id INT IDENTITY(1,1) NOT NULL,
        order_id INT NOT NULL,
        order_status_id INT NOT NULL,
        description NVARCHAR(500) NULL,
        updated_by INT NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_ORDER_TRACKING_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_ORDER_TRACKING PRIMARY KEY CLUSTERED (tracking_id),
        CONSTRAINT FK_ORDER_TRACKING_Order FOREIGN KEY (order_id) REFERENCES dbo.ORDERS(order_id),
        CONSTRAINT FK_ORDER_TRACKING_Status FOREIGN KEY (order_status_id) REFERENCES dbo.ORDER_STATUS(order_status_id),
        CONSTRAINT FK_ORDER_TRACKING_UpdatedBy FOREIGN KEY (updated_by) REFERENCES dbo.USERS(user_id)
    );
END;
GO

IF OBJECT_ID(N'dbo.PAYMENTS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PAYMENTS
    (
        payment_id INT IDENTITY(1,1) NOT NULL,
        order_id INT NOT NULL,
        payment_code VARCHAR(40) NOT NULL,
        payment_method VARCHAR(30) NOT NULL,
        payment_amount DECIMAL(18,2) NOT NULL,
        payment_date DATETIME2(3) NOT NULL CONSTRAINT DF_PAYMENTS_PaymentDate DEFAULT SYSUTCDATETIME(),
        payment_status_id INT NOT NULL,
        transaction_reference NVARCHAR(120) NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_PAYMENTS_CreatedAt DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2(3) NOT NULL CONSTRAINT DF_PAYMENTS_UpdatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_PAYMENTS PRIMARY KEY CLUSTERED (payment_id),
        CONSTRAINT UQ_PAYMENTS_Code UNIQUE (payment_code),
        CONSTRAINT FK_PAYMENTS_Order FOREIGN KEY (order_id) REFERENCES dbo.ORDERS(order_id),
        CONSTRAINT FK_PAYMENTS_Status FOREIGN KEY (payment_status_id) REFERENCES dbo.PAYMENT_STATUS(payment_status_id),
        CONSTRAINT CK_PAYMENTS_Code CHECK (payment_code = UPPER(payment_code) AND payment_code NOT LIKE '% %'),
        CONSTRAINT CK_PAYMENTS_Method CHECK (payment_method IN ('TRANSFER','CARD','CASH','CHECK','YAPE','PLIN','OTHER')),
        CONSTRAINT CK_PAYMENTS_Amount CHECK (payment_amount > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.AUDIT_LOG', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AUDIT_LOG
    (
        audit_id BIGINT IDENTITY(1,1) NOT NULL,
        user_id INT NULL,
        action VARCHAR(60) NOT NULL,
        table_name SYSNAME NOT NULL,
        record_id BIGINT NULL,
        old_value NVARCHAR(MAX) NULL,
        new_value NVARCHAR(MAX) NULL,
        ip_address VARCHAR(45) NULL,
        user_agent NVARCHAR(512) NULL,
        created_at DATETIME2(3) NOT NULL CONSTRAINT DF_AUDIT_LOG_CreatedAt DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_AUDIT_LOG PRIMARY KEY CLUSTERED (audit_id),
        CONSTRAINT FK_AUDIT_LOG_User FOREIGN KEY (user_id) REFERENCES dbo.USERS(user_id),
        CONSTRAINT CK_AUDIT_LOG_Action CHECK (action IN ('INSERT','UPDATE','DELETE','SOFT_DELETE','RESTORE','LOGIN','LOGOUT','PASSWORD_CHANGE','APPROVE','REJECT','EXPORT','IMPORT')),
        CONSTRAINT CK_AUDIT_LOG_OldJson CHECK (old_value IS NULL OR ISJSON(old_value) = 1),
        CONSTRAINT CK_AUDIT_LOG_NewJson CHECK (new_value IS NULL OR ISJSON(new_value) = 1)
    );
END;
GO

/* ============================================================
   Indices unicos filtrados y busquedas frecuentes
   ============================================================ */

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_WORKERS_Document_Active' AND object_id = OBJECT_ID(N'dbo.WORKERS'))
    CREATE UNIQUE INDEX UX_WORKERS_Document_Active ON dbo.WORKERS(document_type, document_number) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_WORKERS_Email_Active' AND object_id = OBJECT_ID(N'dbo.WORKERS'))
    CREATE UNIQUE INDEX UX_WORKERS_Email_Active ON dbo.WORKERS(email) WHERE email IS NOT NULL AND deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_CLIENTS_Document_Active' AND object_id = OBJECT_ID(N'dbo.CLIENTS'))
    CREATE UNIQUE INDEX UX_CLIENTS_Document_Active ON dbo.CLIENTS(document_type, document_number) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_CLIENTS_Email_Active' AND object_id = OBJECT_ID(N'dbo.CLIENTS'))
    CREATE UNIQUE INDEX UX_CLIENTS_Email_Active ON dbo.CLIENTS(email) WHERE email IS NOT NULL AND deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_USERS_Username_Active' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE UNIQUE INDEX UX_USERS_Username_Active ON dbo.USERS(username) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_USERS_Email_Active' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE UNIQUE INDEX UX_USERS_Email_Active ON dbo.USERS(email) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_USERS_Worker_Active' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE UNIQUE INDEX UX_USERS_Worker_Active ON dbo.USERS(worker_id) WHERE worker_id IS NOT NULL AND deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_USERS_Client_Active' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE UNIQUE INDEX UX_USERS_Client_Active ON dbo.USERS(client_id) WHERE client_id IS NOT NULL AND deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_PROVIDERS_Document_Active' AND object_id = OBJECT_ID(N'dbo.PROVIDERS'))
    CREATE UNIQUE INDEX UX_PROVIDERS_Document_Active ON dbo.PROVIDERS(document_type, document_number) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_PROVIDERS_Email_Active' AND object_id = OBJECT_ID(N'dbo.PROVIDERS'))
    CREATE UNIQUE INDEX UX_PROVIDERS_Email_Active ON dbo.PROVIDERS(contact_email) WHERE contact_email IS NOT NULL AND deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ROLES_CreatedAt' AND object_id = OBJECT_ID(N'dbo.ROLES'))
    CREATE INDEX IX_ROLES_CreatedAt ON dbo.ROLES(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ROLE_PERMISSIONS_RoleId' AND object_id = OBJECT_ID(N'dbo.ROLE_PERMISSIONS'))
    CREATE INDEX IX_ROLE_PERMISSIONS_RoleId ON dbo.ROLE_PERMISSIONS(role_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ROLE_PERMISSIONS_PermissionId' AND object_id = OBJECT_ID(N'dbo.ROLE_PERMISSIONS'))
    CREATE INDEX IX_ROLE_PERMISSIONS_PermissionId ON dbo.ROLE_PERMISSIONS(permission_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_USER_ROLES_UserId' AND object_id = OBJECT_ID(N'dbo.USER_ROLES'))
    CREATE INDEX IX_USER_ROLES_UserId ON dbo.USER_ROLES(user_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_USER_ROLES_RoleId' AND object_id = OBJECT_ID(N'dbo.USER_ROLES'))
    CREATE INDEX IX_USER_ROLES_RoleId ON dbo.USER_ROLES(role_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_USERS_Email' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE INDEX IX_USERS_Email ON dbo.USERS(email);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_USERS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE INDEX IX_USERS_CreatedAt ON dbo.USERS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_USERS_WorkerId' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE INDEX IX_USERS_WorkerId ON dbo.USERS(worker_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_USERS_ClientId' AND object_id = OBJECT_ID(N'dbo.USERS'))
    CREATE INDEX IX_USERS_ClientId ON dbo.USERS(client_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_WORKERS_Email' AND object_id = OBJECT_ID(N'dbo.WORKERS'))
    CREATE INDEX IX_WORKERS_Email ON dbo.WORKERS(email);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_WORKERS_DocumentNumber' AND object_id = OBJECT_ID(N'dbo.WORKERS'))
    CREATE INDEX IX_WORKERS_DocumentNumber ON dbo.WORKERS(document_number);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_WORKERS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.WORKERS'))
    CREATE INDEX IX_WORKERS_CreatedAt ON dbo.WORKERS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CLIENTS_Email' AND object_id = OBJECT_ID(N'dbo.CLIENTS'))
    CREATE INDEX IX_CLIENTS_Email ON dbo.CLIENTS(email);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CLIENTS_DocumentNumber' AND object_id = OBJECT_ID(N'dbo.CLIENTS'))
    CREATE INDEX IX_CLIENTS_DocumentNumber ON dbo.CLIENTS(document_number);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CLIENTS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.CLIENTS'))
    CREATE INDEX IX_CLIENTS_CreatedAt ON dbo.CLIENTS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CLIENT_REQUESTS_Status_CreatedAt' AND object_id = OBJECT_ID(N'dbo.CLIENT_REQUESTS'))
    CREATE INDEX IX_CLIENT_REQUESTS_Status_CreatedAt ON dbo.CLIENT_REQUESTS(request_status_id, created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CLIENT_REQUESTS_Email' AND object_id = OBJECT_ID(N'dbo.CLIENT_REQUESTS'))
    CREATE INDEX IX_CLIENT_REQUESTS_Email ON dbo.CLIENT_REQUESTS(email);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CLIENT_REQUESTS_DocumentNumber' AND object_id = OBJECT_ID(N'dbo.CLIENT_REQUESTS'))
    CREATE INDEX IX_CLIENT_REQUESTS_DocumentNumber ON dbo.CLIENT_REQUESTS(document_number);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CLIENT_REQUESTS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.CLIENT_REQUESTS'))
    CREATE INDEX IX_CLIENT_REQUESTS_CreatedAt ON dbo.CLIENT_REQUESTS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_CATEGORIES_Name_Active' AND object_id = OBJECT_ID(N'dbo.CATEGORIES'))
    CREATE UNIQUE INDEX UX_CATEGORIES_Name_Active ON dbo.CATEGORIES(category_name) WHERE deleted_at IS NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_CATEGORIES_CreatedAt' AND object_id = OBJECT_ID(N'dbo.CATEGORIES'))
    CREATE INDEX IX_CATEGORIES_CreatedAt ON dbo.CATEGORIES(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PRODUCTS_CategoryId' AND object_id = OBJECT_ID(N'dbo.PRODUCTS'))
    CREATE INDEX IX_PRODUCTS_CategoryId ON dbo.PRODUCTS(category_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PRODUCTS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.PRODUCTS'))
    CREATE INDEX IX_PRODUCTS_CreatedAt ON dbo.PRODUCTS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PROVIDERS_DocumentNumber' AND object_id = OBJECT_ID(N'dbo.PROVIDERS'))
    CREATE INDEX IX_PROVIDERS_DocumentNumber ON dbo.PROVIDERS(document_number);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PROVIDERS_Email' AND object_id = OBJECT_ID(N'dbo.PROVIDERS'))
    CREATE INDEX IX_PROVIDERS_Email ON dbo.PROVIDERS(contact_email);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PROVIDERS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.PROVIDERS'))
    CREATE INDEX IX_PROVIDERS_CreatedAt ON dbo.PROVIDERS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PURCHASES_ProviderId' AND object_id = OBJECT_ID(N'dbo.PURCHASES'))
    CREATE INDEX IX_PURCHASES_ProviderId ON dbo.PURCHASES(provider_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PURCHASES_Status_Date' AND object_id = OBJECT_ID(N'dbo.PURCHASES'))
    CREATE INDEX IX_PURCHASES_Status_Date ON dbo.PURCHASES(purchase_status_id, purchase_date);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PURCHASES_CreatedAt' AND object_id = OBJECT_ID(N'dbo.PURCHASES'))
    CREATE INDEX IX_PURCHASES_CreatedAt ON dbo.PURCHASES(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PURCHASE_DETAILS_PurchaseId' AND object_id = OBJECT_ID(N'dbo.PURCHASE_DETAILS'))
    CREATE INDEX IX_PURCHASE_DETAILS_PurchaseId ON dbo.PURCHASE_DETAILS(purchase_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PURCHASE_DETAILS_ProductId' AND object_id = OBJECT_ID(N'dbo.PURCHASE_DETAILS'))
    CREATE INDEX IX_PURCHASE_DETAILS_ProductId ON dbo.PURCHASE_DETAILS(product_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PURCHASE_DETAILS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.PURCHASE_DETAILS'))
    CREATE INDEX IX_PURCHASE_DETAILS_CreatedAt ON dbo.PURCHASE_DETAILS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_BATCHES_ProductId_Status' AND object_id = OBJECT_ID(N'dbo.BATCHES'))
    CREATE INDEX IX_BATCHES_ProductId_Status ON dbo.BATCHES(product_id, batch_status_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_BATCHES_ExpirationDate' AND object_id = OBJECT_ID(N'dbo.BATCHES'))
    CREATE INDEX IX_BATCHES_ExpirationDate ON dbo.BATCHES(expiration_date) WHERE expiration_date IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_BATCHES_CreatedAt' AND object_id = OBJECT_ID(N'dbo.BATCHES'))
    CREATE INDEX IX_BATCHES_CreatedAt ON dbo.BATCHES(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_INVENTORY_MOVEMENTS_Product_CreatedAt' AND object_id = OBJECT_ID(N'dbo.INVENTORY_MOVEMENTS'))
    CREATE INDEX IX_INVENTORY_MOVEMENTS_Product_CreatedAt ON dbo.INVENTORY_MOVEMENTS(product_id, created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_INVENTORY_MOVEMENTS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.INVENTORY_MOVEMENTS'))
    CREATE INDEX IX_INVENTORY_MOVEMENTS_CreatedAt ON dbo.INVENTORY_MOVEMENTS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_INVENTORY_MOVEMENTS_BatchId' AND object_id = OBJECT_ID(N'dbo.INVENTORY_MOVEMENTS'))
    CREATE INDEX IX_INVENTORY_MOVEMENTS_BatchId ON dbo.INVENTORY_MOVEMENTS(batch_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_INVENTORY_MOVEMENTS_Reference' AND object_id = OBJECT_ID(N'dbo.INVENTORY_MOVEMENTS'))
    CREATE INDEX IX_INVENTORY_MOVEMENTS_Reference ON dbo.INVENTORY_MOVEMENTS(reference_type, reference_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDERS_ClientId' AND object_id = OBJECT_ID(N'dbo.ORDERS'))
    CREATE INDEX IX_ORDERS_ClientId ON dbo.ORDERS(client_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDERS_Status_Date' AND object_id = OBJECT_ID(N'dbo.ORDERS'))
    CREATE INDEX IX_ORDERS_Status_Date ON dbo.ORDERS(order_status_id, order_date);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDERS_PaymentStatus' AND object_id = OBJECT_ID(N'dbo.ORDERS'))
    CREATE INDEX IX_ORDERS_PaymentStatus ON dbo.ORDERS(payment_status_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDERS_OrderDate' AND object_id = OBJECT_ID(N'dbo.ORDERS'))
    CREATE INDEX IX_ORDERS_OrderDate ON dbo.ORDERS(order_date);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDERS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.ORDERS'))
    CREATE INDEX IX_ORDERS_CreatedAt ON dbo.ORDERS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDER_DETAILS_OrderId' AND object_id = OBJECT_ID(N'dbo.ORDER_DETAILS'))
    CREATE INDEX IX_ORDER_DETAILS_OrderId ON dbo.ORDER_DETAILS(order_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDER_DETAILS_ProductId' AND object_id = OBJECT_ID(N'dbo.ORDER_DETAILS'))
    CREATE INDEX IX_ORDER_DETAILS_ProductId ON dbo.ORDER_DETAILS(product_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDER_DETAILS_BatchId' AND object_id = OBJECT_ID(N'dbo.ORDER_DETAILS'))
    CREATE INDEX IX_ORDER_DETAILS_BatchId ON dbo.ORDER_DETAILS(batch_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDER_DETAILS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.ORDER_DETAILS'))
    CREATE INDEX IX_ORDER_DETAILS_CreatedAt ON dbo.ORDER_DETAILS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDER_TRACKING_Order_CreatedAt' AND object_id = OBJECT_ID(N'dbo.ORDER_TRACKING'))
    CREATE INDEX IX_ORDER_TRACKING_Order_CreatedAt ON dbo.ORDER_TRACKING(order_id, created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ORDER_TRACKING_CreatedAt' AND object_id = OBJECT_ID(N'dbo.ORDER_TRACKING'))
    CREATE INDEX IX_ORDER_TRACKING_CreatedAt ON dbo.ORDER_TRACKING(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PAYMENTS_OrderId' AND object_id = OBJECT_ID(N'dbo.PAYMENTS'))
    CREATE INDEX IX_PAYMENTS_OrderId ON dbo.PAYMENTS(order_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PAYMENTS_Status_Date' AND object_id = OBJECT_ID(N'dbo.PAYMENTS'))
    CREATE INDEX IX_PAYMENTS_Status_Date ON dbo.PAYMENTS(payment_status_id, payment_date);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_PAYMENTS_CreatedAt' AND object_id = OBJECT_ID(N'dbo.PAYMENTS'))
    CREATE INDEX IX_PAYMENTS_CreatedAt ON dbo.PAYMENTS(created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AUDIT_LOG_User_CreatedAt' AND object_id = OBJECT_ID(N'dbo.AUDIT_LOG'))
    CREATE INDEX IX_AUDIT_LOG_User_CreatedAt ON dbo.AUDIT_LOG(user_id, created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AUDIT_LOG_Table_Record' AND object_id = OBJECT_ID(N'dbo.AUDIT_LOG'))
    CREATE INDEX IX_AUDIT_LOG_Table_Record ON dbo.AUDIT_LOG(table_name, record_id, created_at);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_AUDIT_LOG_CreatedAt' AND object_id = OBJECT_ID(N'dbo.AUDIT_LOG'))
    CREATE INDEX IX_AUDIT_LOG_CreatedAt ON dbo.AUDIT_LOG(created_at);
GO

/* ============================================================
   Datos iniciales
   ============================================================ */

MERGE dbo.ROLES AS target
USING
(
    VALUES
        ('ADMIN',  N'Administrador general del sistema'),
        ('WORKER', N'Trabajador operativo o administrativo'),
        ('CLIENT', N'Cliente o socio con acceso al portal')
) AS source(role_name, description)
ON target.role_name = source.role_name
WHEN MATCHED THEN
    UPDATE SET description = source.description, is_active = 1
WHEN NOT MATCHED THEN
    INSERT (role_name, description) VALUES (source.role_name, source.description);
GO

MERGE dbo.PERMISSIONS AS target
USING
(
    VALUES
        ('USERS_VIEW',        N'Ver usuarios',                  N'Permite listar y consultar usuarios'),
        ('USERS_CREATE',      N'Crear usuarios',                N'Permite crear usuarios'),
        ('USERS_UPDATE',      N'Actualizar usuarios',           N'Permite actualizar usuarios'),
        ('USERS_DELETE',      N'Eliminar usuarios',             N'Permite aplicar soft delete a usuarios'),
        ('ROLES_MANAGE',      N'Gestionar roles',               N'Permite administrar roles y permisos'),
        ('PRODUCTS_VIEW',     N'Ver productos',                 N'Permite consultar productos'),
        ('PRODUCTS_CREATE',   N'Crear productos',               N'Permite registrar productos'),
        ('PRODUCTS_UPDATE',   N'Actualizar productos',          N'Permite actualizar productos'),
        ('PRODUCTS_DELETE',   N'Eliminar productos',            N'Permite aplicar soft delete a productos'),
        ('INVENTORY_VIEW',    N'Ver inventario',                N'Permite consultar stock y lotes'),
        ('INVENTORY_MOVE',    N'Mover inventario',              N'Permite registrar entradas, salidas y reservas'),
        ('INVENTORY_ADJUST',  N'Ajustar inventario',            N'Permite registrar ajustes de inventario'),
        ('ORDERS_VIEW',       N'Ver pedidos',                   N'Permite consultar pedidos'),
        ('ORDERS_CREATE',     N'Crear pedidos',                 N'Permite registrar pedidos'),
        ('ORDERS_UPDATE',     N'Actualizar pedidos',            N'Permite actualizar pedidos'),
        ('ORDERS_CANCEL',     N'Cancelar pedidos',              N'Permite cancelar pedidos'),
        ('PURCHASES_VIEW',    N'Ver compras',                   N'Permite consultar compras'),
        ('PURCHASES_CREATE',  N'Crear compras',                 N'Permite registrar compras'),
        ('PURCHASES_UPDATE',  N'Actualizar compras',            N'Permite actualizar compras'),
        ('PURCHASES_CANCEL',  N'Cancelar compras',              N'Permite cancelar compras'),
        ('CLIENTS_VIEW',      N'Ver clientes',                  N'Permite consultar clientes'),
        ('CLIENTS_APPROVE',   N'Aprobar solicitudes',           N'Permite aprobar o rechazar solicitudes'),
        ('REPORTS_VIEW',      N'Ver reportes',                  N'Permite acceder a reportes'),
        ('AUDIT_VIEW',        N'Ver auditoria',                 N'Permite consultar auditoria')
) AS source(permission_code, permission_name, description)
ON target.permission_code = source.permission_code
WHEN MATCHED THEN
    UPDATE SET permission_name = source.permission_name, description = source.description, is_active = 1
WHEN NOT MATCHED THEN
    INSERT (permission_code, permission_name, description)
    VALUES (source.permission_code, source.permission_name, source.description);
GO

INSERT INTO dbo.ROLE_PERMISSIONS (role_id, permission_id)
SELECT r.role_id, p.permission_id
FROM dbo.ROLES r
CROSS JOIN dbo.PERMISSIONS p
WHERE r.role_name = 'ADMIN'
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.ROLE_PERMISSIONS rp
      WHERE rp.role_id = r.role_id
        AND rp.permission_id = p.permission_id
  );
GO

INSERT INTO dbo.ROLE_PERMISSIONS (role_id, permission_id)
SELECT r.role_id, p.permission_id
FROM dbo.ROLES r
JOIN dbo.PERMISSIONS p
    ON p.permission_code IN
    (
        'PRODUCTS_VIEW','PRODUCTS_CREATE','PRODUCTS_UPDATE',
        'INVENTORY_VIEW','INVENTORY_MOVE','INVENTORY_ADJUST',
        'ORDERS_VIEW','ORDERS_CREATE','ORDERS_UPDATE','ORDERS_CANCEL',
        'PURCHASES_VIEW','PURCHASES_CREATE','PURCHASES_UPDATE',
        'CLIENTS_VIEW','CLIENTS_APPROVE','REPORTS_VIEW'
    )
WHERE r.role_name = 'WORKER'
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.ROLE_PERMISSIONS rp
      WHERE rp.role_id = r.role_id
        AND rp.permission_id = p.permission_id
  );
GO

INSERT INTO dbo.ROLE_PERMISSIONS (role_id, permission_id)
SELECT r.role_id, p.permission_id
FROM dbo.ROLES r
JOIN dbo.PERMISSIONS p
    ON p.permission_code IN ('PRODUCTS_VIEW','ORDERS_VIEW','ORDERS_CREATE')
WHERE r.role_name = 'CLIENT'
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.ROLE_PERMISSIONS rp
      WHERE rp.role_id = r.role_id
        AND rp.permission_id = p.permission_id
  );
GO

MERGE dbo.ORDER_STATUS AS target
USING
(
    VALUES
        ('PENDING',    N'Pendiente',     N'Pedido registrado y pendiente de atencion'),
        ('PROCESSING', N'En proceso',    N'Pedido en validacion o preparacion inicial'),
        ('PREPARED',   N'Preparado',     N'Pedido preparado para despacho'),
        ('DISPATCHED', N'Despachado',    N'Pedido enviado al cliente'),
        ('COMPLETED',  N'Completado',    N'Pedido entregado y cerrado'),
        ('CANCELLED',  N'Cancelado',     N'Pedido cancelado')
) AS source(status_code, status_name, description)
ON target.status_code = source.status_code
WHEN MATCHED THEN
    UPDATE SET status_name = source.status_name, description = source.description
WHEN NOT MATCHED THEN
    INSERT (status_code, status_name, description)
    VALUES (source.status_code, source.status_name, source.description);
GO

MERGE dbo.PAYMENT_STATUS AS target
USING
(
    VALUES
        ('PENDING',   N'Pendiente',  N'Pago pendiente'),
        ('PAID',      N'Pagado',     N'Pago completo'),
        ('PARTIAL',   N'Parcial',    N'Pago parcial'),
        ('CANCELLED', N'Cancelado',  N'Pago cancelado')
) AS source(status_code, status_name, description)
ON target.status_code = source.status_code
WHEN MATCHED THEN
    UPDATE SET status_name = source.status_name, description = source.description
WHEN NOT MATCHED THEN
    INSERT (status_code, status_name, description)
    VALUES (source.status_code, source.status_name, source.description);
GO

MERGE dbo.REQUEST_STATUS AS target
USING
(
    VALUES
        ('PENDING',  N'Pendiente', N'Solicitud pendiente de revision'),
        ('APPROVED', N'Aprobada',  N'Solicitud aprobada'),
        ('REJECTED', N'Rechazada', N'Solicitud rechazada')
) AS source(status_code, status_name, description)
ON target.status_code = source.status_code
WHEN MATCHED THEN
    UPDATE SET status_name = source.status_name, description = source.description
WHEN NOT MATCHED THEN
    INSERT (status_code, status_name, description)
    VALUES (source.status_code, source.status_name, source.description);
GO

MERGE dbo.PURCHASE_STATUS AS target
USING
(
    VALUES
        ('PENDING',   N'Pendiente', N'Compra registrada y pendiente'),
        ('APPROVED',  N'Aprobada',  N'Compra aprobada'),
        ('RECEIVED',  N'Recibida',  N'Compra recibida y disponible para inventario'),
        ('CANCELLED', N'Cancelada', N'Compra cancelada')
) AS source(status_code, status_name, description)
ON target.status_code = source.status_code
WHEN MATCHED THEN
    UPDATE SET status_name = source.status_name, description = source.description
WHEN NOT MATCHED THEN
    INSERT (status_code, status_name, description)
    VALUES (source.status_code, source.status_name, source.description);
GO

MERGE dbo.BATCH_STATUS AS target
USING
(
    VALUES
        ('AVAILABLE', N'Disponible', N'Lote disponible'),
        ('RESERVED',  N'Reservado',  N'Lote reservado para pedidos'),
        ('EXHAUSTED', N'Agotado',    N'Lote sin stock'),
        ('EXPIRED',   N'Vencido',    N'Lote vencido'),
        ('BLOCKED',   N'Bloqueado',  N'Lote bloqueado por control de calidad')
) AS source(status_code, status_name, description)
ON target.status_code = source.status_code
WHEN MATCHED THEN
    UPDATE SET status_name = source.status_name, description = source.description
WHEN NOT MATCHED THEN
    INSERT (status_code, status_name, description)
    VALUES (source.status_code, source.status_name, source.description);
GO

/* ============================================================
   Triggers de updated_at
   ============================================================ */

CREATE OR ALTER TRIGGER dbo.trg_ROLES_SetUpdatedAt
ON dbo.ROLES
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.ROLES t
    JOIN inserted i ON i.role_id = t.role_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_WORKERS_SetUpdatedAt
ON dbo.WORKERS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.WORKERS t
    JOIN inserted i ON i.worker_id = t.worker_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_CLIENTS_SetUpdatedAt
ON dbo.CLIENTS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.CLIENTS t
    JOIN inserted i ON i.client_id = t.client_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_USERS_SetUpdatedAt
ON dbo.USERS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.USERS t
    JOIN inserted i ON i.user_id = t.user_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_CLIENT_REQUESTS_SetUpdatedAt
ON dbo.CLIENT_REQUESTS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.CLIENT_REQUESTS t
    JOIN inserted i ON i.request_id = t.request_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_CATEGORIES_SetUpdatedAt
ON dbo.CATEGORIES
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.CATEGORIES t
    JOIN inserted i ON i.category_id = t.category_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_PRODUCTS_SetUpdatedAt
ON dbo.PRODUCTS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.PRODUCTS t
    JOIN inserted i ON i.product_id = t.product_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_PROVIDERS_SetUpdatedAt
ON dbo.PROVIDERS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.PROVIDERS t
    JOIN inserted i ON i.provider_id = t.provider_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_PURCHASES_SetUpdatedAt
ON dbo.PURCHASES
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.PURCHASES t
    JOIN inserted i ON i.purchase_id = t.purchase_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_BATCHES_SetUpdatedAt
ON dbo.BATCHES
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.BATCHES t
    JOIN inserted i ON i.batch_id = t.batch_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_CURRENT_INVENTORY_SetUpdatedAt
ON dbo.CURRENT_INVENTORY
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.CURRENT_INVENTORY t
    JOIN inserted i ON i.inventory_id = t.inventory_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_ORDERS_SetUpdatedAt
ON dbo.ORDERS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.ORDERS t
    JOIN inserted i ON i.order_id = t.order_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_PAYMENTS_SetUpdatedAt
ON dbo.PAYMENTS
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(updated_at) RETURN;

    UPDATE t
       SET updated_at = SYSUTCDATETIME()
    FROM dbo.PAYMENTS t
    JOIN inserted i ON i.payment_id = t.payment_id;
END;
GO

/* ============================================================
   Triggers de soft delete
   ============================================================ */

CREATE OR ALTER TRIGGER dbo.trg_USERS_SoftDelete
ON dbo.USERS
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET is_active = 0,
           deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.USERS t
    JOIN deleted d ON d.user_id = t.user_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_WORKERS_SoftDelete
ON dbo.WORKERS
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET is_active = 0,
           deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.WORKERS t
    JOIN deleted d ON d.worker_id = t.worker_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_CLIENTS_SoftDelete
ON dbo.CLIENTS
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET is_active = 0,
           deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.CLIENTS t
    JOIN deleted d ON d.client_id = t.client_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_CATEGORIES_SoftDelete
ON dbo.CATEGORIES
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET is_active = 0,
           deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.CATEGORIES t
    JOIN deleted d ON d.category_id = t.category_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_PRODUCTS_SoftDelete
ON dbo.PRODUCTS
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET is_active = 0,
           deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.PRODUCTS t
    JOIN deleted d ON d.product_id = t.product_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_PROVIDERS_SoftDelete
ON dbo.PROVIDERS
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET is_active = 0,
           deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.PROVIDERS t
    JOIN deleted d ON d.provider_id = t.provider_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_PURCHASES_SoftDelete
ON dbo.PURCHASES
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.PURCHASES t
    JOIN deleted d ON d.purchase_id = t.purchase_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_ORDERS_SoftDelete
ON dbo.ORDERS
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
       SET deleted_at = COALESCE(t.deleted_at, SYSUTCDATETIME())
    FROM dbo.ORDERS t
    JOIN deleted d ON d.order_id = t.order_id;
END;
GO

/* ============================================================
   Triggers de consistencia de detalle y lote
   ============================================================ */

CREATE OR ALTER TRIGGER dbo.trg_PURCHASE_DETAILS_RecalculateTotal
ON dbo.PURCHASE_DETAILS
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    WITH changed AS
    (
        SELECT purchase_id FROM inserted
        UNION
        SELECT purchase_id FROM deleted
    )
    UPDATE p
       SET total_amount =
           ISNULL
           (
               (
                   SELECT SUM(pd.subtotal)
                   FROM dbo.PURCHASE_DETAILS pd
                   WHERE pd.purchase_id = p.purchase_id
               ),
               0
           ),
           updated_at = SYSUTCDATETIME()
    FROM dbo.PURCHASES p
    JOIN changed c ON c.purchase_id = p.purchase_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_ORDER_DETAILS_RecalculateTotal
ON dbo.ORDER_DETAILS
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    WITH changed AS
    (
        SELECT order_id FROM inserted
        UNION
        SELECT order_id FROM deleted
    )
    UPDATE o
       SET total_amount =
           ISNULL
           (
               (
                   SELECT SUM(od.subtotal)
                   FROM dbo.ORDER_DETAILS od
                   WHERE od.order_id = o.order_id
               ),
               0
           ),
           updated_at = SYSUTCDATETIME()
    FROM dbo.ORDERS o
    JOIN changed c ON c.order_id = o.order_id;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_ORDER_DETAILS_ValidateBatchProduct
ON dbo.ORDER_DETAILS
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN dbo.BATCHES b ON b.batch_id = i.batch_id
        WHERE i.batch_id IS NOT NULL
          AND b.product_id <> i.product_id
    )
    BEGIN
        THROW 51001, 'El lote asignado al detalle de pedido no pertenece al producto indicado.', 1;
    END;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_INVENTORY_MOVEMENTS_ValidateBatchProduct
ON dbo.INVENTORY_MOVEMENTS
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN dbo.BATCHES b ON b.batch_id = i.batch_id
        WHERE i.batch_id IS NOT NULL
          AND b.product_id <> i.product_id
    )
    BEGIN
        THROW 51002, 'El lote asignado al movimiento de inventario no pertenece al producto indicado.', 1;
    END;
END;
GO

/* ============================================================
   Procedimientos auxiliares
   ============================================================ */

CREATE OR ALTER PROCEDURE dbo.usp_InsertAuditLog
    @user_id INT = NULL,
    @action VARCHAR(60),
    @table_name SYSNAME,
    @record_id BIGINT = NULL,
    @old_value NVARCHAR(MAX) = NULL,
    @new_value NVARCHAR(MAX) = NULL,
    @ip_address VARCHAR(45) = NULL,
    @user_agent NVARCHAR(512) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.AUDIT_LOG
    (
        user_id,
        action,
        table_name,
        record_id,
        old_value,
        new_value,
        ip_address,
        user_agent
    )
    VALUES
    (
        @user_id,
        @action,
        @table_name,
        @record_id,
        @old_value,
        @new_value,
        @ip_address,
        @user_agent
    );
END;
GO

/*
    Explicacion de arquitectura

    1. Seguridad:
       - El modelo separa usuarios, roles y permisos, permitiendo control de acceso por perfil.
       - password_hash obliga a almacenar hashes, no passwords planos.
       - AUDIT_LOG permite registrar acciones criticas con usuario, IP, agente y valores JSON.
       - Las FKs no usan borrado en cascada, protegiendo trazabilidad de pedidos, compras e inventario.

    2. Normalizacion:
       - Estados, roles, permisos, clientes, trabajadores, productos, lotes y movimientos estan separados.
       - Los detalles de pedidos y compras evitan duplicar cabeceras y calculan subtotal de forma consistente.
       - UBIGEO centraliza ubicaciones para clientes, proveedores y trabajadores.

    3. Escalabilidad y rendimiento:
       - Indices cubren busquedas por client_id, product_id, estados, fechas, emails, documentos y created_at.
       - CURRENT_INVENTORY mantiene stock agregado por producto para consultas rapidas.
       - INVENTORY_MOVEMENTS conserva el kardex historico para auditoria y reportes.
       - Indices unicos filtrados permiten soft delete sin perder control sobre duplicados activos.

    4. Gestion agroexportadora:
       - BATCHES permite trazabilidad por lote, fechas de produccion/vencimiento y control de calidad.
       - Incoterms y estados de pedido soportan flujos de despacho/exportacion.
       - El diseno acepta arandano, palta y nuevos productos mediante categorias y productos extensibles.
*/
