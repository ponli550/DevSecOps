-- Run once as the RDS admin user. Passwords are typed at the prompt, never stored here.
CREATE DATABASE IF NOT EXISTS casenotes CHARACTER SET utf8mb4;
USE casenotes;

CREATE TABLE IF NOT EXISTS notes (
  id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  body       VARCHAR(500) NOT NULL,
  created_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Least privilege: the app can read and add notes, nothing else.
-- Create the user separately so the password stays out of this file:
--   CREATE USER 'appuser'@'%' IDENTIFIED BY '<typed at prompt>' REQUIRE SSL;
GRANT SELECT, INSERT ON casenotes.notes TO 'appuser'@'%';
