
-- ============================================================================
-- APARTMENT SOCIETY MAINTENANCE AND COMPLAINT SYSTEM
-- STEP 4: DEMO REPORTS
-- Database: Oracle Database
-- ============================================================================


-- ============================================================================
-- REPORT 1: PENDING AND UNPAID MAINTENANCE BILLS
-- Purpose: Display owner details and bills that are unpaid or partially paid.
-- ============================================================================

SELECT
    FlatOwner.Name AS Owner_Name,
    FlatOwner.FlatNo AS Flat_Number,
    MaintenanceBill.Month AS Bill_Month,
    MaintenanceBill.Amount AS Bill_Amount,
    MaintenanceBill.DueDate AS Due_Date,
    MaintenanceBill.Status AS Payment_Status
FROM
    FlatOwner
JOIN
    MaintenanceBill
ON
    FlatOwner.FlatNo = MaintenanceBill.FlatNo
WHERE
    MaintenanceBill.Status IN ('Unpaid', 'Partial')
ORDER BY
    MaintenanceBill.DueDate,
    FlatOwner.FlatNo;


-- ============================================================================
-- REPORT 2: MONTHLY MAINTENANCE BILLING SUMMARY
-- Purpose: Calculate the number of bills, total billed amount, and the amount
--          associated with bills marked as paid for each month.
-- Note: This report uses bill status, not actual Payment transactions.
-- ============================================================================

SELECT
    MaintenanceBill.Month AS Billing_Month,
    COUNT(*) AS Number_Of_Bills,
    SUM(MaintenanceBill.Amount) AS Total_Billed_Amount,
    SUM(
        CASE
            WHEN MaintenanceBill.Status = 'Paid'
            THEN MaintenanceBill.Amount
            ELSE 0
        END
    ) AS Amount_From_Paid_Bills
FROM
    MaintenanceBill
GROUP BY
    MaintenanceBill.Month
ORDER BY
    MaintenanceBill.Month;


-- ============================================================================
-- REPORT 3: UNRESOLVED COMPLAINTS BY CATEGORY
-- Purpose: Count open and in-progress complaints in each category.
--          Display categories with the highest count first.
-- Purpose: Count open and in-progress complaints in each category and show the categories with the highest number first.
-- For example, the society may receive complaints about plumbing, electrical problems, lifts, water supply and security.
-- The administrator wants to know which category has the most unresolved complaints.
-- ============================================================================
SELECT
    Complaint.Category AS Complaint_Category,
    COUNT(*) AS Number_Of_Complaints
FROM
    Complaint
WHERE
    Complaint.Status IN ('Open', 'In Progress')
GROUP BY
    Complaint.Category
ORDER BY
    Number_Of_Complaints DESC;


-- ============================================================================
-- REPORT 4: VENDOR WORK-ORDER PERFORMANCE
-- Purpose: Display the total assigned, completed, and pending work orders
--          for each vendor, including vendors with no assigned work orders.
-- Note: A missing CompletionDate is treated as a pending work order.
-- ============================================================================

SELECT
    Vendor.Name AS Vendor_Name,
    Vendor.ServiceType AS Service_Type,
    COUNT(WorkOrder.WorkOrderID) AS Total_Assigned_Work_Orders,
    SUM(
        CASE
            WHEN WorkOrder.CompletionDate IS NOT NULL
            THEN 1
            ELSE 0
        END
    ) AS Completed_Work_Orders,
    SUM(
        CASE
            WHEN WorkOrder.CompletionDate IS NULL
            THEN 1
            ELSE 0
        END
    ) AS Pending_Work_Orders
FROM
    Vendor
LEFT JOIN        
    WorkOrder
ON
    Vendor.VendorID = WorkOrder.VendorID
GROUP BY
    Vendor.Name,
    Vendor.ServiceType
ORDER BY
    Vendor.Name;


-- ============================================================================
-- REPORT 5: PAYMENT SUMMARY BY PAYMENT METHOD
-- Purpose: Count payment transactions and calculate the total amount
--          recorded for each payment method.
-- ============================================================================

SELECT
    Payment.PaymentMode AS Payment_Method,
    COUNT(*) AS Number_Of_Payments,
    SUM(Payment.Amount) AS Total_Payment_Amount
FROM
    Payment
GROUP BY
    Payment.PaymentMode
ORDER BY
    Total_Payment_Amount DESC;


-- ============================================================================
-- REPORT 6: OVERDUE MAINTENANCE BILLS
-- Purpose: Identify unpaid or partially paid bills whose due dates have
--          passed, and display the corresponding owner and bill details.
-- Note: SYSDATE returns the current date and time from the Oracle database.
-- ============================================================================

SELECT
    FlatOwner.Name AS Owner_Name,
    FlatOwner.FlatNo AS Flat_Number,
    MaintenanceBill.BillID AS Bill_ID,
    MaintenanceBill.Month AS Billing_Month,
    MaintenanceBill.Amount AS Bill_Amount,
    MaintenanceBill.DueDate AS Due_Date,
    MaintenanceBill.Status AS Payment_Status
FROM
    FlatOwner
JOIN
    MaintenanceBill
ON
    FlatOwner.FlatNo = MaintenanceBill.FlatNo
WHERE
    MaintenanceBill.Status IN ('Unpaid', 'Partial')
    AND MaintenanceBill.DueDate < SYSDATE
ORDER BY
    MaintenanceBill.DueDate;


-- ============================================================================
-- END OF STEP 4: DEMO REPORTS
-- ============================================================================