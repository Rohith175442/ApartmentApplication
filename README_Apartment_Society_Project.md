# Apartment Society Maintenance & Complaint System

**Reviewed project package — Oracle Database + Python + Streamlit**

## 1. What this project does

This application manages flat owners, maintenance bills, payments, complaints, vendors, work orders, and society notices. Oracle stores the records; `app.py` uses Python (`oracledb`, `pandas`) and Streamlit to display and update them.

## 2. Project structure

| File/folder | Purpose |
|---|---|
| `app.py` | Main Streamlit application; checks the schema before showing modules. |
| `02_create_tables.sql` | Creates all seven project tables in a fresh, empty schema. |
| `02b_create_remaining_tables.sql` | Targeted recovery DDL for the reported case where `FLATOWNER` exists and the other six tables are absent. Use only after verification. |
| `03_insert_sample_data.sql` | Full demonstration data; run once in a fresh schema after creating all tables. |
| `03b_insert_related_sample_data.sql` | Optional seed for the six related tables without reinserting FlatOwner; use only when those tables are newly created and empty and the existing flat numbers match the sample data. |
| `04_queries.sql` | Six example reporting queries. |
| `05_views.sql` | Creates `PendingComplaintsView`. Run after tables exist. |
| `06_verify_schema.sql` | Read-only schema inspection; safe to run at any time. |
| `01_drop_tables.sql` | Destructive reset script. Drops all seven project tables and data. |
| `00_RUN_ALL.sql` | Combined destructive rebuild/demo script; drops and recreates tables. Use only when intentionally resetting a disposable schema. |
| `test_connection.py` | Prints Oracle connectivity and table/column information. |
| `.streamlit/secrets.toml.example` | Safe template for local Oracle credentials. |
| `diagrams/Apartment_Society_ER_Diagram.png` | Updated ER diagram matching `02_create_tables.sql`. |
| `requirements.txt` | Python dependencies. |

## 3. Schema used by the app

The app expects these seven tables in the **same Oracle account and service** used in `.streamlit/secrets.toml`: `FLATOWNER`, `MAINTENANCEBILL`, `PAYMENT`, `COMPLAINT`, `VENDOR`, `WORKORDER`, and `NOTICE`. The app checks table names and required columns at startup and shows a clear error if the connected schema is incomplete.

Relationships defined in `02_create_tables.sql`:

- `MAINTENANCEBILL.FLATNO` → `FLATOWNER.FLATNO`
- `COMPLAINT.FLATNO` → `FLATOWNER.FLATNO`
- `PAYMENT.BILLID` → `MAINTENANCEBILL.BILLID`
- `WORKORDER.COMPLAINTID` → `COMPLAINT.COMPLAINTID`
- `WORKORDER.VENDORID` → `VENDOR.VENDORID`
- `NOTICE` is independent in the current schema.

The foreign-key columns are nullable in the current DDL; the diagram reflects that rather than assuming every child record must have a parent. `FLATOWNER.FLATNO` is both `NOT NULL` and `UNIQUE`, allowing the two tables to reference it.

## 4. First-time setup (do this carefully)

### A. Check the Oracle connection

The typical local settings for this project are host `localhost`, port `1521`, service name `freepdb1`, and username `system` **if that is the account where you created the tables**. Use the same service and username in SQL Developer and Streamlit. Do not share your password.

Create your local secrets file:

1. Copy `.streamlit/secrets.toml.example` to `.streamlit/secrets.toml`.
2. Open `secrets.toml` locally and replace `YOUR_ORACLE_PASSWORD` with your actual Oracle password.
3. Never upload or share the real `secrets.toml`. It is excluded from this ZIP.

### B. Check before changing anything

In SQL Developer, connect using the same user and service as the app, open a SQL Worksheet, and run `06_verify_schema.sql`. This script only reads metadata.

**Important for your current situation:** you previously found `FLATOWNER` but not the other six tables in `USER_TABLES`. Do not run `01_drop_tables.sql` or `00_RUN_ALL.sql` just to fix that error; the combined script deletes existing project data before rebuilding. First verify that SQL Developer is connected to the same service/account as Streamlit. If the six tables are truly absent, `02b_create_remaining_tables.sql` is provided to create those six while preserving `FLATOWNER`. Run it only if the verification query confirms those six tables are absent in the current schema. Before using `03b_insert_related_sample_data.sql`, confirm the existing `FLATOWNER` contains the sample flat numbers A-101 through D-403 and that the six newly created tables are empty. Do not blindly rerun the full sample-data script if owners already exist, because duplicate primary/unique keys may be raised.

### C. Fresh empty schema only

If this is a **new, disposable project schema with no data to preserve**, run `02_create_tables.sql` once, then `03_insert_sample_data.sql` once, and optionally `05_views.sql`. Run scripts in SQL Developer using **Run Script (F5)** when executing a whole file. Do not use `00_RUN_ALL.sql` unless you deliberately want its destructive drop-and-recreate behavior.

## 5. Run the app in VS Code (after the database tables exist)

Open the project folder in VS Code, open Terminal → New Terminal, and make sure the terminal is in this folder. Then run:

```powershell
# Create the environment only if it does not already exist
py -m venv .venv

# Activate it in PowerShell
.\.venv\Scripts\Activate.ps1

# Install dependencies (first setup or if packages are missing)
python -m pip install -r requirements.txt

# Start the website
python -m streamlit run app.py
```

If `.venv` already exists and works, do not recreate it; just activate it and start Streamlit. Open the local URL printed in the terminal, usually `http://localhost:8501`. Keep the terminal running while using the app.

## 6. Daily startup

1. Ensure the Oracle database/listener is running.
2. Open the existing project folder in VS Code.
3. Activate `.venv` in the terminal.
4. Run `python -m streamlit run app.py`.

You do **not** need to rerun SQL scripts every day. Committed database records persist in Oracle. Closing Streamlit stops the website but does not delete the database.

## 7. App features

- **Dashboard:** live row counts from the seven Oracle tables.
- **Owner Management:** displays owner and flat details.
- **Maintenance Bills:** displays bill amounts, due dates, and statuses.
- **Payment Tracking:** displays payments and payment modes.
- **Complaint Management:** lists complaints, inserts a new complaint, and updates its status.
- **Vendor Management:** lists service vendors.
- **Work Orders:** lists complaint/vendor assignments and dates.
- **Society Notices:** lists notices.

Complaint submission validates that a description is entered and commits the insert. Status changes also commit to Oracle. The demo currently creates complaint IDs using `MAX(COMPLAINTID) + 1`, which is acceptable for a single-user classroom demo but can collide if multiple users submit simultaneously. A database sequence is recommended if this becomes a multi-user application.

## 8. Troubleshooting

### `ORA-00942: table or view does not exist`

The connected user cannot see a referenced table. Check that all seven tables exist under the user in `secrets.toml`, and confirm the SQL Developer connection uses the same username and service. If tables are in another schema, either connect as that schema owner or deliberately grant access and qualify the schema names; do not guess.

### `ORA-12505` or connection/listener error

Check host, port, and service name. This project was previously configured for service name `freepdb1` on `localhost:1521`; do not replace it with SID `XE` unless your actual Oracle setup uses that SID.

### `ModuleNotFoundError`

Activate `.venv` and run `python -m pip install -r requirements.txt`.

### Password or secrets error

Ensure `.streamlit/secrets.toml` exists and has a `[oracle]` section with `user`, `password`, `host`, `port`, and `service_name`. Never paste the password into chat or screenshots.

### A table exists but the app still reports it missing

Run `06_verify_schema.sql` in the exact account/service used by Streamlit. The app validates `USER_TAB_COLUMNS`, so tables owned by a different schema will not count as the current user's own tables.

## 9. Presentation explanation

“My project is an Apartment Society Maintenance and Complaint System. Oracle Database stores data in seven tables. Python connects to Oracle using the `oracledb` driver, and Streamlit provides the user interface. The dashboard displays database record counts. Separate modules show owners, maintenance bills, payments, complaints, vendors, work orders, and notices. Users can submit complaints and update complaint status, and those changes are committed to Oracle.”

## 10. Final safety checklist

- Keep your actual `.streamlit/secrets.toml` private.
- Use the same Oracle username and service in SQL Developer and Streamlit.
- Do not run `01_drop_tables.sql` or `00_RUN_ALL.sql` unless intentionally resetting data.
- Run sample-data inserts only once per fresh schema.
- Test all pages and complaint actions before the presentation.
