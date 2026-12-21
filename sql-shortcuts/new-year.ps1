#@ID: new-year
#@API: 1
#@TITLE: Open a new year | فتح سنة جديدة
#@NOTE: Backs up the chosen year, restores the backup as a NEW database for the new year, then empties the invoices and movements you tick below - only in the new one. Items, customers, suppliers and accounts stay. The old year is never changed. | يأخذ نسخة احتياطية من السنة المختارة ويستعيدها كقاعدة جديدة للسنة الجديدة، ثم يحذف الفواتير والحركات المحددة أدناه من القاعدة الجديدة فقط. تبقى الأصناف والعملاء والموردون والحسابات. السنة القديمة لا تتغير أبداً.
#@BUTTON: Open the new year | فتح السنة الجديدة
#@FIELD: src | list | Year to copy from | السنة المنسوخ منها | | refresh
#@FIELD: year | text | New year | السنة الجديدة | |
#@FIELD: bak | folder | Backup folder (on the server) | مجلد النسخة الاحتياطية (على الخادم) | |
#@FIELD: bal | choice | Accounts, customers, suppliers | أرصدة الحسابات والعملاء والموردين | carry | | carry=Closing balance becomes the opening balance~الرصيد الختامي يصبح افتتاحياً ; zero=Start from zero~البدء من الصفر ; asis=Leave as they are~تركها كما هي
#@FIELD: stock | choice | Stock quantities | كميات المخزون | carry | | carry=Quantity on hand becomes the opening quantity~الكمية الحالية تصبح افتتاحية ; zero=Start from zero~البدء من الصفر ; asis=Leave as they are~تركها كما هي
#@FIELD: serial | choice | Document numbers | أرقام المستندات | restart | | restart=Start again from 1~تبدأ من 1 ; continue=Continue after the old year~تكمل بعد السنة القديمة
#@GROUP: Delete these from the NEW year (the old year keeps everything) | يُحذف من السنة الجديدة (وتبقى كاملة في القديمة)
#@FIELD: d_sales | check | Sales invoices and returns | فواتير ومرتجعات المبيعات | 1 |
#@FIELD: d_purch | check | Purchase invoices and returns | فواتير ومرتجعات المشتريات | 1 |
#@FIELD: d_pos | check | Point of sale invoices | فواتير نقاط البيع | 1 |
#@FIELD: d_sto | check | Stock movements, transfers and counts | حركات المخزون والتحويل والجرد | 1 |
#@FIELD: d_acc | check | Vouchers and journal entries | السندات والقيود | 1 |
#@FIELD: d_offer | check | Quotations | عروض الأسعار | 1 |
#@FIELD: d_ttk | check | Item orders (tickets) | طلبات الأصناف | 1 |
#@FIELD: d_shift | check | Cashier shifts | ورديات الكاشير | 1 |
#@FIELD: d_misc | check | Notifications, send log and temporary report rows | التنبيهات وسجل الإرسال وبيانات التقارير المؤقتة | 1 |
#@FIELD: d_hist | check | Change history log | سجل التعديلات | 1 |
#@FIELD: d_cust | check | CUSTOMERS too (names, ID and tax numbers) | العملاء أيضاً (الأسماء والهويات والأرقام الضريبية) | 0 |
#@FIELD: d_supp | check | SUPPLIERS too (names and tax numbers) | الموردون أيضاً (الأسماء والأرقام الضريبية) | 0 |
#@FIELD: d_items | check | ITEMS too (names, barcodes, prices and stock) | الأصناف أيضاً (الأسماء والباركود والأسعار والمخزون) | 0 |
#@END

# =============================================================================
#  WHAT IS DELETED - one line per tick, the detail tables before their headers.
#  A table that an older TreeSoft version does not have is simply skipped.
#  To add something: a #@FIELD line above and a line here.
#  pos_hash (the chain of the electronic invoices) is never touched.
# =============================================================================
$groups = @{
    d_sales = 'sales_dtl,sales_hdr,d_sales_dtl,d_sales_hdr'
    d_purch = 'pu_dtl,pu_hdr,d_pu_dtl,d_pu_hdr'
    d_pos   = 'pos_tamin_sdad,pos_tafseel,pos_hdr_r,pos_dtl,pos_hdr,d_pos_dtl,d_pos_hdr,r_pos_dtl,r_pos_hdr'
    d_sto   = 'sto_dtl,sto_hdr,recv_dtl,recv_hdr'
    d_acc   = 'cost_dtl,acc_dtl,acc_hdr,d_acc_dtl,d_acc_hdr'
    d_offer = 'salofr_dtl,salofr_hdr'
    d_ttk   = 'ttk_dtl,ttk_hdr'
    d_shift = 'pos_shifts'
    d_misc  = 'notify,pos_esend,tbl_rpt'
    d_hist  = 'hist_log,hist_sess'
    d_cust  = 'customers'
    d_supp  = 'suppliers'
    d_items = 'items'
}

# every year database: db + company (2 digits) + y + year (4 digits)
$years = @(SqlRows "SELECT name FROM sys.databases WHERE name LIKE N'db[0-9][0-9]y[0-9][0-9][0-9][0-9]' ORDER BY RIGHT(name, 4) DESC, name" | ForEach-Object { [string]$_.name })

# the master database of a year: named in the ServerSetting.txt of its folder,
# otherwise dbmstr
function Get-Master([string]$db) {
    if ($Local) {
        $p = Split-Path -Parent ([string](SqlVal ('SELECT TOP 1 physical_name FROM sys.master_files WHERE type = 0 AND database_id = DB_ID(' + (N $db) + ')')))
        for ($i = 0; ($i -lt 4) -and $p; $i++) {
            $f = Join-Path $p 'ServerSetting.txt'
            if (Test-Path -LiteralPath $f) {
                $l = @([System.IO.File]::ReadAllLines($f))
                if (($l.Count -ge 2) -and $l[1].Trim() -and (SqlVal ('SELECT DB_ID(' + (N $l[1].Trim()) + ')'))) { return $l[1].Trim() }
            }
            $p = Split-Path -Parent $p
        }
    }
    if (SqlVal "SELECT DB_ID(N'dbmstr')") { return 'dbmstr' }
    return ''
}

if ($Phase -eq 'Init') {
    Set-Choices 'src' $years
    if ($years.Count -eq 0) {
        Warn (T 'There is no TreeSoft year on this server (a name like db01y2026).' 'لا توجد سنة تري سوفت على هذا الخادم (اسم مثل db01y2026).')
        return
    }
    $cur = [string]$V['src']
    if ($years -notcontains $cur) { if ($years -contains $WorkDb) { $cur = $WorkDb } else { $cur = $years[0] } }
    Set-Field 'src' $cur
    if ((-not $V['year']) -or ($V['_changed'] -eq 'src')) { Set-Field 'year' ([string]([int]$cur.Substring(5) + 1)) }
    if (-not $V['bak']) {
        $b = ''
        try { $b = [string](SqlVal "DECLARE @p nvarchar(512); EXEC master.dbo.xp_instance_regread N'HKEY_LOCAL_MACHINE', N'Software\Microsoft\MSSQLServer\MSSQLServer', N'BackupDirectory', @p OUTPUT; SELECT @p") } catch { }
        Set-Field 'bak' $b
    }
    return
}

# ---------------------------------------------------------------------- CHECK
$src = [string]$V['src']
$year = ([string]$V['year']).Trim()
$bak = ([string]$V['bak']).Trim().TrimEnd('\')
if ($years -notcontains $src) { Stop-Bad (T 'Choose the year to copy from.' 'اختر السنة المنسوخ منها.') }
if ($year -notmatch '^20[0-9][0-9]$') { Stop-Bad (T 'Write the new year with 4 digits, for example 2027.' 'اكتب السنة الجديدة بأربعة أرقام، مثل 2027.') }
$comp = $src.Substring(2, 2)
$oldYear = $src.Substring(5)
if ([int]$year -le [int]$oldYear) { Stop-Bad (T 'The new year must be after the year it is copied from.' 'يجب أن تكون السنة الجديدة بعد السنة المنسوخ منها.') }
$new = 'db' + $comp + 'y' + $year
if (SqlVal ('SELECT DB_ID(' + (N $new) + ')')) { Stop-Bad ((T 'This year already exists and is never overwritten:' 'هذه السنة موجودة ولا تتم الكتابة فوقها أبداً:') + ' ' + $new) }
$st = [string](SqlVal ('SELECT state_desc FROM sys.databases WHERE name = ' + (N $src)))
if ($st -ne 'ONLINE') { Stop-Bad ((T 'This database is not ONLINE, repair it first with "Fix SQL problems":' 'هذه القاعدة ليست ONLINE، أصلحها أولاً من "إصلاح مشاكل SQL":') + ' ' + $src + ' (' + $st + ')') }
if (-not (SqlVal "SELECT OBJECT_ID(N'dbo.accounts')" $src)) { Stop-Bad ((T 'This does not look like a TreeSoft year:' 'لا تبدو هذه قاعدة سنة لتري سوفت:') + ' ' + $src) }
$mst = Get-Master $src
if ((-not $mst) -or (-not (SqlVal "SELECT OBJECT_ID(N'dbo.years')" $mst))) { Stop-Bad (T 'The master database (dbmstr) with the list of years was not found, so TreeSoft could not open the new year.' 'لم يتم العثور على القاعدة الرئيسية (dbmstr) التي فيها قائمة السنوات، فلن يستطيع تري سوفت فتح السنة الجديدة.') }
if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $mst) -gt 0) { Stop-Bad ((T 'This year is already in the list of years of' 'هذه السنة موجودة في قائمة السنوات في') + ' ' + $mst) }
if ([string](SqlVal "SELECT CAST(DATABASEPROPERTYEX(DB_NAME(), 'Updateability') AS nvarchar(30))" $mst) -ne 'READ_WRITE') { Stop-Bad ($mst + ': READ ONLY') }
if (-not $bak) { Stop-Bad (T 'Choose the backup folder.' 'اختر مجلد النسخة الاحتياطية.') }

# carried balances already contain the documents, so those must go
if (($V['bal'] -eq 'carry') -and ($V['d_acc'] -ne '1')) { Stop-Bad (T 'The closing balances already contain the vouchers. Tick "Vouchers and journal entries", or choose "Leave as they are" for the balances - otherwise they are counted twice.' 'الأرصدة الختامية تشمل السندات أصلاً. ضع علامة على "السندات والقيود" أو اختر "تركها كما هي" للأرصدة - وإلا احتُسبت مرتين.') }
if (($V['stock'] -eq 'carry') -and (($V['d_sales'] -ne '1') -or ($V['d_purch'] -ne '1') -or ($V['d_sto'] -ne '1'))) { Stop-Bad (T 'The quantities on hand already contain the invoices and stock movements. Tick sales, purchases and stock movements, or choose "Leave as they are" for the stock - otherwise they are counted twice.' 'الكميات الحالية تشمل الفواتير وحركات المخزون أصلاً. ضع علامة على المبيعات والمشتريات وحركات المخزون أو اختر "تركها كما هي" للمخزون - وإلا احتُسبت مرتين.') }

$files = @(SqlRows ('SELECT type, name, physical_name, CAST(size AS bigint) * 8192 AS bytes FROM sys.master_files WHERE database_id = DB_ID(' + (N $src) + ') ORDER BY type, file_id'))
$bytes = [long]0
foreach ($f in $files) {
    if ([int]$f.type -gt 1) { Stop-Bad (T 'This database has FILESTREAM / full-text files, which this shortcut does not copy.' 'تحتوي هذه القاعدة على ملفات خاصة لا ينسخها هذا الاختصار.') }
    $bytes += [long]$f.bytes
}
if ($Local) {
    $dv = New-Object System.IO.DriveInfo([System.IO.Path]::GetPathRoot([string]$files[0].physical_name))
    if ($dv.AvailableFreeSpace -lt ($bytes * 1.2 + 200MB)) { Stop-Bad ((T 'Not enough free space on' 'المساحة الحرة لا تكفي على') + ' ' + $dv.Name) }
}

# the dates the new year accepts, from the row of the old year
$row = @(SqlRows ('SELECT TOP 1 * FROM dbo.years WHERE comp_id = ' + (N $comp) + ' ORDER BY CASE WHEN yrcode = ' + (N $oldYear) + ' THEN 0 ELSE 1 END, yrcode DESC') $mst)
$add = [int]$year - [int]$oldYear
function Shift([string]$d, [int]$n) {
    $o = [DateTime]::MinValue
    if (-not [DateTime]::TryParseExact($d.Trim(), 'yyyyMMdd', [System.Globalization.CultureInfo]::InvariantCulture, 'None', [ref]$o)) { return '' }
    return $o.AddYears($n).ToString('yyyyMMdd')
}
$from = $year + '0101'; $to = $year + '1231'
if (($row.Count -gt 0) -and ([string]$row[0].yrcode).Trim() -eq $oldYear) {
    $e = Shift ([string]$row[0].calend) $add
    if ($e -and ($e.Substring(0, 4) -eq $year -or $e.Substring(0, 4) -eq [string]([int]$year + 1))) {
        $to = $e
        $from = ([DateTime]::ParseExact($e, 'yyyyMMdd', [System.Globalization.CultureInfo]::InvariantCulture)).AddYears(-1).AddDays(1).ToString('yyyyMMdd')
    }
}

$kill = New-Object System.Collections.ArrayList
foreach ($g in ($groups.Keys | Sort-Object)) { if ($V[$g] -eq '1') { foreach ($t in $groups[$g].Split(',')) { if (SqlVal ('SELECT OBJECT_ID(N''dbo.' + $t + ''', N''U'')') $src) { [void]$kill.Add($t) } } } }

Plan (T ('Backup:  ' + $src + '  ->  ' + $bak) 'نسخة احتياطية')
Plan (T ('New database:  ' + $new + '   (' + [string][int]($bytes / 1MB) + ' MB)') 'قاعدة جديدة')
Plan (T ('Dates the new year accepts:  ' + $from.Insert(6, '-').Insert(4, '-') + '  ..  ' + $to.Insert(6, '-').Insert(4, '-')) 'التواريخ المقبولة في السنة الجديدة')
$cnt = @{}
foreach ($r in (SqlRows 'SELECT t.name, SUM(p.rows) AS n FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1) GROUP BY t.name' $src)) { $cnt[[string]$r.name] = [long]$r.n }
$parts = @()
foreach ($t in $kill) { if ($cnt[$t] -gt 0) { $parts += ($t + ' ' + $cnt[$t]) } }
if ($parts.Count -eq 0) { $parts = @('0') }
Plan (T ('Rows emptied in the new database only:  ' + ($parts -join ', ')) 'صفوف تُحذف من القاعدة الجديدة فقط')
Plan ((T 'Kept' 'يبقى') + ':  items ' + [long]$cnt['items'] * [int]($V['d_items'] -ne '1') + ', customers ' + [long]$cnt['customers'] * [int]($V['d_cust'] -ne '1') + ', suppliers ' + [long]$cnt['suppliers'] * [int]($V['d_supp'] -ne '1') + ', accounts ' + [long]$cnt['accounts'])
if (($V['d_items'] -eq '1') -or ($V['d_cust'] -eq '1') -or ($V['d_supp'] -eq '1')) { Warn (T 'You ticked customers, suppliers or items: they will be EMPTY in the new year.' 'وضعت علامة على العملاء أو الموردين أو الأصناف: ستكون فارغة في السنة الجديدة.') }

if ($V['stock'] -eq 'carry') {
    $n = [int](SqlVal ("SELECT COUNT(*) FROM (SELECT item_no, SUM(qty) q FROM dbo.whbins GROUP BY item_no) w LEFT JOIN (SELECT itemno, SUM(q) q FROM (" +
        " SELECT itemno, CASE WHEN invtype IN ('06','07') THEN qty*pkqty ELSE -qty*pkqty END q FROM dbo.pu_dtl UNION ALL" +
        " SELECT itemno, CASE WHEN invtype IN ('14','15') THEN qty*pkqty ELSE -qty*pkqty END FROM dbo.sales_dtl UNION ALL" +
        " SELECT itemno, CASE WHEN trtype IN ('31','35') OR (trtype IN ('45','46') AND whno = '' AND towhno <> '') THEN qty*pkqty" +
        " WHEN trtype = '32' OR (trtype IN ('45','46') AND towhno = '' AND whno <> '') THEN -qty*pkqty ELSE 0 END FROM dbo.sto_dtl) x GROUP BY itemno) m" +
        " ON m.itemno = w.item_no WHERE ABS(w.q - ISNULL(m.q, 0)) > 0.01") $src)
    if ($n -gt 0) { Warn ((T 'Items whose stored quantity is not the same as their movements. Rebuild the stock balances in TreeSoft first, then come back:' 'أصناف كميتها المخزنة لا تطابق حركاتها. أعد بناء أرصدة المخزون في تري سوفت أولاً ثم ارجع:') + ' ' + $n) }
}
if ($Phase -ne 'Run') { return }

# ------------------------------------------------------------------------ RUN
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$bf = $bak + '\' + $src + '_before-' + $year + '_' + $stamp + '.bak'
Step ((T 'Backing up' 'أخذ نسخة احتياطية') + ':  ' + $src)
if ($Local) {
    if (-not (Test-Path -LiteralPath $bak)) { [void](New-Item -ItemType Directory -Path $bak -Force) }
    Grant-Sql $bak
} else { try { [void](Sql ('EXEC master.dbo.xp_create_subdir ' + (N $bak))) } catch { } }
[void](Sql ('BACKUP DATABASE ' + (Q $src) + ' TO DISK = ' + (N $bf) + ' WITH COPY_ONLY, INIT, CHECKSUM'))
[void](Sql ('RESTORE VERIFYONLY FROM DISK = ' + (N $bf) + ' WITH CHECKSUM'))
Info ('    ' + $bf)
Stop-IfAsked

Step ((T 'Creating the new database' 'إنشاء القاعدة الجديدة') + ':  ' + $new)
function Server-HasFile([string]$f) {
    $r = @(SqlRows ('EXEC master.dbo.xp_fileexist ' + (N $f)))
    return (($r.Count -gt 0) -and ([int]$r[0][0] -eq 1))
}
$mv = @()
$i = 0
$ren = @()
foreach ($f in $files) {
    $i++
    $dir = Split-Path -Parent ([string]$f.physical_name)
    if ([int]$f.type -eq 1) { $base = $new + '_log'; $ext = '.ldf' } else { $base = $new; $ext = '.mdf' }
    $seen = @($files | Where-Object { $_.type -eq $f.type })
    if ([string]$seen[0].name -ne [string]$f.name) { $base += '_' + $i; if ([int]$f.type -eq 0) { $ext = '.ndf' } }
    $p = $dir + '\' + $base + $ext
    for ($k = 2; Server-HasFile $p; $k++) { $p = $dir + '\' + $base + '_' + $k + $ext }
    $mv += 'MOVE ' + (N ([string]$f.name)) + ' TO ' + (N $p)
    if ([string]$f.name -ne $base) { $ren += 'ALTER DATABASE ' + (Q $new) + ' MODIFY FILE (NAME = ' + (N ([string]$f.name)) + ', NEWNAME = ' + (N $base) + ')' }
    Info ('    ' + $p)
}
# no REPLACE: SQL Server itself refuses to write over an existing database
[void](Sql ('RESTORE DATABASE ' + (Q $new) + ' FROM DISK = ' + (N $bf) + ' WITH ' + ($mv -join ', ') + ', CHECKSUM, RECOVERY'))

$inTran = $false
try {
    foreach ($x in $ren) { try { [void](Sql $x) } catch { } }
    if ([string](SqlVal 'SELECT DB_NAME()' $new) -ne $new) { Stop-Bad 'DB_NAME()' }
    $own = SqlVal ('SELECT SUSER_SNAME(owner_sid) FROM sys.databases WHERE name = ' + (N $src))
    if ($own) { try { [void](Sql ('ALTER AUTHORIZATION ON DATABASE::' + (Q $new) + ' TO ' + (Q ([string]$own)))) } catch { } }
    Stop-IfAsked

    # ---- closing balances, by TreeSoft's own rules, before anything is deleted
    [void](Sql 'SET XACT_ABORT ON; BEGIN TRANSACTION' $new)
    $inTran = $true
    $trg = @(SqlRows "SELECT QUOTENAME(OBJECT_NAME(parent_id)) AS t, QUOTENAME(name) AS g FROM sys.triggers WHERE parent_id > 0 AND is_disabled = 0 AND name LIKE N'trg[_]hist%'" $new)
    foreach ($x in $trg) { [void](Sql ('DISABLE TRIGGER dbo.' + $x.g + ' ON dbo.' + $x.t) $new) }

    if ($V['bal'] -eq 'carry') {
        Step (T 'Working out the closing balances' 'حساب الأرصدة الختامية')
        [void](Sql ("UPDATE a SET a_curbal = ROUND(ISNULL(a.a_opnbal, 0) + ISNULL(x.s, 0), 2) FROM dbo.accounts a LEFT JOIN (SELECT a_key, SUM(a_damt - a_camt) s FROM dbo.acc_dtl GROUP BY a_key) x ON x.a_key = a.a_key" +
            " WHERE LEN(a.a_key) = 9 AND a.glcurrency = ''") $new)
        [void](Sql ("UPDATE c SET cu_curbal = ROUND(ISNULL(c.cu_opnbal, 0) + ISNULL(x.s, 0), 2) FROM dbo.customers c LEFT JOIN (SELECT cu_no, SUM(a_damt - a_camt) s FROM dbo.acc_dtl WHERE a_type NOT IN ('04','14') GROUP BY cu_no) x ON x.cu_no = c.cu_no" +
            " WHERE c.cf_fcy = ''") $new)
        [void](Sql ("UPDATE c SET su_curbal = ROUND(ISNULL(c.su_opnbal, 0) + ISNULL(x.s, 0), 2), cf_curfcy = ROUND(ISNULL(c.su_opnfcy, 0) + ISNULL(x.f, 0), 2) FROM dbo.suppliers c LEFT JOIN" +
            " (SELECT su_no, SUM(a_damt - a_camt) s, SUM(CASE WHEN jddbcr = 'D' THEN ISNULL(jdfcamt, 0) ELSE -ISNULL(jdfcamt, 0) END) f FROM dbo.acc_dtl WHERE a_type NOT IN ('06','16') GROUP BY su_no) x ON x.su_no = c.su_no") $new)
    }

    Step (T 'Emptying the new year' 'تفريغ السنة الجديدة')
    # what may shrink: the ticked tables and the ones that hang on them
    $may = @{}
    foreach ($t in $kill) { $may[$t] = 1 }
    $fk = @(SqlRows 'SELECT OBJECT_NAME(parent_object_id) AS c, OBJECT_NAME(referenced_object_id) AS p FROM sys.foreign_keys WHERE delete_referential_action = 1' $new)
    do { $more = $false; foreach ($x in $fk) { if ($may.ContainsKey([string]$x.p) -and -not $may.ContainsKey([string]$x.c)) { $may[[string]$x.c] = 1; $more = $true } } } while ($more)
    $rowsQ = 'SELECT t.name, SUM(p.rows) AS n FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1) GROUP BY t.name'
    $before = @{}
    foreach ($r in (SqlRows $rowsQ $new)) { $before[[string]$r.name] = [long]$r.n }
    $done = 0
    foreach ($t in $kill) {
        $done++
        if ($before[$t] -gt 0) {
            [void](Sql ("IF DB_NAME() <> " + (N $new) + " RAISERROR('wrong database', 16, 1) ELSE IF EXISTS (SELECT * FROM sys.foreign_keys WHERE referenced_object_id = OBJECT_ID(N'dbo." + $t + "')) DELETE FROM dbo." + (Q $t) + ' ELSE TRUNCATE TABLE dbo.' + (Q $t)) $new)
            Info ('    ' + $t + '   -' + $before[$t])
        }
        Progress $done $kill.Count
    }

    if ($V['bal'] -eq 'carry') {
        Step (T 'Opening balances' 'الأرصدة الافتتاحية')
        $pl = [double](SqlVal "SELECT ISNULL(SUM(a_curbal), 0) FROM dbo.accounts WHERE LEN(a_key) = 9 AND a_type IN ('2','3')" $new)
        [void](Sql ("UPDATE dbo.accounts SET a_opnbal = CASE WHEN a_type IN ('2','3') THEN 0 ELSE a_curbal END, a_curbal = CASE WHEN a_type IN ('2','3') THEN 0 ELSE a_curbal END WHERE LEN(a_key) = 9;" +
            " UPDATE p SET a_opnbal = ISNULL(x.o, 0), a_curbal = ISNULL(x.o, 0) FROM dbo.accounts p OUTER APPLY (SELECT SUM(c.a_opnbal) o FROM dbo.accounts c WHERE LEN(c.a_key) = 9 AND LEFT(c.a_key, LEN(p.a_key)) = p.a_key) x WHERE LEN(p.a_key) < 9;" +
            " UPDATE dbo.customers SET cu_opnbal = cu_curbal, cf_opnfcy = cf_curfcy; UPDATE dbo.suppliers SET su_opnbal = su_curbal, su_opnfcy = cf_curfcy;") $new)
        if ([Math]::Abs($pl) -ge 0.01) {
            $amt = ([Math]::Abs($pl)).ToString('N2')
            if ($pl -lt 0) { $pe = 'profit'; $pa = 'ربح' } else { $pe = 'loss'; $pa = 'خسارة' }
            Warn (T ('Income and expense accounts start from zero, as in TreeSoft. Make the closing entry of the old year in the new one: ' + $pe + ' ' + $amt) ('حسابات الإيرادات والمصروفات تبدأ من الصفر كما في تري سوفت. سجّل قيد إقفال السنة القديمة في الجديدة: ' + $pa + ' ' + $amt))
        }
    } elseif ($V['bal'] -eq 'zero') {
        Step (T 'Balances start from zero' 'الأرصدة تبدأ من الصفر')
        [void](Sql 'UPDATE dbo.accounts SET a_opnbal = 0, a_curbal = 0; UPDATE dbo.customers SET cu_opnbal = 0, cu_curbal = 0, cf_opnfcy = 0, cf_curfcy = 0; UPDATE dbo.suppliers SET su_opnbal = 0, su_curbal = 0, su_opnfcy = 0, cf_curfcy = 0;' $new)
    }

    if ($V['stock'] -eq 'carry') {
        Step (T 'Opening stock' 'المخزون الافتتاحي')
        [void](Sql ("UPDATE w SET openbal = w.qty + w.openbal, qty = 0, rsvqty = 0, openfcost = w.fcost," +
            " openlcost = CASE WHEN i.item_curcost > 0 THEN i.item_curcost WHEN w.lcost > 0 THEN w.lcost ELSE ISNULL(i.static_cost, 0) END," +
            " lcost = CASE WHEN i.item_curcost > 0 THEN i.item_curcost WHEN w.lcost > 0 THEN w.lcost ELSE ISNULL(i.static_cost, 0) END FROM dbo.whbins w JOIN dbo.items i ON i.item_no = w.item_no;" +
            " UPDATE i SET item_obalance = ISNULL(x.o, 0), item_cbalance = ISNULL(x.o, 0), item_opencost = item_curcost FROM dbo.items i LEFT JOIN (SELECT item_no, SUM(openbal) o FROM dbo.whbins GROUP BY item_no) x ON x.item_no = i.item_no;") $new)
    } elseif ($V['stock'] -eq 'zero') {
        Step (T 'Stock starts from zero' 'المخزون يبدأ من الصفر')
        [void](Sql 'UPDATE dbo.whbins SET qty = 0, openbal = 0, rsvqty = 0; UPDATE dbo.items SET item_obalance = 0, item_cbalance = 0;' $new)
    }

    # the last used number per document type is kept in branchs.jv_NN
    if ($V['serial'] -eq 'continue') {
        Step (T 'Document numbers continue' 'أرقام المستندات تكمل')
        if (SqlVal "SELECT OBJECT_ID(N'dbo.move_tr_serial')" $new) { [void](Sql ('EXEC dbo.move_tr_serial @old_db = ' + (N $src) + ', @move_serial = 1') $new) }
        else { Stop-Bad (T 'This TreeSoft version cannot continue the numbers. Choose "Start again from 1".' 'هذه النسخة من تري سوفت لا تدعم إكمال الأرقام. اختر "تبدأ من 1".') }
    } else {
        $jv = @(SqlRows "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.branchs') AND name LIKE N'jv[_][0-9][0-9]'" $new | ForEach-Object { (Q ([string]$_.name)) + ' = 0' })
        if ($jv.Count -gt 0) { [void](Sql ('UPDATE dbo.branchs SET ' + ($jv -join ', ')) $new) }
    }

    foreach ($x in $trg) { [void](Sql ('ENABLE TRIGGER dbo.' + $x.g + ' ON dbo.' + $x.t) $new) }

    # nothing that was not ticked may have lost a row
    foreach ($r in (SqlRows $rowsQ $new)) {
        $t = [string]$r.name
        if ((-not $may.ContainsKey($t)) -and ([long]$r.n -ne $before[$t])) { Stop-Bad ((T 'Safety check: rows changed in a table that must stay:' 'فحص الأمان: تغيرت صفوف جدول يجب أن يبقى:') + ' ' + $t) }
        if (($kill -contains $t) -and ([long]$r.n -ne 0)) { Stop-Bad ((T 'Safety check: not emptied:' 'فحص الأمان: لم يُفرغ:') + ' ' + $t) }
    }
    Stop-IfAsked
    [void](Sql 'IF @@TRANCOUNT <> 1 RAISERROR(''transaction lost'', 16, 1) ELSE COMMIT TRANSACTION' $new)
    $inTran = $false

    # ---- TreeSoft only offers the years listed in the master database
    Step ((T 'Adding the year to the list of' 'إضافة السنة إلى قائمة') + '  ' + $mst)
    $cols = @(SqlRows "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.years') AND is_identity = 0 AND is_computed = 0 ORDER BY column_id" $mst | ForEach-Object { [string]$_.name })
    $set = @{ comp_id = (N $comp); yrcode = (N $year); calstart = (N $from); calend = (N $to); update_date = (N (Get-Date -Format 'yyyyMMdd')) }
    if ($row.Count -gt 0) {
        $srcYr = ([string]$row[0].yrcode).Trim()
        $sel = @($cols | ForEach-Object { if ($set.ContainsKey($_.ToLower())) { $set[$_.ToLower()] } elseif ($_ -eq 'calname') { 'REPLACE(calname, ' + (N $srcYr) + ', ' + (N $year) + ')' } else { Q $_ } })
        [void](Sql ('INSERT INTO dbo.years (' + (($cols | ForEach-Object { Q $_ }) -join ', ') + ') SELECT ' + ($sel -join ', ') + ' FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $srcYr)) $mst)
    } else {
        $k = @($cols | Where-Object { $set.ContainsKey($_.ToLower()) })
        [void](Sql ('INSERT INTO dbo.years (' + (($k | ForEach-Object { Q $_ }) -join ', ') + ') VALUES (' + (($k | ForEach-Object { $set[$_.ToLower()] }) -join ', ') + ')') $mst)
    }
    if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $mst) -ne 1) { Stop-Bad 'years' }
} catch {
    $why = $_.Exception.GetBaseException()
    $failed = $new + '_failed_' + $stamp
    Close-Conn      # rolls back whatever was open
    try {
        [void](Sql ('ALTER DATABASE ' + (Q $new) + ' SET SINGLE_USER WITH ROLLBACK IMMEDIATE; ALTER DATABASE ' + (Q $new) + ' MODIFY NAME = ' + (Q $failed) + '; ALTER DATABASE ' + (Q $failed) + ' SET MULTI_USER;'))
        Warn ((T 'The new year was NOT opened. The unfinished copy was renamed and can be deleted:' 'لم تُفتح السنة الجديدة. أعيدت تسمية النسخة غير المكتملة ويمكن حذفها:') + ' ' + $failed)
    } catch { Warn ((T 'The new year was NOT finished. This unfinished copy remains:' 'لم تكتمل السنة الجديدة. بقيت هذه النسخة غير المكتملة:') + ' ' + $new) }
    if ($why -is [System.OperationCanceledException]) { throw $why }
    Stop-Bad ($why.Message + '   ' + (T 'The old year was not changed.' 'السنة القديمة لم تتغير.'))
}
Good ((T 'Done. The new year is ready' 'تم. السنة الجديدة جاهزة') + ':  ' + $new)
Info (T 'Open TreeSoft, choose the new year and check a few balances. Do not run TreeSoft''s own "transfer balances" on top of this.' 'افتح تري سوفت واختر السنة الجديدة وراجع بعض الأرصدة. لا تشغل "نقل الأرصدة" من تري سوفت فوق ذلك.')
#@EOF
