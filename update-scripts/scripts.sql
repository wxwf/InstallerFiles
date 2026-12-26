-- =============================================================================
--  TREESOFT-UPDATE-SCRIPTS          (keep this line - the updater looks for it)
-- =============================================================================
--  The "Advanced" button of TreesoftUpdate lists every script in THIS file,
--  next to the scripts of the customer's Treesoft folder.
--
--  TO ADD A SCRIPT: edit this file on GitHub (the pencil icon), add at the end:
--
--      --#TITLE: the name shown in the list
--      --#NOTE: one line that explains it (optional) | السطر الثاني بالعربي
--      --#DB: all            <- where it runs:
--                               all     = every year database (db01y2025, db01y2026 ...)
--                               newest  = only the newest year of each company
--                               dbmstr  = the master database, once
--                               (all / newest is only the default - it can be
--                               changed in Advanced and in default-checked.txt)
--      exec ...              <- the script itself, any length; GO lines are fine
--
--  Everything up to the next --#TITLE line belongs to that script.
--
--  A script here runs ONLY when it is ticked. Which ones are ticked by default
--  is written in the other file: default-checked.txt (write the TITLE there).
--  Order of a run: scripts folder, script_update.sql, other .sql files,
--  WAC_Install.sql, and then the scripts of this file from top to bottom.
--
--  A script that fails is tried again, so write it so that running it twice
--  does no harm.
--  THIS REPOSITORY IS PUBLIC - never put a password or a customer's data here.
-- =============================================================================

--#TITLE: التكلفه بالطريقة القديمة
--#NOTE: Back to the old cost method. Item costs of the newest year are calculated again. | الرجوع إلى طريقة التكلفة القديمة وإعادة حساب تكلفة أصناف آخر سنة.
--#DB: newest
exec wac_set_mode 0

--#TITLE: نهاية السنة المالية 2027
--#NOTE: The newest year of each company accepts dates until 31-12-2027. Nothing else changes. | آخر سنة لكل شركة تقبل التواريخ حتى 31-12-2027. لا يتغير أي شيء آخر.
--#DB: dbmstr
-- Changes one value: years.calend (the last day of the year) of the newest year
-- of each company. It is only moved later, never earlier, so running it again
-- does nothing. TreeSoft must be opened again to see the new date.
DECLARE @end char(8), @msg nvarchar(4000);
SET @end = '20271231';
SET @msg = N'';
SELECT @msg = @msg + RTRIM(y.comp_id) + N'/' + RTRIM(y.yrcode) + N': ' + ISNULL(RTRIM(y.calend), N'-') + N' -> ' + @end + N'   '
FROM dbo.years y
WHERE y.yrcode = (SELECT MAX(n.yrcode) FROM dbo.years n WHERE n.comp_id = y.comp_id AND n.yrcode LIKE '[12][0-9][0-9][0-9]')
  AND y.yrcode <= LEFT(@end, 4)
  AND (y.calend IS NULL OR ISDATE(y.calend) = 0 OR y.calend < @end);
UPDATE y SET calend = @end
FROM dbo.years y
WHERE y.yrcode = (SELECT MAX(n.yrcode) FROM dbo.years n WHERE n.comp_id = y.comp_id AND n.yrcode LIKE '[12][0-9][0-9][0-9]')
  AND y.yrcode <= LEFT(@end, 4)
  AND (y.calend IS NULL OR ISDATE(y.calend) = 0 OR y.calend < @end);
IF @msg = N'' SET @msg = N'nothing to change';
PRINT @msg;
