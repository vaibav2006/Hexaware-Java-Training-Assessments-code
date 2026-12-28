CREATE DATABASE StreamGuardDB;

USE StreamGuardDB;

SHOW DATABASES;

USE StreamGuardDB;
SELECT DATABASE();


USE StreamGuardDB;

-- 1. STREAMER TABLE
CREATE TABLE Streamer (
    StreamerID INT AUTO_INCREMENT PRIMARY KEY,
    ChannelName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL
);

-- 2. VIEWER TABLE
CREATE TABLE Viewer (
    ViewerID INT AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) UNIQUE NOT NULL,
    Email VARCHAR(100) NOT NULL
);

-- 3. STREAM TABLE
CREATE TABLE Stream (
    StreamID INT AUTO_INCREMENT PRIMARY KEY,
    StreamerID INT NOT NULL,
    Title VARCHAR(150) NOT NULL,
    StartedAt DATETIME,
    EndedAt DATETIME,
    Status VARCHAR(20) DEFAULT 'Live',
    FOREIGN KEY (StreamerID)
        REFERENCES Streamer(StreamerID)
);

-- 4. CHATMESSAGE TABLE
CREATE TABLE ChatMessage (
    MessageID BIGINT AUTO_INCREMENT PRIMARY KEY,
    StreamID INT NOT NULL,
    ViewerID INT NOT NULL,
    Content VARCHAR(500) NOT NULL,
    PostedAt DATETIME(6) DEFAULT CURRENT_TIMESTAMP(6),
    Status VARCHAR(20) DEFAULT 'Visible',
    FOREIGN KEY (StreamID)
        REFERENCES Stream(StreamID),
    FOREIGN KEY (ViewerID)
        REFERENCES Viewer(ViewerID),
    INDEX idx_stream_posted (StreamID, PostedAt)
);

-- 5. MODERATIONACTION TABLE
CREATE TABLE ModerationAction (
    ActionID INT AUTO_INCREMENT PRIMARY KEY,
    MessageID BIGINT NOT NULL,
    ActionType VARCHAR(20) NOT NULL,
    Reason VARCHAR(200),
    ActedAt DATETIME(6) DEFAULT CURRENT_TIMESTAMP(6),
    FOREIGN KEY (MessageID)
        REFERENCES ChatMessage(MessageID)
);

-- 6. BANNEDTERM TABLE
CREATE TABLE BannedTerm (
    TermID INT AUTO_INCREMENT PRIMARY KEY,
    Term VARCHAR(100) NOT NULL,
    Severity VARCHAR(20) NOT NULL
);

SHOW TABLES;
DESC Streamer;
DESC Viewer;
DESC Stream;
DESC ChatMessage;
DESC ModerationAction;
DESC BannedTerm;

USE StreamGuardDB;

INSERT INTO Streamer (ChannelName, Email) VALUES
('GamingWithArun', 'arun@gmail.com'),
('TechWorld', 'techworld@gmail.com'),
('ProGamer', 'progamer@gmail.com'),
('NovaPlayer', 'nova@gmail.com'),
('CrazyGaming', 'crazy@gmail.com'),
('PixelMaster', 'pixel@gmail.com'),
('LiveLegends', 'legends@gmail.com'),
('GameZone', 'gamezone@gmail.com'),
('EliteGamer', 'elite@gmail.com'),
('StreamKing', 'king@gmail.com');

INSERT INTO Viewer (Username, Email) VALUES
('Player01', 'player01@gmail.com'),
('Player02', 'player02@gmail.com'),
('Player03', 'player03@gmail.com'),
('Player04', 'player04@gmail.com'),
('Player05', 'player05@gmail.com'),
('Player06', 'player06@gmail.com'),
('Player07', 'player07@gmail.com'),
('Player08', 'player08@gmail.com'),
('Player09', 'player09@gmail.com'),
('Player10', 'player10@gmail.com');

INSERT INTO Stream
(StreamerID, Title, StartedAt, EndedAt, Status)
VALUES
(1, 'PUBG Live Gameplay', NOW() - INTERVAL 2 HOUR, NULL, 'Live'),
(2, 'Java Programming Tutorial', NOW() - INTERVAL 3 HOUR, NULL, 'Live'),
(3, 'Valorant Tournament', NOW() - INTERVAL 1 HOUR, NULL, 'Live'),
(4, 'Minecraft Survival', NOW() - INTERVAL 5 HOUR, NOW() - INTERVAL 3 HOUR, 'Ended'),
(5, 'GTA V Gaming', NOW() - INTERVAL 4 HOUR, NULL, 'Live'),
(6, 'Python Coding Session', NOW() - INTERVAL 6 HOUR, NOW() - INTERVAL 2 HOUR, 'Ended'),
(7, 'Free Fire Live', NOW() - INTERVAL 1 HOUR, NULL, 'Live'),
(8, 'Web Development', NOW() - INTERVAL 7 HOUR, NOW() - INTERVAL 4 HOUR, 'Ended'),
(9, 'CS Gaming', NOW() - INTERVAL 2 HOUR, NULL, 'Live'),
(10, 'Technology Discussion', NOW() - INTERVAL 8 HOUR, NOW() - INTERVAL 5 HOUR, 'Ended');


INSERT INTO ChatMessage
(StreamID, ViewerID, Content, PostedAt, Status)

WITH RECURSIVE Numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM Numbers
    WHERE n < 200
)


INSERT INTO ChatMessage
(StreamID, ViewerID, Content, PostedAt, Status)

WITH RECURSIVE Numbers AS (
    SELECT 1 AS n

    UNION ALL

    SELECT n + 1
    FROM Numbers
    WHERE n < 200
)
SELECT
    MOD(n - 1, 10) + 1,
    MOD(n - 1, 10) + 1,

    CASE MOD(n, 10)
        WHEN 0 THEN 'Great gameplay! Keep going.'
        WHEN 1 THEN 'This is spam, stop sending repeated messages.'
        WHEN 2 THEN 'Amazing match! Well played.'
        WHEN 3 THEN 'Click this suspicious scam link now.'
        WHEN 4 THEN 'You are playing very well.'
        WHEN 5 THEN 'Stop being toxic in the chat.'
        WHEN 6 THEN 'Can you explain this game strategy?'
        WHEN 7 THEN 'This player is an idiot.'
        WHEN 8 THEN 'Subscribe for more gaming content.'
        WHEN 9 THEN 'Hello everyone! Welcome to the stream.'
    END,

    NOW(6) - INTERVAL n SECOND,

    CASE
        WHEN MOD(n, 20) = 0 THEN 'Hidden'
        WHEN MOD(n, 15) = 0 THEN 'Flagged'
        ELSE 'Visible'
    END

FROM Numbers;

INSERT INTO ModerationAction
(MessageID, ActionType, Reason, ActedAt)
VALUES
(1, 'Hide', 'Spam message detected', NOW(6)),
(2, 'Hide', 'Suspicious scam link detected', NOW(6)),
(4, 'Warn', 'Toxic language detected', NOW(6)),
(6, 'Hide', 'Abusive language detected', NOW(6)),
(11, 'Escalate', 'Requires human moderator review', NOW(6)),
(17, 'Warn', 'Repeated promotional message', NOW(6)),
(21, 'Hide', 'Spam content detected', NOW(6)),
(26, 'Escalate', 'Borderline abusive content', NOW(6)),
(34, 'Timeout', 'Toxic behaviour detected', NOW(6)),
(41, 'Hide', 'Spam content detected', NOW(6));


INSERT INTO BannedTerm (Term, Severity) VALUES
('spam', 'Medium'),
('scam', 'High'),
('idiot', 'Medium'),
('toxic', 'Medium'),
('hack', 'High'),
('bot', 'Low'),
('giveaway', 'Low'),
('subscribe', 'Low'),
('hate', 'High'),
('fake', 'Medium');

SELECT 'Streamer' AS TableName, COUNT(*) AS TotalRecords FROM Streamer
UNION ALL
SELECT 'Viewer', COUNT(*) FROM Viewer
UNION ALL
SELECT 'Stream', COUNT(*) FROM Stream
UNION ALL
SELECT 'ChatMessage', COUNT(*) FROM ChatMessage
UNION ALL
SELECT 'ModerationAction', COUNT(*) FROM ModerationAction
UNION ALL
SELECT 'BannedTerm', COUNT(*) FROM BannedTerm;
