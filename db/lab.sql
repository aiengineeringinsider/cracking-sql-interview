-- ===========================================================================
--  Cracking SQL 2027  -  Interview lab schemas (Chapter 10)
--  Unfamiliar data for practice: a ride service, hotel rooms, service outages,
--  app logins, marketing touches, a bill of materials, an LLM evaluation set,
--  and churn labels. Load into any database that already holds ShopLens:
--      psql -d shoplens -f db/lab.sql
-- ===========================================================================
DROP SCHEMA IF EXISTS lab CASCADE;
CREATE SCHEMA lab;

-- Ride service --------------------------------------------------------------
CREATE TABLE lab.riders (
    rider_id   int PRIMARY KEY,
    rider_name text NOT NULL,
    home_city  text NOT NULL
);
INSERT INTO lab.riders VALUES
 (1,'Ana','Lisbon'), (2,'Ben','Lisbon'), (3,'Chen','Porto'), (4,'Dara','Porto'),
 (5,'Eli','Lisbon'), (6,'Fay','Porto'), (7,'Gus','Lisbon');

CREATE TABLE lab.trips (
    trip_id      int PRIMARY KEY,
    rider_id     int NOT NULL REFERENCES lab.riders,
    city         text NOT NULL,
    requested_at timestamp NOT NULL,
    status       text NOT NULL CHECK (status IN ('completed','cancelled')),
    fare         numeric(6,2)          -- NULL when cancelled
);
INSERT INTO lab.trips VALUES
 (101,1,'Lisbon','2026-10-01 08:05','completed',12.40),
 (102,2,'Lisbon','2026-10-01 08:40','completed', 9.10),
 (103,1,'Lisbon','2026-10-01 18:15','completed',15.00),
 (104,3,'Porto', '2026-10-01 18:20','completed', 7.80),
 (105,4,'Porto', '2026-10-02 08:10','cancelled', NULL),
 (106,5,'Lisbon','2026-10-02 08:30','completed',22.50),
 (107,3,'Porto', '2026-10-02 18:05','completed',11.20),
 (108,2,'Lisbon','2026-10-02 18:45','completed', 9.10),
 (109,6,'Porto', '2026-10-03 08:20','completed',30.00),
 (110,1,'Lisbon','2026-10-03 08:25','completed',12.40),
 (111,4,'Porto', '2026-10-03 18:30','cancelled', NULL),
 (112,5,'Lisbon','2026-10-03 18:50','completed',41.00),
 (113,3,'Porto', '2026-10-03 12:10','completed', 9.50);

-- Hotel rooms (overlapping intervals) ----------------------------------------
CREATE TABLE lab.bookings (
    booking_id int PRIMARY KEY,
    room_no    int  NOT NULL,
    guest      text NOT NULL,
    check_in   date NOT NULL,
    check_out  date NOT NULL CHECK (check_out > check_in)   -- guest leaves that morning
);
INSERT INTO lab.bookings VALUES
 (1, 201, 'Ito',    '2026-12-01', '2026-12-04'),
 (2, 201, 'Novak',  '2026-12-04', '2026-12-06'),
 (3, 201, 'Okoye',  '2026-12-05', '2026-12-08'),
 (4, 202, 'Silva',  '2026-12-01', '2026-12-10'),
 (5, 202, 'Kaur',   '2026-12-03', '2026-12-05'),
 (6, 203, 'Moreau', '2026-12-02', '2026-12-03');

-- Service outages (merge intervals) -----------------------------------------
CREATE TABLE lab.outages (
    outage_id  int PRIMARY KEY,
    service    text NOT NULL,
    started_at timestamp NOT NULL,
    ended_at   timestamp NOT NULL CHECK (ended_at > started_at)
);
INSERT INTO lab.outages VALUES
 (1,'api',   '2026-11-02 10:00','2026-11-02 10:30'),
 (2,'api',   '2026-11-02 10:20','2026-11-02 11:00'),
 (3,'api',   '2026-11-02 10:40','2026-11-02 10:50'),
 (4,'api',   '2026-11-02 13:00','2026-11-02 13:15'),
 (5,'search','2026-11-02 09:00','2026-11-02 09:45'),
 (6,'search','2026-11-02 09:45','2026-11-02 10:00'),
 (7,'search','2026-11-02 12:00','2026-11-02 12:05');

-- App logins (streaks, cumulative distinct users) ---------------------------
CREATE TABLE lab.logins (
    user_id    int  NOT NULL,
    login_date date NOT NULL,
    PRIMARY KEY (user_id, login_date)
);
INSERT INTO lab.logins VALUES
 (1,'2026-11-01'),(1,'2026-11-02'),(1,'2026-11-04'),(1,'2026-11-05'),(1,'2026-11-06'),
 (1,'2026-11-09'),
 (2,'2026-11-01'),(2,'2026-11-03'),(2,'2026-11-05'),(2,'2026-11-07'),
 (3,'2026-11-02'),(3,'2026-11-03'),(3,'2026-11-04'),
 (4,'2026-11-04'),(4,'2026-11-05'),
 (5,'2026-11-06');

-- Marketing touches and signups (attribution) --------------------------------
CREATE TABLE lab.touches (
    user_id    int NOT NULL,
    touched_at timestamp NOT NULL,
    channel    text NOT NULL
);
INSERT INTO lab.touches VALUES
 (1,'2026-09-01 10:00','search'), (1,'2026-09-03 12:00','email'),  (1,'2026-09-05 09:00','social'),
 (2,'2026-09-02 08:00','social'), (2,'2026-09-02 20:00','social'),
 (3,'2026-09-04 11:00','email'),  (3,'2026-09-06 15:00','social'),
 (4,'2026-09-01 09:00','search'),
 (5,'2026-09-07 10:00','social'),                                    -- after signup
 (6,'2026-09-03 10:00','email');                                     -- never signed up
CREATE TABLE lab.signups (
    user_id      int PRIMARY KEY,
    signed_up_at timestamp NOT NULL
);
INSERT INTO lab.signups VALUES
 (1,'2026-09-05 08:00'), (2,'2026-09-03 09:00'), (3,'2026-09-06 16:00'),
 (4,'2026-09-02 10:00'), (5,'2026-09-06 10:00');

-- Bill of materials (recursive rollup) --------------------------------------
CREATE TABLE lab.bom (
    parent_part text NOT NULL,
    child_part  text NOT NULL,
    qty         int  NOT NULL CHECK (qty > 0),
    PRIMARY KEY (parent_part, child_part)
);
INSERT INTO lab.bom VALUES
 ('bike','frame',1), ('bike','wheel',2), ('bike','drivetrain',1),
 ('wheel','rim',1), ('wheel','spoke',32), ('wheel','tire',1),
 ('drivetrain','chain',1), ('drivetrain','crank',1), ('drivetrain','bolt',4),
 ('crank','bolt',2), ('frame','bolt',6);
CREATE TABLE lab.part_cost (
    part      text PRIMARY KEY,
    unit_cost numeric(8,2) NOT NULL
);
INSERT INTO lab.part_cost VALUES
 ('frame',120.00), ('rim',18.00), ('spoke',0.35), ('tire',22.00),
 ('chain',15.00), ('crank',40.00), ('bolt',0.20);

-- LLM evaluation set (near-duplicate removal) -------------------------------
CREATE TABLE lab.eval_examples (
    example_id int PRIMARY KEY,
    prompt     text NOT NULL,
    expected   text NOT NULL,
    added_at   date NOT NULL
);
INSERT INTO lab.eval_examples VALUES
 (1,'What is the capital of France?','Paris','2026-08-01'),
 (2,'what is the capital of france','Paris','2026-08-03'),
 (3,'What is  the capital of France ?','Paris','2026-08-04'),
 (4,'Convert 5 km to miles.','3.11','2026-08-02'),
 (5,'Convert 5 km to miles','3.1','2026-08-05'),
 (6,'Who wrote Hamlet?','Shakespeare','2026-08-02'),
 (7,'Name the author of Hamlet.','Shakespeare','2026-08-06');

-- Churn labels and activity (leakage-free features) -------------------------
CREATE TABLE lab.activity (
    user_id       int NOT NULL,
    activity_date date NOT NULL
);
INSERT INTO lab.activity VALUES
 (1,'2026-05-10'),(1,'2026-05-20'),(1,'2026-06-05'),(1,'2026-06-25'),
 (2,'2026-05-15'),(2,'2026-07-01'),(2,'2026-07-02'),(2,'2026-07-03'),
 (3,'2026-04-01'),(3,'2026-06-28'),
 (4,'2026-06-10');
CREATE TABLE lab.labels (
    user_id    int  NOT NULL,
    label_date date NOT NULL,          -- the day the outcome is measured
    churned    boolean NOT NULL,
    PRIMARY KEY (user_id, label_date)
);
INSERT INTO lab.labels VALUES
 (1,'2026-06-01',false), (2,'2026-06-01',true), (3,'2026-06-01',true),
 (4,'2026-07-01',false), (1,'2026-07-01',false), (2,'2026-07-01',false);
