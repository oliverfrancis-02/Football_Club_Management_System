PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS PlayerStatistic;
DROP TABLE IF EXISTS Match;
DROP TABLE IF EXISTS Player;
DROP TABLE IF EXISTS Coach;
DROP TABLE IF EXISTS Team;
DROP TABLE IF EXISTS Stadium;
DROP TABLE IF EXISTS Club;

CREATE TABLE Club (
    club_id INTEGER PRIMARY KEY,
    club_name TEXT NOT NULL UNIQUE,
    city TEXT NOT NULL,
    founded_year INTEGER CHECK (founded_year >= 1800)
);

CREATE TABLE Team (
    team_id INTEGER PRIMARY KEY,
    club_id INTEGER NOT NULL,
    team_name TEXT NOT NULL,
    category TEXT NOT NULL,
    UNIQUE (club_id, team_name),
    FOREIGN KEY (club_id) REFERENCES Club(club_id)
);

CREATE TABLE Coach (
    coach_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL,
    coach_name TEXT NOT NULL,
    role TEXT NOT NULL,
    phone TEXT UNIQUE,
    FOREIGN KEY (team_id) REFERENCES Team(team_id)
);

CREATE TABLE Player (
    player_id INTEGER PRIMARY KEY,
    team_id INTEGER NOT NULL,
    player_name TEXT NOT NULL,
    position TEXT NOT NULL,
    jersey_number INTEGER NOT NULL CHECK (jersey_number BETWEEN 1 AND 99),
    nationality TEXT,
    date_of_birth TEXT,
    UNIQUE (team_id, jersey_number),
    FOREIGN KEY (team_id) REFERENCES Team(team_id)
);

CREATE TABLE Stadium (
    stadium_id INTEGER PRIMARY KEY,
    stadium_name TEXT NOT NULL UNIQUE,
    city TEXT NOT NULL,
    capacity INTEGER CHECK (capacity > 0)
);

CREATE TABLE Match (
    match_id INTEGER PRIMARY KEY,
    home_team_id INTEGER NOT NULL,
    away_team_id INTEGER NOT NULL,
    stadium_id INTEGER NOT NULL,
    match_date TEXT NOT NULL,
    home_score INTEGER DEFAULT 0 CHECK (home_score >= 0),
    away_score INTEGER DEFAULT 0 CHECK (away_score >= 0),
    CHECK (home_team_id <> away_team_id),
    FOREIGN KEY (home_team_id) REFERENCES Team(team_id),
    FOREIGN KEY (away_team_id) REFERENCES Team(team_id),
    FOREIGN KEY (stadium_id) REFERENCES Stadium(stadium_id)
);

CREATE TABLE PlayerStatistic (
    statistic_id INTEGER PRIMARY KEY,
    player_id INTEGER NOT NULL,
    match_id INTEGER NOT NULL,
    goals INTEGER DEFAULT 0 CHECK (goals >= 0),
    assists INTEGER DEFAULT 0 CHECK (assists >= 0),
    minutes_played INTEGER DEFAULT 0 CHECK (minutes_played BETWEEN 0 AND 130),
    UNIQUE (player_id, match_id),
    FOREIGN KEY (player_id) REFERENCES Player(player_id),
    FOREIGN KEY (match_id) REFERENCES Match(match_id)
);

INSERT INTO Club VALUES
(1, 'Bengaluru United FC', 'Bengaluru', 2015),
(2, 'Mysuru Warriors FC', 'Mysuru', 2018);

INSERT INTO Team VALUES
(1, 1, 'Bengaluru United Senior Team', 'Senior'),
(2, 1, 'Bengaluru United U21', 'Youth'),
(3, 2, 'Mysuru Warriors Senior Team', 'Senior');

INSERT INTO Coach VALUES
(1, 1, 'Arjun Kumar', 'Head Coach', '9000000001'),
(2, 2, 'Rahul Nair', 'Youth Coach', '9000000002'),
(3, 3, 'Vikram Rao', 'Head Coach', '9000000003');

INSERT INTO Player VALUES
(1, 1, 'Aarav Sharma', 'Forward', 9, 'India', '2000-05-14'),
(2, 1, 'Rohan Das', 'Midfielder', 8, 'India', '2001-09-20'),
(3, 1, 'Kabir Singh', 'Defender', 4, 'India', '1999-02-11'),
(4, 2, 'Dev Patel', 'Forward', 10, 'India', '2005-01-08'),
(5, 3, 'Aditya Rao', 'Goalkeeper', 1, 'India', '1998-07-19'),
(6, 3, 'Neil Joseph', 'Defender', 5, 'India', '2000-12-01');

INSERT INTO Stadium VALUES
(1, 'Bengaluru Football Arena', 'Bengaluru', 25000),
(2, 'Mysuru Sports Stadium', 'Mysuru', 18000);

INSERT INTO Match VALUES
(1, 1, 3, 1, '2026-10-15', 2, 1),
(2, 3, 1, 2, '2026-11-01', 0, 0);

INSERT INTO PlayerStatistic VALUES
(1, 1, 1, 1, 0, 90),
(2, 2, 1, 0, 1, 90), 
(3, 3, 1, 0, 0, 90),
(4, 5, 1, 0, 0, 90);


