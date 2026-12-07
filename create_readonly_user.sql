-- Run this as a MySQL administrator.
-- Replace the password with a unique, strong password before running.
-- The database name contains a hyphen, so it must remain backtick-quoted.

CREATE USER IF NOT EXISTS 'gradschool_reader'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_A_STRONG_PASSWORD';

GRANT SELECT ON `root-graduateSchoolDatabase`.* TO 'gradschool_reader'@'localhost';

FLUSH PRIVILEGES;

-- Confirm the grants:
SHOW GRANTS FOR 'gradschool_reader'@'localhost';
