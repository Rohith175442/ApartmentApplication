-- ============================================================================
-- APARTMENT SOCIETY MAINTENANCE AND COMPLAINT SYSTEM
-- Oracle - Cleanup / Drop Tables  (MAXIMUM COMPATIBILITY - plain SQL only)
-- ============================================================================
-- Drops all 7 project tables (child tables first).
-- NOTE: if a table does not exist yet you may see "ORA-00942: table or view
-- does not exist". That is HARMLESS - it just means there was nothing to drop.
-- Works in any tool: db<>fiddle, OneCompiler, Live SQL, APEX, SQL Developer,
-- SQL Developer Web, SQL*Plus.
-- ============================================================================

DROP TABLE WorkOrder CASCADE CONSTRAINTS;
DROP TABLE Payment CASCADE CONSTRAINTS;
DROP TABLE MaintenanceBill CASCADE CONSTRAINTS;
DROP TABLE Complaint CASCADE CONSTRAINTS;
DROP TABLE Notice CASCADE CONSTRAINTS;
DROP TABLE Vendor CASCADE CONSTRAINTS;
DROP TABLE FlatOwner CASCADE CONSTRAINTS;

-- All project tables dropped (if they existed).
