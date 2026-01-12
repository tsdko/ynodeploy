-- YNOServer Database Schema for MariaDB
-- Generated based on db.Exec operations from ynoserver codebase

-- Players table - core player information
CREATE TABLE IF NOT EXISTS players (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
    ip VARCHAR(39) CHARACTER SET ascii COLLATE ascii_general_ci DEFAULT NULL,
    rank INT NOT NULL DEFAULT 0,
    banned TINYINT(1) NOT NULL,
    muted TINYINT(1) NOT NULL DEFAULT 0,
    UNIQUE KEY ip (ip)
);

-- Accounts table - registered user accounts
CREATE TABLE IF NOT EXISTS accounts (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
    ip VARCHAR(39) CHARACTER SET ascii COLLATE ascii_general_ci DEFAULT NULL,
    user VARCHAR(12) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL UNIQUE,
    pass CHAR(60) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    badge VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL DEFAULT 'null',
    badgeSlotRows INT NOT NULL DEFAULT 1,
    badgeSlotCols INT NOT NULL DEFAULT 3,
    screenshotLimit INT NOT NULL DEFAULT 10,
    inactive TINYINT(1) NOT NULL DEFAULT 0,
    timestampRegistered TIMESTAMP NULL DEFAULT NULL,
    timestampLoggedIn TIMESTAMP NULL DEFAULT NULL,
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    INDEX inactive (inactive)
);

-- Player sessions - authentication tokens
CREATE TABLE IF NOT EXISTS playerSessions (
    sessionId VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    expiration DATETIME NOT NULL,
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    UNIQUE KEY sessionId (sessionId),
    INDEX uuid (uuid)
);

-- Player game data - per-game player information
CREATE TABLE IF NOT EXISTS playerGameData (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    game CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    name VARCHAR(12) NOT NULL DEFAULT '',
    systemName VARCHAR(32) NOT NULL DEFAULT '',
    spriteName VARCHAR(32) NOT NULL DEFAULT '',
    spriteIndex TINYINT(8) NOT NULL DEFAULT 0,
    online TINYINT(1) NOT NULL DEFAULT 0,
    timestampLastActive TIMESTAMP NOT NULL DEFAULT UTC_TIMESTAMP,
    lastGlobalMsgId CHAR(12) DEFAULT NULL,
    lastPartyMsgId CHAR(12) DEFAULT NULL,
    medalCountBronze TINYINT(100) DEFAULT 0,
    medalCountSilver TINYINT(100) DEFAULT 0,
    medalCountGold TINYINT(100) DEFAULT 0,
    medalCountPlatinum TINYINT(100) DEFAULT 0,
    medalCountDiamond TINYINT(100) DEFAULT 0,
    PRIMARY KEY (uuid, game),
    FOREIGN KEY (uuid) REFERENCES players(uuid)
);

-- Player moderation actions
CREATE TABLE IF NOT EXISTS playerModerationActions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    action INT NOT NULL,
    reason VARCHAR(255) NOT NULL DEFAULT '',
    time TIMESTAMP NOT NULL,
    expiry TIMESTAMP NOT NULL,
    FOREIGN KEY (uuid) REFERENCES players(uuid) ON DELETE CASCADE,
    INDEX idx_uuid_action (uuid, action),
    INDEX idx_expiry (expiry)
);

-- Player blocks
CREATE TABLE IF NOT EXISTS playerBlocks (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    targetUuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    PRIMARY KEY (uuid, targetUuid),
    INDEX uuid (uuid),
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    FOREIGN KEY (targetUuid) REFERENCES players(uuid)
);

-- Chat messages
CREATE TABLE IF NOT EXISTS chatMessages (
    msgId CHAR(12) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    mapId CHAR(4) CHARACTER SET ascii COLLATE ascii_general_ci DEFAULT NULL,
    prevMapId CHAR(4) CHARACTER SET ascii COLLATE ascii_general_ci DEFAULT NULL,
    prevLocations VARCHAR(512) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
    x INT NOT NULL DEFAULT 0,
    y INT NOT NULL DEFAULT 0,
    contents VARCHAR(150) NOT NULL,
    partyId INT DEFAULT NULL,
    timestamp TIMESTAMP NOT NULL DEFAULT UTC_TIMESTAMP,
    FOREIGN KEY (uuid) REFERENCES players(uuid) ON DELETE CASCADE,
    INDEX partyId (partyId)/*,
    FOREIGN KEY (partyId) REFERENCES parties(id) ON DELETE CASCADE*/
);

-- Game locations
CREATE TABLE IF NOT EXISTS gameLocations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    game VARCHAR(16) NOT NULL,
    title VARCHAR(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
    titleJP VARCHAR(255) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci DEFAULT NULL,
    depth INT NOT NULL,
    minDepth INT NOT NULL DEFAULT 0,
    mapIds TEXT DEFAULT NULL,
    secret TINYINT(1) NOT NULL DEFAULT 0,
    UNIQUE KEY game (game, title)
);

-- Player game locations
CREATE TABLE IF NOT EXISTS playerGameLocations (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    locationId INT NOT NULL,
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (uuid, locationId),
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    FOREIGN KEY (locationId) REFERENCES gameLocations(id),
    INDEX uuid (uuid),
    INDEX locationId (locationId)
);

-- Event periods
CREATE TABLE IF NOT EXISTS eventPeriods (
    id INT AUTO_INCREMENT PRIMARY KEY,
    periodOrdinal INT NOT NULL,
    startDate DATE NOT NULL,
    endDate DATE NOT NULL,
    INDEX idx_periodOrdinal (periodOrdinal)
);

-- Game event periods
CREATE TABLE IF NOT EXISTS gameEventPeriods (
    id INT AUTO_INCREMENT PRIMARY KEY,
    periodId INT NOT NULL,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    enableVms TINYINT(1) NOT NULL DEFAULT 0,
    FOREIGN KEY (periodId) REFERENCES eventPeriods(id),
    INDEX periodId (periodId)
);

-- Event locations
CREATE TABLE IF NOT EXISTS eventLocations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    locationId INT DEFAULT NULL,
    gamePeriodId INT NOT NULL,
    type INT NOT NULL,
    exp INT NOT NULL,
    startDate DATE NOT NULL,
    endDate DATE NOT NULL,
    FOREIGN KEY (gamePeriodId) REFERENCES gameEventPeriods(id),
    FOREIGN KEY (locationId) REFERENCES gameLocations(id)
);

-- Player event locations
CREATE TABLE IF NOT EXISTS playerEventLocations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    locationId INT DEFAULT NULL,
    gamePeriodId INT NOT NULL,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    startDate DATE NOT NULL,
    endDate DATE NOT NULL,
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    FOREIGN KEY (gamePeriodId) REFERENCES gameEventPeriods(id),
    FOREIGN KEY (locationId) REFERENCES gameLocations(id)
);

-- Player event location queue
CREATE TABLE IF NOT EXISTS playerEventLocationQueue (
    game VARCHAR(16) NOT NULL,
    date DATE NOT NULL,
    queueIndex INT NOT NULL,
    locationId INT NOT NULL,
    PRIMARY KEY (game, date, queueIndex),
    FOREIGN KEY (locationId) REFERENCES gameLocations(id)
);

-- Event VMs
CREATE TABLE IF NOT EXISTS eventVms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    gamePeriodId INT NOT NULL,
    mapId INT NOT NULL,
    eventIds JSON NOT NULL,
    exp INT NOT NULL,
    startDate DATE NOT NULL,
    endDate DATE NOT NULL,
    FOREIGN KEY (gamePeriodId) REFERENCES gameEventPeriods(id)
);

-- Event completions
CREATE TABLE IF NOT EXISTS eventCompletions (
    eventId INT NOT NULL,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    type INT NOT NULL DEFAULT 0,
    timestampCompleted TIMESTAMP NULL DEFAULT NULL,
    exp INT NOT NULL,
    PRIMARY KEY (eventId, type, uuid),
    INDEX eventId (eventId),
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    INDEX idx_timestampCompleted (timestampCompleted)
);

-- Player tags
CREATE TABLE IF NOT EXISTS playerTags (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    name VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    timestampUnlocked TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (uuid, name),
    FOREIGN KEY (uuid) REFERENCES players(uuid)
);

-- Player time trials
CREATE TABLE IF NOT EXISTS playerTimeTrials (
    id INT AUTO_INCREMENT,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    mapId INT NOT NULL,
    seconds INT NOT NULL,
    timestampCompleted TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (uuid, mapId),
    UNIQUE KEY id (id),
    FOREIGN KEY (uuid) REFERENCES players(uuid)
);

-- Badges
CREATE TABLE IF NOT EXISTS badges (
    badgeId VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    bp INT NOT NULL DEFAULT 0,
    hidden TINYINT(1) NOT NULL,
    percentUnlocked FLOAT NOT NULL DEFAULT 0
);

-- Player badges
CREATE TABLE IF NOT EXISTS playerBadges (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    badgeId VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    slotRow INT NOT NULL DEFAULT 0,
    slotCol INT NOT NULL DEFAULT 0,
    timestampUnlocked TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (uuid, badgeId),
    FOREIGN KEY (uuid) REFERENCES players(uuid)
);

-- Player badge presets
CREATE TABLE IF NOT EXISTS playerBadgePresets (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    presetId INT NOT NULL,
    data TEXT DEFAULT NULL,
    PRIMARY KEY (uuid, presetId),
    FOREIGN KEY (uuid) REFERENCES players(uuid) ON DELETE CASCADE
);

-- Player minigame scores
CREATE TABLE IF NOT EXISTS playerMinigameScores (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    minigameId VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    score INT NOT NULL,
    timestampCompleted TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (uuid, minigameId),
    FOREIGN KEY (uuid) REFERENCES players(uuid)
);

-- Parties
CREATE TABLE IF NOT EXISTS parties (
    id INT AUTO_INCREMENT PRIMARY KEY,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    owner CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    name VARCHAR(255) NOT NULL,
    public TINYINT(1) NOT NULL,
    pass VARCHAR(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
    theme VARCHAR(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
    description TEXT NOT NULL,
    FOREIGN KEY (owner) REFERENCES players(uuid)
);

-- Party members
CREATE TABLE IF NOT EXISTS partyMembers (
    id INT AUTO_INCREMENT,
    partyId INT NOT NULL,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    FOREIGN KEY (partyId) REFERENCES parties(id),
    PRIMARY KEY (partyId, uuid),
    UNIQUE KEY id (id),
    INDEX uuid (uuid)
);

-- Player friends
CREATE TABLE IF NOT EXISTS playerFriends (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    targetUuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    accepted TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (uuid, targetUuid),
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    FOREIGN KEY (targetUuid) REFERENCES players(uuid),
    INDEX uuid (uuid)
);

-- Schedules
CREATE TABLE IF NOT EXISTS schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT DEFAULT NULL,
    ownerUuid VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    partyId INT DEFAULT NULL,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    official TINYINT(1) NOT NULL DEFAULT 0,
    recurring TINYINT(1) NOT NULL DEFAULT 0,
    intervalValue INT DEFAULT NULL,
    intervalType VARCHAR(20) DEFAULT NULL,
    datetime TIMESTAMP NOT NULL,
    systemName VARCHAR(255) DEFAULT NULL,
    discord VARCHAR(255) DEFAULT NULL,
    youtube VARCHAR(255) DEFAULT NULL,
    twitch VARCHAR(255) DEFAULT NULL,
    niconico VARCHAR(255) DEFAULT NULL,
    openrec VARCHAR(255) DEFAULT NULL,
    bilibili VARCHAR(255) DEFAULT NULL,
    FOREIGN KEY (ownerUuid) REFERENCES players(uuid) ON DELETE CASCADE,
    FOREIGN KEY (partyId) REFERENCES parties(id) ON DELETE SET NULL,
    INDEX idx_game (game),
    INDEX idx_datetime (datetime),
    INDEX idx_owner (ownerUuid)
);

-- Player schedule follows
CREATE TABLE IF NOT EXISTS playerScheduleFollows (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    scheduleId INT NOT NULL,
    PRIMARY KEY (uuid, scheduleId),
    FOREIGN KEY (uuid) REFERENCES players(uuid) ON DELETE CASCADE,
    FOREIGN KEY (scheduleId) REFERENCES schedules(id) ON DELETE CASCADE
);

-- Game player counts
CREATE TABLE IF NOT EXISTS gamePlayerCounts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    playerCount INT NOT NULL
);

-- Game save data
CREATE TABLE IF NOT EXISTS gameSaveData (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
    data MEDIUMBLOB NOT NULL,
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (uuid) REFERENCES players(uuid) ON DELETE CASCADE,
    INDEX idx_timestamp (timestamp)
);

-- Player reports
CREATE TABLE IF NOT EXISTS playerReports (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    targetUuid VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    msgId VARCHAR(12) DEFAULT NULL,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    reason TEXT NOT NULL,
    originalMsg TEXT DEFAULT NULL,
    timestampReported TIMESTAMP NOT NULL,
    actionTaken TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (uuid, targetUuid, msgId),
    FOREIGN KEY (uuid) REFERENCES players(uuid) ON DELETE CASCADE,
    FOREIGN KEY (targetUuid) REFERENCES players(uuid) ON DELETE CASCADE,
    INDEX idx_target (targetUuid),
    INDEX idx_action (actionTaken)
);

-- Push subscriptions (web push notifications)
CREATE TABLE IF NOT EXISTS pushSubscriptions (
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    endpoint VARCHAR(512) NOT NULL,
    p256dh VARCHAR(255) NOT NULL,
    auth VARCHAR(255) NOT NULL,
    PRIMARY KEY (uuid, endpoint),
    FOREIGN KEY (uuid) REFERENCES players(uuid) ON DELETE CASCADE
);

-- Player screenshots
CREATE TABLE IF NOT EXISTS playerScreenshots (
    id CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL PRIMARY KEY,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    game CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    mapId CHAR(4) NOT NULL DEFAULT '0000',
    mapX INT NOT NULL DEFAULT 0,
    mapY INT NOT NULL DEFAULT 0,
    public TINYINT(1) NOT NULL DEFAULT 0,
    publicTimestamp TIMESTAMP NULL DEFAULT NULL,
    spoiler TINYINT(1) NOT NULL DEFAULT 0,
    temp TINYINT(1) NOT NULL DEFAULT 0,
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (uuid) REFERENCES players(uuid)
);

-- Player screenshot likes
CREATE TABLE IF NOT EXISTS playerScreenshotLikes (
    screenshotId CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (uuid, screenshotId),
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    FOREIGN KEY (screenshotId) REFERENCES playerScreenshots(id) ON DELETE CASCADE,
    INDEX uuid (uuid),
    INDEX screenshotId (screenshotId)
);

-- Yume 2kki API query cache
CREATE TABLE IF NOT EXISTS 2kkiApiQueries (
    action VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    query VARCHAR(500) CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
    response TEXT CHARACTER SET utf8mb3 COLLATE utf8mb3_unicode_ci NOT NULL,
    timestampExpired TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (action, query)
);

-- Wiki API query cache
CREATE TABLE IF NOT EXISTS wikiApiQueries (
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    action VARCHAR(255) NOT NULL,
    query TEXT NOT NULL,
    response MEDIUMTEXT NOT NULL,
    timestampExpired TIMESTAMP NOT NULL,
    PRIMARY KEY (game, action, query(255)),
    INDEX idx_expiry (timestampExpired)
);

-- Rankings (ynorankings)

CREATE TABLE IF NOT EXISTS rankingCategories (
    categoryId VARCHAR(40) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    ordinal INT NOT NULL,
    periodic TINYINT(1) DEFAULT 0,
    PRIMARY KEY (categoryId, game)
);

CREATE TABLE IF NOT EXISTS rankingSubCategories (
    categoryId VARCHAR(40) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    subCategoryId VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    game VARCHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    ordinal INT NOT NULL,
    active TINYINT(1) DEFAULT 1,
    PRIMARY KEY (subCategoryId, categoryId, game),
    FOREIGN KEY (categoryId) REFERENCES rankingCategories (categoryId)
);

CREATE TABLE IF NOT EXISTS rankingEntries (
    categoryId VARCHAR(40) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    subCategoryId VARCHAR(32) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    position INT NOT NULL,
    actualPosition INT NOT NULL,
    uuid CHAR(16) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL,
    valueInt INT,
    valueFloat FLOAT,
    timestamp TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (categoryId, subCategoryId, uuid),
    FOREIGN KEY (uuid) REFERENCES players(uuid),
    FOREIGN KEY (categoryId) REFERENCES rankingCategories(categoryId)/*,
    FOREIGN KEY (subCategoryId) REFERENCES rankingSubCategories(subCategoryId)*/
);
