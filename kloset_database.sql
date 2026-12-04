-- ============================================================================
-- KLOSET Clothing & Footwear Retailer - MySQL Database Schema & Seed Data
-- ============================================================================

CREATE DATABASE IF NOT EXISTS kloset_retail_db;
USE kloset_retail_db;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS Stock_Transfers;
DROP TABLE IF EXISTS Production_Materials;
DROP TABLE IF EXISTS Raw_Materials;
DROP TABLE IF EXISTS Production;
DROP TABLE IF EXISTS Sales_Details;
DROP TABLE IF EXISTS Sales_Transactions;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Employee_Schedules;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Stores;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. STORES
CREATE TABLE Stores (
    Store_ID INT PRIMARY KEY,
    Store_Name VARCHAR(100) NOT NULL,
    Store_Type ENUM('Mall Kiosk', 'Standalone', 'Manufacturing Workshop') NOT NULL,
    Location VARCHAR(150) NOT NULL,
    Operating_Hours VARCHAR(100) NOT NULL,
    Contact_Number VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

-- 2. PRODUCTS
CREATE TABLE Products (
    Product_ID INT PRIMARY KEY,
    Product_Name VARCHAR(100) NOT NULL,
    Category ENUM('Clothing', 'Footwear', 'Accessories') NOT NULL,
    Size VARCHAR(20) NOT NULL,
    Color VARCHAR(30) NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    Product_Description VARCHAR(255)
) ENGINE=InnoDB;

-- 3. INVENTORY
CREATE TABLE Inventory (
    Inventory_ID INT PRIMARY KEY,
    Store_ID INT NOT NULL,
    Product_ID INT NOT NULL,
    Quantity_On_Hand INT NOT NULL DEFAULT 0 CHECK (Quantity_On_Hand >= 0),
    Reorder_Level INT NOT NULL DEFAULT 10 CHECK (Reorder_Level >= 0),
    Last_Updated DATETIME NOT NULL,
    UNIQUE KEY uq_store_product (Store_ID, Product_ID),
    FOREIGN KEY (Store_ID) REFERENCES Stores(Store_ID),
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID)
) ENGINE=InnoDB;

-- 4. EMPLOYEES
CREATE TABLE Employees (
    Employee_ID INT PRIMARY KEY,
    Store_ID INT NOT NULL,
    Employee_Name VARCHAR(100) NOT NULL,
    Position VARCHAR(50) NOT NULL,
    Contact_Number VARCHAR(20) NOT NULL,
    Employment_Status ENUM('Active', 'Inactive', 'Part-Time', 'On Leave') NOT NULL,
    FOREIGN KEY (Store_ID) REFERENCES Stores(Store_ID)
) ENGINE=InnoDB;

-- 5. EMPLOYEE_SCHEDULES
CREATE TABLE Employee_Schedules (
    Schedule_ID INT PRIMARY KEY,
    Employee_ID INT NOT NULL,
    Store_ID INT NOT NULL,
    Work_Date DATE NOT NULL,
    Shift_Start TIME NOT NULL,
    Shift_End TIME NOT NULL,
    Assigned_Duty VARCHAR(100) NOT NULL,
    FOREIGN KEY (Employee_ID) REFERENCES Employees(Employee_ID),
    FOREIGN KEY (Store_ID) REFERENCES Stores(Store_ID)
) ENGINE=InnoDB;

-- 6. CUSTOMERS
CREATE TABLE Customers (
    Customer_ID INT PRIMARY KEY,
    Customer_Name VARCHAR(100) NOT NULL,
    Contact_Number VARCHAR(20),
    Email VARCHAR(100),
    Registered_Date DATE NOT NULL
) ENGINE=InnoDB;

-- 7. SALES_TRANSACTIONS
CREATE TABLE Sales_Transactions (
    Transaction_ID INT PRIMARY KEY,
    Store_ID INT NOT NULL,
    Customer_ID INT,
    Employee_ID INT,
    Transaction_Date DATETIME NOT NULL,
    Total_Amount DECIMAL(10,2) NOT NULL CHECK (Total_Amount >= 0),
    Payment_Method ENUM('Cash', 'Card', 'E-wallet') NOT NULL,
    Order_Status ENUM('Completed', 'Exchanged', 'Returned', 'Voided') NOT NULL DEFAULT 'Completed',
    FOREIGN KEY (Store_ID) REFERENCES Stores(Store_ID),
    FOREIGN KEY (Customer_ID) REFERENCES Customers(Customer_ID),
    FOREIGN KEY (Employee_ID) REFERENCES Employees(Employee_ID)
) ENGINE=InnoDB;

-- 8. SALES_DETAILS
CREATE TABLE Sales_Details (
    SalesDetail_ID INT PRIMARY KEY,
    Transaction_ID INT NOT NULL,
    Product_ID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    Unit_Price DECIMAL(10,2) NOT NULL CHECK (Unit_Price >= 0),
    Subtotal DECIMAL(10,2) NOT NULL CHECK (Subtotal >= 0),
    Return_Exchange_Note VARCHAR(200),
    FOREIGN KEY (Transaction_ID) REFERENCES Sales_Transactions(Transaction_ID),
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID)
) ENGINE=InnoDB;

-- 9. PRODUCTION
CREATE TABLE Production (
    Production_ID INT PRIMARY KEY,
    Product_ID INT NOT NULL,
    Workshop_Store_ID INT NOT NULL,
    Supervisor_Employee_ID INT,
    Quantity_Produced INT NOT NULL CHECK (Quantity_Produced >= 0),
    Production_Date DATE NOT NULL,
    Production_Status ENUM('Planned', 'In Progress', 'Completed') NOT NULL,
    Quality_Status ENUM('Passed', 'Rejected', 'For Inspection') NOT NULL,
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID),
    FOREIGN KEY (Workshop_Store_ID) REFERENCES Stores(Store_ID),
    FOREIGN KEY (Supervisor_Employee_ID) REFERENCES Employees(Employee_ID)
) ENGINE=InnoDB;

-- 10. RAW_MATERIALS
CREATE TABLE Raw_Materials (
    Material_ID INT PRIMARY KEY,
    Material_Name VARCHAR(100) NOT NULL,
    Material_Type VARCHAR(50) NOT NULL,
    Available_Quantity DECIMAL(10,2) NOT NULL CHECK (Available_Quantity >= 0),
    Unit_Of_Measurement VARCHAR(30) NOT NULL,
    Reorder_Level DECIMAL(10,2) NOT NULL CHECK (Reorder_Level >= 0)
) ENGINE=InnoDB;

-- 11. PRODUCTION_MATERIALS
CREATE TABLE Production_Materials (
    Production_Material_ID INT PRIMARY KEY,
    Production_ID INT NOT NULL,
    Material_ID INT NOT NULL,
    Quantity_Used DECIMAL(10,2) NOT NULL CHECK (Quantity_Used > 0),
    FOREIGN KEY (Production_ID) REFERENCES Production(Production_ID),
    FOREIGN KEY (Material_ID) REFERENCES Raw_Materials(Material_ID)
) ENGINE=InnoDB;

-- 12. STOCK_TRANSFERS
CREATE TABLE Stock_Transfers (
    Transfer_ID INT PRIMARY KEY,
    Product_ID INT NOT NULL,
    Source_Store_ID INT NOT NULL,
    Destination_Store_ID INT NOT NULL,
    Quantity_Transferred INT NOT NULL CHECK (Quantity_Transferred > 0),
    Transfer_Date DATETIME NOT NULL,
    Transfer_Status ENUM('Pending', 'In Transit', 'Completed', 'Cancelled') NOT NULL,
    CHECK (Source_Store_ID <> Destination_Store_ID),
    FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID),
    FOREIGN KEY (Source_Store_ID) REFERENCES Stores(Store_ID),
    FOREIGN KEY (Destination_Store_ID) REFERENCES Stores(Store_ID)
) ENGINE=InnoDB;

-- SEED DATA: STORES
INSERT INTO Stores VALUES
(1, 'KLOSET Central Workshop & Stockroom', 'Manufacturing Workshop', '142 Industrial Ave, Bagumbayan, Quezon City', '07:00 - 19:00', '+63-2-8911-2201'),
(2, 'KLOSET SM North EDSA Kiosk', 'Mall Kiosk', 'Level 2 City Center, SM North EDSA, Quezon City', '10:00 - 21:00', '+63-2-8911-2202'),
(3, 'KLOSET Trinoma Kiosk', 'Mall Kiosk', 'Level 1 Activity Wing, TriNoma, Quezon City', '10:00 - 21:00', '+63-2-8911-2203'),
(4, 'KLOSET BGC High Street Flagship', 'Standalone', 'B7 Bonifacio High Street, BGC, Taguig City', '10:00 - 22:00', '+63-2-8911-2204'),
(5, 'KLOSET Eastwood Mall Kiosk', 'Mall Kiosk', '2F Eastwood Mall, Libis, Quezon City', '10:00 - 22:00', '+63-2-8911-2205'),
(6, 'KLOSET Megamall Atrium Store', 'Standalone', 'Upper Ground Bldg A, SM Megamall, Mandaluyong', '10:00 - 21:00', '+63-2-8911-2206'),
(7, 'KLOSET Katipunan Avenue Store', 'Standalone', '218 Katipunan Ave, Loyola Heights, Quezon City', '09:30 - 20:30', '+63-2-8911-2207'),
(8, 'KLOSET Gateway Mall Kiosk', 'Mall Kiosk', '2F Gateway Mall 2, Araneta City, Quezon City', '10:00 - 21:00', '+63-2-8911-2208');

-- SEED DATA: PRODUCTS
INSERT INTO Products VALUES
(101, 'Everyday Heavyweight Tee', 'Clothing', 'S', 'Off-White', 699.00, 'Breathable 240gsm cotton casual t-shirt produced in-house'),
(102, 'Everyday Heavyweight Tee', 'Clothing', 'M', 'Off-White', 699.00, 'Breathable 240gsm cotton casual t-shirt produced in-house'),
(103, 'Everyday Heavyweight Tee', 'Clothing', 'L', 'Charcoal Black', 699.00, 'Breathable 240gsm cotton casual t-shirt produced in-house'),
(104, 'Everyday Heavyweight Tee', 'Clothing', 'XL', 'Olive Sage', 699.00, 'Breathable 240gsm cotton casual t-shirt produced in-house'),
(105, 'Relaxed Chino Pants', 'Clothing', '30', 'Khaki Sand', 1499.00, 'Tailored cotton-twill straight-leg chino trousers'),
(106, 'Relaxed Chino Pants', 'Clothing', '32', 'Midnight Navy', 1499.00, 'Tailored cotton-twill straight-leg chino trousers'),
(107, 'Relaxed Chino Pants', 'Clothing', '34', 'Espresso Brown', 1499.00, 'Tailored cotton-twill straight-leg chino trousers'),
(108, 'Urban Windbreaker Jacket', 'Clothing', 'M', 'Slate Blue', 2199.00, 'Water-resistant lightweight zip jacket with lined hood'),
(109, 'Urban Windbreaker Jacket', 'Clothing', 'L', 'Carbon Black', 2199.00, 'Water-resistant lightweight zip jacket with lined hood'),
(110, 'Breezy Linen Midi Dress', 'Clothing', 'S', 'Terracotta', 1799.00, 'Relaxed-fit linen-blend dress with side pockets'),
(111, 'Breezy Linen Midi Dress', 'Clothing', 'M', 'Cream Ivory', 1799.00, 'Relaxed-fit linen-blend dress with side pockets'),
(112, 'Breezy Linen Midi Dress', 'Clothing', 'L', 'Sage Green', 1799.00, 'Relaxed-fit linen-blend dress with side pockets'),
(113, 'Atelier Oxford Shirt', 'Clothing', 'M', 'Sky Blue', 1299.00, 'Crisp button-down woven oxford shirt for smart-casual wear'),
(114, 'Atelier Oxford Shirt', 'Clothing', 'L', 'Crisp White', 1299.00, 'Crisp button-down woven oxford shirt for smart-casual wear'),
(115, 'Stride Court Leather Sneakers', 'Footwear', '38', 'White / Gum', 2899.00, 'Hand-stitched full-grain leather low-top sneakers with rubber sole'),
(116, 'Stride Court Leather Sneakers', 'Footwear', '40', 'White / Gum', 2899.00, 'Hand-stitched full-grain leather low-top sneakers with rubber sole'),
(117, 'Stride Court Leather Sneakers', 'Footwear', '42', 'Triple White', 2899.00, 'Hand-stitched full-grain leather low-top sneakers with rubber sole'),
(118, 'Terra Molded Slide Sandals', 'Footwear', '37', 'Sandstone', 999.00, 'Contoured EVA & rubber footbed sandals for daily comfort'),
(119, 'Terra Molded Slide Sandals', 'Footwear', '39', 'Obsidian', 999.00, 'Contoured EVA & rubber footbed sandals for daily comfort'),
(120, 'Terra Molded Slide Sandals', 'Footwear', '41', 'Obsidian', 999.00, 'Contoured EVA & rubber footbed sandals for daily comfort'),
(121, 'Heritage Chelsea Boots', 'Footwear', '41', 'Chestnut', 3499.00, 'Pull-on leather Chelsea boots with elastic side gussets'),
(122, 'Heritage Chelsea Boots', 'Footwear', '43', 'Dark Espresso', 3499.00, 'Pull-on leather Chelsea boots with elastic side gussets'),
(123, 'Woven Canvas Tote Bag', 'Accessories', 'One Size', 'Natural / Black', 899.00, 'Heavy canvas everyday tote with reinforced straps'),
(124, 'Full-Grain Leather Belt', 'Accessories', 'M/L', 'Cognac Tan', 799.00, '35mm stitched leather belt with brushed metal buckle');

-- SEED DATA: INVENTORY
INSERT INTO Inventory VALUES
(1, 1, 101, 95, 30, '2026-12-01 08:00:00'),
(2, 1, 102, 110, 30, '2026-12-01 08:00:00'),
(3, 1, 103, 85, 30, '2026-12-01 08:00:00'),
(4, 1, 106, 70, 25, '2026-12-01 08:00:00'),
(5, 1, 110, 60, 25, '2026-12-01 08:00:00'),
(6, 1, 115, 50, 20, '2026-12-01 08:00:00'),
(7, 1, 116, 55, 20, '2026-12-01 08:00:00'),
(8, 1, 118, 80, 25, '2026-12-01 08:00:00'),
(9, 1, 121, 40, 15, '2026-12-01 08:00:00'),
(10, 1, 123, 88, 25, '2026-12-01 08:00:00'),
(11, 2, 101, 14, 6, '2026-12-02 10:15:00'),
(12, 2, 102, 3, 6, '2026-12-02 10:15:00'),
(13, 2, 116, 3, 6, '2026-12-02 10:15:00'),
(14, 2, 118, 12, 6, '2026-12-02 10:15:00'),
(15, 3, 103, 16, 6, '2026-12-02 10:30:00'),
(16, 3, 115, 11, 6, '2026-12-02 10:30:00'),
(17, 3, 122, 7, 5, '2026-12-02 10:30:00'),
(18, 4, 110, 22, 10, '2026-12-02 11:00:00'),
(19, 4, 106, 19, 10, '2026-12-02 11:00:00'),
(20, 4, 121, 14, 8, '2026-12-02 11:00:00'),
(21, 4, 117, 15, 8, '2026-12-02 11:00:00'),
(22, 5, 104, 13, 6, '2026-12-02 11:20:00'),
(23, 5, 114, 9, 6, '2026-12-02 11:20:00'),
(24, 6, 111, 18, 10, '2026-12-02 11:45:00'),
(25, 6, 108, 12, 10, '2026-12-02 11:45:00'),
(26, 7, 113, 17, 10, '2026-12-02 12:00:00'),
(27, 7, 123, 15, 8, '2026-12-02 12:00:00'),
(28, 8, 112, 10, 6, '2026-12-02 12:15:00'),
(29, 8, 120, 8, 6, '2026-12-02 12:15:00'),
(30, 8, 124, 12, 6, '2026-12-02 12:15:00');

-- SEED DATA: EMPLOYEES
INSERT INTO Employees VALUES
(1, 1, 'Roberto Santos', 'Production Manager', '+63-917-501-1001', 'Active'),
(2, 1, 'Marites Villanueva', 'Quality Inspector', '+63-917-501-1002', 'Active'),
(3, 1, 'Danilo Cruz', 'Production Worker', '+63-917-501-1003', 'Active'),
(4, 1, 'Jerome Bautista', 'Production Worker', '+63-917-501-1004', 'Active'),
(5, 1, 'Carmela Reyes', 'Inventory Manager', '+63-917-501-1005', 'Active'),
(6, 4, 'Patricia Mendoza', 'Store Manager', '+63-917-501-1006', 'Active'),
(7, 4, 'Kenneth Navarro', 'Sales Staff / Cashier', '+63-917-501-1007', 'Active'),
(8, 4, 'Angelica Flores', 'Sales Staff / Cashier', '+63-917-501-1008', 'Active'),
(9, 2, 'Jessa Marie Ramos', 'Store Manager', '+63-917-501-1009', 'Active'),
(10, 2, 'Christian Dela Cruz', 'Sales Staff / Cashier', '+63-917-501-1010', 'Active'),
(11, 3, 'Paolo Aquino', 'Store Manager', '+63-917-501-1011', 'Active'),
(12, 3, 'Kristine Lim', 'Sales Staff / Cashier', '+63-917-501-1012', 'Active'),
(13, 5, 'Bianca Castillo', 'Sales Staff / Cashier', '+63-917-501-1013', 'Part-Time'),
(14, 5, 'Ramon Gonzales', 'Sales Staff / Cashier', '+63-917-501-1014', 'Active'),
(15, 6, 'Nicole Morales', 'Store Manager', '+63-917-501-1015', 'Active'),
(16, 6, 'Vincent Torres', 'Sales Staff / Cashier', '+63-917-501-1016', 'Active'),
(17, 6, 'Shiela Mae Tan', 'Sales Staff / Cashier', '+63-917-501-1017', 'Active'),
(18, 7, 'Gabriel Mercado', 'Store Manager', '+63-917-501-1018', 'Active'),
(19, 7, 'Clarissa Soriano', 'Sales Staff / Cashier', '+63-917-501-1019', 'Part-Time'),
(20, 8, 'Adrianne Velasco', 'Sales Staff / Cashier', '+63-917-501-1020', 'Active');

-- SEED DATA: EMPLOYEE_SCHEDULES
INSERT INTO Employee_Schedules VALUES
(1, 1, 1, '2026-12-02', '07:30:00', '16:30:00', 'Production Planning & Batch Supervision'),
(2, 2, 1, '2026-12-02', '07:30:00', '16:30:00', 'Quality Inspection & Packaging Check'),
(3, 3, 1, '2026-12-02', '07:30:00', '16:30:00', 'Garment Cutting & Sewing Assembly'),
(4, 4, 1, '2026-12-02', '07:30:00', '16:30:00', 'Footwear Lasting & Sole Bonding'),
(5, 5, 1, '2026-12-02', '08:00:00', '17:00:00', 'Stockroom Audit & Inter-Store Dispatch'),
(6, 6, 4, '2026-12-02', '10:00:00', '19:00:00', 'Store Supervision & Daily Sales Review'),
(7, 7, 4, '2026-12-02', '10:00:00', '19:00:00', 'Cashiering & POS Checkout'),
(8, 8, 4, '2026-12-02', '12:30:00', '21:30:00', 'Customer Assistance, Fitting & Closing'),
(9, 9, 2, '2026-12-02', '10:00:00', '19:00:00', 'Kiosk Operations & Low-Stock Request'),
(10, 10, 2, '2026-12-02', '10:00:00', '19:00:00', 'Cashiering & Inventory Checking'),
(11, 11, 3, '2026-12-02', '10:30:00', '19:30:00', 'Kiosk Display & Staff Supervision'),
(12, 12, 3, '2026-12-02', '12:00:00', '21:00:00', 'POS Sales & Customer Exchanges'),
(13, 15, 6, '2026-12-02', '10:00:00', '19:00:00', 'Branch Operations & Stock Replenishment'),
(14, 16, 6, '2026-12-02', '10:00:00', '19:00:00', 'Cashiering & Customer Assistance'),
(15, 18, 7, '2026-12-02', '09:30:00', '18:30:00', 'Store Opening, Display & Sales Report');

-- SEED DATA: CUSTOMERS
INSERT INTO Customers VALUES
(1, 'Sophia Alcantara', '+63-918-200-0001', 'sophia.alcantara@example.ph', '2026-01-15'),
(2, 'Miguelito Fernandez', '+63-918-200-0002', 'm.fernandez@example.ph', '2026-02-04'),
(3, 'Katrina Domingo', '+63-918-200-0003', 'katrina.domingo@example.ph', '2026-03-19'),
(4, 'Nathaniel Ocampo', '+63-918-200-0004', 'n.ocampo@example.ph', '2026-04-11'),
(5, 'Hannah Mae Pascual', '+63-918-200-0005', 'hannah.pascual@example.ph', '2026-05-22'),
(6, 'Joshua David', '+63-918-200-0006', 'joshua.david@example.ph', '2026-06-08'),
(7, 'Bea Santiago', '+63-918-200-0007', 'bea.santiago@example.ph', '2026-07-14'),
(8, 'Carlito Mendoza', '+63-918-200-0008', 'carlito.m@example.ph', '2026-08-29'),
(9, 'Tricia Villanueva', '+63-918-200-0009', 'tricia.v@example.ph', '2026-09-03'),
(10, 'Daniela Rivera', '+63-918-200-0010', 'daniela.rivera@example.ph', '2026-09-27'),
(11, 'Martin Lopez', '+63-918-200-0011', 'martin.lopez@example.ph', '2026-10-12'),
(12, 'Camille Garcia', '+63-918-200-0012', 'camille.garcia@example.ph', '2026-10-30'),
(13, 'Rafaelito Cruz', '+63-918-200-0013', 'rafael.cruz@example.ph', '2026-11-05'),
(14, 'Alyssa Marie Santos', '+63-918-200-0014', 'alyssa.santos@example.ph', '2026-11-18'),
(15, 'Walk-In Guest', NULL, NULL, '2026-12-01');

-- SEED DATA: SALES_TRANSACTIONS
INSERT INTO Sales_Transactions VALUES
(5001, 4, 1, 7, '2026-11-25 14:15:00', 2798.00, 'Card', 'Completed'),
(5002, 4, 2, 8, '2026-11-25 16:40:00', 3696.00, 'E-wallet', 'Completed'),
(5003, 2, 3, 10, '2026-11-26 11:20:00', 1598.00, 'Cash', 'Completed'),
(5004, 3, 4, 12, '2026-11-26 15:05:00', 3598.00, 'Card', 'Exchanged'),
(5005, 6, 5, 16, '2026-11-27 13:50:00', 2798.00, 'E-wallet', 'Completed'),
(5006, 6, 6, 17, '2026-11-27 18:10:00', 3698.00, 'Cash', 'Completed'),
(5007, 7, 7, 19, '2026-11-28 10:45:00', 3497.00, 'E-wallet', 'Completed'),
(5008, 5, 8, 13, '2026-11-28 17:25:00', 1398.00, 'Cash', 'Completed'),
(5009, 8, 9, 20, '2026-11-29 12:30:00', 2798.00, 'Card', 'Completed'),
(5010, 4, 10, 7, '2026-11-29 15:55:00', 4798.00, 'Card', 'Completed'),
(5011, 2, 11, 10, '2026-11-30 11:10:00', 3698.00, 'E-wallet', 'Completed'),
(5012, 3, 12, 12, '2026-11-30 14:45:00', 4298.00, 'Cash', 'Returned'),
(5013, 6, 13, 16, '2026-12-01 13:20:00', 4297.00, 'Card', 'Completed'),
(5014, 7, 14, 19, '2026-12-01 16:05:00', 2698.00, 'E-wallet', 'Completed'),
(5015, 2, 15, 10, '2026-12-01 19:30:00', 1998.00, 'Cash', 'Completed'),
(5016, 4, 1, 8, '2026-12-02 10:50:00', 3598.00, 'Card', 'Completed'),
(5017, 5, 3, 14, '2026-12-02 13:15:00', 2798.00, 'E-wallet', 'Completed'),
(5018, 8, 15, 20, '2026-12-02 15:40:00', 2197.00, 'Cash', 'Completed');

-- SEED DATA: SALES_DETAILS
INSERT INTO Sales_Details VALUES
(1, 5001, 110, 1, 1799.00, 1799.00, NULL),
(2, 5001, 118, 1, 999.00, 999.00, NULL),
(3, 5002, 102, 2, 699.00, 1398.00, NULL),
(4, 5002, 106, 1, 1499.00, 1499.00, NULL),
(5, 5002, 124, 1, 799.00, 799.00, NULL),
(6, 5003, 101, 1, 699.00, 699.00, NULL),
(7, 5003, 123, 1, 899.00, 899.00, NULL),
(8, 5004, 115, 1, 2899.00, 2899.00, 'Exchanged size 38 for size 40'),
(9, 5004, 103, 1, 699.00, 699.00, NULL),
(10, 5005, 111, 1, 1799.00, 1799.00, NULL),
(11, 5005, 119, 1, 999.00, 999.00, NULL),
(12, 5006, 108, 1, 2199.00, 2199.00, NULL),
(13, 5006, 105, 1, 1499.00, 1499.00, NULL),
(14, 5007, 113, 2, 1299.00, 2598.00, NULL),
(15, 5007, 123, 1, 899.00, 899.00, NULL),
(16, 5008, 104, 2, 699.00, 1398.00, NULL),
(17, 5009, 112, 1, 1799.00, 1799.00, NULL),
(18, 5009, 120, 1, 999.00, 999.00, NULL),
(19, 5010, 121, 1, 3499.00, 3499.00, NULL),
(20, 5010, 114, 1, 1299.00, 1299.00, NULL),
(21, 5011, 109, 1, 2199.00, 2199.00, NULL),
(22, 5011, 107, 1, 1499.00, 1499.00, NULL),
(23, 5012, 122, 1, 3499.00, 3499.00, 'Returned due to fit preference; refunded'),
(24, 5012, 124, 1, 799.00, 799.00, NULL),
(25, 5013, 116, 1, 2899.00, 2899.00, NULL),
(26, 5013, 102, 1, 699.00, 699.00, NULL),
(27, 5013, 101, 1, 699.00, 699.00, NULL),
(28, 5014, 110, 1, 1799.00, 1799.00, NULL),
(29, 5014, 123, 1, 899.00, 899.00, NULL),
(30, 5015, 118, 2, 999.00, 1998.00, NULL),
(31, 5016, 117, 1, 2899.00, 2899.00, NULL),
(32, 5016, 103, 1, 699.00, 699.00, NULL),
(33, 5017, 114, 1, 1299.00, 1299.00, NULL),
(34, 5017, 106, 1, 1499.00, 1499.00, NULL),
(35, 5018, 101, 1, 699.00, 699.00, NULL),
(36, 5018, 102, 1, 699.00, 699.00, NULL),
(37, 5018, 124, 1, 799.00, 799.00, NULL);

-- SEED DATA: RAW_MATERIALS
INSERT INTO Raw_Materials VALUES
(1, 'Heavyweight Combed Cotton Fabric', 'Fabric', 850.00, 'Meters', 200.00),
(2, 'Washed Linen-Cotton Blend', 'Fabric', 420.00, 'Meters', 120.00),
(3, 'Stretch Twill Chino Fabric', 'Fabric', 510.00, 'Meters', 150.00),
(4, 'Water-Repellent Ripstop Nylon', 'Fabric', 180.00, 'Meters', 100.00),
(5, 'Full-Grain Cowhide Leather', 'Leather', 1450.00, 'Sq. Feet', 400.00),
(6, 'Vulcanized Gum & EVA Sole Sheets', 'Rubber', 620.00, 'Sheets', 150.00),
(7, 'High-Tenacity Polyester Thread', 'Thread', 340.00, 'Spools', 80.00),
(8, 'Brass Zippers & Snap Buttons', 'Hardware', 2800.00, 'Pieces', 500.00),
(9, 'Recycled Kraft Shoe & Apparel Boxes', 'Packaging', 1950.00, 'Boxes', 400.00),
(10, 'Woven Neck Labels & Care Tags', 'Packaging', 4500.00, 'Pieces', 1000.00);

-- SEED DATA: PRODUCTION
INSERT INTO Production VALUES
(9001, 102, 1, 1, 150, '2026-11-18', 'Completed', 'Passed'),
(9002, 103, 1, 1, 120, '2026-11-19', 'Completed', 'Passed'),
(9003, 106, 1, 1, 90, '2026-11-21', 'Completed', 'Passed'),
(9004, 110, 1, 1, 75, '2026-11-23', 'Completed', 'Passed'),
(9005, 115, 1, 1, 60, '2026-11-25', 'Completed', 'Passed'),
(9006, 116, 1, 1, 65, '2026-11-26', 'Completed', 'Passed'),
(9007, 118, 1, 1, 110, '2026-11-27', 'Completed', 'Passed'),
(9008, 121, 1, 1, 40, '2026-11-28', 'Completed', 'For Inspection'),
(9009, 108, 1, 1, 55, '2026-11-29', 'Completed', 'Passed'),
(9010, 113, 1, 1, 80, '2026-11-30', 'In Progress', 'For Inspection'),
(9011, 123, 1, 1, 100, '2026-12-01', 'Completed', 'Passed'),
(9012, 104, 1, 1, 130, '2026-12-02', 'Planned', 'For Inspection');

-- SEED DATA: PRODUCTION_MATERIALS
INSERT INTO Production_Materials VALUES
(1, 9001, 1, 180.00),
(2, 9001, 7, 15.00),
(3, 9001, 9, 150.00),
(4, 9002, 1, 145.00),
(5, 9002, 7, 12.00),
(6, 9003, 3, 135.00),
(7, 9003, 8, 90.00),
(8, 9004, 2, 150.00),
(9, 9004, 10, 75.00),
(10, 9005, 5, 240.00),
(11, 9005, 6, 60.00),
(12, 9005, 9, 60.00),
(13, 9007, 6, 110.00),
(14, 9009, 4, 85.00),
(15, 9011, 1, 120.00);

-- SEED DATA: STOCK_TRANSFERS
INSERT INTO Stock_Transfers VALUES
(7001, 102, 1, 2, 20, '2026-11-24 09:30:00', 'Completed'),
(7002, 110, 1, 4, 15, '2026-11-25 10:15:00', 'Completed'),
(7003, 115, 1, 3, 12, '2026-11-26 11:00:00', 'Completed'),
(7004, 106, 1, 6, 18, '2026-11-27 08:45:00', 'Completed'),
(7005, 108, 1, 7, 10, '2026-11-28 14:20:00', 'Completed'),
(7006, 118, 1, 5, 15, '2026-11-29 13:10:00', 'In Transit'),
(7007, 123, 1, 8, 20, '2026-11-30 16:00:00', 'Completed'),
(7008, 101, 4, 2, 8, '2026-12-01 11:40:00', 'Completed'),
(7009, 116, 1, 2, 10, '2026-12-02 09:00:00', 'Pending'),
(7010, 114, 1, 6, 14, '2026-12-02 10:30:00', 'In Transit');