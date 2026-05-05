CREATE DATABASE er_monitoring;
USE er_monitoring;

CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5) NOT NULL,
    Heart_Rate INT NOT NULL CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);


CREATE INDEX idx_patient_recordtime
ON Vitals_Logs (Patient_ID, Record_Time);

INSERT INTO Patients (Patient_ID, Full_Name)
VALUES
('BN001', 'Nguyen Van A'),
('BN002', 'Tran Thi B'),
('BN003', 'Le Van C');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure, Record_Time)
VALUES
('BN001', 88, '120/80', '2026-05-05 08:00:00'),
('BN001', 132, '145/95', '2026-05-05 08:10:00'),
('BN002', 72, '118/78', '2026-05-05 08:05:00');

CREATE VIEW ER_Dashboard_View AS
SELECT p.Patient_ID, p.Full_Name, p.Admission_Time, COALESCE(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Heart_Rate, COALESCE(v.Blood_Pressure, 'Pending') AS Blood_Pressure, v.Record_Time,
    CASE
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        WHEN v.Heart_Rate IS NULL THEN 'Pending'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN (
    SELECT vl.*
    FROM Vitals_Logs vl
    INNER JOIN (
        SELECT Patient_ID, MAX(Record_Time) AS Latest_Record
        FROM Vitals_Logs
        GROUP BY Patient_ID
    ) latest
		ON vl.Patient_ID = latest.Patient_ID
       AND vl.Record_Time = latest.Latest_Record
) v
    ON p.Patient_ID = v.Patient_ID;


SELECT * FROM ER_Dashboard_View;

UPDATE ER_Dashboard_View
SET Heart_Rate = '90'
WHERE Patient_ID = 'BN001';

INSERT INTO ER_Dashboard_View (Patient_ID, Full_Name)
VALUES
('BN004', 'Pham Van D');