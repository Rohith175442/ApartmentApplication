-- 2.1 FlatOwner - flat owners of the society
CREATE TABLE FlatOwner (
    OwnerID   NUMBER(6)       PRIMARY KEY,
    FlatNo    VARCHAR2(10)    UNIQUE
                              NOT NULL,
    Name      VARCHAR2(100)   NOT NULL,
    Phone     VARCHAR2(15),
    JoinDate  DATE            NOT NULL
);

-- 2.2 MaintenanceBill - monthly maintenance bill per flat
CREATE TABLE MaintenanceBill (
    BillID    NUMBER(6)       PRIMARY KEY,
    FlatNo    VARCHAR2(10)    REFERENCES FlatOwner(FlatNo),
    Month     VARCHAR2(20)    NOT NULL,
    Amount    NUMBER(10,2)    NOT NULL
                              CHECK (Amount > 0),
    DueDate   DATE            NOT NULL,
    Status    VARCHAR2(15)    NOT NULL
                              CHECK (Status IN ('Paid','Unpaid','Partial'))
);

-- 2.3 Payment - payments made against bills
--     (column is PaymentMode because MODE is a reserved word in Oracle 23ai/26ai)
CREATE TABLE Payment (
    PaymentID   NUMBER(6)     PRIMARY KEY,
    BillID      NUMBER(6)     REFERENCES MaintenanceBill(BillID),
    PaymentDate DATE          NOT NULL,
    PaymentMode VARCHAR2(15)  NOT NULL
                              CHECK (PaymentMode IN ('Cash','Cheque','Online','Card')),
    Amount      NUMBER(10,2)  NOT NULL
                              CHECK (Amount > 0)
);

-- 2.4 Complaint - complaints raised by owners
CREATE TABLE Complaint (
    ComplaintID    NUMBER(6)   PRIMARY KEY,
    FlatNo         VARCHAR2(10)REFERENCES FlatOwner(FlatNo),
    Category       VARCHAR2(30)NOT NULL,
    Description    VARCHAR2(500),
    ComplaintDate  DATE        NOT NULL,
    Status         VARCHAR2(20)NOT NULL
                               CHECK (Status IN ('Open','In Progress','Resolved','Closed'))
);

-- 2.5 Vendor - external service vendors
CREATE TABLE Vendor (
    VendorID    VARCHAR2(10)   PRIMARY KEY,
    Name        VARCHAR2(100)  NOT NULL,
    ServiceType VARCHAR2(30)   NOT NULL,
    Contact     VARCHAR2(15)
);

-- 2.6 WorkOrder - assigns complaints to vendors
CREATE TABLE WorkOrder (
    WorkOrderID    VARCHAR2(10) PRIMARY KEY,
    ComplaintID    NUMBER(6)    REFERENCES Complaint(ComplaintID),
    VendorID       VARCHAR2(10) REFERENCES Vendor(VendorID),
    AssignedDate   DATE         NOT NULL,
    CompletionDate DATE
);

-- 2.7 Notice - society notices
CREATE TABLE Notice (
    NoticeID   VARCHAR2(10)   PRIMARY KEY,
    Title      VARCHAR2(150)  NOT NULL,
    Content    VARCHAR2(1000),
    NoticeDate DATE           NOT NULL
);