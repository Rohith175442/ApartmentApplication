"""Apartment Society Maintenance & Complaint System."""
from contextlib import closing
import oracledb
import pandas as pd
import streamlit as st

st.set_page_config(page_title="Apartment Society Management", page_icon="🏢", layout="wide")

TABLES = {"FLATOWNER", "MAINTENANCEBILL", "PAYMENT", "COMPLAINT", "VENDOR", "WORKORDER", "NOTICE"}
REQUIRED_COLUMNS = {
    "FLATOWNER": {"OWNERID", "FLATNO", "NAME", "PHONE", "JOINDATE"},
    "MAINTENANCEBILL": {"BILLID", "FLATNO", "MONTH", "AMOUNT", "DUEDATE", "STATUS"},
    "PAYMENT": {"PAYMENTID", "BILLID", "PAYMENTDATE", "PAYMENTMODE", "AMOUNT"},
    "COMPLAINT": {"COMPLAINTID", "FLATNO", "CATEGORY", "DESCRIPTION", "COMPLAINTDATE", "STATUS"},
    "VENDOR": {"VENDORID", "NAME", "SERVICETYPE", "CONTACT"},
    "WORKORDER": {"WORKORDERID", "COMPLAINTID", "VENDORID", "ASSIGNEDDATE", "COMPLETIONDATE"},
    "NOTICE": {"NOTICEID", "TITLE", "CONTENT", "NOTICEDATE"},
}


# ------------------------- DATABASE FUNCTIONS -------------------------

def connect():
    """Open a fresh Oracle connection for one operation."""
    if "oracle" not in st.secrets:
        raise RuntimeError("Oracle settings are missing. Create .streamlit/secrets.toml from secrets.toml.example.")

    cfg = st.secrets["oracle"]
    required = ("user", "password", "host", "port", "service_name")
    missing = [key for key in required if key not in cfg or str(cfg[key]).strip() == ""]
    if missing:
        raise RuntimeError("Missing Oracle setting(s): " + ", ".join(missing))

    return oracledb.connect(
        user=cfg["user"],
        password=cfg["password"],
        host=cfg["host"],
        port=int(cfg["port"]),
        service_name=cfg["service_name"],
    )


def read_query(sql, params=None):
    with closing(connect()) as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params or {})
            columns = [col[0] for col in cur.description] if cur.description else []
            rows = cur.fetchall() if cur.description else []
    return pd.DataFrame(rows, columns=columns)


def execute_dml(sql, params=None):
    with closing(connect()) as conn:
        try:
            with conn.cursor() as cur:
                cur.execute(sql, params or {})
                affected = cur.rowcount
            conn.commit()
            return affected
        except Exception:
            conn.rollback()
            raise



def register_payment(payment_id, bill_id, payment_mode, amount):
    """Call the Oracle procedure that records a payment and recalculates bill status."""
    with closing(connect()) as conn:
        try:
            with conn.cursor() as cur:
                cur.callproc(
                    "REGISTER_MAINTENANCE_PAYMENT",
                    [int(payment_id), int(bill_id), str(payment_mode), float(amount)],
                )
            conn.commit()
        except Exception:
            conn.rollback()
            raise


def schema_check():
    df = read_query("SELECT TABLE_NAME, COLUMN_NAME FROM USER_TAB_COLUMNS")
    found = {}
    for _, row in df.iterrows():
        found.setdefault(str(row["TABLE_NAME"]).upper(), set()).add(str(row["COLUMN_NAME"]).upper())

    missing_tables = sorted(TABLES - set(found))
    missing_columns = {
        table: sorted(columns - found.get(table, set()))
        for table, columns in REQUIRED_COLUMNS.items()
        if table in found and columns - found.get(table, set())
    }
    return missing_tables, missing_columns


# ------------------------- NAVIGATION -------------------------

st.sidebar.title("🏢 Society Management")
st.sidebar.caption("Apartment administration portal")
st.sidebar.divider()

pages = [
    "Dashboard", "Owner Management", "Maintenance Bills", "Payment Tracking",
    "Complaint Management", "Complaint Audit History", "Bill Payment Summary",
    "PL/SQL Implementation", "Vendor Management", "Work Orders", "Society Notices",
]
page = st.sidebar.radio("Navigation", pages)

st.sidebar.divider()
st.sidebar.caption("Oracle Database | Streamlit")


# ------------------------- SCHEMA VALIDATION -------------------------

try:
    missing_tables, missing_columns = schema_check()

    if missing_tables or missing_columns:
        st.error("The connected Oracle schema does not match this project yet.")
        if missing_tables:
            st.write("**Missing tables:** " + ", ".join(missing_tables))
        if missing_columns:
            for table, cols in missing_columns.items():
                st.write(f"**{table} missing columns:** " + ", ".join(cols))
        st.info(
            "Check .streamlit/secrets.toml and confirm that Streamlit and SQL Developer "
            "use the same Oracle account and service. Do not run the reset script just "
            "to start the app."
        )
        st.stop()

    # =================================================================
    # DASHBOARD
    # =================================================================
    if page == "Dashboard":
        st.title("🏢 Apartment Society Dashboard")
        st.caption("Central overview of apartment maintenance, payments and complaints.")

        summary = read_query("""
            SELECT
                (SELECT COUNT(*) FROM FLATOWNER) AS TOTAL_OWNERS,
                (SELECT COUNT(*) FROM MAINTENANCEBILL) AS TOTAL_BILLS,
                (SELECT NVL(SUM(AMOUNT), 0) FROM MAINTENANCEBILL) AS TOTAL_BILLED,
                (SELECT NVL(SUM(AMOUNT), 0) FROM PAYMENT) AS TOTAL_COLLECTED,
                (SELECT COUNT(*) FROM COMPLAINT) AS TOTAL_COMPLAINTS
            FROM DUAL
        """)

        total_owners = int(summary.iloc[0]["TOTAL_OWNERS"])
        total_bills = int(summary.iloc[0]["TOTAL_BILLS"])
        total_billed = float(summary.iloc[0]["TOTAL_BILLED"])
        total_collected = float(summary.iloc[0]["TOTAL_COLLECTED"])
        total_complaints = int(summary.iloc[0]["TOTAL_COMPLAINTS"])

        # Outstanding is calculated from bill amounts minus actual payments.
        outstanding_df = read_query("""
            SELECT NVL(SUM(GREATEST(MB.AMOUNT - NVL(P.TOTAL_PAID, 0), 0)), 0) AS OUTSTANDING
            FROM MAINTENANCEBILL MB
            LEFT JOIN (
                SELECT BILLID, SUM(AMOUNT) AS TOTAL_PAID
                FROM PAYMENT
                GROUP BY BILLID
            ) P ON MB.BILLID = P.BILLID
        """)
        outstanding_amount = float(outstanding_df.iloc[0]["OUTSTANDING"])

        open_complaints_df = read_query("""
            SELECT COUNT(*) AS TOTAL
            FROM COMPLAINT
            WHERE STATUS IN ('Open', 'In Progress')
        """)
        pending_workorders_df = read_query("""
            SELECT COUNT(*) AS TOTAL
            FROM WORKORDER
            WHERE COMPLETIONDATE IS NULL
        """)
        overdue_count_df = read_query("""
            SELECT COUNT(*) AS TOTAL
            FROM MAINTENANCEBILL MB
            LEFT JOIN (
                SELECT BILLID, SUM(AMOUNT) AS TOTAL_PAID
                FROM PAYMENT
                GROUP BY BILLID
            ) P ON MB.BILLID = P.BILLID
            WHERE MB.DUEDATE < SYSDATE
              AND MB.AMOUNT > NVL(P.TOTAL_PAID, 0)
        """)

        open_complaints = int(open_complaints_df.iloc[0]["TOTAL"])
        pending_workorders = int(pending_workorders_df.iloc[0]["TOTAL"])
        overdue_count = int(overdue_count_df.iloc[0]["TOTAL"])

        st.divider()
        st.subheader("Financial Overview")
        c1, c2, c3, c4 = st.columns(4)
        c1.metric("Flat Owners", f"{total_owners:,}")
        c2.metric("Maintenance Billed", f"₹{total_billed:,.0f}")
        c3.metric("Payments Collected", f"₹{total_collected:,.0f}")
        c4.metric("Outstanding Amount", f"₹{outstanding_amount:,.0f}")

        st.divider()
        st.subheader("Management Overview")
        c1, c2, c3, c4 = st.columns(4)
        c1.metric("Total Bills", f"{total_bills:,}")
        c2.metric("Total Complaints", f"{total_complaints:,}")
        c3.metric("Open Complaints", f"{open_complaints:,}")
        c4.metric("Pending Work Orders", f"{pending_workorders:,}")
        st.warning(f"Overdue maintenance bills requiring attention: {overdue_count}")

        st.divider()
        st.subheader("Society Performance")
        left, right = st.columns(2)

        with left:
            st.markdown("**Maintenance Bill Status**")
            bill_status = read_query("""
                SELECT STATUS, COUNT(*) AS TOTAL
                FROM MAINTENANCEBILL
                GROUP BY STATUS
                ORDER BY STATUS
            """)
            if not bill_status.empty:
                st.bar_chart(bill_status.set_index("STATUS")["TOTAL"])
            else:
                st.info("No maintenance bill records are available.")

        with right:
            st.markdown("**Complaint Status**")
            complaint_status = read_query("""
                SELECT STATUS, COUNT(*) AS TOTAL
                FROM COMPLAINT
                GROUP BY STATUS
                ORDER BY STATUS
            """)
            if not complaint_status.empty:
                st.bar_chart(complaint_status.set_index("STATUS")["TOTAL"])
            else:
                st.info("No complaint records are available.")

        st.divider()
        st.subheader("Recent Pending Complaints")
        recent_complaints = read_query("""
            SELECT COMPLAINTID, FLATNO, CATEGORY, STATUS, COMPLAINTDATE
            FROM COMPLAINT
            WHERE STATUS IN ('Open', 'In Progress')
            ORDER BY COMPLAINTDATE DESC, COMPLAINTID DESC
        """)
        if not recent_complaints.empty:
            st.dataframe(recent_complaints.head(5), use_container_width=True, hide_index=True)
        else:
            st.success("There are no pending complaints.")

        st.divider()
        st.subheader("Overdue Maintenance Bills")
        overdue_bills = read_query("""
            SELECT
                MB.BILLID,
                MB.FLATNO,
                FO.NAME AS OWNER_NAME,
                MB.MONTH,
                MB.AMOUNT,
                NVL(P.TOTAL_PAID, 0) AS AMOUNT_PAID,
                MB.AMOUNT - NVL(P.TOTAL_PAID, 0) AS BALANCE_DUE,
                MB.DUEDATE
            FROM MAINTENANCEBILL MB
            JOIN FLATOWNER FO ON MB.FLATNO = FO.FLATNO
            LEFT JOIN (
                SELECT BILLID, SUM(AMOUNT) AS TOTAL_PAID
                FROM PAYMENT
                GROUP BY BILLID
            ) P ON MB.BILLID = P.BILLID
            WHERE MB.DUEDATE < SYSDATE
              AND MB.AMOUNT > NVL(P.TOTAL_PAID, 0)
            ORDER BY MB.DUEDATE
        """)
        if not overdue_bills.empty:
            st.dataframe(overdue_bills, use_container_width=True, hide_index=True)
        else:
            st.success("There are no overdue maintenance bills.")

        st.caption("Dashboard figures are retrieved directly from your Oracle database.")

    # =================================================================
    # OWNER MANAGEMENT
    # =================================================================
    elif page == "Owner Management":
        st.title("Owner Management")
        st.subheader("Flat Owner Records")
        owners = read_query("""
            SELECT OWNERID, FLATNO, NAME, PHONE, JOINDATE
            FROM FLATOWNER
            ORDER BY OWNERID
        """)
        st.dataframe(owners, use_container_width=True, hide_index=True)

    # =================================================================
    # MAINTENANCE BILLS
    # =================================================================
    elif page == "Maintenance Bills":
        st.title("Maintenance Management")
        st.subheader("Maintenance Bill Records")
        bills = read_query("""
            SELECT BILLID, FLATNO, MONTH, AMOUNT, DUEDATE, STATUS
            FROM MAINTENANCEBILL
            ORDER BY BILLID
        """)
        st.dataframe(bills, use_container_width=True, hide_index=True)

    # =================================================================
    # PAYMENT TRACKING
    # =================================================================
    elif page == "Payment Tracking":
        st.title("Payment Management")
        st.caption("Record payments through an Oracle PL/SQL procedure and track the remaining balance.")
        with st.expander("File 07: Register_Maintenance_Payment procedure — how it works", expanded=True):
            st.markdown(
                """
                When you submit the payment form below, Streamlit calls the Oracle procedure
                `REGISTER_MAINTENANCE_PAYMENT`. The procedure checks that the amount is positive,
                locks and checks the selected bill, prevents overpayment, inserts the payment,
                and recalculates the bill status as **Paid**, **Partial** or **Unpaid**.
                """
            )

        payment_summary = read_query("""
            SELECT BILLID, FLATNO, MONTH,
                   BILLAMOUNT AS BILL_AMOUNT,
                   AMOUNTPAID AS AMOUNT_PAID,
                   BALANCEDUE AS BALANCE,
                   STATUS
            FROM BillPaymentSummaryView
            ORDER BY BILLID
        """)

        st.subheader("Bill-wise payment summary")
        st.dataframe(payment_summary, use_container_width=True, hide_index=True)

        st.divider()
        st.subheader("Record a New Payment")
        payable = payment_summary[payment_summary["BALANCE"] > 0] if not payment_summary.empty else payment_summary

        if payable.empty:
            st.info("There are no bills with an outstanding balance.")
        else:
            with st.form("record_payment_form", clear_on_submit=True):
                bill_ids = payable["BILLID"].tolist()
                selected_bill = st.selectbox(
                    "Select Bill",
                    bill_ids,
                    format_func=lambda bill_id: (
                        f"Bill {bill_id} | Flat "
                        f"{payable.loc[payable['BILLID'] == bill_id, 'FLATNO'].iloc[0]} | "
                        f"Balance ₹{float(payable.loc[payable['BILLID'] == bill_id, 'BALANCE'].iloc[0]):,.2f}"
                    ),
                )
                selected_row = payable.loc[payable["BILLID"] == selected_bill].iloc[0]
                remaining = float(selected_row["BALANCE"])
                st.caption(f"Outstanding balance for this bill: ₹{remaining:,.2f}")
                payment_mode = st.selectbox("Payment Mode", ["Cash", "Cheque", "Online", "Card"])
                payment_amount = st.number_input(
                    "Payment Amount (₹)", min_value=0.01, max_value=remaining,
                    value=min(500.0, remaining), step=100.0, format="%.2f"
                )
                payment_submitted = st.form_submit_button("Record Payment", type="primary")

            if payment_submitted:
                try:
                    next_payment_id = int(read_query(
                        "SELECT NVL(MAX(PAYMENTID), 0) + 1 AS NEXT_ID FROM PAYMENT"
                    ).iloc[0]["NEXT_ID"])
                    register_payment(next_payment_id, selected_bill, payment_mode, payment_amount)
                    st.success(
                        f"Payment recorded successfully. Payment ID: {next_payment_id}. "
                        "The bill status has been recalculated by Oracle."
                    )
                    st.rerun()
                except Exception as exc:
                    st.error(f"Could not record payment. Confirm that the DBMS enhancement SQL has been installed. Details: {exc}")

        st.divider()
        st.subheader("Payment Transaction History")
        payments = read_query("""
            SELECT PAYMENTID, BILLID, PAYMENTDATE, PAYMENTMODE, AMOUNT
            FROM PAYMENT
            ORDER BY PAYMENTID DESC
        """)
        st.dataframe(payments, use_container_width=True, hide_index=True)

    # =================================================================
    # COMPLAINT MANAGEMENT
    # =================================================================
    elif page == "Complaint Management":
        st.title("Complaint Management")
        complaints = read_query("""
            SELECT COMPLAINTID, FLATNO, CATEGORY, DESCRIPTION, COMPLAINTDATE, STATUS
            FROM COMPLAINT
            ORDER BY COMPLAINTDATE DESC, COMPLAINTID DESC
        """)
        st.markdown("### Existing Complaints")
        if complaints.empty:
            st.info("No complaints have been recorded yet.")
        else:
            st.dataframe(complaints, use_container_width=True, hide_index=True)

        st.divider()
        st.markdown("### Submit a New Complaint")
        owners = read_query("SELECT FLATNO, NAME FROM FLATOWNER ORDER BY FLATNO")

        if owners.empty:
            st.warning("No flat owners are available. Add owner data before submitting complaints.")
        else:
            with st.form("new_complaint_form", clear_on_submit=True):
                flat_options = owners["FLATNO"].tolist()
                flat_no = st.selectbox(
                    "Select Flat Number",
                    flat_options,
                    format_func=lambda value: (
                        f"{value} — "
                        f"{owners.loc[owners['FLATNO'] == value, 'NAME'].iloc[0]}"
                    ),
                )
                category = st.selectbox(
                    "Complaint Category",
                    ["Plumbing", "Electrical", "Lift", "Water", "Housekeeping",
                     "Security", "Pest Control", "Gardening", "Other"],
                )
                description = st.text_area(
                    "Complaint Description",
                    max_chars=500,
                    placeholder="Describe the problem clearly...",
                )
                submitted = st.form_submit_button("Submit Complaint", type="primary")

            if submitted:
                if not description.strip():
                    st.warning("Please enter a complaint description.")
                else:
                    try:
                        # MAX + 1 is retained for a single-user classroom demo.
                        next_id = int(read_query("""
                            SELECT NVL(MAX(COMPLAINTID), 500) + 1 AS NEXT_ID
                            FROM COMPLAINT
                        """).iloc[0]["NEXT_ID"])

                        execute_dml("""
                            INSERT INTO COMPLAINT
                                (COMPLAINTID, FLATNO, CATEGORY, DESCRIPTION, COMPLAINTDATE, STATUS)
                            VALUES
                                (:id, :flat, :category, :description, SYSDATE, 'Open')
                        """, {
                            "id": next_id,
                            "flat": flat_no,
                            "category": category,
                            "description": description.strip(),
                        })
                        st.success(f"Complaint submitted successfully. Complaint ID: {next_id}")
                        st.rerun()
                    except Exception as exc:
                        st.error(f"Could not submit complaint: {exc}")

        st.divider()
        st.markdown("### Update Complaint Status")
        current = read_query("""
            SELECT COMPLAINTID, FLATNO, CATEGORY, STATUS
            FROM COMPLAINT
            ORDER BY COMPLAINTID DESC
        """)

        if current.empty:
            st.info("There are no complaints to update.")
        else:
            statuses = ["Open", "In Progress", "Resolved", "Closed"]
            with st.form("update_complaint_form"):
                ids = current["COMPLAINTID"].tolist()
                selected_id = st.selectbox("Select Complaint ID", ids)
                existing = current.loc[
                    current["COMPLAINTID"] == selected_id, "STATUS"
                ].iloc[0]
                new_status = st.selectbox(
                    "New Status",
                    statuses,
                    index=statuses.index(existing) if existing in statuses else 0,
                )
                update_clicked = st.form_submit_button("Update Status", type="primary")

            if update_clicked:
                try:
                    affected = execute_dml("""
                        UPDATE COMPLAINT
                        SET STATUS = :status
                        WHERE COMPLAINTID = :id
                    """, {"status": new_status, "id": selected_id})

                    if not affected:
                        st.warning("No complaint row was updated. Refresh and try again.")
                    else:
                        st.success(f"Complaint {selected_id} status updated to {new_status}.")
                        st.rerun()
                except Exception as exc:
                    st.error(f"Could not update complaint: {exc}")

    # =================================================================
    # COMPLAINT AUDIT HISTORY (File 07)
    # =================================================================
    elif page == "Complaint Audit History":
        st.title("Complaint Audit History")
        st.caption(
            "Demonstration of the ComplaintAudit table, ComplaintAuditView, "
            "the audit sequence and the automatic Oracle trigger."
        )
        st.info(
            "Change a complaint's status in Complaint Management. The Oracle trigger "
            "automatically inserts the previous status, new status, timestamp and "
            "database username into ComplaintAudit. The view displays those same records."
        )

        # Show whether the File 07 database objects are installed and valid.
        object_status = read_query("""
            SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
            FROM USER_OBJECTS
            WHERE OBJECT_NAME IN (
                'COMPLAINTAUDIT', 'COMPLAINTAUDITSEQ',
                'TRG_COMPLAINT_STATUS_AUDIT', 'COMPLAINTAUDITVIEW'
            )
            ORDER BY OBJECT_TYPE, OBJECT_NAME
        """)
        st.subheader("File 07 audit objects in Oracle")
        st.dataframe(object_status, use_container_width=True, hide_index=True)

        audit_table = read_query("""
            SELECT AUDITID, COMPLAINTID, OLDSTATUS, NEWSTATUS, CHANGEDAT, CHANGEDBY
            FROM ComplaintAudit
            ORDER BY CHANGEDAT DESC, AUDITID DESC
        """)
        audit_view = read_query("""
            SELECT AUDITID, COMPLAINTID, OLDSTATUS, NEWSTATUS, CHANGEDAT, CHANGEDBY
            FROM ComplaintAuditView
            ORDER BY CHANGEDAT DESC, AUDITID DESC
        """)

        m1, m2 = st.columns(2)
        m1.metric("Audit records in table", len(audit_table))
        m2.metric("Records returned by audit view", len(audit_view))

        tab_table, tab_view = st.tabs(["1. ComplaintAudit Table", "2. ComplaintAuditView"])
        with tab_table:
            st.markdown("**Direct records stored in the audit table**")
            if audit_table.empty:
                st.warning("The audit table is empty. Change an existing complaint status to generate a record.")
            else:
                st.dataframe(audit_table, use_container_width=True, hide_index=True)
        with tab_view:
            st.markdown("**Records retrieved through the database view**")
            if audit_view.empty:
                st.warning("The audit view currently returns no records.")
            else:
                audit_ids = ["All"] + sorted(
                    audit_view["COMPLAINTID"].dropna().astype(int).unique().tolist(),
                    reverse=True,
                )
                selected_audit_id = st.selectbox("Filter by Complaint ID", audit_ids)
                displayed_audit = audit_view
                if selected_audit_id != "All":
                    displayed_audit = audit_view[audit_view["COMPLAINTID"] == selected_audit_id]
                st.dataframe(displayed_audit, use_container_width=True, hide_index=True)

        with st.expander("How the audit trigger and sequence work (for project demonstration)"):
            st.markdown(
                """
                1. The administrator changes a complaint's Status in Complaint Management.
                2. `TRG_COMPLAINT_STATUS_AUDIT` runs automatically after the update.
                3. `COMPLAINTAUDITSEQ.NEXTVAL` generates the unique Audit ID.
                4. The trigger inserts the Complaint ID, old status, new status, timestamp and Oracle username into `COMPLAINTAUDIT`.
                5. `COMPLAINTAUDITVIEW` reads and displays the stored audit records.
                """
            )

    # =================================================================
    # BILL PAYMENT SUMMARY (File 07)
    # =================================================================
    elif page == "Bill Payment Summary":
        st.title("Bill Payment Summary")
        st.caption(
            "Bill-wise payment totals and outstanding balances from "
            "the Oracle view BILLPAYMENTSUMMARYVIEW."
        )
        summary_view = read_query("""
            SELECT BILLID, FLATNO, MONTH,
                   BILLAMOUNT, AMOUNTPAID, BALANCEDUE, STATUS
            FROM BillPaymentSummaryView
            ORDER BY BILLID
        """)
        if summary_view.empty:
            st.info("No maintenance bills are available.")
        else:
            total_billed_view = float(summary_view["BILLAMOUNT"].sum())
            total_paid_view = float(summary_view["AMOUNTPAID"].sum())
            total_balance_view = float(summary_view["BALANCEDUE"].sum())
            m1, m2, m3 = st.columns(3)
            m1.metric("Total billed", f"₹{total_billed_view:,.2f}")
            m2.metric("Total paid", f"₹{total_paid_view:,.2f}")
            m3.metric("Total balance due", f"₹{total_balance_view:,.2f}")
            st.dataframe(summary_view, use_container_width=True, hide_index=True)

        with st.expander("How this feature works (for project demonstration)"):
            st.markdown(
                """
                `BILLPAYMENTSUMMARYVIEW` combines `MAINTENANCEBILL` and `PAYMENT`.
                It calculates the total amount paid for each bill and the remaining
                balance. The view keeps the report query reusable and up to date.
                """
            )

    # =================================================================
    # PL/SQL IMPLEMENTATION (File 07 - source code for demonstration)
    # =================================================================
    elif page == "PL/SQL Implementation":
        st.title("PL/SQL Implementation – File 07")
        st.caption(
            "View the Oracle SQL/PLSQL definitions used by this project, "
            "along with their purpose and live database object status."
        )
        st.info(
            "These code panels display the definitions installed in the Oracle schema. "
            "The trigger and sequence run automatically in Oracle; the payment procedure "
            "is called by the Payment Tracking form."
        )

        audit_table_code = '''CREATE TABLE ComplaintAudit (
    AuditID       NUMBER(10) PRIMARY KEY,
    ComplaintID   NUMBER(6) NOT NULL,
    OldStatus     VARCHAR2(20),
    NewStatus     VARCHAR2(20) NOT NULL,
    ChangedAt     TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    ChangedBy     VARCHAR2(128) DEFAULT USER NOT NULL
);'''

        sequence_code = '''CREATE SEQUENCE ComplaintAuditSeq
START WITH 1
INCREMENT BY 1
NOCACHE;'''

        trigger_code = '''CREATE OR REPLACE TRIGGER trg_complaint_status_audit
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
/'''

        procedure_code = '''CREATE OR REPLACE PROCEDURE Register_Maintenance_Payment (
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
        RAISE_APPLICATION_ERROR(-20001,
            'Payment amount must be greater than zero.');
    END IF;

    SELECT Amount INTO v_BillAmount
    FROM MaintenanceBill
    WHERE BillID = p_BillID
    FOR UPDATE;

    SELECT NVL(SUM(Amount), 0) INTO v_AlreadyPaid
    FROM Payment
    WHERE BillID = p_BillID;

    IF v_AlreadyPaid + p_Amount > v_BillAmount THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Payment exceeds the outstanding bill balance.');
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
/'''

        bill_view_code = '''CREATE OR REPLACE VIEW BillPaymentSummaryView AS
SELECT
    MB.BillID,
    MB.FlatNo,
    MB.Month,
    MB.Amount AS BillAmount,
    NVL(SUM(P.Amount), 0) AS AmountPaid,
    GREATEST(MB.Amount - NVL(SUM(P.Amount), 0), 0) AS BalanceDue,
    MB.Status
FROM MaintenanceBill MB
LEFT JOIN Payment P ON P.BillID = MB.BILLID
GROUP BY MB.BillID, MB.FlatNo, MB.Month, MB.Amount, MB.Status;'''

        audit_view_code = '''CREATE OR REPLACE VIEW ComplaintAuditView AS
SELECT AuditID, ComplaintID, OldStatus, NewStatus, ChangedAt, ChangedBy
FROM ComplaintAudit;'''

        st.subheader("File 07 database objects")
        t1, t2, t3, t4, t5 = st.tabs([
            "Audit Table", "Sequence & Trigger", "Payment Procedure", "Views", "Live Object Status"
        ])
        with t1:
            st.markdown("**1. ComplaintAudit table**")
            st.write("Stores every complaint status change recorded by the trigger.")
            st.code(audit_table_code, language="sql")
            st.markdown("**What to point out:** OldStatus, NewStatus, ChangedAt and ChangedBy preserve the audit details.")
        with t2:
            st.markdown("**2. ComplaintAuditSeq sequence**")
            st.write("Generates a unique AuditID whenever the trigger inserts an audit record.")
            st.code(sequence_code, language="sql")
            st.markdown("**3. TRG_COMPLAINT_STATUS_AUDIT trigger**")
            st.write("Runs automatically after a complaint Status is updated to a different value.")
            st.code(trigger_code, language="sql")
            st.caption(":OLD refers to the previous values; :NEW refers to the updated values.")
        with t3:
            st.markdown("**4. REGISTER_MAINTENANCE_PAYMENT stored procedure**")
            st.write("Validates the payment, prevents overpayment, inserts the payment and recalculates the bill status.")
            st.code(procedure_code, language="sql")
            st.caption("The Streamlit Payment Tracking form calls this procedure. The Python application commits the transaction after a successful call.")
        with t4:
            st.markdown("**5. BILLPAYMENTSUMMARYVIEW**")
            st.write("Combines maintenance bills and payments to calculate amount paid and balance due.")
            st.code(bill_view_code, language="sql")
            st.markdown("**6. COMPLAINTAUDITVIEW**")
            st.write("Provides a reusable view of the complaint audit history.")
            st.code(audit_view_code, language="sql")
        with t5:
            st.markdown("**Oracle object compilation/status check**")
            st.write("This table reads the current status of the six File 07 objects from your connected Oracle schema.")
            object_status = read_query("""
                SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
                FROM USER_OBJECTS
                WHERE OBJECT_NAME IN (
                    'COMPLAINTAUDIT', 'COMPLAINTAUDITSEQ',
                    'TRG_COMPLAINT_STATUS_AUDIT',
                    'REGISTER_MAINTENANCE_PAYMENT',
                    'BILLPAYMENTSUMMARYVIEW', 'COMPLAINTAUDITVIEW'
                )
                ORDER BY OBJECT_TYPE, OBJECT_NAME
            """)
            if object_status.empty:
                st.warning("No File 07 objects were found in the connected Oracle schema. Check that File 07 was executed in this same schema.")
            else:
                st.dataframe(object_status, use_container_width=True, hide_index=True)
                expected_objects = 6
                valid_objects = int((object_status["STATUS"] == "VALID").sum())
                c1, c2 = st.columns(2)
                c1.metric("Objects found", f"{len(object_status)} / {expected_objects}")
                c2.metric("Objects marked VALID", f"{valid_objects} / {expected_objects}")
                if len(object_status) == expected_objects and valid_objects == expected_objects:
                    st.success("All six File 07 database objects are present and VALID.")
                else:
                    st.warning("Some File 07 objects are missing or not VALID. Review the SQL script in SQL Developer.")

        with st.expander("How to present this page to your professor"):
            st.markdown(
                "1. Show the trigger code and explain that it automatically records a complaint status change.\n"
                "2. Show the sequence and explain how it creates the Audit ID.\n"
                "3. Show the payment procedure and then demonstrate it using Payment Tracking.\n"
                "4. Show both views and their live outputs in the Complaint Audit History and Bill Payment Summary pages.\n"
                "5. Finish with Live Object Status to show that Oracle has the six File 07 objects."
            )

    # =================================================================
    # VENDOR MANAGEMENT
    # =================================================================
    elif page == "Vendor Management":
        st.title("Vendor Management")
        st.subheader("Registered Vendors")
        vendors = read_query("""
            SELECT VENDORID, NAME, SERVICETYPE, CONTACT
            FROM VENDOR
            ORDER BY NAME
        """)
        st.dataframe(vendors, use_container_width=True, hide_index=True)

    # =================================================================
    # WORK ORDERS
    # =================================================================
    elif page == "Work Orders":
        st.title("Work Order Management")
        st.caption("Assign registered complaints to vendors and track repair completion.")

        # -------------------------------------------------------------
        # CREATE A NEW WORK ORDER
        # -------------------------------------------------------------
        st.subheader("Create New Work Order")

        # Only show active complaints that do not already have a work order.
        available_complaints = read_query("""
            SELECT
                C.COMPLAINTID,
                C.FLATNO,
                C.CATEGORY,
                C.DESCRIPTION,
                C.STATUS
            FROM COMPLAINT C
            WHERE C.STATUS IN ('Open', 'In Progress')
              AND NOT EXISTS (
                  SELECT 1
                  FROM WORKORDER W
                  WHERE W.COMPLAINTID = C.COMPLAINTID
              )
            ORDER BY C.COMPLAINTDATE DESC, C.COMPLAINTID DESC
        """)

        available_vendors = read_query("""
            SELECT VENDORID, NAME, SERVICETYPE
            FROM VENDOR
            ORDER BY NAME
        """)

        if available_complaints.empty:
            st.info(
                "There are no unassigned open complaints. "
                "Register a new complaint or check whether existing complaints "
                "already have work orders."
            )
        elif available_vendors.empty:
            st.warning(
                "No vendors are registered. Add a vendor in Vendor Management "
                "before creating a work order."
            )
        else:
            complaint_ids = available_complaints["COMPLAINTID"].tolist()
            vendor_ids = available_vendors["VENDORID"].tolist()

            def complaint_label(complaint_id):
                row = available_complaints.loc[
                    available_complaints["COMPLAINTID"] == complaint_id
                ].iloc[0]
                description = str(row["DESCRIPTION"] or "")
                short_description = (
                    description[:65] + "..." if len(description) > 65 else description
                )
                return (
                    f"Complaint {complaint_id} | Flat {row['FLATNO']} | "
                    f"{row['CATEGORY']} | {short_description}"
                )

            def vendor_label(vendor_id):
                row = available_vendors.loc[
                    available_vendors["VENDORID"] == vendor_id
                ].iloc[0]
                return f"{vendor_id} | {row['NAME']} ({row['SERVICETYPE']})"

            with st.form("create_work_order_form", clear_on_submit=True):
                selected_complaint_id = st.selectbox(
                    "Select Unassigned Complaint",
                    complaint_ids,
                    format_func=complaint_label,
                )
                selected_vendor_id = st.selectbox(
                    "Assign Vendor",
                    vendor_ids,
                    format_func=vendor_label,
                )
                st.caption(
                    "Choose a vendor whose service type matches the complaint. "
                    "The assignment is made manually by the administrator."
                )
                create_work_order = st.form_submit_button(
                    "Create Work Order", type="primary"
                )

            if create_work_order:
                try:
                    # MAX + 1 is suitable for this single-user classroom demo.
                    # For a multi-user production system, use an Oracle SEQUENCE.
                    next_number_df = read_query("""
                        SELECT NVL(
                            MAX(TO_NUMBER(REGEXP_SUBSTR(WORKORDERID, '[0-9]+$'))),
                            0
                        ) + 1 AS NEXT_NUMBER
                        FROM WORKORDER
                    """)
                    next_number = int(next_number_df.iloc[0]["NEXT_NUMBER"])
                    new_workorder_id = f"W{next_number:03d}"

                    # Recheck that the complaint has not been assigned since
                    # the dropdown was loaded.
                    already_assigned = read_query("""
                        SELECT COUNT(*) AS TOTAL
                        FROM WORKORDER
                        WHERE COMPLAINTID = :complaint_id
                    """, {"complaint_id": selected_complaint_id})

                    if int(already_assigned.iloc[0]["TOTAL"]) > 0:
                        st.warning(
                            "This complaint already has a work order. "
                            "Refresh the page and select another complaint."
                        )
                    else:
                        execute_dml("""
                            INSERT INTO WORKORDER
                                (WORKORDERID, COMPLAINTID, VENDORID,
                                 ASSIGNEDDATE, COMPLETIONDATE)
                            VALUES
                                (:workorder_id, :complaint_id, :vendor_id,
                                 SYSDATE, NULL)
                        """, {
                            "workorder_id": new_workorder_id,
                            "complaint_id": selected_complaint_id,
                            "vendor_id": selected_vendor_id,
                        })

                        # Move a newly assigned complaint from Open to In Progress.
                        execute_dml("""
                            UPDATE COMPLAINT
                            SET STATUS = 'In Progress'
                            WHERE COMPLAINTID = :complaint_id
                              AND STATUS = 'Open'
                        """, {"complaint_id": selected_complaint_id})

                        st.success(
                            f"Work order {new_workorder_id} created successfully. "
                            f"Complaint {selected_complaint_id} was assigned to "
                            f"vendor {selected_vendor_id}."
                        )
                        st.rerun()

                except Exception as exc:
                    st.error(f"Could not create work order: {exc}")

        # -------------------------------------------------------------
        # UPDATE WORK ORDER COMPLETION
        # -------------------------------------------------------------
        st.divider()
        st.subheader("Update Work Order Completion")

        pending_workorders = read_query("""
            SELECT
                W.WORKORDERID,
                W.COMPLAINTID,
                W.VENDORID,
                W.ASSIGNEDDATE,
                C.FLATNO,
                C.CATEGORY
            FROM WORKORDER W
            LEFT JOIN COMPLAINT C ON W.COMPLAINTID = C.COMPLAINTID
            WHERE W.COMPLETIONDATE IS NULL
            ORDER BY W.ASSIGNEDDATE DESC
        """)

        if pending_workorders.empty:
            st.info("There are no pending work orders to update.")
        else:
            pending_ids = pending_workorders["WORKORDERID"].tolist()

            def pending_workorder_label(workorder_id):
                row = pending_workorders.loc[
                    pending_workorders["WORKORDERID"] == workorder_id
                ].iloc[0]
                return (
                    f"{workorder_id} | Complaint {row['COMPLAINTID']} | "
                    f"Flat {row['FLATNO']} | {row['CATEGORY']} | "
                    f"Vendor {row['VENDORID']}"
                )

            from datetime import date, datetime, time

            with st.form("complete_work_order_form"):
                selected_workorder_id = st.selectbox(
                    "Select Pending Work Order",
                    pending_ids,
                    format_func=pending_workorder_label,
                )
                completion_date = st.date_input(
                    "Completion Date",
                    value=date.today(),
                    min_value=date(2000, 1, 1),
                )
                mark_complaint_resolved = st.checkbox(
                    "Also mark the related complaint as Resolved",
                    value=True,
                )
                complete_work_order = st.form_submit_button(
                    "Save Completion", type="primary"
                )

            if complete_work_order:
                try:
                    assigned_row = pending_workorders.loc[
                        pending_workorders["WORKORDERID"] == selected_workorder_id
                    ].iloc[0]
                    assigned_value = assigned_row["ASSIGNEDDATE"]
                    if hasattr(assigned_value, "date"):
                        assigned_date = assigned_value.date()
                    else:
                        assigned_date = assigned_value

                    if completion_date < assigned_date:
                        st.error("Completion date cannot be earlier than the assigned date.")
                    else:
                        completion_datetime = datetime.combine(
                            completion_date, time.min
                        )
                        execute_dml("""
                            UPDATE WORKORDER
                            SET COMPLETIONDATE = :completion_date
                            WHERE WORKORDERID = :workorder_id
                              AND COMPLETIONDATE IS NULL
                        """, {
                            "completion_date": completion_datetime,
                            "workorder_id": selected_workorder_id,
                        })

                        if mark_complaint_resolved:
                            execute_dml("""
                                UPDATE COMPLAINT
                                SET STATUS = 'Resolved'
                                WHERE COMPLAINTID = :complaint_id
                            """, {
                                "complaint_id": int(assigned_row["COMPLAINTID"])
                            })

                        st.success(
                            f"Work order {selected_workorder_id} marked as completed."
                        )
                        st.rerun()

                except Exception as exc:
                    st.error(f"Could not update work order completion: {exc}")

        # -------------------------------------------------------------
        # DISPLAY ALL WORK ORDER RECORDS
        # -------------------------------------------------------------
        st.divider()
        st.subheader("Work Order Records")

        workorders = read_query("""
            SELECT WORKORDERID, COMPLAINTID, VENDORID,
                   ASSIGNEDDATE, COMPLETIONDATE
            FROM WORKORDER
            ORDER BY ASSIGNEDDATE DESC, WORKORDERID DESC
        """)

        if workorders.empty:
            st.info("No work orders have been created yet.")
        else:
            st.dataframe(
                workorders,
                use_container_width=True,
                hide_index=True,
            )

    # =================================================================
    # SOCIETY NOTICES
    # =================================================================
    elif page == "Society Notices":
        st.title("Society Notice Board")
        st.caption("Publish announcements for residents and view previously published society notices.")

        st.subheader("Add New Society Notice")
        with st.form("add_society_notice_form", clear_on_submit=True):
            notice_title = st.text_input(
                "Notice Title",
                placeholder="e.g. Water Supply Interruption"
            )
            notice_content = st.text_area(
                "Notice Content",
                placeholder="Enter the complete announcement for residents..."
            )
            publish_notice = st.form_submit_button("Publish Notice", type="primary")

        if publish_notice:
            if not notice_title.strip() or not notice_content.strip():
                st.warning("Please enter both the notice title and notice content.")
            else:
                try:
                    next_notice_number = int(read_query("""
                        SELECT NVL(MAX(TO_NUMBER(SUBSTR(NOTICEID, 2))), 0) + 1 AS NEXT_ID
                        FROM NOTICE
                        WHERE REGEXP_LIKE(NOTICEID, '^N[0-9]+$')
                    """).iloc[0]["NEXT_ID"])
                    new_notice_id = f"N{next_notice_number:02d}"

                    execute_dml("""
                        INSERT INTO NOTICE (NOTICEID, TITLE, CONTENT, NOTICEDATE)
                        VALUES (:notice_id, :title, :content, SYSDATE)
                    """, {
                        "notice_id": new_notice_id,
                        "title": notice_title.strip(),
                        "content": notice_content.strip()
                    })
                    st.success(f"Notice {new_notice_id} published successfully.")
                    st.rerun()
                except Exception as exc:
                    st.error(f"Could not publish the notice. Details: {exc}")

        st.divider()
        st.subheader("Published Society Notices")
        notices = read_query("""
            SELECT NOTICEID, TITLE, CONTENT, NOTICEDATE
            FROM NOTICE
            ORDER BY NOTICEDATE DESC, NOTICEID DESC
        """)
        st.dataframe(notices, use_container_width=True, hide_index=True)

except Exception as exc:
    st.error("Unable to load this page or connect to Oracle.")
    st.code(str(exc))
    st.markdown("""
    **Check these items:**
    - Oracle database service is running.
    - `.streamlit/secrets.toml` has the correct host, port, username and service name.
    - SQL Developer and Streamlit use the same Oracle account and service.
    - All seven project tables exist in that account's schema.
    """)
