
-- ============================================================================
-- APARTMENT SOCIETY MAINTENANCE AND COMPLAINT SYSTEM
-- STEP 5: VIEWS
-- Database: Oracle Database
-- ============================================================================


-- ============================================================================
-- VIEW: PendingComplaintsView
-- Purpose:
-- Display open and in-progress complaints along with owner details,
-- complaint category, assigned vendor, and work-order information.
-- ============================================================================

CREATE OR REPLACE VIEW PendingComplaintsView AS

SELECT
    Complaint.ComplaintID AS Complaint_ID,
    FlatOwner.Name AS Owner_Name,
    FlatOwner.FlatNo AS Flat_Number,
    Complaint.Category AS Complaint_Category,
    Complaint.Status AS Complaint_Status,
    Vendor.Name AS Vendor_Name,
    WorkOrder.WorkOrderID AS Work_Order_ID,
    WorkOrder.AssignedDate AS Assigned_Date,
    WorkOrder.CompletionDate AS Completion_Date

FROM
    Complaint

JOIN
    FlatOwner
ON
    Complaint.FlatNo = FlatOwner.FlatNo

LEFT JOIN
    WorkOrder
ON
    Complaint.ComplaintID = WorkOrder.ComplaintID

LEFT JOIN
    Vendor
ON
    WorkOrder.VendorID = Vendor.VendorID

WHERE
    Complaint.Status IN ('Open', 'In Progress');


-- ============================================================================
-- VIEW DEMO
-- Purpose: Display the records stored through PendingComplaintsView.
-- ============================================================================

SELECT *
FROM PendingComplaintsView;


-- ============================================================================
-- END OF STEP 5: VIEWS
-- ============================================================================
