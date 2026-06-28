-- ============================================================
--  KB Gold Test Laboratory Automation System
--  Database Creation Script for SQL Server (SSMS)
--  Student: Muhammad Umar Adnan, Saboor Arif & Nauman Naseer 
--  Roll No  F2024266564         ,F2024266553 & F2024266574
-- ============================================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = 'KBGoldLabDB')
    DROP DATABASE KBGoldLabDB;
GO

CREATE DATABASE KBGoldLabDB;
GO

USE KBGoldLabDB;
GO

CREATE TABLE Role (
    role_id     INT PRIMARY KEY IDENTITY(1,1),
    role_name   VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE Permission (
    permission_id   INT PRIMARY KEY IDENTITY(1,1),
    permission_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE RolePermission (
    role_id         INT NOT NULL,
    permission_id   INT NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    FOREIGN KEY (role_id) REFERENCES Role(role_id),
    FOREIGN KEY (permission_id) REFERENCES Permission(permission_id)
);

CREATE TABLE Users (
    user_id         INT PRIMARY KEY IDENTITY(1,1),
    full_name       VARCHAR(100) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    phone           VARCHAR(20),
    password_hash   VARCHAR(255) NOT NULL,
    role_id         INT NOT NULL,
    is_active       BIT NOT NULL DEFAULT 1,
    created_at      DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (role_id) REFERENCES Role(role_id)
);

CREATE TABLE AuditLog (
    log_id          INT PRIMARY KEY IDENTITY(1,1),
    user_id         INT NOT NULL,
    action          VARCHAR(100) NOT NULL,
    table_name      VARCHAR(50),
    record_id       INT,
    logged_at       DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Customer (
    customer_id     INT PRIMARY KEY IDENTITY(1,1),
    full_name       VARCHAR(100) NOT NULL,
    phone           VARCHAR(20) NOT NULL,
    address         VARCHAR(255),
    created_at      DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE GoldTest (
    test_id             INT PRIMARY KEY IDENTITY(1,1),
    customer_id         INT NOT NULL,
    operator_id         INT NOT NULL,
    weight_grams        DECIMAL(10,3) NOT NULL,
    karat_input         VARCHAR(10),
    puri_grams          DECIMAL(10,3),
    purity_percent      DECIMAL(5,2),
    karat_calculated    DECIMAL(5,2),
    charges             DECIMAL(12,2),
    status              VARCHAR(20) NOT NULL DEFAULT 'Draft',
    test_date           DATETIME NOT NULL DEFAULT GETDATE(),
    notes               VARCHAR(500),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (operator_id) REFERENCES Users(user_id),
    CHECK (status IN ('Draft', 'Completed', 'Cancelled'))
);

CREATE TABLE GoldRate (
    rate_id             INT PRIMARY KEY IDENTITY(1,1),
    rate_per_gram_pkr   DECIMAL(12,2) NOT NULL,
    source              VARCHAR(20) NOT NULL,
    set_by_user_id      INT NULL,
    effective_from      DATETIME NOT NULL DEFAULT GETDATE(),
    is_active           BIT NOT NULL DEFAULT 1,
    FOREIGN KEY (set_by_user_id) REFERENCES Users(user_id),
    CHECK (source IN ('API', 'Manual'))
);

CREATE TABLE Invoice (
    invoice_id      INT PRIMARY KEY IDENTITY(1,1),
    test_id         INT NOT NULL UNIQUE,
    gold_rate_id    INT NOT NULL,
    subtotal        DECIMAL(12,2) NOT NULL,
    total_amount    DECIMAL(12,2) NOT NULL,
    pdf_path        VARCHAR(255),
    generated_at    DATETIME NOT NULL DEFAULT GETDATE(),
    generated_by    INT NOT NULL,
    FOREIGN KEY (test_id) REFERENCES GoldTest(test_id),
    FOREIGN KEY (gold_rate_id) REFERENCES GoldRate(rate_id),
    FOREIGN KEY (generated_by) REFERENCES Users(user_id)
);

CREATE TABLE WhatsAppDeliveryLog (
    log_id          INT PRIMARY KEY IDENTITY(1,1),
    invoice_id      INT NOT NULL,
    phone_number    VARCHAR(20) NOT NULL,
    status          VARCHAR(20) NOT NULL,
    sent_at         DATETIME NOT NULL DEFAULT GETDATE(),
    message_id      VARCHAR(100),
    FOREIGN KEY (invoice_id) REFERENCES Invoice(invoice_id),
    CHECK (status IN ('Sent', 'Delivered', 'Failed', 'Pending'))
);

INSERT INTO Role (role_name) VALUES ('Admin'), ('Operator'), ('Accountant');
INSERT INTO Permission (permission_name) VALUES
('Manage Users'), ('Manage Rates'), ('Enter Test'), ('Generate Invoice'),
('Send WhatsApp'), ('View Reports'), ('Export Reports'), ('View Dashboard');
INSERT INTO RolePermission (role_id, permission_id) VALUES
(1,1),(1,2),(1,3),(1,4),(1,5),(1,6),(1,7),(1,8),
(2,3),(2,4),(2,5),(3,6),(3,7),(3,8);
INSERT INTO Users (full_name, email, phone, password_hash, role_id) VALUES
('Admin User','admin@kbgold.com','03001111111','hashed_pw_admin',1),
('Ali Operator','ali@kbgold.com','03002222222','hashed_pw_ali',2),
('Sara Operator','sara@kbgold.com','03003333333','hashed_pw_sara',2),
('Bilal Accountant','bilal@kbgold.com','03004444444','hashed_pw_bilal',3);
INSERT INTO Customer (full_name, phone, address) VALUES
('Muhammad Khan','03001234567','Lahore, Punjab'),
('Fatima Bibi','03007654321','Karachi, Sindh'),
('Hassan Raza','03111222333','Islamabad'),
('Ayesha Noor','03214567890','Faisalabad, Punjab'),
('Usman Tariq','03339876543','Multan, Punjab');
INSERT INTO GoldRate (rate_per_gram_pkr, source, set_by_user_id, effective_from, is_active) VALUES
(28500.00,'API',NULL,'2026-06-01 08:00:00',0),
(28750.00,'API',NULL,'2026-06-15 09:00:00',0),
(29000.00,'Manual',1,'2026-06-16 10:00:00',1);
INSERT INTO GoldTest (customer_id, operator_id, weight_grams, karat_input, puri_grams, purity_percent, karat_calculated, charges, status, test_date, notes) VALUES
(1,2,10.500,'22K',9.625,91.67,22.00,500.00,'Completed','2026-06-10 11:30:00','Ring sample'),
(2,2,5.250,'18K',3.938,75.00,18.00,300.00,'Completed','2026-06-11 14:00:00','Bracelet'),
(3,3,15.000,'24K',15.000,100.00,24.00,750.00,'Completed','2026-06-12 09:15:00','Pure gold bar'),
(4,3,8.000,'21K',7.000,87.50,21.00,400.00,'Draft','2026-06-16 16:00:00','Pending confirmation'),
(5,2,12.750,'22K',11.688,91.67,22.00,600.00,'Completed','2026-06-14 10:45:00','Chain'),
(1,2,3.500,'18K',2.625,75.00,18.00,200.00,'Completed','2026-06-15 13:20:00','Small ring');
INSERT INTO Invoice (test_id, gold_rate_id, subtotal, total_amount, pdf_path, generated_at, generated_by) VALUES
(1,2,275625.00,276125.00,'/invoices/INV-001.pdf','2026-06-10 11:35:00',2),
(2,2,113218.75,113518.75,'/invoices/INV-002.pdf','2026-06-11 14:05:00',2),
(3,2,435000.00,435750.00,'/invoices/INV-003.pdf','2026-06-12 09:20:00',3),
(5,3,339975.00,340575.00,'/invoices/INV-005.pdf','2026-06-14 10:50:00',2),
(6,3,76125.00,76325.00,'/invoices/INV-006.pdf','2026-06-15 13:25:00',2);
INSERT INTO WhatsAppDeliveryLog (invoice_id, phone_number, status, sent_at, message_id) VALUES
(1,'03001234567','Delivered','2026-06-10 11:40:00','wamid.001'),
(2,'03007654321','Delivered','2026-06-11 14:10:00','wamid.002'),
(3,'03111222333','Sent','2026-06-12 09:25:00','wamid.003'),
(4,'03339876543','Failed','2026-06-14 10:55:00',NULL),
(5,'03001234567','Delivered','2026-06-15 13:30:00','wamid.005');
INSERT INTO AuditLog (user_id, action, table_name, record_id) VALUES
(1,'CREATE_USER','Users',2),(2,'CREATE_TEST','GoldTest',1),(2,'GENERATE_INVOICE','Invoice',1),
(1,'OVERRIDE_RATE','GoldRate',3),(3,'EXPORT_REPORT','Invoice',NULL);
GO
PRINT 'KBGoldLabDB created successfully.';
GO
