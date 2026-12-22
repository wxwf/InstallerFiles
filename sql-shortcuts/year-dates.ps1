#@ID: year-dates
#@API: 1
#@TITLE: Fix the dates of a year | تصحيح تواريخ سنة
#@NOTE: Corrects the dates of one year in the list of years (dbmstr.years): its first and last day and the 12 monthly periods the reports use (for example a 2026 year whose months still say 2022), and if you tick them the VAT periods of the year database. No document, balance or report file is touched. The old values are saved in a file first. | يصحح تواريخ سنة واحدة في قائمة السنوات (dbmstr.years): أول وآخر يوم والفترات الشهرية الاثنتي عشرة التي تستخدمها التقارير (مثل سنة 2026 أشهرها ما زالت 2022). وإن اخترت ذلك فترات الضريبة في قاعدة السنة. لا يتم المساس بأي مستند أو رصيد أو ملف تقرير. تُحفظ القيم القديمة في ملف أولاً.
#@BUTTON: Fix the dates | تصحيح التواريخ
#@FIELD: mst | list | Master database | القاعدة الرئيسية | | refresh
#@FIELD: yr | list | Company and year | الشركة والسنة | | refresh
#@FIELD: start | text | First day of the year  (yyyy-mm-dd or dd-mm-yyyy) | أول يوم في السنة  (yyyy-mm-dd أو dd-mm-yyyy) | |
#@FIELD: end | text | Last day of the year | آخر يوم في السنة | |
#@FIELD: cname | text | Year name  (empty = leave it as it is) | اسم السنة  (فارغ = يبقى كما هو) | |
#@GROUP: Also in the year database | وأيضاً في قاعدة السنة
#@FIELD: tax | check | Move the VAT periods into these dates  [taxperiods] - the tax reports choose from them | نقل فترات الضريبة إلى هذه التواريخ  [taxperiods] - تختار منها تقارير الضريبة | 1 |
#@FIELD: ycopy | check | Its old copy of the list of years, if it has this year  [years] | نسختها القديمة من قائمة السنوات إن كانت فيها هذه السنة  [years] | 1 |
#@END

# =============================================================================
#  WHAT CHANGES: one row of <master>.dbo.years (company + year):
#     calstart, calend     the first and the last day the year accepts
#     per01 .. per12       the first day of each of its 12 months
#     calname              only when a name is written
#     update_date          today
#  and, when ticked, in the year database: taxperiods (the VAT periods, moved
#  into the new dates) and its old copy of years (same values, only if it has
#  this year). Nothing else: not the documents, not the balances, not the reports.
#  Before the change the old row is written to
#     %ProgramData%\SQL Manager\year-dates\   as an UPDATE that puts it back,
#  and TreeSoft's own history trigger (trg_hist_years) logs it as well.
# =============================================================================
$ci = [System.Globalization.CultureInfo]::InvariantCulture
$perCols = @(1..12 | ForEach-Object { 'per' + $_.ToString('00') })

# the master databases: TreeSoft names them dbm..., they have a list of years.
# Only those are opened (a year database may have AUTO_CLOSE).
$masters = @()
foreach ($r in (SqlRows "SELECT name FROM sys.databases WHERE name LIKE N'dbm%' AND state_desc = N'ONLINE' ORDER BY CASE WHEN name = N'dbmstr' THEN 0 ELSE 1 END, name")) {
    $n = [string]$r.name
    try { if (SqlVal ('SELECT OBJECT_ID(N' + "'" + (Q $n).Replace("'", "''") + ".dbo.years')")) { $masters += $n } } catch { }
}
$mst = [string]$V['mst']
if ($masters -notcontains $mst) { if ($masters.Count -gt 0) { $mst = $masters[0] } else { $mst = '' } }

# the years of the master, shown as "company name - year"
$yrShow = @()
$yrKey = @{}
if ($mst) {
    $names = @{}
    try { if (SqlVal "SELECT OBJECT_ID(N'dbo.companys')" $mst) { foreach ($r in (SqlRows 'SELECT comp_id, comp_name FROM dbo.companys' $mst)) { $names[([string]$r.comp_id).Trim()] = ([string]$r.comp_name).Trim() } } } catch { }
    foreach ($r in (SqlRows 'SELECT comp_id, yrcode FROM dbo.years ORDER BY comp_id, yrcode DESC' $mst)) {
        $c = ([string]$r.comp_id).Trim(); $y = ([string]$r.yrcode).Trim()
        $s = [string]$names[$c]
        if (-not $s) { $s = (T 'Company' 'الشركة') + ' ' + $c } else { $s = $s + ' (' + $c + ')' }
        $s = $s + '  -  ' + $y
        $yrShow += $s
        $yrKey[$s] = $c + '|' + $y
    }
}
$sel = [string]$V['yr']
if (-not $yrKey.ContainsKey($sel)) {
    $sel = ''
    foreach ($s in $yrShow) { if ($WorkDb -eq ('db' + $yrKey[$s].Replace('|', 'y'))) { $sel = $s } }
    if ((-not $sel) -and ($yrShow.Count -gt 0)) { $sel = $yrShow[0] }
}
$comp = ''; $year = ''
if ($sel) { $p = $yrKey[$sel].Split('|'); $comp = $p[0]; $year = $p[1] }

function Get-Row { return @(SqlRows ('SELECT * FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $mst)[0] }
function D8([string]$s) {
    $o = [DateTime]::MinValue
    if ([DateTime]::TryParseExact($s.Trim(), 'yyyyMMdd', $ci, 'None', [ref]$o)) { return $o }
    return $null
}
function Show8($v) { $s = ([string]$v).Trim(); if ($s.Length -eq 8) { return $s.Insert(6, '-').Insert(4, '-') }; if ($s) { return $s }; return '-' }
# 2026-01-01, 2026/1/1, 20260101, 01-01-2026, 1/1/2026 (Arabic digits too)
function Read-Date([string]$s) {
    $s = $s.Trim()
    $d = '٠١٢٣٤٥٦٧٨٩'
    for ($i = 0; $i -lt 10; $i++) { $s = $s.Replace([string]$d[$i], [string]$i) }
    $y = 0; $m = 0; $dd = 0
    if ($s -match '^([0-9]{4})[-/.]?([0-9]{1,2})[-/.]?([0-9]{1,2})$') { $y = [int]$Matches[1]; $m = [int]$Matches[2]; $dd = [int]$Matches[3] }
    elseif ($s -match '^([0-9]{1,2})[-/.]([0-9]{1,2})[-/.]([0-9]{4})$') { $y = [int]$Matches[3]; $m = [int]$Matches[2]; $dd = [int]$Matches[1] }
    else { return $null }
    if (($m -lt 1) -or ($m -gt 12) -or ($dd -lt 1) -or ($dd -gt [DateTime]::DaysInMonth([Math]::Max(1, [Math]::Min($y, 9999)), $m)) -or ($y -lt 1990) -or ($y -gt 2100)) { return $null }
    return (New-Object DateTime($y, $m, $dd))
}
# the documents of the year database: their first and last date
function Doc-Range([string]$db) {
    $q = @()
    foreach ($d in @(@('sales_hdr', 'invmdate'), @('pu_hdr', 'invmdate'), @('acc_hdr', 'a_mdate'), @('sto_hdr', 'trmdate'), @('salofr_hdr', 'invmdate'))) {
        if (SqlVal ('SELECT COL_LENGTH(N''dbo.' + $d[0] + ''', N''' + $d[1] + ''')') $db) { $q += ('SELECT MIN(' + (Q $d[1]) + ') AS a, MAX(' + (Q $d[1]) + ') AS b, COUNT(*) AS n FROM dbo.' + (Q $d[0]) + ' WHERE ' + (Q $d[1]) + ' LIKE N''[12][0-9][0-9][0-9][01][0-9][0-3][0-9]''') }
    }
    if (SqlVal "SELECT COL_LENGTH(N'dbo.pos_hdr', N'date')" $db) { $q += 'SELECT CONVERT(char(8), MIN([date]), 112), CONVERT(char(8), MAX([date]), 112), COUNT(*) FROM dbo.pos_hdr WHERE [date] IS NOT NULL' }
    if ($q.Count -eq 0) { return $null }
    return @(SqlRows ('SELECT MIN(a) AS a, MAX(b) AS b, SUM(n) AS n FROM (' + ($q -join ' UNION ALL ') + ') x') $db)[0]
}
function Doc-Outside([string]$db, [string]$f, [string]$t) {
    $p = @()
    foreach ($d in @(@('sales_hdr', 'invmdate'), @('pu_hdr', 'invmdate'), @('acc_hdr', 'a_mdate'), @('sto_hdr', 'trmdate'), @('salofr_hdr', 'invmdate'))) {
        if (SqlVal ('SELECT COL_LENGTH(N''dbo.' + $d[0] + ''', N''' + $d[1] + ''')') $db) {
            $n = [long](SqlVal ('SELECT COUNT(*) FROM dbo.' + (Q $d[0]) + ' WHERE ' + (Q $d[1]) + ' LIKE N''[12][0-9][0-9][0-9][01][0-9][0-3][0-9]'' AND (' + (Q $d[1]) + ' < ' + (N $f) + ' OR ' + (Q $d[1]) + ' > ' + (N $t) + ')') $db)
            if ($n -gt 0) { $p += ($d[0] + ' ' + $n) }
        }
    }
    if (SqlVal "SELECT COL_LENGTH(N'dbo.pos_hdr', N'date')" $db) {
        $n = [long](SqlVal ('SELECT COUNT(*) FROM dbo.pos_hdr WHERE [date] < CONVERT(datetime, ' + (N $f) + ', 112) OR [date] >= DATEADD(day, 1, CONVERT(datetime, ' + (N $t) + ', 112))') $db)
        if ($n -gt 0) { $p += ('pos_hdr ' + $n) }
    }
    return $p
}
$ydb = 'db' + $comp + 'y' + $year
$hasYdb = $false
if ($comp) { $hasYdb = [bool](SqlVal ('SELECT DB_ID(' + (N $ydb) + ')')) }

# ----------------------------------------------------------------------- INIT
if ($Phase -eq 'Init') {
    Set-Choices 'mst' $masters
    if (-not $mst) { Warn (T 'No master database with a list of years (dbmstr) on this server.' 'لا توجد قاعدة رئيسية فيها قائمة السنوات (dbmstr) على هذا الخادم.'); return }
    Set-Field 'mst' $mst
    Set-Choices 'yr' $yrShow
    if (-not $sel) { Warn ((T 'The list of years is empty in' 'قائمة السنوات فارغة في') + ' ' + $mst); return }
    Set-Field 'yr' $sel
    $r = Get-Row
    $cs = D8 ([string]$r.calstart); $ce = D8 ([string]$r.calend); $yi = [int]$year
    Info ((T 'Now in' 'الآن في') + ' ' + $mst + '.dbo.years  (' + $comp + ' / ' + $year + '):')
    Info ('    ' + (T 'First day' 'أول يوم') + ' ' + (Show8 $r.calstart) + '    ' + (T 'Last day' 'آخر يوم') + ' ' + (Show8 $r.calend) + '    ' + (T 'Name' 'الاسم') + ' ' + ([string]$r.calname).Trim())
    Info ('    ' + (T 'Months' 'الأشهر') + ':  ' + (@($perCols | ForEach-Object { (Show8 $r[$_]) }) -join ', '))
    # what looks wrong
    $bad = @()
    if (-not $cs) { $bad += (T 'the first day is not a date' 'أول يوم ليس تاريخاً') }
    if (-not $ce) { $bad += (T 'the last day is not a date' 'آخر يوم ليس تاريخاً') }
    if ($cs -and $ce) {
        if ($ce -le $cs) { $bad += (T 'the last day is before the first day' 'آخر يوم قبل أول يوم') }
        elseif ($ce -ne $cs.AddYears(1).AddDays(-1)) { $bad += (T ('the year is ' + [int](($ce - $cs).TotalDays + 1) + ' days long, not one year') ('طول السنة ' + [int](($ce - $cs).TotalDays + 1) + ' يوماً وليس سنة واحدة')) }
        if (($cs.Year -ne $yi) -and ($ce.Year -ne $yi)) { $bad += (T ('its dates are not in ' + $year) ('تواريخها ليست في ' + $year)) }
    }
    $wrongM = @()
    for ($m = 0; $m -lt 12; $m++) {
        $pd = D8 ([string]$r[$perCols[$m]])
        if ($cs) { $want = $cs.AddMonths($m); if ((-not $pd) -or ($pd -ne $want)) { $wrongM += $perCols[$m] } }
    }
    if ($wrongM.Count -gt 0) { $bad += ((T 'months that do not follow the first day:' 'أشهر لا تتبع أول يوم:') + ' ' + ($wrongM -join ', ')) }
    if ($bad.Count -gt 0) { Warn ((T 'Looks wrong:' 'يبدو خطأ:') + ' ' + ($bad -join ';  ')) } else { Good (T 'The dates of this year look right.' 'تواريخ هذه السنة تبدو صحيحة.') }
    if ($hasYdb) {
        try {
            $dr = Doc-Range $ydb
            if ($dr -and ([long]$dr.n -gt 0)) { Info ((T 'Documents in' 'المستندات في') + ' ' + $ydb + ':  ' + (Show8 $dr.a) + '  ..  ' + (Show8 $dr.b) + '   (' + $dr.n + ')') }
            else { Info ((T 'No documents yet in' 'لا توجد مستندات بعد في') + ' ' + $ydb) }
        } catch { }
        try {
            if (SqlVal "SELECT CASE WHEN COL_LENGTH(N'dbo.taxperiods', N'prd_start') > 0 AND COL_LENGTH(N'dbo.taxperiods', N'prd_end') > 0 THEN 1 END" $ydb) {
                $tp = @(SqlRows 'SELECT prd_no, prd_start, prd_end FROM dbo.taxperiods ORDER BY prd_brno, prd_no' $ydb)
                if ($tp.Count -gt 0) { Info ((T ('VAT periods in ' + $ydb + ':') ('فترات الضريبة في ' + $ydb + ':')) + '  ' + (@($tp | ForEach-Object { [string]$_.prd_no + ' ' + (Show8 $_.prd_start) + '..' + (Show8 $_.prd_end) }) -join ',  ')) }
                else { Info (T ('No VAT periods in ' + $ydb) ('لا توجد فترات ضريبة في ' + $ydb)) }
            }
            if (SqlVal "SELECT OBJECT_ID(N'dbo.years', N'U')" $ydb) {
                $c2 = @(SqlRows ('SELECT calstart, calend, per01 FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $ydb)
                if ($c2.Count -eq 1) { Info ((T ('Old copy of the list of years in ' + $ydb + ':') ('نسخة قديمة من قائمة السنوات في ' + $ydb + ':')) + '  ' + (Show8 $c2[0].calstart) + ' .. ' + (Show8 $c2[0].calend) + ',  per01 ' + (Show8 $c2[0].per01)) }
            }
        } catch { }
    } else { Warn ((T 'There is no database for this year on this server:' 'لا توجد قاعدة لهذه السنة على هذا الخادم:') + ' ' + $ydb) }
    # suggested dates: they follow the chosen year until the user types others
    if ((-not $V['start']) -or ($V['_changed'] -eq 'yr') -or ($V['_changed'] -eq 'mst')) {
        if ($ce -and ($ce.Year -eq $yi)) { $e = $ce; $s = $ce.AddYears(-1).AddDays(1) }
        elseif ($cs -and ($cs.Year -eq $yi)) { $s = $cs; $e = $cs.AddYears(1).AddDays(-1) }
        else { $s = New-Object DateTime($yi, 1, 1); $e = New-Object DateTime($yi, 12, 31) }
        Set-Field 'start' $s.ToString('yyyy-MM-dd', $ci)
        Set-Field 'end' $e.ToString('yyyy-MM-dd', $ci)
        $nm = ([string]$r.calname).Trim()
        if ($nm) { $nm = [regex]::Replace($nm, '(?<![0-9])(19|20)[0-9]{2}(?![0-9])', $year) }
        Set-Field 'cname' $nm
    }
    return
}

# ---------------------------------------------------------------------- CHECK
if (-not $mst) { Stop-Bad (T 'Choose the master database.' 'اختر القاعدة الرئيسية.') }
if (-not $sel) { Stop-Bad (T 'Choose the company and year.' 'اختر الشركة والسنة.') }
$s = Read-Date ([string]$V['start'])
$e = Read-Date ([string]$V['end'])
if (-not $s) { Stop-Bad (T 'Write the first day like 2026-01-01 or 01-01-2026.' 'اكتب أول يوم مثل 2026-01-01 أو 01-01-2026.') }
if (-not $e) { Stop-Bad (T 'Write the last day like 2026-12-31 or 31-12-2026.' 'اكتب آخر يوم مثل 2026-12-31 أو 31-12-2026.') }
if ($e -le $s) { Stop-Bad (T 'The last day must be after the first day.' 'يجب أن يكون آخر يوم بعد أول يوم.') }
if ($e -gt $s.AddMonths(24)) { Stop-Bad (T 'A year cannot be longer than 2 years.' 'لا يمكن أن تكون السنة أطول من سنتين.') }
if ($e -lt $s.AddMonths(1)) { Stop-Bad (T 'A year cannot be shorter than 1 month.' 'لا يمكن أن تكون السنة أقصر من شهر.') }
$f8 = $s.ToString('yyyyMMdd', $ci); $t8 = $e.ToString('yyyyMMdd', $ci)
if ($e -ne $s.AddYears(1).AddDays(-1)) { Warn (T ('These dates are not exactly one year: ' + [int](($e - $s).TotalDays + 1) + ' days.') ('هذه التواريخ ليست سنة واحدة بالضبط: ' + [int](($e - $s).TotalDays + 1) + ' يوماً.')) }
if (($s.Year -ne [int]$year) -and ($e.Year -ne [int]$year)) { Warn (T ('Neither the first nor the last day is in ' + $year + '. Check that you chose the right year.') ('لا أول يوم ولا آخر يوم في ' + $year + '. تأكد أنك اخترت السنة الصحيحة.')) }
$yname = ([string]$V['cname']).Trim()
if ($yname.Length -gt 50) { Stop-Bad (T 'The year name can have 50 letters at most.' 'اسم السنة 50 حرفاً على الأكثر.') }
if ([string](SqlVal "SELECT CAST(DATABASEPROPERTYEX(DB_NAME(), 'Updateability') AS nvarchar(30))" $mst) -ne 'READ_WRITE') { Stop-Bad ($mst + ': READ ONLY') }

# another year of the same company with dates over these
$ov = @()
foreach ($r in (SqlRows ('SELECT yrcode, calstart, calend FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode <> ' + (N $year)) $mst)) {
    $a = D8 ([string]$r.calstart); $b = D8 ([string]$r.calend)
    if ($a -and $b -and ($a -le $e) -and ($b -ge $s)) { $ov += (([string]$r.yrcode).Trim() + ' (' + (Show8 $r.calstart) + ' .. ' + (Show8 $r.calend) + ')') }
}
if ($ov.Count -gt 0) { Warn ((T 'Another year of this company has dates inside these. Usually the years follow each other without overlapping:' 'سنة أخرى لهذه الشركة تواريخها داخل هذه. عادةً تتتابع السنوات بدون تداخل:') + ' ' + ($ov -join ', ')) }

# documents of the year database outside the new dates
if ($hasYdb) {
    $outside = @()
    try { $outside = @(Doc-Outside $ydb $f8 $t8) } catch { }
    if ($outside.Count -gt 0) { Warn ((T ('Documents in ' + $ydb + ' are dated outside these dates. They are not changed or deleted, but TreeSoft may not accept or show them:') ('مستندات في ' + $ydb + ' تاريخها خارج هذه التواريخ. لا تتغير ولا تحذف لكن قد لا يقبلها أو يظهرها تري سوفت:')) + ' ' + ($outside -join ', ')) }
}

# ------------------------------------------------- what changes, and where
# $jobs: one per database: the UPDATEs, the checks after them, and the UPDATEs
# that put the old values back (written to the safety file before anything)
$jobs = @()
$today = Get-Date -Format 'yyyyMMdd'
function Row-Job([string]$db, $row, [string]$what) {
    $chg = @()
    foreach ($k in @($new.Keys)) { if ($row.Table.Columns.Contains($k) -and (([string]$row[$k]).Trim() -ne [string]$new[$k])) { $chg += $k } }
    if ($chg.Count -eq 0) { return $null }
    $w = ' WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)
    $up = @(); $chk = @(); $set = @()
    foreach ($k in $chg) { $up += ((Q $k) + ' = ' + (N ([string]$new[$k]))); $chk += ('RTRIM(ISNULL(' + (Q $k) + ', '''')) = ' + (N ([string]$new[$k]))) }
    if ($row.Table.Columns.Contains('update_date')) { $up += ('[update_date] = ' + (N $today)); $chg += 'update_date' }
    foreach ($k in $chg) { if ($row[$k] -is [DBNull]) { $set += ((Q $k) + ' = NULL') } else { $set += ((Q $k) + ' = ' + (N ([string]$row[$k]))) } }
    $pl = @()
    foreach ($k in $chg) { if ($k -ne 'update_date') {
        if ($k -eq 'calname') { $o = ([string]$row[$k]).Trim(); $v = [string]$new[$k] } else { $o = Show8 $row[$k]; $v = Show8 $new[$k] }
        if (-not $o) { $o = '-' }
        $pl += ('    ' + $k + ':  ' + $o + '  ->  ' + $v) } }
    return @{ db = $db; what = $what; plan = $pl
        sql = @('UPDATE dbo.years SET ' + ($up -join ', ') + $w)
        chk = @('SELECT COUNT(*) FROM dbo.years' + $w + ' AND ' + ($chk -join ' AND '))
        undo = @('UPDATE dbo.years SET ' + ($set -join ', ') + $w + ';') }
}
$new = New-Object System.Collections.Specialized.OrderedDictionary
$new['calstart'] = $f8; $new['calend'] = $t8
for ($m = 0; $m -lt 12; $m++) { $new[$perCols[$m]] = $s.AddMonths($m).ToString('yyyyMMdd', $ci) }
if ($yname) { $new['calname'] = $yname }

# 1. the line of the master database - TreeSoft's list of years
$r = Get-Row
$j = Row-Job $mst $r ($mst + '.dbo.years')
if ($j) { $jobs += $j }

# 2. the old copy of the list of years inside the year database, if it has this year
$ydbYears = $false
if ($hasYdb) { $ydbYears = [bool](SqlVal "SELECT OBJECT_ID(N'dbo.years', N'U')" $ydb) }
if (($V['ycopy'] -eq '1') -and $ydbYears) {
    $yr2 = @(SqlRows ('SELECT * FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $ydb)
    if ($yr2.Count -eq 1) { $j = Row-Job $ydb $yr2[0] ($ydb + '.dbo.years'); if ($j) { $jobs += $j } }
}

# 3. the VAT periods of the year database (the tax reports choose from them):
#    moved into the new dates, same months and days; the last day of a month stays
#    the last day. Only when NONE of them is in the year yet.
function Map-Date([DateTime]$d) {
    $last = ($d.Day -eq [DateTime]::DaysInMonth($d.Year, $d.Month))
    foreach ($y in @($s.Year, ($s.Year + 1), ($s.Year + 2))) {
        $dd = $d.Day; $dim = [DateTime]::DaysInMonth($y, $d.Month)
        if ($last -or ($dd -gt $dim)) { $dd = $dim }
        $c = New-Object DateTime($y, $d.Month, $dd)
        if ($c -ge $s) { return $c }
    }
    return $null
}
$taxNote = ''
if (($V['tax'] -eq '1') -and $hasYdb -and (SqlVal "SELECT CASE WHEN COL_LENGTH(N'dbo.taxperiods', N'prd_start') > 0 AND COL_LENGTH(N'dbo.taxperiods', N'prd_end') > 0 AND COL_LENGTH(N'dbo.taxperiods', N'prd_no') > 0 AND COL_LENGTH(N'dbo.taxperiods', N'prd_brno') > 0 THEN 1 END" $ydb)) {
    $tp = @(SqlRows 'SELECT ISNULL(prd_brno, '''') AS b, prd_no AS n, prd_start AS a, prd_end AS z, prd_name AS nm FROM dbo.taxperiods ORDER BY prd_brno, prd_no' $ydb)
    $keys = @($tp | ForEach-Object { ([string]$_.b) + '|' + ([string]$_.n) } | Sort-Object -Unique)
    $inside = @($tp | Where-Object { $a = D8 ([string]$_.a); $z = D8 ([string]$_.z); $a -and $z -and ($a -ge $s) -and ($z -le $e) })
    if ($tp.Count -eq 0) { $taxNote = T ('There are no VAT periods in ' + $ydb + '.taxperiods - add them in TreeSoft.') ('لا توجد فترات ضريبة في ' + $ydb + '.taxperiods - أضفها من تري سوفت.') }
    elseif ($keys.Count -ne $tp.Count) { Warn (T 'The VAT periods (taxperiods) have the same number twice, so they are not moved. Correct them in TreeSoft.' 'فترات الضريبة (taxperiods) فيها رقم مكرر فلا يتم نقلها. صححها من تري سوفت.') }
    elseif ($inside.Count -gt 0) { $taxNote = T ('VAT periods already in this year (' + $inside.Count + ' of ' + $tp.Count + ') - taxperiods is left as it is.') ('فترات ضريبة موجودة في هذه السنة (' + $inside.Count + ' من ' + $tp.Count + ') - يبقى taxperiods كما هو.') }
    else {
        $sql = @(); $chk = @(); $undo = @(); $pl = @(); $bad = @()
        foreach ($p in $tp) {
            $a = D8 ([string]$p.a); $z = D8 ([string]$p.z)
            if ((-not $a) -or (-not $z) -or ($z -lt $a)) { $bad += [string]$p.n; continue }
            $na = Map-Date $a
            if (-not $na) { $bad += [string]$p.n; continue }
            $nz = $na.AddDays(($z - $a).TotalDays)
            $nzm = Map-Date $z
            if ($nzm -and ($nzm -ge $na) -and ([Math]::Abs(($nzm - $nz).TotalDays) -le 3)) { $nz = $nzm }
            if ($nz -gt $e) { $bad += [string]$p.n; continue }
            $w = ' WHERE ISNULL(prd_brno, '''') = ' + (N ([string]$p.b)) + ' AND prd_no = ' + [string][int]$p.n
            $a8 = $na.ToString('yyyyMMdd', $ci); $z8 = $nz.ToString('yyyyMMdd', $ci)
            $sql += ('UPDATE dbo.taxperiods SET prd_start = ' + (N $a8) + ', prd_end = ' + (N $z8) + $w)
            $chk += ('SELECT COUNT(*) FROM dbo.taxperiods' + $w + ' AND prd_start = ' + (N $a8) + ' AND prd_end = ' + (N $z8))
            $undo += ('UPDATE dbo.taxperiods SET prd_start = ' + (N ([string]$p.a)) + ', prd_end = ' + (N ([string]$p.z)) + $w + ';')
            $br = ''; if (([string]$p.b).Trim()) { $br = ([string]$p.b).Trim() + '/' }
            $pl += ('    ' + $br + [string]$p.n + ' ' + ([string]$p.nm).Trim() + ':  ' + (Show8 $p.a) + ' .. ' + (Show8 $p.z) + '  ->  ' + (Show8 $a8) + ' .. ' + (Show8 $z8))
        }
        if ($bad.Count -gt 0) { Warn ((T 'These VAT periods do not fit into the new dates and are not moved:' 'فترات الضريبة هذه لا تقع في التواريخ الجديدة ولا يتم نقلها:') + ' ' + ($bad -join ', ')) }
        if ($sql.Count -gt 0) { $jobs += @{ db = $ydb; what = ($ydb + '.dbo.taxperiods  (' + (T 'VAT periods' 'فترات الضريبة') + ')'); plan = $pl; sql = $sql; chk = $chk; undo = $undo } }
    }
}
if ($jobs.Count -eq 0) {
    if ($taxNote) { Info $taxNote }
    Stop-Bad (T 'Nothing to change: this year already has these dates.' 'لا يوجد ما يتغير: هذه السنة لها هذه التواريخ أصلاً.')
}

foreach ($j in $jobs) {
    Plan ((T 'Changes in' 'يتغير في') + '  ' + $j.what + ':')
    foreach ($x in $j.plan) { Plan $x }
}
if ($taxNote) { Plan $taxNote }
if ($hasYdb -and $ydbYears -and ($V['ycopy'] -ne '1')) { Plan (T ('Not changed: the copy of the list of years in ' + $ydb) ('لا يتغير: نسخة قائمة السنوات في ' + $ydb)) }
Plan (T 'Not touched: documents, balances and the report files.' 'لا يتم المساس بالمستندات والأرصدة وملفات التقارير.')
if ($Phase -ne 'Run') { return }

# ------------------------------------------------------------------------ RUN
# the old values first, as UPDATEs that put them back
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$dir = Join-Path $env:ProgramData 'SQL Manager\year-dates'
if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force) }
$bf = Join-Path $dir ($mst + '_' + $comp + '_' + $year + '_before_' + $stamp + '.sql')
# (brackets: in PowerShell the comma binds tighter than +)
$undo = @(('-- SQL Manager "Fix the dates of a year": the values BEFORE the change of ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')),
    '-- Run this whole file (SQL Manager query window or sqlcmd) to put them back.')
foreach ($j in $jobs) { $undo += ''; $undo += ('USE ' + (Q $j.db) + ';'); $undo += $j.undo }
[System.IO.File]::WriteAllLines($bf, [string[]]$undo, (New-Object System.Text.UTF8Encoding($true)))
if (-not (Test-Path -LiteralPath $bf)) { Stop-Bad 'safety file' }
Step (T 'Old values saved' 'حُفظت القيم القديمة')
Info ('    ' + $bf)

$done = @()
foreach ($j in $jobs) {
    Step ((T 'Changing' 'تغيير') + '  ' + $j.what)
    # one transaction per database: every line changed and checked, or none
    $q = 'SET XACT_ABORT ON; BEGIN TRANSACTION;'
    for ($i = 0; $i -lt $j.sql.Count; $i++) {
        $q += ' ' + $j.sql[$i] + '; IF @@ROWCOUNT <> 1 BEGIN ROLLBACK TRANSACTION; RAISERROR(''not exactly one line'', 16, 1); RETURN; END;'
        $q += ' IF (' + $j.chk[$i] + ') <> 1 BEGIN ROLLBACK TRANSACTION; RAISERROR(''the new values did not stay as written (letters of the name?)'', 16, 1); RETURN; END;'
    }
    $q += ' COMMIT TRANSACTION;'
    try { [void](Sql $q $j.db) }
    catch {
        $m = $_.Exception.GetBaseException().Message
        if ($done.Count -gt 0) { Stop-Bad ($m + '   ' + (T ('Already changed: ' + ($done -join ', ') + '. The file above puts them back.') ('تم تغيير: ' + ($done -join ', ') + '. الملف أعلاه يعيدها.'))) }
        Stop-Bad ($m + '   ' + (T 'Nothing was changed.' 'لم يتغير شيء.'))
    }
    $done += $j.what
    foreach ($x in $j.plan) { Info $x }
}
Good (T 'Done. Close TreeSoft and open it again so it reads the new dates.' 'تم. أغلق تري سوفت وافتحه من جديد ليقرأ التواريخ الجديدة.')
#@EOF
