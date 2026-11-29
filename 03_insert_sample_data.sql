-- ============================================================================
-- STEP 3 : INSERT SAMPLE DATA
-- ============================================================================

-- 3.1 FlatOwner (12 flats)
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (1,  'A-101', 'Ramesh Sharma',  '9876543210', TO_DATE('15-JAN-2020','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (2,  'A-102', 'Priya Patel',    '9876543211', TO_DATE('20-FEB-2020','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (3,  'A-103', 'Karan Malhotra', '9876543215', TO_DATE('11-MAR-2020','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (4,  'B-201', 'Amit Singh',     '9876543212', TO_DATE('10-MAR-2021','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (5,  'B-202', 'Sneha Reddy',    '9876543213', TO_DATE('05-APR-2021','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (6,  'B-203', 'Vikram Rao',     '9876543216', TO_DATE('22-MAY-2021','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (7,  'C-301', 'Rajiv Mehta',    '9876543214', TO_DATE('12-JUN-2022','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (8,  'C-302', 'Anjali Nair',    '9876543217', TO_DATE('18-JUL-2022','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (9,  'C-303', 'Deepak Verma',   '9876543218', TO_DATE('30-AUG-2022','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (10, 'D-401', 'Farah Khan',     '9876543219', TO_DATE('09-SEP-2023','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (11, 'D-402', 'Manish Gupta',   '9876543220', TO_DATE('14-OCT-2023','DD-MON-YYYY'));
INSERT INTO FlatOwner (OwnerID, FlatNo, Name, Phone, JoinDate) VALUES (12, 'D-403', 'Pooja Iyer',     '9876543221', TO_DATE('02-NOV-2023','DD-MON-YYYY'));
select * from FlatOwner;
-- 3.2 MaintenanceBill (48 bills = 12 flats x 4 months)
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (101, 'A-101', 'January-2025',  2000, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (102, 'A-101', 'February-2025', 2000, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (103, 'A-101', 'March-2025',    2000, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (104, 'A-101', 'April-2025',    2000, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (105, 'A-102', 'January-2025',  2000, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (106, 'A-102', 'February-2025', 2000, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (107, 'A-102', 'March-2025',    2000, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Partial');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (108, 'A-102', 'April-2025',    2000, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (109, 'A-103', 'January-2025',  2000, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (110, 'A-103', 'February-2025', 2000, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (111, 'A-103', 'March-2025',    2000, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (112, 'A-103', 'April-2025',    2000, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (113, 'B-201', 'January-2025',  2500, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (114, 'B-201', 'February-2025', 2500, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (115, 'B-201', 'March-2025',    2500, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (116, 'B-201', 'April-2025',    2500, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (117, 'B-202', 'January-2025',  2500, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Partial');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (118, 'B-202', 'February-2025', 2500, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (119, 'B-202', 'March-2025',    2500, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (120, 'B-202', 'April-2025',    2500, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (121, 'B-203', 'January-2025',  2500, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (122, 'B-203', 'February-2025', 2500, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (123, 'B-203', 'March-2025',    2500, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (124, 'B-203', 'April-2025',    2500, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (125, 'C-301', 'January-2025',  3000, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (126, 'C-301', 'February-2025', 3000, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (127, 'C-301', 'March-2025',    3000, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (128, 'C-301', 'April-2025',    3000, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (129, 'C-302', 'January-2025',  3000, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (130, 'C-302', 'February-2025', 3000, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (131, 'C-302', 'March-2025',    3000, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (132, 'C-302', 'April-2025',    3000, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Partial');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (133, 'C-303', 'January-2025',  3000, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (134, 'C-303', 'February-2025', 3000, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (135, 'C-303', 'March-2025',    3000, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (136, 'C-303', 'April-2025',    3000, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (137, 'D-401', 'January-2025',  3500, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (138, 'D-401', 'February-2025', 3500, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (139, 'D-401', 'March-2025',    3500, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (140, 'D-401', 'April-2025',    3500, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (141, 'D-402', 'January-2025',  3500, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (142, 'D-402', 'February-2025', 3500, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Partial');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (143, 'D-402', 'March-2025',    3500, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (144, 'D-402', 'April-2025',    3500, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (145, 'D-403', 'January-2025',  3500, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (146, 'D-403', 'February-2025', 3500, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (147, 'D-403', 'March-2025',    3500, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Paid');
INSERT INTO MaintenanceBill (BillID, FlatNo, Month, Amount, DueDate, Status) VALUES (148, 'D-403', 'April-2025',    3500, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Unpaid');

-- 3.3 Payment (34 payments)
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (1,  101, TO_DATE('02-FEB-2025','DD-MON-YYYY'), 'Online', 2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (2,  102, TO_DATE('03-MAR-2025','DD-MON-YYYY'), 'Cash',   2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (3,  103, TO_DATE('02-APR-2025','DD-MON-YYYY'), 'Online', 2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (4,  105, TO_DATE('01-FEB-2025','DD-MON-YYYY'), 'Cheque', 2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (5,  106, TO_DATE('01-MAR-2025','DD-MON-YYYY'), 'Online', 2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (6,  109, TO_DATE('02-FEB-2025','DD-MON-YYYY'), 'Cash',   2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (7,  111, TO_DATE('03-APR-2025','DD-MON-YYYY'), 'Online', 2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (8,  113, TO_DATE('01-FEB-2025','DD-MON-YYYY'), 'Online', 2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (9,  114, TO_DATE('02-MAR-2025','DD-MON-YYYY'), 'Card',   2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (10, 118, TO_DATE('03-MAR-2025','DD-MON-YYYY'), 'Online', 2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (11, 119, TO_DATE('01-APR-2025','DD-MON-YYYY'), 'Cash',   2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (12, 120, TO_DATE('02-MAY-2025','DD-MON-YYYY'), 'Online', 2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (13, 121, TO_DATE('01-FEB-2025','DD-MON-YYYY'), 'Cheque', 2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (14, 122, TO_DATE('02-MAR-2025','DD-MON-YYYY'), 'Online', 2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (15, 123, TO_DATE('03-APR-2025','DD-MON-YYYY'), 'Cash',   2500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (16, 127, TO_DATE('01-APR-2025','DD-MON-YYYY'), 'Online', 3000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (17, 129, TO_DATE('02-FEB-2025','DD-MON-YYYY'), 'Online', 3000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (18, 130, TO_DATE('01-MAR-2025','DD-MON-YYYY'), 'Card',   3000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (19, 131, TO_DATE('02-APR-2025','DD-MON-YYYY'), 'Online', 3000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (20, 133, TO_DATE('03-FEB-2025','DD-MON-YYYY'), 'Cash',   3000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (21, 134, TO_DATE('01-MAR-2025','DD-MON-YYYY'), 'Online', 3000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (22, 137, TO_DATE('01-FEB-2025','DD-MON-YYYY'), 'Online', 3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (23, 138, TO_DATE('02-MAR-2025','DD-MON-YYYY'), 'Cheque', 3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (24, 139, TO_DATE('03-APR-2025','DD-MON-YYYY'), 'Online', 3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (25, 140, TO_DATE('01-MAY-2025','DD-MON-YYYY'), 'Card',   3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (26, 141, TO_DATE('02-FEB-2025','DD-MON-YYYY'), 'Online', 3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (27, 143, TO_DATE('01-APR-2025','DD-MON-YYYY'), 'Online', 3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (28, 145, TO_DATE('01-FEB-2025','DD-MON-YYYY'), 'Online', 3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (29, 146, TO_DATE('02-MAR-2025','DD-MON-YYYY'), 'Cash',   3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (30, 147, TO_DATE('03-APR-2025','DD-MON-YYYY'), 'Online', 3500);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (31, 107, TO_DATE('05-APR-2025','DD-MON-YYYY'), 'Online', 1000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (32, 117, TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Cash',   1200);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (33, 132, TO_DATE('05-MAY-2025','DD-MON-YYYY'), 'Online', 2000);
INSERT INTO Payment (PaymentID, BillID, PaymentDate, PaymentMode, Amount) VALUES (34, 142, TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Cheque', 1200);

-- 3.4 Complaint (12 complaints)
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (501, 'A-101', 'Plumbing',     'Leakage in kitchen sink needs immediate repair.',       TO_DATE('01-FEB-2025','DD-MON-YYYY'), 'Resolved');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (502, 'B-201', 'Lift',         'Lift is not working from the 3rd floor onwards.',       TO_DATE('05-FEB-2025','DD-MON-YYYY'), 'Open');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (503, 'C-301', 'Security',     'Main gate lock is broken and not closing properly.',    TO_DATE('10-FEB-2025','DD-MON-YYYY'), 'In Progress');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (504, 'A-102', 'Plumbing',     'Low water pressure in the bathroom.',                   TO_DATE('12-FEB-2025','DD-MON-YYYY'), 'Open');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (505, 'B-202', 'Electrical',   'Lobby light on the 2nd floor is flickering.',           TO_DATE('15-FEB-2025','DD-MON-YYYY'), 'Resolved');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (506, 'C-302', 'Lift',         'Lift door making loud noise while closing.',            TO_DATE('20-FEB-2025','DD-MON-YYYY'), 'In Progress');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (507, 'D-401', 'Water',        'No water supply in the top floor flats since morning.', TO_DATE('25-FEB-2025','DD-MON-YYYY'), 'Open');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (508, 'A-103', 'Housekeeping', 'Staircase not cleaned for the last three days.',        TO_DATE('01-MAR-2025','DD-MON-YYYY'), 'Resolved');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (509, 'B-203', 'Security',     'Unknown person seen near the parking area at night.',   TO_DATE('05-MAR-2025','DD-MON-YYYY'), 'Closed');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (510, 'C-303', 'Pest Control', 'Cockroaches found near the garbage chute.',             TO_DATE('09-MAR-2025','DD-MON-YYYY'), 'Open');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (511, 'D-402', 'Gardening',    'Overgrown plants blocking the walkway.',                TO_DATE('14-MAR-2025','DD-MON-YYYY'), 'In Progress');
INSERT INTO Complaint (ComplaintID, FlatNo, Category, Description, ComplaintDate, Status) VALUES (512, 'D-403', 'Electrical',   'Power backup not switching on during outage.',          TO_DATE('18-MAR-2025','DD-MON-YYYY'), 'Resolved');

-- 3.5 Vendor (8 vendors)
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V01', 'QuickFix Plumbers',       'Plumbing',     '9111111111');
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V02', 'LiftCare Services',       'Lift',         '9222222222');
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V03', 'SecureGuard',             'Security',     '9333333333');
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V04', 'BrightSpark Electrical',  'Electrical',   '9444444444');
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V05', 'AquaTech Water Solutions','Water',        '9555555555');
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V06', 'GreenThumb Landscaping',  'Gardening',    '9666666666');
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V07', 'CleanSweep Housekeeping', 'Housekeeping', '9777777777');
INSERT INTO Vendor (VendorID, Name, ServiceType, Contact) VALUES ('V08', 'PestiSafe Pest Control',  'Pest Control', '9888888888');

-- 3.6 WorkOrder (12 work orders)
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W001', 501, 'V01', TO_DATE('02-FEB-2025','DD-MON-YYYY'), TO_DATE('04-FEB-2025','DD-MON-YYYY'));
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W002', 502, 'V02', TO_DATE('06-FEB-2025','DD-MON-YYYY'), NULL);
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W003', 503, 'V03', TO_DATE('11-FEB-2025','DD-MON-YYYY'), NULL);
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W004', 504, 'V01', TO_DATE('13-FEB-2025','DD-MON-YYYY'), NULL);
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W005', 505, 'V04', TO_DATE('16-FEB-2025','DD-MON-YYYY'), TO_DATE('18-FEB-2025','DD-MON-YYYY'));
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W006', 506, 'V02', TO_DATE('21-FEB-2025','DD-MON-YYYY'), NULL);
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W007', 507, 'V05', TO_DATE('26-FEB-2025','DD-MON-YYYY'), NULL);
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W008', 508, 'V07', TO_DATE('02-MAR-2025','DD-MON-YYYY'), TO_DATE('03-MAR-2025','DD-MON-YYYY'));
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W009', 509, 'V03', TO_DATE('06-MAR-2025','DD-MON-YYYY'), TO_DATE('08-MAR-2025','DD-MON-YYYY'));
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W010', 510, 'V08', TO_DATE('10-MAR-2025','DD-MON-YYYY'), NULL);
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W011', 511, 'V06', TO_DATE('15-MAR-2025','DD-MON-YYYY'), NULL);
INSERT INTO WorkOrder (WorkOrderID, ComplaintID, VendorID, AssignedDate, CompletionDate) VALUES ('W012', 512, 'V04', TO_DATE('19-MAR-2025','DD-MON-YYYY'), TO_DATE('21-MAR-2025','DD-MON-YYYY'));

-- 3.7 Notice (6 notices)
INSERT INTO Notice (NoticeID, Title, Content, NoticeDate) VALUES ('N01', 'General Body Meeting', 'Monthly general body meeting is scheduled on 10th March at 6:00 PM in the community hall.', TO_DATE('01-MAR-2025','DD-MON-YYYY'));
INSERT INTO Notice (NoticeID, Title, Content, NoticeDate) VALUES ('N02', 'Water Supply Interruption', 'Water supply will be unavailable on 5th March from 10:00 AM to 4:00 PM due to overhead tank cleaning.', TO_DATE('25-FEB-2025','DD-MON-YYYY'));
INSERT INTO Notice (NoticeID, Title, Content, NoticeDate) VALUES ('N03', 'Lift Maintenance', 'The B-wing lift will be under maintenance on 12th March from 9:00 AM to 1:00 PM. Please use the staircase.', TO_DATE('08-MAR-2025','DD-MON-YYYY'));
INSERT INTO Notice (NoticeID, Title, Content, NoticeDate) VALUES ('N04', 'Maintenance Bill Due', 'April 2025 maintenance bills are due on 5th May 2025. Kindly pay on time to avoid penalty.', TO_DATE('05-APR-2025','DD-MON-YYYY'));
INSERT INTO Notice (NoticeID, Title, Content, NoticeDate) VALUES ('N05', 'Holi Celebration', 'Holi celebration will be held in the community park on 14th March from 10:00 AM onwards. All are welcome.', TO_DATE('10-MAR-2025','DD-MON-YYYY'));
INSERT INTO Notice (NoticeID, Title, Content, NoticeDate) VALUES ('N06', 'Pest Control Drive', 'A society-wide pest control drive is scheduled on 20th March. Please keep your premises ready.', TO_DATE('15-MAR-2025','DD-MON-YYYY'));

COMMIT;