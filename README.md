# ERP Analytics & Transaction Management System  
**(SQL Server + Flask + HTML/CSS/JavaScript)**

---

## 📌 Project Overview

This project is a **mini ERP (Enterprise Resource Planning) system** built using **SQL Server**, **Flask (Python)**, and **Vanilla Frontend (HTML/CSS/JavaScript)**.

The system demonstrates **real-world enterprise database usage** by clearly separating:

- **Analytical Reporting (Window Functions)**
- **Transactional Business Operations (Stored Procedures)**
- **Clean, modular ERP-style UI**

The goal of this project is to showcase **advanced SQL skills**, **backend integration**, and **professional ERP architecture**.

---

## 🏗️ System Architecture

SQL Server (AdventureWorks2022)
|
| pyodbc
|
Flask Backend (REST APIs)
|
| fetch()
|
Frontend (HTML + CSS + JavaScript)

yaml
Copy code

---

## 📁 Project Structure

ERP_Project/
│
├── backend/
│ ├── app.py # Flask application (API routes)
│ ├── db.py # Database connection helper
│ └── config.py # SQL Server configuration
│
├── frontend/
│ ├── index.html # Dashboard / Navigation
│ ├── transactions.html # Transactional operations
│ ├── reports.html # Analytical reports
│ ├── script.js # Frontend logic (fetch + DOM)
│ └── style.css # UI styling
│
└── README.md

yaml
Copy code

---

## 🎯 Design Philosophy (ERP Best Practices)

The system is intentionally divided into **three clear layers**:

### 1️⃣ Dashboard (Navigation Only)
- Entry point to the system
- No data processing
- Redirects to:
  - Transactions
  - Reports

---

### 2️⃣ Transactions Page (Operational Layer)

Used for **business operations and parameter-based queries**.

Each stored procedure:
- Has its **own form**
- Accepts **user input**
- Executes on button click
- Displays result **below the form**
- No page reloads

#### 🔹 Transaction Categories

**A. Create / Update Operations**
- Update Product Price
- Reorder Inventory
- Cancel Sales Order
- Deactivate Product
- Create Sales Order

**B. Read + Parameter (Single Row)**
- Customer Last Purchase
- Customer Profile
- Daily Sales Validation
- Employee Sales Contribution

**C. Read + Parameter (Multiple Rows)**
- Supplier Purchase Summary
- Inventory Reorder Plan
- Sales Audit Reports

✔ Realistic ERP behavior  
✔ Immediate feedback  
✔ Clean UI flow  

---

### 3️⃣ Reports Page (Analytical Layer)

Used for **business intelligence and analytics**.

✔ No input fields  
✔ Dropdown-driven  
✔ Window function–based queries  
✔ Read-only reports  

---

## 📊 Analytical Reports (Window Functions)

These reports are implemented as **pure SQL queries (not stored procedures)** and are loaded dynamically.

| Report Name | SQL Concept Used |
|------------|------------------|
| Month-over-Month Revenue Growth | `LAG()` |
| Year-over-Year Revenue Growth | `LAG()`, Percentage Change |
| Top Products per Category | `RANK()`, `PARTITION BY` |
| Salesperson Performance Ranking | `RANK()` |
| Inventory Stock Aging | `ROW_NUMBER()` |
| Customer Purchase Frequency | `LAG()`, `DATEDIFF()` |
| Running Total of Revenue | `SUM() OVER()` |

📌 These queries represent **real enterprise analytics use cases**.

---

## 🔌 Backend API Design

### 🔹 Transaction Routes (With Parameters)

/customer-last-purchase
/update-product-price
/supplier-purchase-summary
/employee-performance
/reorder-inventory
/cancel-sales-order
/deactivate-product
/inventory-reorder-plan

graphql
Copy code

### 🔹 Analytical Report Routes (No Parameters)

/reports/mom_growth
/reports/yoy_growth
/reports/top_products
/reports/salesperson_rank
/reports/inventory_aging
/reports/purchase_frequency
/reports/running_total

yaml
Copy code

✔ JSON-only communication  
✔ Clean REST-style endpoints  
✔ CORS enabled  

---

## 🧠 Key SQL Concepts Demonstrated

- Stored Procedures
- Transactions & Error Handling
- Window Functions (`LAG`, `RANK`, `ROW_NUMBER`)
- Aggregations
- ERP-style data modeling
- Read vs Write separation
- Analytical vs Operational SQL

---

## 🛠️ Technology Stack

**Backend**
- Python
- Flask
- pyodbc

**Database**
- Microsoft SQL Server
- AdventureWorks2022

**Frontend**
- HTML5
- CSS3
- JavaScript (Fetch API)

---

## ✅ Features Highlights

✔ Professional ERP architecture  
✔ Clean UI with consistent behavior  
✔ Dynamic forms & reports  
✔ No page reloads  
✔ Strong SQL depth  
✔ Interview-ready project  

---

## 🚀 How to Run the Project

### 1️⃣ Database
- Install SQL Server
- Restore **AdventureWorks2022**
- Ensure stored procedures exist

### 2️⃣ Backend
```bash
cd backend
python app.py
Backend runs at:

cpp
Copy code
http://127.0.0.1:5000
3️⃣ Frontend
Open directly in browser:

bash
Copy code
frontend/index.html
```

---

© 2026 Piyush Anil Patil. All rights reserved.

This project is created for educational and portfolio purposes.
Unauthorized copying, redistribution, or commercial use without permission is prohibited.



