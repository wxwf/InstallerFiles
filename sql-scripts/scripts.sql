-- =============================================================================
--  Treesoft SQL Manager  -  READY SCRIPTS
-- =============================================================================
--  The "Ready scripts" button in the SQL window reads THIS file and lists every
--  script in it by its title.
--
--  TO ADD A SCRIPT: edit this file on GitHub (the pencil icon), add at the end:
--
--      --#TITLE: the title shown in the list
--      --#NOTE: one line that explains it (optional)
--      SELECT ...            <- the script itself, any length; GO lines are fine
--
--  Everything up to the next --#TITLE line belongs to that script.
--  Nothing runs by itself: the script opens in the editor and is run with F5,
--  on the database chosen in the window.
--
--  THIS REPOSITORY IS PUBLIC - never put a password or a customer's data here.
-- =============================================================================

--#TITLE: Row count of every table
--#NOTE: Approximate rows per table from the catalog - instant, even on huge tables. Biggest first.
SELECT s.name AS [schema], t.name AS [table],
       SUM(p.rows) AS [rows]
  FROM sys.tables t
  JOIN sys.schemas s ON s.schema_id = t.schema_id
  JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
 GROUP BY s.name, t.name
 ORDER BY [rows] DESC;

--#TITLE: Find a column by name in every table
--#NOTE: Change the text between the % signs, then F5.
SELECT s.name AS [schema], t.name AS [table], c.name AS [column],
       TYPE_NAME(c.user_type_id) AS [type], c.max_length
  FROM sys.columns c
  JOIN sys.tables t ON t.object_id = c.object_id
  JOIN sys.schemas s ON s.schema_id = t.schema_id
 WHERE c.name LIKE N'%item%'
 ORDER BY s.name, t.name, c.column_id;

--#TITLE: Find text inside procedures, views, functions and triggers
--#NOTE: Change the text between the % signs, then F5.
SELECT OBJECT_SCHEMA_NAME(m.object_id) AS [schema],
       OBJECT_NAME(m.object_id) AS [object],
       o.type_desc
  FROM sys.sql_modules m
  JOIN sys.objects o ON o.object_id = m.object_id
 WHERE m.definition LIKE N'%invoice%'
 ORDER BY 1, 2;

--#TITLE: Size of every database on this server
--#NOTE: Data and log size in MB, from master - does not open any database.
SELECT d.name,
       d.state_desc,
       d.recovery_model_desc,
       CAST(SUM(CASE WHEN mf.type = 0 THEN mf.size END) * 8 / 1024.0 AS decimal(12, 1)) AS data_mb,
       CAST(SUM(CASE WHEN mf.type = 1 THEN mf.size END) * 8 / 1024.0 AS decimal(12, 1)) AS log_mb
  FROM sys.databases d
  JOIN sys.master_files mf ON mf.database_id = d.database_id
 GROUP BY d.name, d.state_desc, d.recovery_model_desc
 ORDER BY d.name;

--#TITLE: Who is connected and what is blocked
--#NOTE: Sessions on this server, which program and database they use, and who blocks whom.
SELECT s.session_id, s.login_name, s.host_name, s.program_name,
       DB_NAME(r.database_id) AS [database], r.status, r.command,
       r.blocking_session_id, r.wait_type, r.wait_time
  FROM sys.dm_exec_sessions s
  LEFT JOIN sys.dm_exec_requests r ON r.session_id = s.session_id
 WHERE s.is_user_process = 1
 ORDER BY r.blocking_session_id DESC, s.session_id;

--#TITLE: Last backup of every database
--#NOTE: From msdb history - when each database was last backed up, and to where.
SELECT d.name,
       MAX(b.backup_finish_date) AS last_backup,
       (SELECT TOP 1 mf.physical_device_name
          FROM msdb.dbo.backupset b2
          JOIN msdb.dbo.backupmediafamily mf ON mf.media_set_id = b2.media_set_id
         WHERE b2.database_name = d.name
         ORDER BY b2.backup_finish_date DESC) AS last_file
  FROM sys.databases d
  LEFT JOIN msdb.dbo.backupset b ON b.database_name = d.name AND b.type = 'D'
 WHERE d.database_id > 4
 GROUP BY d.name
 ORDER BY d.name;
