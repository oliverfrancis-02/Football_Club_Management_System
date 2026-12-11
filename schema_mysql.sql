-- Football Club Management System - ADBMS Phase 1 (MySQL 8.0+)
-- Run this script in MySQL Workbench. It creates/recreates the project database.

CREATE DATABASE IF NOT EXISTS FootballClubDB;
USE FootballClubDB;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS TicketBooking;
DROP TABLE IF EXISTS PlayerInjury;
DROP TABLE IF EXISTS PlayerStatistic;
DROP TABLE IF EXISTS `Match`;
DROP TABLE IF EXISTS Player;
DROP TABLE IF EXISTS Coach;
DROP TABLE IF EXISTS Team;
DROP TABLE IF EXISTS Stadium;
DROP TABLE IF EXISTS Club;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE Club (
    club_id INT PRIMARY KEY AUTO_INCREMENT,
    club_name VARCHAR(120) NOT NULL UNIQUE,
    city VARCHAR(80) NOT NULL,
    founded_year YEAR NULL
) ENGINE=InnoDB;

CREATE TABLE Team (
    team_id INT PRIMARY KEY AUTO_INCREMENT,
    club_id INT NOT NULL,
    team_name VARCHAR(120) NOT NULL,
    category VARCHAR(40) NOT NULL,
    UNIQUE (club_id, team_name),
    CONSTRAINT fk_team_club FOREIGN KEY (club_id) REFERENCES Club(club_id)
) ENGINE=InnoDB;

CREATE TABLE Coach (
    coach_id INT PRIMARY KEY AUTO_INCREMENT,
    team_id INT NOT NULL,
    coach_name VARCHAR(100) NOT NULL,
    role VARCHAR(60) NOT NULL,
    phone VARCHAR(25) UNIQUE,
    CONSTRAINT fk_coach_team FOREIGN KEY (team_id) REFERENCES Team(team_id)
) ENGINE=InnoDB;

CREATE TABLE Player (
    player_id INT PRIMARY KEY AUTO_INCREMENT,
    team_id INT NOT NULL,
    player_name VARCHAR(100) NOT NULL,
    position VARCHAR(30) NOT NULL,
    jersey_number TINYINT NOT NULL,
    nationality VARCHAR(60),
    date_of_birth DATE,
    UNIQUE (team_id, jersey_number),
    CONSTRAINT chk_jersey_number CHECK (jersey_number BETWEEN 1 AND 99),
    CONSTRAINT fk_player_team FOREIGN KEY (team_id) REFERENCES Team(team_id)
) ENGINE=InnoDB;

CREATE TABLE Stadium (
    stadium_id INT PRIMARY KEY AUTO_INCREMENT,
    stadium_name VARCHAR(120) NOT NULL UNIQUE,
    city VARCHAR(80) NOT NULL,
    capacity INT,
    CONSTRAINT chk_stadium_capacity CHECK (capacity IS NULL OR capacity > 0)
) ENGINE=InnoDB;

CREATE TABLE `Match` (
    match_id INT PRIMARY KEY AUTO_INCREMENT,
    home_team_id INT NOT NULL,
    away_team_id INT NOT NULL,
    stadium_id INT NOT NULL,
    match_date DATE NOT NULL,
    home_score INT NOT NULL DEFAULT 0,
    away_score INT NOT NULL DEFAULT 0,
    CONSTRAINT chk_different_teams CHECK (home_team_id <> away_team_id),
    CONSTRAINT chk_home_score CHECK (home_score >= 0),
    CONSTRAINT chk_away_score CHECK (away_score >= 0),
    CONSTRAINT fk_match_home FOREIGN KEY (home_team_id) REFERENCES Team(team_id),
    CONSTRAINT fk_match_away FOREIGN KEY (away_team_id) REFERENCES Team(team_id),
    CONSTRAINT fk_match_stadium FOREIGN KEY (stadium_id) REFERENCES Stadium(stadium_id)
) ENGINE=InnoDB;

CREATE TABLE PlayerStatistic (
    statistic_id INT PRIMARY KEY AUTO_INCREMENT,
    player_id INT NOT NULL,
    match_id INT NOT NULL,
    goals INT NOT NULL DEFAULT 0,
    assists INT NOT NULL DEFAULT 0,
    minutes_played SMALLINT NOT NULL DEFAULT 0,
    UNIQUE (player_id, match_id),
    CONSTRAINT chk_stat_goals CHECK (goals >= 0),
    CONSTRAINT chk_stat_assists CHECK (assists >= 0),
    CONSTRAINT chk_minutes CHECK (minutes_played BETWEEN 0 AND 130),
    CONSTRAINT fk_stat_player FOREIGN KEY (player_id) REFERENCES Player(player_id),
    CONSTRAINT fk_stat_match FOREIGN KEY (match_id) REFERENCES `Match`(match_id)
) ENGINE=InnoDB;

-- EXTRA FEATURE 1: Player Injury Management
CREATE TABLE PlayerInjury (
    injury_id INT PRIMARY KEY AUTO_INCREMENT,
    player_id INT NOT NULL,
    injury_type VARCHAR(100) NOT NULL,
    injury_date DATE NOT NULL,
    expected_return_date DATE NULL,
    recovery_status ENUM('Injured','Recovering','Recovered') NOT NULL DEFAULT 'Injured',
    notes VARCHAR(500),
    CONSTRAINT chk_injury_dates CHECK (expected_return_date IS NULL OR expected_return_date >= injury_date),
    CONSTRAINT fk_injury_player FOREIGN KEY (player_id) REFERENCES Player(player_id)
) ENGINE=InnoDB;

-- EXTRA FEATURE 2: Match Ticket Booking
CREATE TABLE TicketBooking (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    match_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(150) NOT NULL,
    ticket_quantity INT NOT NULL,
    ticket_price DECIMAL(10,2) NOT NULL,
    booking_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_status ENUM('Pending','Paid','Cancelled') NOT NULL DEFAULT 'Pending',
    CONSTRAINT chk_ticket_quantity CHECK (ticket_quantity > 0),
    CONSTRAINT chk_ticket_price CHECK (ticket_price >= 0),
    CONSTRAINT fk_booking_match FOREIGN KEY (match_id) REFERENCES `Match`(match_id)
) ENGINE=InnoDB;

-- Sample data (IDs are inserted explicitly for predictable classroom examples)
INSERT INTO Club (club_id, club_name, city, founded_year) VALUES
(1, 'Bengaluru United FC', 'Bengaluru', 2015),
(2, 'Mysuru Warriors FC', 'Mysuru', 2018);

INSERT INTO Team (team_id, club_id, team_name, category) VALUES
(1, 1, 'Bengaluru United Senior Team', 'Senior'),
(2, 1, 'Bengaluru United U21', 'Youth'),
(3, 2, 'Mysuru Warriors Senior Team', 'Senior');

INSERT INTO Coach (coach_id, team_id, coach_name, role, phone) VALUES
(1, 1, 'Arjun Kumar', 'Head Coach', '9000000001'),
(2, 2, 'Rahul Nair', 'Youth Coach', '9000000002'),
(3, 3, 'Vikram Rao', 'Head Coach', '9000000003');

INSERT INTO Player (player_id, team_id, player_name, position, jersey_number, nationality, date_of_birth) VALUES
(1, 1, 'Aarav Sharma', 'Forward', 9, 'India', '2000-05-14'),
(2, 1, 'Rohan Das', 'Midfielder', 8, 'India', '2001-09-20'),
(3, 1, 'Kabir Singh', 'Defender', 4, 'India', '1999-02-11'),
(4, 2, 'Dev Patel', 'Forward', 10, 'India', '2005-01-08'),
(5, 3, 'Aditya Rao', 'Goalkeeper', 1, 'India', '1998-07-19'),
(6, 3, 'Neil Joseph', 'Defender', 5, 'India', '2000-12-01');

INSERT INTO Stadium (stadium_id, stadium_name, city, capacity) VALUES
(1, 'Bengaluru Football Arena', 'Bengaluru', 25000),
(2, 'Mysuru Sports Stadium', 'Mysuru', 18000);

INSERT INTO `Match` (match_id, home_team_id, away_team_id, stadium_id, match_date, home_score, away_score) VALUES
(1, 1, 3, 1, '2026-10-15', 2, 1),
(2, 3, 1, 2, '2026-11-01', 0, 0);

INSERT INTO PlayerStatistic (statistic_id, player_id, match_id, goals, assists, minutes_played) VALUES
(1, 1, 1, 1, 0, 90),
(2, 2, 1, 0, 1, 90),
(3, 3, 1, 0, 0, 90),
(4, 5, 1, 0, 0, 90);

INSERT INTO PlayerInjury (injury_id, player_id, injury_type, injury_date, expected_return_date, recovery_status, notes) VALUES
(1, 2, 'Ankle sprain', '2026-09-20', '2026-10-20', 'Recovering', 'Light training only');

INSERT INTO TicketBooking (booking_id, match_id, customer_name, customer_email, ticket_quantity, ticket_price, payment_status) VALUES
(1, 1, 'Sample Customer', 'customer@example.com', 2, 500.00, 'Paid'),
(2, 2, 'Demo Customer', 'demo@example.com', 3, 350.00, 'Pending');

-- =============================================
-- EXAMPLE QUERIES: existing project modules
-- =============================================
-- 1. View all clubs
SELECT * FROM Club;

-- 2. Teams with their club names (JOIN)
SELECT t.team_id, t.team_name, t.category, c.club_name
FROM Team t JOIN Club c ON c.club_id = t.club_id;

-- 3. Players with team details
SELECT p.player_id, p.player_name, p.position, p.jersey_number, p.nationality, t.team_name
FROM Player p JOIN Team t ON t.team_id = p.team_id
ORDER BY p.player_name;

-- 4. Match fixtures and stadiums
SELECT m.match_id, ht.team_name AS home_team, at.team_name AS away_team,
       m.match_date, m.home_score, m.away_score, s.stadium_name
FROM `Match` m
JOIN Team ht ON ht.team_id = m.home_team_id
JOIN Team at ON at.team_id = m.away_team_id
JOIN Stadium s ON s.stadium_id = m.stadium_id
ORDER BY m.match_date;

-- 5. Player goal/assist totals (aggregate + GROUP BY)
SELECT p.player_id, p.player_name, SUM(ps.goals) AS total_goals, SUM(ps.assists) AS total_assists
FROM Player p LEFT JOIN PlayerStatistic ps ON ps.player_id = p.player_id
GROUP BY p.player_id, p.player_name
ORDER BY total_goals DESC, total_assists DESC;

-- 6. Update a match score (example)
-- UPDATE `Match` SET home_score = 3, away_score = 1 WHERE match_id = 1;

-- 7. Find players by position (change 'Forward' as needed)
SELECT player_name, position, jersey_number FROM Player WHERE position = 'Forward';

-- =============================================
-- EXAMPLE QUERIES: extra feature 1 - injuries
-- =============================================
-- 8. Injury history with player/team names
SELECT i.injury_id, p.player_name, t.team_name, i.injury_type, i.injury_date,
       i.expected_return_date, i.recovery_status, i.notes
FROM PlayerInjury i
JOIN Player p ON p.player_id = i.player_id
JOIN Team t ON t.team_id = p.team_id
ORDER BY i.injury_date DESC;

-- 9. Players currently injured or recovering
SELECT p.player_name, i.injury_type, i.recovery_status, i.expected_return_date
FROM PlayerInjury i JOIN Player p ON p.player_id = i.player_id
WHERE i.recovery_status IN ('Injured', 'Recovering');

-- 10. Add an injury record (example; use an existing player_id)
-- INSERT INTO PlayerInjury (player_id, injury_type, injury_date, expected_return_date, recovery_status, notes)
-- VALUES (1, 'Hamstring strain', '2026-10-01', '2026-10-25', 'Injured', 'Assessment scheduled');

-- 11. Mark an injury as recovered
-- UPDATE PlayerInjury SET recovery_status = 'Recovered' WHERE injury_id = 1;

-- =============================================
-- EXAMPLE QUERIES: extra feature 2 - ticket booking
-- =============================================
-- 12. Ticket bookings with match details
SELECT b.booking_id, b.customer_name, b.customer_email, b.ticket_quantity,
       b.ticket_price, (b.ticket_quantity * b.ticket_price) AS booking_total,
       b.payment_status, m.match_date, ht.team_name AS home_team, at.team_name AS away_team
FROM TicketBooking b
JOIN `Match` m ON m.match_id = b.match_id
JOIN Team ht ON ht.team_id = m.home_team_id
JOIN Team at ON at.team_id = m.away_team_id
ORDER BY b.booking_date DESC;

-- 13. Revenue from paid bookings per match
SELECT m.match_id, m.match_date, ht.team_name AS home_team, at.team_name AS away_team,
       COALESCE(SUM(CASE WHEN b.payment_status = 'Paid' THEN b.ticket_quantity * b.ticket_price ELSE 0 END), 0) AS paid_revenue
FROM `Match` m
JOIN Team ht ON ht.team_id = m.home_team_id
JOIN Team at ON at.team_id = m.away_team_id
LEFT JOIN TicketBooking b ON b.match_id = m.match_id
GROUP BY m.match_id, m.match_date, ht.team_name, at.team_name
ORDER BY paid_revenue DESC;

-- 14. Book tickets (example; ensure match_id exists)
-- INSERT INTO TicketBooking (match_id, customer_name, customer_email, ticket_quantity, ticket_price, payment_status)
-- VALUES (1, 'Ananya Rao', 'ananya@example.com', 2, 500.00, 'Pending');

-- 15. Mark booking as paid
-- UPDATE TicketBooking SET payment_status = 'Paid' WHERE booking_id = 2;

-- 16. Dashboard counts
SELECT (SELECT COUNT(*) FROM Club) AS total_clubs,
       (SELECT COUNT(*) FROM Team) AS total_teams,
       (SELECT COUNT(*) FROM Player) AS total_players,
       (SELECT COUNT(*) FROM `Match`) AS total_matches,
       (SELECT COUNT(*) FROM PlayerInjury WHERE recovery_status <> 'Recovered') AS active_injuries,
       (SELECT COUNT(*) FROM TicketBooking WHERE payment_status = 'Paid') AS paid_bookings;
