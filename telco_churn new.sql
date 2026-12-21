CREATE DATABASE telecom_churn;
USE telecom_churn;
SHOW DATABASES;
SELECT COUNT(*) 
FROM telco_churn_raw;
DESCRIBE telco_churn_raw;

SELECT *
FROM telco_churn_raw
WHERE TotalCharges = '';
SELECT * FROM telco_churn_raw;
SELECT COUNT(*)
FROM telco_churn_raw
WHERE TotalCharges IS NULL
OR TRIM(TotalCharges) = '';
--  so here it contains 11 missing values
-- in total charges column
UPDATE telco_churn_raw
SET TotalCharges = NULL
WHERE TRIM(TotalCharges) = '';
-- this sets the empty spaces in total charges columns
-- to null
-- on counting we got 11 null values there
 --  already the datatype of total charges is text
 -- but we need to convert them to decimels
ALTER TABLE telco_churn_raw
MODIFY TotalCharges DECIMAL(10,2) NULL; 

--  here all the datatypes are required to change 
ALTER TABLE telco_churn_raw
MODIFY SeniorCitizen TINYINT; -- suitable for storing small whole numbers ...alter
-- bigint can store large numbers ...not needed here 

ALTER TABLE telco_churn_raw
MODIFY tenure INT; -- because it requires whole numbers
-- not decimal values

ALTER TABLE telco_churn_raw
MODIFY MonthlyCharges DECIMAL(10,2); -- changed  to monthly
-- amount paid by customers so it should be decimal 

-- to check duplicate customer id'savepoint
SELECT customerID,COUNT(*) 
FROM telco_churn_raw
GROUP BY customerID
HAVING  COUNT(*) > 1; --  here no duplictate customerid 
--  is found

-- to check any missing value is found in every column
SELECT
    SUM(customerID IS NULL) AS missing_customerID,
    SUM(gender IS NULL) AS missing_gender,
    SUM(SeniorCitizen IS NULL) AS missing_SeniorCitizen,
    SUM(Partner IS NULL) AS missing_Partner,
    SUM(Dependents IS NULL) AS missing_Dependents,
    SUM(tenure IS NULL) AS missing_tenure,
    SUM(PhoneService IS NULL) AS missing_PhoneService,
    SUM(MultipleLines IS NULL) AS missing_MultipleLines,
    SUM(InternetService IS NULL) AS missing_InternetService,
    SUM(OnlineSecurity IS NULL) AS missing_OnlineSecurity,
    SUM(OnlineBackup IS NULL) AS missing_OnlineBackup,
    SUM(DeviceProtection IS NULL) AS missing_DeviceProtection,
    SUM(TechSupport IS NULL) AS missing_TechSupport,
    SUM(StreamingTV IS NULL) AS missing_StreamingTV,
    SUM(StreamingMovies IS NULL) AS missing_StreamingMovies,
    SUM(Contract IS NULL) AS missing_Contract,
    SUM(PaperlessBilling IS NULL) AS missing_PaperlessBilling,
    SUM(PaymentMethod IS NULL) AS missing_PaymentMethod,
    SUM(MonthlyCharges IS NULL) AS missing_MonthlyCharges,
    SUM(TotalCharges IS NULL) AS missing_TotalCharges,
    SUM(Churn IS NULL) AS missing_Churn
FROM telco_churn_raw; --  here  there is only null values 
--  in totalcharges column
-- this are not removed because this customers have zero
-- months of tenure(they just joined the company)
-- so they doesnt completed any moths of service so their 
-- total charges are null
-- Since these customers had zero tenure,
--  I retained the records and handled the missing
--  values without deleting customer information.

-- data cleaning checking inconsistent values
-- 1)check gender
 SELECT DISTINCT gender
FROM telco_churn_raw; 

-- 2)check seniorcitizen
SELECT DISTINCT SeniorCitizen
FROM telco_churn_raw;

-- 3)check partner
SELECT DISTINCT Partner
FROM telco_churn_raw;

-- 4)check dependends
SELECT DISTINCT Dependents
FROM telco_churn_raw;

-- 5)check phone service
SELECT DISTINCT PhoneService
FROM telco_churn_raw;

-- 6)check multiple lines
SELECT DISTINCT
 MultipleLines
 FROM telco_churn_raw;
 
 -- 7)check internet service
 SELECT DISTINCT InternetService
FROM telco_churn_raw;

-- 8)check onlinesecurity
SELECT DISTINCT OnlineSecurity
FROM telco_churn_raw;

-- 9)check onlinebackup
SELECT DISTINCT OnlineBackup
FROM telco_churn_raw;

-- 10)check DeviceProtection
SELECT DISTINCT DeviceProtection
FROM telco_churn_raw;

-- 11)check techsupport
SELECT DISTINCT TechSupport
FROM telco_churn_raw;

-- 12)check streaming TV
SELECT DISTINCT StreamingTV
FROM telco_churn_raw;

-- 13)check streaming movies
SELECT DISTINCT StreamingMovies
FROM telco_churn_raw;

-- 14)check contract
SELECT DISTINCT Contract
 FROM telco_churn_raw;  
 
 -- 15)check paperless billing
SELECT DISTINCT PaperlessBilling 
FROM telco_churn_raw; 

-- 16)check payment method
SELECT DISTINCT PaymentMethod 
FROM telco_churn_raw;

-- 17)check churn
SELECT DISTINCT Churn 
FROM telco_churn_raw;

-- check tenure
SELECT
    MIN(tenure) AS Minimum_Tenure,
    MAX(tenure) AS Maximum_Tenure
FROM telco_churn_raw; --  min value means
-- some customers just joined
-- max means lober service providing customers are
-- there for 6 years 

-- check monthly charges
SELECT
    MIN(MonthlyCharges) AS Minimum_Charges,
    MAX(MonthlyCharges) AS Maximum_Charges
FROM telco_churn_raw;  --  min and mx means
-- the lowest and highest amount charged to a customer

-- check total charges
SELECT
    MIN(TotalCharges) AS Minimum_Total,
    MAX(TotalCharges) AS Maximum_Total
FROM telco_churn_raw; -- min and max means
-- the lowest and highest amount paid by a customer

-- creating four tables
-- 1)Customers table
 CREATE TABLE Customers (
    customerID VARCHAR(20) PRIMARY KEY,
    gender VARCHAR(10),
    SeniorCitizen TINYINT,
    Partner VARCHAR(5),
    Dependents VARCHAR(5),
    tenure INT
); -- It stores basic customer information
--  separately from service and billing details.

-- so here needed to be inserted data from 
-- telco real table
INSERT INTO Customers (customerID,gender,
SeniorCitizen,Partner,Dependents,tenure)
SELECT customerID,gender,SeniorCitizen,Partner
,Dependents,tenure
FROM telco_churn_raw;

SELECT COUNT(*)
FROM Customers; -- 7043 customer details were there

-- 2) service table
CREATE TABLE Services (
    customerID VARCHAR(20) PRIMARY KEY,
    PhoneService VARCHAR(5),
    MultipleLines VARCHAR(25),
    InternetService VARCHAR(20),
    OnlineSecurity VARCHAR(25),
    OnlineBackup VARCHAR(25),
    DeviceProtection VARCHAR(25),
    TechSupport VARCHAR(25),
    StreamingTV VARCHAR(25),
    StreamingMovies VARCHAR(25),
    FOREIGN KEY (customerID) REFERENCES Customers(customerID)
); -- This table will store the services
 -- used by each customer.

--  insert data
INSERT INTO Services (customerID,PhoneService,MultipleLines,
    InternetService,OnlineSecurity,OnlineBackup,
    DeviceProtection,TechSupport,StreamingTV,StreamingMovies)
SELECT
    customerID,PhoneService,MultipleLines,
    InternetService,OnlineSecurity,OnlineBackup,DeviceProtection,
    TechSupport,StreamingTV,StreamingMovies
FROM telco_churn_raw;

-- 3)billing table
-- this stores customers billing information
 CREATE TABLE Billing (customerID VARCHAR(20) PRIMARY KEY,
    PaperlessBilling VARCHAR(5),MonthlyCharges DECIMAL(10,2),
    TotalCharges DECIMAL(10,2),PaymentMethod VARCHAR(40),
    FOREIGN KEY (customerID) REFERENCES Customers(customerID)
);  

-- insert data
INSERT INTO Billing (
    customerID,PaperlessBilling,MonthlyCharges,
    TotalCharges,PaymentMethod)
SELECT
    customerID,PaperlessBilling,MonthlyCharges,TotalCharges,
    PaymentMethod
FROM telco_churn_raw;

-- 4) Contracts table
 -- This table stores contract and customer churn information.
 CREATE TABLE Contracts (
    customerID VARCHAR(20) PRIMARY KEY,Contract VARCHAR(20),
    Churn VARCHAR(5),
    FOREIGN KEY (customerID) REFERENCES Customers(customerID)
);

-- insert data
INSERT INTO Contracts (
    customerID,Contract,Churn)
SELECT
    customerID,Contract,Churn
FROM telco_churn_raw;

-- to check whether all the 7043 
--  were successfully transferred
SELECT 'Customers' AS Table_Name, COUNT(*) AS Total_Rows FROM Customers
UNION ALL
SELECT 'Services', COUNT(*) FROM Services
UNION ALL
SELECT 'Billing', COUNT(*) FROM Billing
UNION ALL
SELECT 'Contracts', COUNT(*) FROM Contracts;

-- JOINS
-- INNER JOIN- combine customer service
-- with their service information
SELECT *
FROM Customers c
INNER JOIN Services s
ON c.customerID = s.customerID
LIMIT 10; -- to retrieve customer details along
--  with their subscribed services.

-- To combine customer details 
-- with their billing information
SELECT
    c.customerID,c.gender,c.tenure,
    b.MonthlyCharges,b.TotalCharges,b.PaymentMethod
FROM Customers c
INNER JOIN Billing b
ON c.customerID = b.customerID; -- to analyse customer tenure,
--  monthly charges, total charges,and payment methods.

-- combine customer information with contact details
--  and churn status
SELECT
    c.customerID,c.gender,c.tenure,
    ct.Contract,ct.Churn
FROM Customers c
INNER JOIN Contracts ct
ON c.customerID = ct.customerID; -- to analyse customer tenure,
--  contract type, and churn status.

-- LEFT JOIN-customer and billing
-- Identify customers who do not have 
-- matching billing records
SELECT
    c.customerID,c.gender,
    b.MonthlyCharges,b.TotalCharges
FROM Customers c
LEFT JOIN Billing b
ON c.customerID = b.customerID; -- no unmatched records were 
-- found

-- 3-table INNER JOIN-Customers,services,billing
-- Combine customer details, subscribed services 
-- and billing information in one result.
SELECT
    c.customerID,c.gender,c.tenure,
    s.InternetService,s.PhoneService,
    b.MonthlyCharges,b.TotalCharges
FROM Customers c
INNER JOIN Services s
    ON c.customerID = s.customerID
INNER JOIN Billing b
    ON c.customerID = b.customerID;
    -- to analyse customer information, subscribed 
    -- services and billing details.
    
-- GROUP BY with JOIN
-- Find the number of customers under each contract type 
-- and their churn status.
SELECT
    ct.Contract,ct.Churn,
    COUNT(c.customerID) AS Total_Customers
FROM Customers c
INNER JOIN Contracts ct
    ON c.customerID = ct.customerID
GROUP BY
    ct.Contract,ct.Churn
ORDER BY
    ct.Contract; -- -- based on contract type and 
    -- counts customers in each group.
-- Business Insight:
-- Month-to-month contracts have the highest customer churn.
-- Two-year contracts have the lowest customer churn.
-- Longer contract periods are associated with better customer retention.

--  window function
-- Rank contract types by customer churn
SELECT
    Contract,Churned_Customers,
    RANK() OVER (ORDER BY Churned_Customers DESC) 
    AS Churn_Rank
FROM (SELECT Contract,
        COUNT(*) AS Churned_Customers
    FROM Contracts
    WHERE Churn = 'Yes'
    GROUP BY Contract
) AS Churn_Summary;
-- the number of customers who have churned.

--  User-Defined Functions
-- Categorise customers based on how long they 
-- have stayed with the company.
DELIMITER //

CREATE FUNCTION CustomerCategory(p_tenure INT)
RETURNS VARCHAR(30)
DETERMINISTIC
BEGIN
    IF p_tenure <= 12 THEN
        RETURN 'New Customer';
    ELSEIF p_tenure <= 48 THEN
        RETURN 'Regular Customer';
    ELSE
        RETURN 'Long-term Customer';
    END IF;
END //

DELIMITER ;

-- testing the function
SELECT
    CustomerCategory(6) AS Category_1,
    CustomerCategory(24) AS Category_2,
    CustomerCategory(60) AS Category_3;
    
-- applying this function to customer data
-- Display customer tenure and their category

SELECT
    customerID,
    tenure,
    CustomerCategory(tenure) AS Customer_Category
FROM Customers
LIMIT 10;

-- UDF(User defined function)
-- Monthly charge category function
-- This function will classify customers
-- based on their monthly charges
DELIMITER //

CREATE FUNCTION ChargeCategory(p_charge DECIMAL(10,2))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_charge < 35 THEN
        RETURN 'Low';
    ELSEIF p_charge <= 70 THEN
        RETURN 'Medium';
    ELSE
        RETURN 'High';
    END IF;
END //

DELIMITER ;

-- testing
SELECT
    ChargeCategory(25) AS Category_1,
    ChargeCategory(50) AS Category_2,
    ChargeCategory(90) AS Category_3;
    
-- we are applying this to customer data's billing table
SELECT
    customerID,
    MonthlyCharges,
    ChargeCategory(MonthlyCharges) AS Charge_Category
FROM Billing
LIMIT 10;   

-- Stored procedure
-- to find customers based on their contract type.
DELIMITER //

CREATE PROCEDURE GetCustomersByContract(
    IN p_contract VARCHAR(20)
)
BEGIN
    SELECT
        c.customerID,
        c.tenure,
        ct.Contract,
        ct.Churn
    FROM Customers c
    INNER JOIN Contracts ct
        ON c.customerID = ct.customerID
    WHERE ct.Contract = p_contract;
END //

DELIMITER ;

-- test 1-Month-to-month customers
CALL GetCustomersByContract('Month-to-month');
-- This should display customers who have a month-to-month contract.

-- test 2-One-year-contract customers
CALL GetCustomersByContract('One year');
-- This should display customers who have a one-year contract.

-- stored procedure
-- This procedure will calculate the total number 
-- of customers and average monthly charges based on churn status.
DELIMITER //

CREATE PROCEDURE GetChurnSummary(
    IN p_churn VARCHAR(5)
)
BEGIN
    SELECT
        ct.Churn,
        COUNT(c.customerID) AS Total_Customers,
        ROUND(AVG(b.MonthlyCharges), 2) AS Average_Monthly_Charges
    FROM Customers c
    INNER JOIN Contracts ct
        ON c.customerID = ct.customerID
    INNER JOIN Billing b
        ON c.customerID = b.customerID
    WHERE ct.Churn = p_churn
    GROUP BY ct.Churn;
END //

DELIMITER ;

-- Test GetChurnSummary()

-- Test 1 – Customers who left
CALL GetChurnSummary('Yes');

-- Test 2 – Customers who stayed
CALL GetChurnSummary('No');

-- to check the contract type that has the highest customer churn rate
SELECT
    Contract,
    COUNT(*) AS Total_Customers,
    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS Churned_Customers,
    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS Churn_Rate_Percentage
FROM Contracts
GROUP BY Contract
ORDER BY Churn_Rate_Percentage DESC;
--  insight:
--    Customers with month-to-month contracts have the highest 
--    churn rate, while customers with two-year contracts have the lowest.

-- payment method that has the highest number of customers who churn
SELECT
    b.PaymentMethod,
    COUNT(*) AS Churned_Customers
FROM Billing b
INNER JOIN Contracts ct
    ON b.customerID = ct.customerID
WHERE ct.Churn = 'Yes'
GROUP BY b.PaymentMethod
ORDER BY Churned_Customers DESC;
-- Insight
--    This helps identify which payment methods 
-- are commonly associated with customer churn.

-- 1. Electronic check has the highest number of churned customers (1,071).
-- 2. Credit card (automatic) has the lowest number of churned customers (232).
-- 3. Electronic check accounts for the largest share of customer exits.
-- 4. The company can investigate customer concerns related to electronic check 
-- payments and improve the payment experience.

-- the internet service that has the highest numnber of churned customers
SELECT
    s.InternetService,
    COUNT(*) AS Churned_Customers
FROM Services s
INNER JOIN Contracts ct
    ON s.customerID = ct.customerID
WHERE ct.Churn = 'Yes'
GROUP BY s.InternetService
ORDER BY Churned_Customers DESC;
-- insight:
--     To identify which internet service category contributes the highest number of customer exits. 
-- Fiber optic contributes the largest number of customer exits.

-- contract type that has the highest average monthly charges
SELECT
    ct.Contract,
    ROUND(AVG(b.MonthlyCharges), 2) AS Average_Monthly_Charges
FROM Contracts ct
INNER JOIN Billing b
    ON ct.customerID = b.customerID
GROUP BY ct.Contract
ORDER BY Average_Monthly_Charges DESC;
-- insight:
-- Month-to-month customers pay slightly more on average each 
-- month than customers with longer-term contracts.


-- the customer cataegory that has highest churn
SELECT
    CustomerCategory(c.tenure) AS Customer_Category,
    COUNT(*) AS Churned_Customers
FROM Customers c
INNER JOIN Contracts ct
    ON c.customerID = ct.customerID
WHERE ct.Churn = 'Yes'
GROUP BY CustomerCategory(c.tenure)
ORDER BY Churned_Customers DESC;
-- insights
-- New customers contribute the largest number of customer exits, 
-- indicating that customer retention during the early stage is important 

-- internet  service that has highest churn rate
SELECT
    s.InternetService,
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN ct.Churn = 'Yes' THEN 1 ELSE 0 END) AS Churned_Customers,
    ROUND(
        SUM(CASE WHEN ct.Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS Churn_Rate_Percentage
FROM Services s
INNER JOIN Contracts ct
    ON s.customerID = ct.customerID
GROUP BY s.InternetService
ORDER BY Churn_Rate_Percentage DESC;
-- insights:
-- Fiber optic customers have the highest churn rate, 
-- indicating a need to investigate possible service 
-- quality, pricing, or customer satisfaction issues.

-- monthly charge category that has highest churn rate
SELECT
    ChargeCategory(b.MonthlyCharges) AS Charge_Category,
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN ct.Churn = 'Yes' THEN 1 ELSE 0 END) AS Churned_Customers,
    ROUND(
        SUM(CASE WHEN ct.Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
    ) AS Churn_Rate_Percentage
FROM Billing b
INNER JOIN Contracts ct
    ON b.customerID = ct.customerID
GROUP BY ChargeCategory(b.MonthlyCharges)
ORDER BY Churn_Rate_Percentage DESC; 
-- Customers paying higher monthly charges show a greater tendency to leave the service. 
-- The company should review its pricing and service value to improve customer retention.

