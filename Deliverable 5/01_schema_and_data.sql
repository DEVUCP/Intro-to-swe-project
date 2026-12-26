USE master;
GO
IF DB_ID('NilecoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE NilecoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NilecoreDB;
END
GO
CREATE DATABASE NilecoreDB;
GO
USE NilecoreDB;
GO

CREATE TABLE Employee (
    Employee_ID INT IDENTITY(1,1) PRIMARY KEY,
    Name        VARCHAR(255) NOT NULL,
    Email       VARCHAR(255) NOT NULL UNIQUE,
    Role        VARCHAR(100) NOT NULL
);

CREATE TABLE Department (
    Department_ID   INT IDENTITY(1,1) PRIMARY KEY,
    Name            VARCHAR(255) NOT NULL UNIQUE,
    Department_Head INT NOT NULL REFERENCES Employee(Employee_ID),
    Budget          DECIMAL(12,2) NOT NULL CHECK (Budget >= 0)
);

CREATE TABLE Agent (
    Agent_ID          INT IDENTITY(1,1) PRIMARY KEY,
    Name              VARCHAR(255) NOT NULL,
    Purpose           TEXT,
    Owner_ID          INT NOT NULL REFERENCES Employee(Employee_ID),
    Department_ID     INT NOT NULL REFERENCES Department(Department_ID),
    Model_Provider    VARCHAR(100) NOT NULL,
    Model_Version     VARCHAR(100) NOT NULL,
    Monthly_Limit     DECIMAL(12,2) NOT NULL CHECK (Monthly_Limit >= 0),
    Status            VARCHAR(50) NOT NULL DEFAULT 'Pending'
                      CHECK (Status IN ('Pending','Trial','Production','Suspended','Retired')),
    Current_Config_ID INT NULL
);

CREATE TABLE Agent_Configuration (
    Config_ID          INT IDENTITY(1,1) PRIMARY KEY,
    Agent_ID           INT NOT NULL REFERENCES Agent(Agent_ID),
    Created_By         INT NOT NULL REFERENCES Employee(Employee_ID),
    Version_Number     INT NOT NULL,
    Configuration_Data TEXT,
    Created_At         DATETIME NOT NULL DEFAULT GETDATE(),
    Change_Reason      TEXT,
    UNIQUE (Agent_ID, Version_Number)
);

ALTER TABLE Agent ADD CONSTRAINT FK_Agent_CurrentConfig
    FOREIGN KEY (Current_Config_ID) REFERENCES Agent_Configuration(Config_ID);

CREATE TABLE Request (
    Request_ID        INT IDENTITY(1,1) PRIMARY KEY,
    Requester_ID      INT NOT NULL REFERENCES Employee(Employee_ID),
    Decision_Maker_ID INT NOT NULL REFERENCES Employee(Employee_ID),
    Agent_ID          INT NULL REFERENCES Agent(Agent_ID),
    Request_Date      DATETIME NOT NULL DEFAULT GETDATE(),
    Reason            TEXT,
    Status            VARCHAR(50) NOT NULL DEFAULT 'Pending'
                      CHECK (Status IN ('Pending','Approved','Rejected')),
    CHECK (Requester_ID <> Decision_Maker_ID)
);

CREATE TABLE Trial (
    Trial_ID   INT IDENTITY(1,1) PRIMARY KEY,
    Agent_ID   INT NOT NULL REFERENCES Agent(Agent_ID),
    Start_Date DATETIME NOT NULL,
    End_Date   DATETIME NOT NULL,
    Accuracy   DECIMAL(5,2) CHECK (Accuracy BETWEEN 0 AND 100),
    Result     VARCHAR(50) NOT NULL DEFAULT 'Running'
               CHECK (Result IN ('Running','Passed','Failed')),
    CHECK (DATEDIFF(DAY, Start_Date, End_Date) = 7)
);

CREATE TABLE [Action] (
    Action_ID   INT IDENTITY(1,1) PRIMARY KEY,
    Agent_ID    INT NOT NULL REFERENCES Agent(Agent_ID),
    Trial_ID    INT NULL REFERENCES Trial(Trial_ID),
    Approver_ID INT NULL REFERENCES Employee(Employee_ID),
    Action_Time DATETIME NOT NULL DEFAULT GETDATE(),
    Description TEXT,
    Risk_Level  VARCHAR(50) NOT NULL CHECK (Risk_Level IN ('Low','Medium','High')),
    Cost        DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (Cost >= 0),
    Status      VARCHAR(50) NOT NULL
                CHECK (Status IN ('Suggested','Pending Approval','Executed','Blocked')),
    CHECK (NOT (Risk_Level = 'High' AND Status = 'Executed' AND Approver_ID IS NULL))
);

CREATE TABLE Tool (
    Tool_ID     INT IDENTITY(1,1) PRIMARY KEY,
    Name        VARCHAR(255) NOT NULL,
    Type        VARCHAR(100),
    Description TEXT
);

CREATE TABLE Agent_Tool (
    Agent_ID INT NOT NULL REFERENCES Agent(Agent_ID),
    Tool_ID  INT NOT NULL REFERENCES Tool(Tool_ID),
    PRIMARY KEY (Agent_ID, Tool_ID)
);

CREATE TABLE Event (
    Event_ID    INT IDENTITY(1,1) PRIMARY KEY,
    Agent_ID    INT NOT NULL REFERENCES Agent(Agent_ID),
    Owner_ID    INT NOT NULL REFERENCES Employee(Employee_ID),
    Approver_ID INT NULL REFERENCES Employee(Employee_ID),
    Type        VARCHAR(100) NOT NULL,
    Description TEXT,
    Event_Time  DATETIME NOT NULL DEFAULT GETDATE()
);

CREATE TABLE Incident (
    Incident_ID     INT IDENTITY(1,1) PRIMARY KEY,
    Agent_ID        INT NOT NULL REFERENCES Agent(Agent_ID),
    Reported_By     INT NOT NULL REFERENCES Employee(Employee_ID),
    Investigator_ID INT NULL REFERENCES Employee(Employee_ID),
    Event_ID        INT NULL REFERENCES Event(Event_ID),
    Severity        VARCHAR(50) NOT NULL CHECK (Severity IN ('Low','Medium','High','Critical')),
    Description     TEXT,
    Status          VARCHAR(50) NOT NULL DEFAULT 'Open'
                    CHECK (Status IN ('Open','Investigating','Resolved')),
    Created_At      DATETIME NOT NULL DEFAULT GETDATE(),
    Resolved_At     DATETIME NULL
);

CREATE TABLE Cost_Forecast (
    Forecast_ID    INT IDENTITY(1,1) PRIMARY KEY,
    Department_ID  INT NOT NULL REFERENCES Department(Department_ID),
    Generated_By   INT NOT NULL REFERENCES Employee(Employee_ID),
    Forecast_Month DATE NOT NULL,
    Predicted_Cost DECIMAL(12,2) NOT NULL,
    Actual_Cost    DECIMAL(12,2) NULL,
    Generated_At   DATETIME NOT NULL DEFAULT GETDATE()
);
GO

INSERT INTO Employee (Name, Email, Role) VALUES
 ('Omar Adel',     'omar@nilecore.com',  'Engineer'),
 ('Mona Said',     'mona@nilecore.com',  'Department Head'),
 ('Karim Fathy',   'karim@nilecore.com', 'Decision Maker'),
 ('Nour Hegazy',   'nour@nilecore.com',  'Incident Investigator'),
 ('Tarek Samir',   'tarek@nilecore.com', 'Department Head'),
 ('Laila Mostafa', 'laila@nilecore.com', 'Agent Owner');

INSERT INTO Department (Name, Department_Head, Budget) VALUES
 ('Finance', 2, 500000),
 ('Customer Support', 5, 300000),
 ('IT', 4, 200000);

INSERT INTO Agent (Name, Purpose, Owner_ID, Department_ID, Model_Provider, Model_Version, Monthly_Limit, Status) VALUES
 ('InvoiceBot',     'Pays supplier invoices',            1, 1, 'OpenAI',    'gpt-4.1',    20000, 'Production'),
 ('AddressUpdater', 'Updates customer contact details',  6, 2, 'Anthropic', 'claude-3.5', 5000,  'Production'),
 ('TicketTriage',   'Sorts support tickets by priority', 6, 2, 'Google',    'gemini-1.5', 3000,  'Trial'),
 ('ReportWriter',   'Drafts monthly finance reports',    1, 1, 'OpenAI',    'gpt-4.1',    8000,  'Trial'),
 ('LogWatcher',     'Scans servers for anomalies',       1, 3, 'Anthropic', 'claude-3.5', 4000,  'Suspended');

INSERT INTO Agent_Configuration (Agent_ID, Created_By, Version_Number, Configuration_Data, Change_Reason) VALUES
 (1, 1, 1, '{"max_invoice":10000}', 'Initial setup'),
 (1, 1, 2, '{"max_invoice":15000,"dup_check":true}', 'Added duplicate payment check'),
 (2, 6, 1, '{"fields":["address","phone"]}', 'Initial setup'),
 (3, 6, 1, '{"labels":["low","high"]}', 'Initial setup'),
 (4, 1, 1, '{"format":"pdf"}', 'Initial setup'),
 (5, 1, 1, '{"interval_min":5}', 'Initial setup');

UPDATE Agent SET Current_Config_ID = 2 WHERE Agent_ID = 1;
UPDATE Agent SET Current_Config_ID = 3 WHERE Agent_ID = 2;
UPDATE Agent SET Current_Config_ID = 4 WHERE Agent_ID = 3;
UPDATE Agent SET Current_Config_ID = 5 WHERE Agent_ID = 4;
UPDATE Agent SET Current_Config_ID = 6 WHERE Agent_ID = 5;

INSERT INTO Request (Requester_ID, Decision_Maker_ID, Agent_ID, Request_Date, Reason, Status) VALUES
 (1, 3, 1,    '2026-10-01', 'Automate supplier invoice payments',   'Approved'),
 (6, 3, 2,    '2026-10-05', 'Automate customer detail updates',     'Approved'),
 (6, 3, 3,    '2026-11-20', 'Triage support tickets automatically', 'Approved'),
 (1, 3, 4,    '2026-11-25', 'Draft monthly reports',                'Approved'),
 (1, 3, NULL, '2026-12-01', 'Agent that approves refunds alone',    'Rejected'),
 (6, 3, NULL, '2026-12-10', 'Agent that deletes old customers',     'Rejected'),
 (1, 3, NULL, '2026-12-15', 'Agent to reconcile bank statements',   'Pending');

INSERT INTO Trial (Agent_ID, Start_Date, End_Date, Accuracy, Result) VALUES
 (1, '2026-09-20 09:00', '2026-09-27 09:00', 96.00, 'Passed'),
 (2, '2026-09-25 09:00', '2026-10-02 09:00', 93.50, 'Passed'),
 (3, '2026-12-14 09:00', '2026-12-21 09:00', 82.00, 'Running'),
 (4, '2026-12-14 09:00', '2026-12-21 09:00', 90.50, 'Running'),
 (5, '2026-10-10 09:00', '2026-10-17 09:00', 91.00, 'Passed');

INSERT INTO [Action] (Agent_ID, Trial_ID, Approver_ID, Action_Time, Description, Risk_Level, Cost, Status) VALUES
 (1, NULL, NULL, '2026-12-01 10:00', 'Paid invoice INV-1001',           'Medium', 12000, 'Executed'),
 (1, NULL, 3,    '2026-12-02 11:30', 'Paid invoice INV-1002',           'High',   15000, 'Executed'),
 (1, NULL, NULL, '2026-12-03 09:15', 'Duplicate payment of INV-1002',   'High',   15000, 'Blocked'),
 (2, NULL, NULL, '2026-12-04 14:00', 'Updated a customer address',      'Low',    0,     'Executed'),
 (2, NULL, NULL, '2026-12-05 15:20', 'Changed a customer phone number', 'Medium', 0,     'Executed'),
 (2, NULL, NULL, '2026-12-06 16:45', 'Bulk edit of customer records',   'High',   0,     'Pending Approval'),
 (3, 3,    NULL, '2026-12-15 10:10', 'Suggested ticket priority change','Low',    5,     'Suggested'),
 (3, 3,    NULL, '2026-12-16 10:40', 'Suggested refund of order 553',   'High',   120,   'Suggested'),
 (4, 4,    NULL, '2026-12-15 08:30', 'Drafted monthly finance report',  'Low',    40,    'Suggested'),
 (4, 4,    NULL, '2026-12-16 12:00', 'Suggested vendor payment',        'Medium', 60,    'Suggested'),
 (5, NULL, 4,    '2026-12-07 03:00', 'Isolated a noisy server',         'High',   300,   'Executed'),
 (5, NULL, NULL, '2026-12-08 03:00', 'Scanned logs for anomalies',      'Low',    75,    'Executed');

INSERT INTO Tool (Name, Type, Description) VALUES
 ('Payments API',         'API',     'Sends payments to suppliers'),
 ('CRM Connector',        'API',     'Reads and edits customer records'),
 ('Email Sender',         'Service', 'Sends emails'),
 ('Log Scanner',          'Script',  'Reads server logs'),
 ('Legacy FTP Connector', 'Service', 'Old connector, no agent uses it');

INSERT INTO Agent_Tool (Agent_ID, Tool_ID) VALUES
 (1,1),(1,3),(2,2),(2,3),(3,2),(4,3),(5,4);

INSERT INTO Event (Agent_ID, Owner_ID, Approver_ID, Type, Description, Event_Time) VALUES
 (1, 1, 3,    'High-risk approval', 'Approval of INV-1002 payment',       '2026-12-02 11:25'),
 (2, 6, NULL, 'Policy violation',   'Customer addresses changed in bulk', '2026-12-06 16:50'),
 (3, 6, NULL, 'Trial started',      'TicketTriage trial started',         '2026-12-14 09:00'),
 (5, 1, 4,    'Kill switch',        'LogWatcher suspended by IT',         '2026-12-09 08:00');

INSERT INTO Incident (Agent_ID, Reported_By, Investigator_ID, Event_ID, Severity, Description, Status, Created_At, Resolved_At) VALUES
 (1, 2, 4,    1,    'High',     'Possible duplicate invoice payment',     'Investigating', '2026-12-03 10:00', NULL),
 (2, 5, NULL, 2,    'Critical', 'Unauthorized bulk address changes',      'Open',          '2026-12-06 17:00', NULL),
 (5, 1, 4,    NULL, 'Medium',   'Log scanning cost higher than expected', 'Resolved',      '2026-12-08 09:00', '2026-12-09 12:00');

INSERT INTO Cost_Forecast (Department_ID, Generated_By, Forecast_Month, Predicted_Cost, Actual_Cost) VALUES
 (1, 2, '2026-10-01', 25000, 24100),
 (1, 2, '2026-11-01', 27000, 26500),
 (1, 2, '2026-12-01', 30000, NULL),
 (2, 5, '2026-12-01', 1500,  NULL);
GO

CREATE TRIGGER trg_Action_AuditLog ON [Action]
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    RAISERROR('Audit log: actions cannot be edited or deleted.', 16, 1);
END
GO
