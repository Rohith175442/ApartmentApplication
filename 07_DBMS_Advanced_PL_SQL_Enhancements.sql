-- ============================================================================
-- APARTMENT SOCIETY DBMS PROJECT - ADVANCED PL/SQL ENHANCEMENTS
-- Run this script ONCE in the same Oracle schema used by Streamlit.
-- SAFE ADDITION: Does not drop, truncate, or rewrite existing project tables.
-- ============================================================================

-- 1. Audit table: stores complaint status changes.
CREATE TABLE ComplaintAudit (
    AuditID       NUMBER(10) PRIMARY KEY,
    ComplaintID   NUMBER(6) NOT NULL,
    OldStatus     VARCHAR2(20),
    NewStatus     VARCHAR2(20) NOT NULL,
    ChangedAt     TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    ChangedBy     VARCHAR2(128) DEFAULT USER NOT NULL
);

CREATE SEQUENCE ComplaintAuditSeq START WITH 1 INCREMENT BY 1 NOCACHE;

-- 2. Trigger: automatically records complaint status changes.
CREATE OR REPLACE TRIGGER trg_complaint_status_audit
AFTER UPDATE OF Status ON Complaint
FOR EACH ROW
WHEN (OLD.Status <> NEW.Status)
BEGIN
    INSERT INTO ComplaintAudit
        (AuditID, ComplaintID, OldStatus, NewStatus, ChangedAt, ChangedBy)
    VALUES
        (ComplaintAuditSeq.NEXTVAL, :OLD.ComplaintID, :OLD.Status,
         :NEW.Status, SYSTIMESTAMP, USER);
END;
/

-- 3. Procedure: records a payment and recalculates the bill status.
CREATE OR REPLACE PROCEDURE Register_Maintenance_Payment (
    p_PaymentID   IN Payment.PaymentID%TYPE,
    p_BillID      IN Payment.BillID%TYPE,
    p_PaymentMode IN Payment.PaymentMode%TYPE,
    p_Amount      IN Payment.Amount%TYPE
)
AS
    v_BillAmount  MaintenanceBill.Amount%TYPE;
    v_AlreadyPaid NUMBER(12,2);
    v_NewTotal    NUMBER(12,2);
BEGIN
    IF p_Amount IS NULL OR p_Amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Payment amount must be greater than zero.');
    END IF;

    SELECT Amount
      INTO v_BillAmount
      FROM MaintenanceBill
     WHERE BillID = p_BillID
       FOR UPDATE;

    SELECT NVL(SUM(Amount), 0)
      INTO v_AlreadyPaid
      FROM Payment
     WHERE BillID = p_BillID;

    IF v_AlreadyPaid + p_Amount > v_BillAmount THEN
        RAISE_APPLICATION_ERROR(-20002, 'Payment exceeds the outstanding bill balance.');
    END IF;

    INSERT INTO Payment
        (PaymentID, BillID, PaymentDate, PaymentMode, Amount)
    VALUES
        (p_PaymentID, p_BillID, SYSDATE, p_PaymentMode, p_Amount);

    v_NewTotal := v_AlreadyPaid + p_Amount;

    UPDATE MaintenanceBill
       SET Status = CASE
           WHEN v_NewTotal >= v_BillAmount THEN 'Paid'
           WHEN v_NewTotal > 0 THEN 'Partial'
           ELSE 'Unpaid'
       END
     WHERE BillID = p_BillID;
END;
/

-- 4. View: bill-wise payment and outstanding balance.
CREATE OR REPLACE VIEW BillPaymentSummaryView AS
SELECT
    MB.BillID,
    MB.FlatNo,
    MB.Month,
    MB.Amount AS BillAmount,
    NVL(SUM(P.Amount), 0) AS AmountPaid,
    GREATEST(MB.Amount - NVL(SUM(P.Amount), 0), 0) AS BalanceDue,
    MB.Status
FROM MaintenanceBill MB
LEFT JOIN Payment P ON P.BillID = MB.BillID
GROUP BY MB.BillID, MB.FlatNo, MB.Month, MB.Amount, MB.Status;

-- 5. View: complaint audit history with latest status changes.
CREATE OR REPLACE VIEW ComplaintAuditView AS
SELECT AuditID, ComplaintID, OldStatus, NewStatus, ChangedAt, ChangedBy
FROM ComplaintAudit;

-- Verify objects after running:
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'COMPLAINTAUDIT', 'COMPLAINTAUDITSEQ',
    'TRG_COMPLAINT_STATUS_AUDIT',
    'REGISTER_MAINTENANCE_PAYMENT',
    'BILLPAYMENTSUMMARYVIEW', 'COMPLAINTAUDITVIEW'
)
ORDER BY OBJECT_TYPE, OBJECT_NAME;

-- Example demonstrations (run manually after checking a bill's actual balance):
-- SELECT * FROM BillPaymentSummaryView ORDER BY BillID;
-- SELECT * FROM ComplaintAuditView ORDER BY ChangedAt DESC;
-- Do not run an INSERT demo against live project data unless intended.
