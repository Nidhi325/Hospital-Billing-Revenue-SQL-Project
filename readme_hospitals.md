### \#Hospital Billing \& Revenue SQL Project

This repository contains an SQL project developed as a data science class assignment to analyze hospital billing, revenue, and patient behavior using SQL queries, views, stored procedures, and triggers on a hospitals table. The project demonstrates end‑to‑end data manipulation and analytics for healthcare finance scenarios such as revenue tracking and high‑value patient identification.

​

**#Project Overview**

The script works on a hospitals table inside the nidhi2 database and assumes fields such as visit\_id, patient details, doctor details, visit dates, billing\_amount, paid\_amount, payment\_method, department, visit\_type, and follow\_up\_flag.

​

It includes cleaning and transformation steps, analytic queries for revenue and patient behavior, creation of summary views, stored procedures for operational tasks, and triggers for audit logging and automatic calculations.

​

**#Features**

Data cleaning and updates



Increases paid\_amount by 5% for insurance payments to simulate insurance adjustments.

​

Sets age to NULL for patients younger than 1 to handle unrealistic or incomplete age values.

​

Deletes records where billing\_amount = 0 to remove invalid visits from analysis.

​

**#Revenue and performance analytics**



Calculates total revenue, total paid revenue, and outstanding revenue using aggregate queries on billing\_amount and paid\_amount.

​

Breaks down revenue and outstanding amounts by doctor and by department, ranking them by total revenue.

​

Identifies top‑spending patients and summarizes monthly revenue using date formatting on visit\_date.

​

Compares average billing by visit\_type and counts follow‑up visits flagged by follow\_up\_flag.

​

Advanced patient and doctor analysis



Detects patients with more than one visit and those whose visit counts exceed the average across all patients.

​

Finds visits where billing is above the patient‑specific average billing to highlight high‑value visits.

​

Identifies doctors whose total revenue is above the average doctor revenue and returns the top 5 earning doctors.

​

**#Time‑series analysis**



Computes daily revenue along with a running total using window functions for cumulative revenue tracking.

​

Performs lag/lead analysis on daily revenue to compare each day to the previous and next day and to derive revenue changes over time.

​

**#Views**

The project defines several reusable views:



monthly\_billing\_summmary



Aggregates data by month and year (using visit\_date), returning total visits, total billing, total paid, total outstanding, and average bill per visit.

​

doctor\_performance



Summarizes each doctor’s total visits, total revenue, and average billing, enabling quick performance comparison.

​

high\_value\_patients



Lists patients whose total billing exceeds 4700, marking them as high‑value patients for the hospital.

​

**#Stored Procedures**

Two stored procedures automate common operations:



settle\_payment(p\_visit\_id, p\_amount)



Updates paid\_amount for a given visit ID to the provided amount, simulating payment settlement.

​

add\_followup(p\_visit\_id)



Sets follow\_up\_flag = 1 for a given visit ID to mark it for follow‑up.

​

Example calls are included in the script (call settle\_payment(1023, 2500.00); and call add\_followup(1023);).

​

**#Triggers and Audit**

The project showcases trigger‑based automation and auditing:



audit\_log table



Stores changes to billing amounts with fields: log\_id, visit\_id, old\_billing, new\_billing, and changed\_at timestamp.

​

trg\_billing\_update (AFTER UPDATE trigger)



On any update to the hospitals table, if billing\_amount changes, inserts a record into audit\_log capturing old and new billing values.

​

trg\_calculate\_outstanding (BEFORE INSERT trigger)



Adds an outstanding\_amount column to hospitals and automatically computes it as billing\_amount - IFNULL(paid\_amount, 0) when a new visit row is inserted.

​

**#How to Run**

Create or select the target database.

​

Make sure the hospitals table already exists with the expected columns (visit\_id, patient and doctor fields, billing fields, dates, and flags).

​

Run the hospitals.sql script in a MySQL client.



Execute the provided SELECT queries and view definitions to explore revenue, doctor performance, high‑value patients, and time‑series trends.

​

**#Learning Objectives**

This project is designed to:



Practice SQL for data cleaning, aggregation, and business‑oriented reporting in a healthcare context.

​

Demonstrate intermediate to advanced SQL concepts such as window functions, views, stored procedures, and triggers on a realistic hospital billing dataset.

​

**#File Structure**

hospitals.sql – Main SQL script containing queries, views, stored procedures, triggers, and audit table definitions for the hospital billing analytics project.

​

**#License**

This project is shared for educational and portfolio purposes as part of a data science class assignment. 

