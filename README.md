# KB Gold Test Laboratory Automation System

**Database Design & Normalization**

## Table of Contents

1. [Project Overview](#project-overview)
2. [Deliverables](#deliverables)
3. [Entity Relationship Diagram (ERD)](#entity-relationship-diagram-erd)
4. [UML Diagrams](#uml-diagrams)
5. [Relational Schema](#relational-schema)
6. [Normalization](#normalization)
7. [Entity Summary](#entity-summary)
8. [Assumptions](#assumptions)
9. [Getting Started (SSMS)](#getting-started-ssms)
10. [Project Files](#project-files)

---

## Project Overview

This project implements the database layer for the **KB Gold Test Laboratory Automation System** — a cloud-ready digital platform for gold purity testing businesses. The system supports:

- Customer and gold test record management
- Automatic purity, karat, and charge calculations
- Invoice generation with gold rate integration (PKR)
- WhatsApp invoice sharing with delivery logging
- Role-based access control (Admin, Operator, Accountant)
- Reporting, analytics, and audit trails

The database is designed in **Third Normal Form (3NF)** and implemented in **SQL Server** using **SSMS**.

---

## Deliverables

| # | Item | Format |
|---|------|--------|
| 1 | ER Diagram | Hard copy (KBGoldLab_HardCopy_Report.docx) |
| 2 | UML Diagrams | Hard copy |
| 3 | Use Case Diagram | Hard copy |
| 4 | Relational Schema | Hard copy |
| 5 | Database | Soft copy (KBGoldLab_Database.sql) |
| 6 | Normalization | Hard copy |
| 7 | Related paperwork | Hard copy |

---

## Entity Relationship Diagram (ERD)

The database supports customers, gold tests, invoices, gold rates, WhatsApp delivery logs, and users with RBAC.

### Entities

- Role, Permission, RolePermission
- Users, AuditLog
- Customer, GoldTest
- GoldRate, Invoice, WhatsAppDeliveryLog

### Relationships

| Relationship | Cardinality |
|--------------|-------------|
| Role → Users | 1 : * |
| Users → GoldTest (operator) | 1 : * |
| Customer → GoldTest | 1 : * |
| GoldTest → Invoice | 1 : 1 |
| GoldRate → Invoice | 1 : * |
| Invoice → WhatsAppDeliveryLog | 1 : * |
| Users → AuditLog | 1 : * |
| Role ↔ Permission | * : * (via RolePermission) |

---

## UML Diagrams

### Class Diagram

`
Customer (customer_id, full_name, phone, address) 1..* GoldTest
GoldTest (test_id, customer_id, operator_id, weight_grams, purity_percent, charges, status) 1..1 Invoice
Invoice (invoice_id, test_id, gold_rate_id, total_amount, pdf_path)
Users (user_id, full_name, email, role_id)
GoldRate (rate_id, rate_per_gram_pkr, source, is_active)
`

### Use Case Diagram

| Actor | Use Cases |
|-------|-----------|
| **Admin / Accountant** | Manage Users, Manage Rates, View Reports, Export Reports, View Dashboard |
| **Operator** | Perform Test, Generate Invoice, Send WhatsApp |
| **Customer** | Receive Invoice via WhatsApp |

### Sequence Diagram (Invoice & WhatsApp Flow)

`
Operator → System: Login
Operator → System: Enter Test Data
System: Auto Calculate Purity/Karat
Operator → System: Generate Invoice
Operator → System: Send WhatsApp
System → WhatsApp API: Send PDF
WhatsApp API → System: Delivery Status
`

---

## Relational Schema

`
Role(role_id PK, role_name)

Permission(permission_id PK, permission_name)

RolePermission(role_id FK, permission_id FK) PK(role_id, permission_id)

Users(user_id PK, full_name, email, phone, password_hash, role_id FK, is_active, created_at)

Customer(customer_id PK, full_name, phone, address, created_at)

GoldTest(test_id PK, customer_id FK, operator_id FK, weight_grams, karat_input,
         puri_grams, purity_percent, karat_calculated, charges, status, test_date, notes)

GoldRate(rate_id PK, rate_per_gram_pkr, source, set_by_user_id FK, effective_from, is_active)

Invoice(invoice_id PK, test_id FK UNIQUE, gold_rate_id FK, subtotal, total_amount,
        pdf_path, generated_at, generated_by FK)

WhatsAppDeliveryLog(log_id PK, invoice_id FK, phone_number, status, sent_at, message_id)

AuditLog(log_id PK, user_id FK, action, table_name, record_id, logged_at)
`

---

## Normalization

### 5.1 Unnormalized Form (UNF)

`
LAB_RECORDS_UNF(
    record_id, customer_name, customer_phone, customer_address,
    operator_name, operator_email, operator_role,
    test_weight, test_purity, test_karat, test_charges, test_status, test_date,
    gold_rate_pkr, rate_source,
    invoice_total, invoice_pdf, whatsapp_status, whatsapp_sent_at
)
`

**Problems:** redundancy, update/insert/delete anomalies.

### 5.2 First Normal Form (1NF)

Atomic values only; one row per test; no repeating groups.

### 5.3 Second Normal Form (2NF)

Separate Customer, Users, Role, GoldRate, GoldTest, and Invoice tables. Non-key attributes depend on the full primary key of each table.

### 5.4 Third Normal Form (3NF)

Transitive dependencies removed:

- 
ole_name stored in Role (not in Users)
- Permissions via RolePermission
- WhatsApp and audit logs in separate tables

Final schema matches the relational schema above and is in **3NF**.

---

## Entity Summary

| Entity | Purpose | Relationships |
|--------|---------|---------------|
| **Customer** | Contact info | 1 customer → many tests |
| **GoldTest** | Purity test record | Links customer & operator |
| **Invoice** | Bill for a test | 1:1 with GoldTest |
| **GoldRate** | PKR per gram | Used by invoices |
| **Users** | Staff accounts | Belongs to Role |
| **WhatsAppDeliveryLog** | Invoice sharing log | Belongs to Invoice |
| **AuditLog** | Security audit trail | Belongs to Users |

---

## Assumptions

- One invoice is generated per completed gold test.
- Gold rate is fetched from API hourly; Admin may override manually.
- Operators perform tests; Accountants view and export reports.
- WhatsApp delivery status is logged per send attempt.
- Passwords are stored as hashes (not plain text).

---

## Getting Started (SSMS)

### Prerequisites

- SQL Server installed locally
- SQL Server Management Studio (SSMS)

### Step 1: Create the database

1. Open SSMS and connect to your SQL Server instance.
2. Open KBGoldLab_Database.sql.
3. Execute the script (F5).

This creates the database KBGoldLabDB with all tables and sample data.

### Step 2: Run practice queries

1. Open KBGoldLab_Practice_Queries.sql.
2. Execute queries individually or in batches.

### Practice queries include

| # | Topic |
|---|-------|
| Q1–Q3 | Basic SELECT |
| Q4–Q8 | INNER JOIN (multi-table) |
| Q9–Q12 | Aggregates & GROUP BY |
| Q13–Q15 | Subqueries |
| Q16–Q17 | Views |
| Q18–Q20 | Advanced joins & audit queries |

---

## Project Files

| File | Description |
|------|-------------|
| KBGoldLab_HardCopy_Report.docx | Hard-copy report (ERD, UML, schema, normalization) |
| KBGoldLab_Database.sql | Database creation script (DDL + sample data) |
| KBGoldLab_Practice_Queries.sql | SQL practice queries for SSMS |
| Project requirements.jpg | Project submission requirements |
| README.md | This file |

---

## Team

| Name | Roll No |
|------|---------|
| Muhammad Umar Adnan | F2024266564 |
| Saboor Arif | F2024266553 |
| Nauman Naseer | F2024266574 |

---

*Database Systems (LAB) — UMT*
