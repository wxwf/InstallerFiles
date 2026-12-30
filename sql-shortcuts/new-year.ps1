#@ID: new-year
#@API: 1
#@TITLE: Open a new year | فتح سنة جديدة
#@NOTE: Backs up the chosen year, restores the backup as a NEW database for the new year, then empties the invoices and movements you tick below - only in the new one. Items, customers, suppliers and accounts stay. The old year is never changed. | يأخذ نسخة احتياطية من السنة المختارة ويستعيدها كقاعدة جديدة للسنة الجديدة، ثم يحذف الفواتير والحركات المحددة أدناه من القاعدة الجديدة فقط. تبقى الأصناف والعملاء والموردون والحسابات. السنة القديمة لا تتغير أبداً.
#@BUTTON: Open the new year | فتح السنة الجديدة
#@FIELD: src | list | Company and year to copy from | الشركة والسنة المنسوخ منها | | refresh
#@FIELD: year | text | New year | السنة الجديدة | |
#@FIELD: bak | folder | Backup folder (on the server) | مجلد النسخة الاحتياطية (على الخادم) | |
#@FIELD: bal | choice | Accounts, customers, suppliers | أرصدة الحسابات والعملاء والموردين | zero | | zero=Start from zero~البدء من الصفر ; carry=Closing balance becomes the opening balance~الرصيد الختامي يصبح افتتاحياً ; asis=Leave as they are~تركها كما هي
#@FIELD: stock | choice | Stock quantities | كميات المخزون | zero | | zero=Start from zero~البدء من الصفر ; carry=Quantity on hand becomes the opening quantity~الكمية الحالية تصبح افتتاحية ; asis=Leave as they are~تركها كما هي
#@FIELD: serial | choice | Document numbers | أرقام المستندات | asis | | asis=Leave as they are (each branch keeps its numbers)~تركها كما هي (كل فرع يحتفظ بأرقامه) ; restart=Start again from 1~تبدأ من 1 ; continue=Continue after the old year~تكمل بعد السنة القديمة
#@FIELD: fixnum | text | Fixed first numbers (optional)  e.g. 05=1001, 02/04=50001 | أرقام بداية ثابتة (اختياري)  مثل 05=1001 و 02/04=50001 | |
#@FIELD: links | choice | Server and server links (year in db) | السيرفر وروابط السيرفرات (السنة في db) | year | | year=Change only the year to the new year~تغيير السنة فقط إلى السنة الجديدة ; asis=Leave as they are~تركها كما هي
#@GROUP: Delete these from the NEW year (the old year keeps everything) | يُحذف من السنة الجديدة (وتبقى كاملة في القديمة)
#@FIELD: d_sales | check | Sales invoices and returns  [sales_hdr, sales_dtl, d_sales_hdr, d_sales_dtl] | فواتير ومرتجعات المبيعات | 1 |
#@FIELD: d_purch | check | Purchase invoices and returns  [pu_hdr, pu_dtl, d_pu_hdr, d_pu_dtl] | فواتير ومرتجعات المشتريات | 1 |
#@FIELD: d_pos | check | Point of sale invoices and returns  [pos_hdr, pos_dtl, pos_hdr_r, pos_tafseel, pos_tamin_sdad, d_pos_hdr, d_pos_dtl, r_pos_hdr, r_pos_dtl] | فواتير ومرتجعات نقاط البيع | 1 |
#@FIELD: d_sto | check | Stock movements, transfers and counts  [sto_hdr, sto_dtl, recv_hdr, recv_dtl] | حركات المخزون والتحويل والجرد | 1 |
#@FIELD: d_acc | check | Vouchers and journal entries  [acc_hdr, acc_dtl, d_acc_hdr, d_acc_dtl, cost_dtl] | السندات والقيود | 1 |
#@FIELD: d_offer | check | Quotations  [salofr_hdr, salofr_dtl] | عروض الأسعار | 1 |
#@FIELD: d_ttk | check | Item orders (tickets)  [ttk_hdr, ttk_dtl] | طلبات الأصناف | 1 |
#@FIELD: d_shift | check | Cashier shifts  [pos_shifts] | ورديات الكاشير | 1 |
#@FIELD: d_misc | check | Notifications and temporary report rows  [notify, tbl_rpt] | التنبيهات وبيانات التقارير المؤقتة | 1 |
#@FIELD: d_hist | check | Change history log  [hist_log, hist_sess] | سجل التعديلات | 1 |
#@FIELD: d_esend | check | E-invoice send log (ZATCA)  [pos_esend] - the e-invoice chain (pos_hash) stays | سجل إرسال الفواتير الإلكترونية (هيئة الزكاة) - وتبقى سلسلة الفواتير (pos_hash) | 1 |
#@FIELD: d_cust | check | CUSTOMERS too (names, ID and tax numbers)  [customers] | العملاء أيضاً (الأسماء والهويات والأرقام الضريبية) | 0 |
#@FIELD: d_supp | check | SUPPLIERS too (names and tax numbers)  [suppliers] | الموردون أيضاً (الأسماء والأرقام الضريبية) | 0 |
#@FIELD: d_items | check | ITEMS too (names, barcodes, prices and stock)  [items] | الأصناف أيضاً (الأسماء والباركود والأسعار والمخزون) | 0 |
#@END

# =============================================================================
#  WHAT IS DELETED - one line per tick, the detail tables before their headers.
#  A table that an older TreeSoft version does not have is simply skipped.
#  To add something: a #@FIELD line above and a line here.
#  pos_hash (the chain of the electronic invoices: counter and last hash) is
#  never touched. pos_esend (the log of what was sent to ZATCA) is emptied by
#  default, as TreeSoft's own formate_db does. The NAMES IN BRACKETS in the #@FIELD lines are only
#  shown: what is deleted is this list - keep the two the same.
#  A table in dbmstr.tbl_to_copy (TreeSoft's own list of what a new year keeps)
#  is never emptied, except customers / suppliers / items by their own boxes.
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
    d_misc  = 'notify,tbl_rpt'
    d_hist  = 'hist_log,hist_sess'
    d_esend = 'pos_esend'
    d_cust  = 'customers'
    d_supp  = 'suppliers'
    d_items = 'items'
}

# every year database: db + company (2 digits) + y + year (4 digits)
$years = @(SqlRows "SELECT name FROM sys.databases WHERE name LIKE N'db[0-9][0-9]y[0-9][0-9][0-9][0-9]' ORDER BY RIGHT(name, 4) DESC, name" | ForEach-Object { [string]$_.name })

# TREESOFT'S DATABASES CLOSE THEMSELVES when nobody is connected (AUTO_CLOSE). The one
# connection of the runner goes from database to database, so each step started the
# year again and closed it again: slow on a big year, and every start is a small risk.
# An idle connection keeps a database open until this program ends.
$keepers = New-Object System.Collections.ArrayList
function Keep-Open([string]$db) {
    try {
        $b = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
        $b['Data Source'] = $env:TSC_SERVER
        $b['Initial Catalog'] = $db
        $b['Pooling'] = $false
        $b['Connect Timeout'] = 20
        $b['Application Name'] = 'SQL Manager shortcut'
        if ($env:TSC_WIN -eq '1') { $b['Integrated Security'] = $true } else { $b['User ID'] = $env:TSC_USER; $b['Password'] = [string]$env:TSC_PWD }
        $kc = New-Object System.Data.SqlClient.SqlConnection($b.ConnectionString)
        $kc.Open()
        [void]$keepers.Add($kc)
    } catch { }
}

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

# THE YEARS ARE SHOWN WITH THE COMPANY NAME (companys of their master database):
# "2026  -  01  -  company name". The year and the number come first, so a long
# name never hides them. The name is used only when that master really lists this
# company and year (a server can hold two TreeSofts), else the database name.
# $yrShow = the lines of the list, $yrDb[line] = its database,
# $yrName[database] = the company for the plan and the report.
$yrShow = @(); $yrDb = @{}; $yrName = @{}; $mstNames = @{}; $mstYears = @{}
foreach ($d in $years) {
    $m = ''
    try { $m = Get-Master $d } catch { }
    if (-not $mstNames.ContainsKey($m)) {
        $mstNames[$m] = @{}; $mstYears[$m] = @{}
        try { if ($m -and (SqlVal "SELECT OBJECT_ID(N'dbo.companys')" $m)) {
            foreach ($r in (SqlRows 'SELECT comp_id, comp_name FROM dbo.companys' $m)) { $mstNames[$m][([string]$r.comp_id).Trim()] = (([string]$r.comp_name) -replace '\s+', ' ').Trim() }
            foreach ($r in (SqlRows 'SELECT comp_id, yrcode FROM dbo.years' $m)) { $mstYears[$m][([string]$r.comp_id).Trim() + '|' + ([string]$r.yrcode).Trim()] = 1 }
        } } catch { }
    }
    $c = $d.Substring(2, 2); $y = $d.Substring(5)
    $s = ''
    if ($mstYears[$m].ContainsKey($c + '|' + $y)) { $s = [string]$mstNames[$m][$c] }
    # (the invisible left-to-right mark keeps numbers after an Arabic name in order)
    if ($s) { $yrName[$d] = $s + [string][char]0x200E + ' (' + $c + ')' } else { $s = $d; $yrName[$d] = $c }
    $s = $y + '  -  ' + $c + '  -  ' + $s
    $yrShow += $s
    $yrDb[$s] = $d
}
# the chosen line -> its database
$pick = [string]$V['src']
if ($yrDb.ContainsKey($pick)) { $pick = [string]$yrDb[$pick] }

# =============================================================================
#  DOCUMENT NUMBERS: branchs.jv_NN is the LAST number used for document type NN
#  (its name is in trtypes.tr_no) in that branch - the next one is jv_NN + 1.
#  "Fixed first numbers" sets it for the types written, e.g.
#     05=1001          credit sales of every branch start at 1001
#     02/04=50001      cash sales of branch 02 start at 50001
#     *=1              every type of every branch starts at 1
#  Later entries win over earlier ones.
# =============================================================================
function Get-JvTypes([string]$db) {
    return @(SqlRows "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.branchs') AND name LIKE N'jv[_][0-9][0-9]' ORDER BY name" $db | ForEach-Object { ([string]$_.name).Substring(3) })
}
function Get-TypeNames([string]$db) {
    $h = @{}
    try { foreach ($r in (SqlRows 'SELECT tr_no, tr_ename, tr_abriv FROM dbo.trtypes' $db)) { $h[([string]$r.tr_no).Trim()] = (([string]$r.tr_ename).Trim() + ' ' + ([string]$r.tr_abriv).Trim()).Trim() } } catch { }
    return $h
}
function Show-Numbers([string]$db) {
    $ty = Get-JvTypes $db
    if ($ty.Count -eq 0) { return }
    $nm = Get-TypeNames $db
    Info (T 'Last document number of each branch (branchs) - the next one is +1:' 'آخر رقم مستند في كل فرع (branchs) - التالي يزيد 1:')
    foreach ($b in (SqlRows ('SELECT br_no, ISNULL(br_name, N'''') AS br_name, ' + (($ty | ForEach-Object { 'ISNULL(' + (Q ('jv_' + $_)) + ', 0) AS ' + (Q ('jv_' + $_)) }) -join ', ') + ' FROM dbo.branchs ORDER BY br_no') $db)) {
        $p = @()
        foreach ($t in $ty) { $v = [long]$b[('jv_' + $t)]; if ($v -ne 0) { $p += ($t + ' ' + $nm[$t] + ' = ' + $v) } }
        if ($p.Count -eq 0) { $p = @(T 'all 0 (start from 1)' 'كلها 0 (تبدأ من 1)') }
        Info ('    ' + ([string]$b.br_no).Trim() + ' ' + ([string]$b.br_name).Trim() + ':  ' + ($p -join ',  '))
    }
    $c = @(); $line = @()
    foreach ($t in $ty) { $line += ($t + ' ' + $nm[$t]).Trim(); if ($line.Count -eq 8) { $c += ($line -join ',  '); $line = @() } }
    if ($line.Count -gt 0) { $c += ($line -join ',  ') }
    Info (T 'Type codes for "Fixed first numbers":' 'أكواد الأنواع لـ "أرقام بداية ثابتة":')
    foreach ($x in $c) { Info ('    ' + $x) }
}
# the fixed numbers for the screen: one line per branch and number
function Fix-Lines($fix, [hashtable]$nm, [hashtable]$bn) {
    $g = New-Object System.Collections.Specialized.OrderedDictionary
    foreach ($k in @($fix.Keys)) {
        $bt = $k.Split('|'); $gk = $bt[0] + '|' + $fix[$k]
        if (-not $g.Contains($gk)) { $g.Add($gk, (New-Object System.Collections.ArrayList)) }
        [void]$g[$gk].Add($bt[1])
    }
    $out = @()
    foreach ($gk in @($g.Keys)) {
        $bv = $gk.Split('|'); $ts = @($g[$gk])
        if ($ts.Count -le 3) { $te = @($ts | ForEach-Object { ($_ + ' ' + $nm[$_]).Trim() }) -join ',  '; $ta = $te } else { $te = 'types ' + ($ts -join ', '); $ta = 'الأنواع ' + ($ts -join ', ') }
        $w = $bv[0] + ' ' + $bn[$bv[0]] + ':  '
        $out += (T ('Branch ' + $w + $te + '  ->  first number ' + $bv[1]) ('فرع ' + $w + $ta + '  ->  أول رقم ' + $bv[1]))
    }
    return $out
}
# =============================================================================
#  THE DATES OF THE NEW YEAR (Dec 2026, owner: "include the dates fixed too").
#  Besides its line in <master>.dbo.years (calstart / calend / per01..per12):
#   * taxperiods (the VAT periods the tax reports choose from) of the NEW
#     database are moved into the new year's dates - same months and days, the
#     last day of a month stays the last day; only when none is in it yet;
#   * the year database's own old copy of dbo.years gets the new year's line too.
#  Dates that belong to the data itself stay as they are (offers, price
#  promotions, item expiry, the e-invoice start date).
# =============================================================================
function Map-TaxDate([DateTime]$d, [DateTime]$s) {
    $last = ($d.Day -eq [DateTime]::DaysInMonth($d.Year, $d.Month))
    foreach ($y in @($s.Year, ($s.Year + 1), ($s.Year + 2))) {
        $dd = $d.Day; $dim = [DateTime]::DaysInMonth($y, $d.Month)
        if ($last -or ($dd -gt $dim)) { $dd = $dim }
        $c = New-Object DateTime($y, $d.Month, $dd)
        if ($c -ge $s) { return $c }
    }
    return $null
}
function D8([string]$t) {
    $o = [DateTime]::MinValue
    if ([DateTime]::TryParseExact($t.Trim(), 'yyyyMMdd', [System.Globalization.CultureInfo]::InvariantCulture, 'None', [ref]$o)) { return $o }
    return $null
}
# the VAT periods of $db moved into $s..$e: @{ Moves = list of @{ b; n; a; z; nm }; Note = '' }
function Get-TaxMoves([string]$db, [DateTime]$s, [DateTime]$e) {
    $res = @{ Moves = @(); Note = '' }
    if (-not (SqlVal "SELECT CASE WHEN COL_LENGTH(N'dbo.taxperiods', N'prd_start') > 0 AND COL_LENGTH(N'dbo.taxperiods', N'prd_end') > 0 AND COL_LENGTH(N'dbo.taxperiods', N'prd_no') > 0 AND COL_LENGTH(N'dbo.taxperiods', N'prd_brno') > 0 THEN 1 END" $db)) { return $res }
    $tp = @(SqlRows 'SELECT ISNULL(prd_brno, '''') AS b, prd_no AS n, prd_start AS a, prd_end AS z, prd_name AS nm FROM dbo.taxperiods ORDER BY prd_brno, prd_no' $db)
    if ($tp.Count -eq 0) { $res.Note = T 'There are no VAT periods (taxperiods) - add them in TreeSoft.' 'لا توجد فترات ضريبة (taxperiods) - أضفها من تري سوفت.'; return $res }
    $keys = @($tp | ForEach-Object { ([string]$_.b) + '|' + ([string]$_.n) } | Sort-Object -Unique)
    if ($keys.Count -ne $tp.Count) { $res.Note = T 'The VAT periods (taxperiods) have the same number twice - not moved, correct them in TreeSoft.' 'فترات الضريبة فيها رقم مكرر - لم تُنقل، صححها من تري سوفت.'; return $res }
    $inside = @($tp | Where-Object { $a = D8 ([string]$_.a); $z = D8 ([string]$_.z); $a -and $z -and ($a -ge $s) -and ($z -le $e) })
    if ($inside.Count -gt 0) { $res.Note = T ('VAT periods already in the new year (' + $inside.Count + ' of ' + $tp.Count + ') - taxperiods is left as it is.') ('فترات ضريبة موجودة في السنة الجديدة - يبقى taxperiods كما هو.'); return $res }
    $bad = @(); $older = @()
    # a database used for two years has the periods of both: only the last twelve
    # months of each branch move, or the first quarter would be there twice
    $mxz = @{}
    foreach ($p in $tp) { $z = D8 ([string]$p.z); $b = [string]$p.b; if ($z -and ((-not $mxz.ContainsKey($b)) -or ($z -gt $mxz[$b]))) { $mxz[$b] = $z } }
    foreach ($p in $tp) {
        $a = D8 ([string]$p.a); $z = D8 ([string]$p.z)
        if ((-not $a) -or (-not $z) -or ($z -lt $a)) { $bad += [string]$p.n; continue }
        if ($a -lt $mxz[[string]$p.b].AddDays(1).AddYears(-1)) { $older += [string]$p.n; continue }
        $na = Map-TaxDate $a $s
        if (-not $na) { $bad += [string]$p.n; continue }
        $nz = $na.AddDays(($z - $a).TotalDays)
        $nzm = Map-TaxDate $z $s
        if ($nzm -and ($nzm -ge $na) -and ([Math]::Abs(($nzm - $nz).TotalDays) -le 3)) { $nz = $nzm }
        if ($nz -gt $e) { $bad += [string]$p.n; continue }
        $res.Moves += @{ b = [string]$p.b; n = [int]$p.n; a = ([string]$p.a).Trim(); z = ([string]$p.z).Trim(); na = $na.ToString('yyyyMMdd'); nz = $nz.ToString('yyyyMMdd'); nm = ([string]$p.nm).Trim() }
    }
    if ($bad.Count -gt 0) { $res.Note = (T 'These VAT periods do not fit into the new year and stay as they are:' 'فترات ضريبة لا تقع في السنة الجديدة وتبقى كما هي:') + ' ' + ($bad -join ', ') }
    if ($older.Count -gt 0) { if ($res.Note) { $res.Note += '   ' }; $res.Note += (T 'Older VAT periods stay as they are:' 'فترات ضريبة أقدم تبقى كما هي:') + ' ' + ($older -join ', ') }
    return $res
}
# =============================================================================
#  SERVER AND SERVER LINKS (Dec 2026, owner): the tables server and server_links
#  name the database of another server in their column db (db01y2026). In the NEW
#  database only the four digits of the YEAR become the new year; the company
#  number, the server, the login and every other column stay as they are.
#  A db that is not written like a year (db + number + y + 4 digits) is left.
#  The passwords in these tables are never read or shown.
# =============================================================================
$lnkIs = '(' + (@(@('[0-9]', '[0-9][0-9]', '[0-9][0-9][0-9]') | ForEach-Object { "LTRIM(RTRIM(db)) COLLATE Latin1_General_BIN LIKE N'[dD][bB]" + $_ + "[yY][0-9][0-9][0-9][0-9]'" }) -join ' OR ') + ')'
# (STUFF gives NULL, never an error, for a text that is too short)
function Link-New([string]$y) { return 'STUFF(LTRIM(RTRIM(db)), LEN(LTRIM(RTRIM(db))) - 3, 4, ' + (N $y) + ')' }
# one entry per row: @{ t = table; id; s = server; o = db now; n = db then ('' = not a year) }
function Get-Links([string]$db, [string]$y) {
    $l = @()
    foreach ($t in @('server', 'server_links')) {
        if (-not (SqlVal ("SELECT CASE WHEN OBJECT_ID(N'dbo." + $t + "', N'U') IS NOT NULL THEN COL_LENGTH(N'dbo." + $t + "', N'db') END") $db)) { continue }
        $id = "N''"; $sv = "N''"
        if ($t -eq 'server') { if (SqlVal "SELECT COL_LENGTH(N'dbo.server', N'server')" $db) { $sv = '[server]' } }
        else {
            if (SqlVal "SELECT COL_LENGTH(N'dbo.server_links', N'server_id')" $db) { $id = '[server_id]' }
            if (SqlVal "SELECT COL_LENGTH(N'dbo.server_links', N'server_name')" $db) { $sv = '[server_name]' }
        }
        foreach ($r in @(SqlRows ('SELECT ' + $id + ' AS i, ' + $sv + " AS s, ISNULL(db, N'') AS o, CASE WHEN " + $lnkIs + ' THEN ' + (Link-New $y) + " ELSE N'' END AS n FROM dbo." + $t + ' ORDER BY 1, 2, 3') $db)) {
            $l += @{ t = $t; id = ([string]$r.i).Trim(); s = ([string]$r.s).Trim(); o = ([string]$r.o).Trim(); n = ([string]$r.n).Trim() }
        }
    }
    return $l
}
# everything in db before the four digits of the year (db + company number + y), of
# every row: it must be the same before and after, or nothing is saved
function Link-Heads($l) { return (@($l | ForEach-Object { $h = $_.o; if ($_.n) { $h = $h.Substring(0, $h.Length - 4) }; $_.t + '|' + $_.id + '|' + $_.s + '|' + $h } | Sort-Object -CaseSensitive) -join "`n") }
function Link-Name($x) { return '    ' + $x.t + '   ' + ($x.id + ' ' + $x.s).Trim() + [string][char]0x200E + ':  ' }
function Show8([string]$t) { $t = $t.Trim(); if ($t.Length -eq 8) { return $t.Insert(6, '-').Insert(4, '-') }; return $t }
# "05=1001, 02/04=50001" -> one entry per branch and type: key 'branch|type' = first number
function Read-Fix([string]$s, [string]$db) {
    $out = New-Object System.Collections.Specialized.OrderedDictionary
    $s = $s.Trim()
    if (-not $s) { return $out }
    # Arabic-Indic digits and the Arabic comma are accepted too
    $d = '٠١٢٣٤٥٦٧٨٩'
    for ($i = 0; $i -lt 10; $i++) { $s = $s.Replace([string]$d[$i], [string]$i) }
    $s = $s -replace '\s*([=/])\s*', '$1'
    $ty = Get-JvTypes $db
    $brs = @(SqlRows 'SELECT br_no FROM dbo.branchs ORDER BY br_no' $db | ForEach-Object { ([string]$_.br_no).Trim() })
    if ($ty.Count -eq 0) { Stop-Bad (T 'This TreeSoft version has no document numbers in branchs, so "Fixed first numbers" cannot be used.' 'هذه النسخة من تري سوفت لا تحفظ أرقام المستندات في branchs، فلا يمكن استخدام "أرقام بداية ثابتة".') }
    foreach ($p in @($s -split '[,;\s\u060C]+' | Where-Object { $_ })) {
        if ($p -notmatch '^(?:([0-9]{1,2})/)?([0-9]{1,2}|\*)=([0-9]{1,10})$') { Stop-Bad ((T 'Fixed first numbers: write them like 05=1001 or 02/04=50001 (branch/type=number). Not understood:' 'أرقام بداية ثابتة: اكتبها مثل 05=1001 أو 02/04=50001 (فرع/نوع=رقم). غير مفهوم:') + ' ' + $p) }
        $bb = $Matches[1]; $tt = $Matches[2]; $n = [long]$Matches[3]
        if (($n -lt 1) -or ($n -gt 2147483647)) { Stop-Bad ((T 'Fixed first numbers: the number must be from 1 to 2147483647:' 'أرقام بداية ثابتة: يجب أن يكون الرقم من 1 إلى 2147483647:') + ' ' + $p) }
        if ($bb) { $bb = $bb.PadLeft(2, '0'); if ($brs -notcontains $bb) { Stop-Bad ((T 'Fixed first numbers: there is no such branch:' 'أرقام بداية ثابتة: لا يوجد فرع بهذا الرقم:') + ' ' + $bb + '   (' + ($brs -join ', ') + ')') }; $bl = @($bb) } else { $bl = $brs }
        if ($tt -eq '*') { $tl = $ty } else { $tt = $tt.PadLeft(2, '0'); if ($ty -notcontains $tt) { Stop-Bad ((T 'Fixed first numbers: branchs has no number for this document type:' 'أرقام بداية ثابتة: لا يوجد رقم لهذا النوع في branchs:') + ' ' + $tt) }; $tl = @($tt) }
        foreach ($b in $bl) { foreach ($t in $tl) { $k = $b + '|' + $t; if ($out.Contains($k)) { $out.Remove($k) }; $out.Add($k, $n) } }
    }
    return $out
}

if ($Phase -eq 'Init') {
    Set-Choices 'src' $yrShow
    if ($years.Count -eq 0) {
        Warn (T 'There is no TreeSoft year on this server (a name like db01y2026).' 'لا توجد سنة تري سوفت على هذا الخادم (اسم مثل db01y2026).')
        return
    }
    $cur = $pick
    if ($years -notcontains $cur) { if ($years -contains $WorkDb) { $cur = $WorkDb } else { $cur = $years[0] } }
    foreach ($s in $yrShow) { if ($yrDb[$s] -eq $cur) { Set-Field 'src' $s } }
    if ((-not $V['year']) -or ($V['_changed'] -eq 'src')) { Set-Field 'year' ([string]([int]$cur.Substring(5) + 1)) }
    if (-not $V['bak']) {
        $b = ''
        try { $b = [string](SqlVal "DECLARE @p nvarchar(512); EXEC master.dbo.xp_instance_regread N'HKEY_LOCAL_MACHINE', N'Software\Microsoft\MSSQLServer\MSSQLServer', N'BackupDirectory', @p OUTPUT; SELECT @p") } catch { }
        Set-Field 'bak' $b
    }
    Info ('Company:  ' + $yrName[$cur] + '   ' + $cur + '  |  الشركة')
    try { Show-Numbers $cur } catch { }
    return
}

# ---------------------------------------------------------------------- CHECK
$src = $pick
$year = ([string]$V['year']).Trim()
$bak = ([string]$V['bak']).Trim().TrimEnd('\')
if ($years -notcontains $src) { Stop-Bad (T 'Choose the year to copy from.' 'اختر السنة المنسوخ منها.') }
if ($year -notmatch '^20[0-9][0-9]$') { Stop-Bad (T 'Write the new year with 4 digits, for example 2027.' 'اكتب السنة الجديدة بأربعة أرقام، مثل 2027.') }
$comp = $src.Substring(2, 2)
$oldYear = $src.Substring(5)
if ([int]$year -le [int]$oldYear) { Stop-Bad (T 'The new year must be after the year it is copied from.' 'يجب أن تكون السنة الجديدة بعد السنة المنسوخ منها.') }
$new = 'db' + $comp + 'y' + $year
if (SqlVal ('SELECT DB_ID(' + (N $new) + ')')) { Stop-Bad ((T 'This year already exists and is never overwritten:' 'هذه السنة موجودة ولا تتم الكتابة فوقها أبداً:') + ' ' + $new) }
$like = @(SqlRows ('SELECT name FROM sys.databases WHERE name LIKE ' + (N ($new + '[_]%')) + ' ORDER BY name') | ForEach-Object { [string]$_.name })
if ($like.Count -gt 0) { Warn ((T 'Other databases carry this year in their name (an earlier try?). They are not touched:' 'قواعد أخرى تحمل هذه السنة في اسمها (محاولة سابقة؟). لن يتم المساس بها:') + ' ' + ($like -join ', ')) }
$newer = @($years | Where-Object { ($_.Substring(2, 2) -eq $comp) -and ([int]$_.Substring(5) -gt [int]$src.Substring(5)) })
if ($newer.Count -gt 0) { Warn ((T 'This company has a newer year than the one you copy from. Usually the newest year is copied:' 'لهذه الشركة سنة أحدث من المنسوخ منها. عادةً تُنسخ أحدث سنة:') + ' ' + ($newer -join ', ')) }
if ([int]$year -gt [int]$src.Substring(5) + 1) { Warn ((T 'The new year is not the year right after' 'السنة الجديدة ليست السنة التالية مباشرة لـ') + ' ' + $src.Substring(5)) }
$st = [string](SqlVal ('SELECT state_desc FROM sys.databases WHERE name = ' + (N $src)))
if ($st -ne 'ONLINE') { Stop-Bad ((T 'This database is not ONLINE, repair it first with "Fix SQL problems":' 'هذه القاعدة ليست ONLINE، أصلحها أولاً من "إصلاح مشاكل SQL":') + ' ' + $src + ' (' + $st + ')') }
Keep-Open $src
if (-not (SqlVal "SELECT OBJECT_ID(N'dbo.accounts')" $src)) { Stop-Bad ((T 'This does not look like a TreeSoft year:' 'لا تبدو هذه قاعدة سنة لتري سوفت:') + ' ' + $src) }
$mst = Get-Master $src
if ($mst) { Keep-Open $mst }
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
    $needData = [long]($bytes * 1.2) + 200MB
    if ($dv.AvailableFreeSpace -lt $needData) { Stop-Bad ((T 'Not enough free space on' 'المساحة الحرة لا تكفي على') + ' ' + $dv.Name) }
    # the backup is about as big as the used part of the database
    $used = [long](SqlVal "SELECT ISNULL(SUM(CAST(FILEPROPERTY(name, 'SpaceUsed') AS bigint)), 0) * 8192 FROM sys.database_files WHERE type = 0" $src)
    $bv = New-Object System.IO.DriveInfo([System.IO.Path]::GetPathRoot($bak))
    $needBak = $used + 100MB
    if ($bv.Name -eq $dv.Name) { $needBak += $needData }
    if ($bv.IsReady -and ($bv.AvailableFreeSpace -lt $needBak)) { Stop-Bad ((T 'Not enough free space for the backup on' 'المساحة الحرة لا تكفي للنسخة الاحتياطية على') + ' ' + $bv.Name + '  ' + [string][int]($needBak / 1MB) + ' MB / ' + [string][int]($bv.AvailableFreeSpace / 1MB) + ' MB') }
}
# FILES OF A DATABASE WITH THE NEW NAME may lie in the data folder: a year that
# was detached, perhaps with real data. They are never used or written over, and
# no second set is made beside them - the owner decides what they are first.
function Server-HasFile([string]$f) {
    $r = @(SqlRows ('EXEC master.dbo.xp_fileexist ' + (N $f)))
    return (($r.Count -gt 0) -and ([int]$r[0][0] -eq 1))
}
foreach ($d in @($files | ForEach-Object { Split-Path -Parent ([string]$_.physical_name) } | Sort-Object -Unique)) {
    foreach ($x in @(($new + '.mdf'), ($new + '_log.ldf'), ($new + '.ldf'))) {
        if (Server-HasFile ($d + '\' + $x)) { Stop-Bad ((T 'A database file with the new name already exists - maybe a detached year with data. Nothing was done. Attach it if it is the real year, otherwise move it away first:' 'يوجد ملف قاعدة بيانات بالاسم الجديد - ربما سنة مفصولة فيها بيانات. لم يتم عمل شيء. أرفقها إن كانت السنة الحقيقية وإلا انقلها أولاً:') + ' ' + $d + '\' + $x) }
    }
}

# the dates the new year accepts, from the row of the old year
$row = @(SqlRows ('SELECT TOP 1 * FROM dbo.years WHERE comp_id = ' + (N $comp) + ' ORDER BY CASE WHEN yrcode = ' + (N $oldYear) + ' THEN 0 ELSE 1 END, yrcode DESC') $mst)
# THE NEW YEAR GETS EXACTLY ITS OWN YEAR. The stored end of the old year says
# nothing by itself: it is often made longer to go on working in it (TreeSoft's
# own sample year is 2025-01-01 .. 2026-12-31), and adding years to such an end
# once gave the year 2027 the dates of 2028. Only an old year that is EXACTLY one
# year long keeps its months (April .. March); every other one gets 1 January ..
# 31 December.
$from = $year + '0101'; $to = $year + '1231'
$yrNote = ''; $yrOdd = $false
if (($row.Count -gt 0) -and ([string]$row[0].yrcode).Trim() -eq $oldYear) {
    $ys = D8 ([string]$row[0].calstart); $ye = D8 ([string]$row[0].calend)
    if ($ys -and $ye) {
        # (March .. 28 February written before a leap year counts as one year too)
        $one = ($ye -eq $ys.AddYears(1).AddDays(-1)) -or (($ys.ToString('MMdd') -eq '0301') -and ($ye.ToString('MMdd') -eq '0228') -and ($ye -eq $ys.AddYears(1).AddDays(-2)))
        if ($one -and (($ys.Year -eq [int]$oldYear) -or ($ye.Year -eq [int]$oldYear))) {
            $ys = $ys.AddYears([int]$year - [int]$oldYear)
            $from = $ys.ToString('yyyyMMdd'); $to = $ys.AddYears(1).AddDays(-1).ToString('yyyyMMdd')
        } else {
            $yrNote = T ('The old year is written as ' + (Show8 $row[0].calstart) + ' .. ' + (Show8 $row[0].calend) + ' (not one year of ' + $oldYear + '). The new year does not follow that: it gets 1 January to 31 December ' + $year + '.') ('السنة القديمة مسجلة ' + (Show8 $row[0].calstart) + ' .. ' + (Show8 $row[0].calend) + ' (ليست سنة ' + $oldYear + ' واحدة). السنة الجديدة لا تتبع ذلك: من 1 يناير إلى 31 ديسمبر ' + $year + '.')
            # other months than January .. December: perhaps a fiscal year
            $yrOdd = (($ys.ToString('MMdd') -ne '0101') -or ($ye.ToString('MMdd') -ne '1231'))
        }
    }
}

$kill = New-Object System.Collections.ArrayList
foreach ($g in ($groups.Keys | Sort-Object)) { if ($V[$g] -eq '1') { foreach ($t in $groups[$g].Split(',')) { if (SqlVal ('SELECT OBJECT_ID(N''dbo.' + $t + ''', N''U'')') $src) { [void]$kill.Add($t) } } } }
# what TreeSoft itself keeps in a new year is never emptied by mistake
$keepList = @()
try { if (SqlVal "SELECT OBJECT_ID(N'dbo.tbl_to_copy')" $mst) { $keepList = @(SqlRows 'SELECT tbl_name FROM dbo.tbl_to_copy' $mst | ForEach-Object { ([string]$_.tbl_name).Trim().ToLower() }) } } catch { }
foreach ($t in $kill) {
    if (($keepList -contains $t.ToLower()) -and (@('customers', 'suppliers', 'items') -notcontains $t.ToLower())) { Stop-Bad ((T 'TreeSoft keeps this table in a new year (dbmstr.tbl_to_copy), so it is not emptied:' 'يحتفظ تري سوفت بهذا الجدول في السنة الجديدة (dbmstr.tbl_to_copy) فلا يتم تفريغه:') + ' ' + $t) }
}

# fixed first numbers: never a number that a document KEPT in the new year
# already has (that box not ticked) - two documents would get the same number
$fix = Read-Fix ([string]$V['fixnum']) $src
if ($fix.Count -gt 0) {
    foreach ($d in @(@('acc_hdr', 'a_brno', 'a_type', 'a_ref'), @('sales_hdr', 'branch', 'invtype', 'ref'), @('pu_hdr', 'branch', 'invtype', 'ref'), @('salofr_hdr', 'branch', 'invtype', 'ref'), @('sto_hdr', 'branch', 'trtype', 'ref'))) {
        if ($kill -contains $d[0]) { continue }
        if (-not (SqlVal ('SELECT COL_LENGTH(N''dbo.' + $d[0] + ''', N''' + $d[3] + ''') + COL_LENGTH(N''dbo.' + $d[0] + ''', N''' + $d[1] + ''') + COL_LENGTH(N''dbo.' + $d[0] + ''', N''' + $d[2] + ''')') $src)) { continue }
        $mx = @{}
        foreach ($r in (SqlRows ('SELECT RTRIM(' + (Q $d[1]) + ') AS b, RTRIM(' + (Q $d[2]) + ') AS t, MAX(' + (Q $d[3]) + ') AS m FROM dbo.' + (Q $d[0]) + ' GROUP BY ' + (Q $d[1]) + ', ' + (Q $d[2])) $src)) { if ($r.m -isnot [DBNull]) { $mx[([string]$r.b) + '|' + ([string]$r.t)] = [long]$r.m } }
        foreach ($k in @($fix.Keys)) {
            if ($mx.ContainsKey($k) -and ($mx[$k] -ge $fix[$k])) { Stop-Bad ((T ('Fixed first numbers: ' + $d[0] + ' is kept in the new year and already has this number. Tick its box or choose a bigger number:') ('أرقام بداية ثابتة: الجدول ' + $d[0] + ' يبقى في السنة الجديدة وفيه هذا الرقم. ضع علامة على خياره أو اختر رقماً أكبر:')) + ' ' + $k.Replace('|', '/') + '=' + $fix[$k] + '  (' + $mx[$k] + ')') }
        }
    }
}

# THE TABLES OF THE OLD YEAR ARE NOT SEARCHED HERE (owner, Dec 2026: "no need to read
# the tables and check pos_esend"): counting in pos_esend alone read the XML of every
# e-invoice. Only small lists and SQL Server's own row counts are used. Two options that
# are off by default still read documents, because the numbers would be wrong without it:
# "Fixed first numbers" with a box not ticked, and carrying the stock over.
# who still works in the old year: what they save from now on is not copied
$who = @(SqlRows ("SELECT DISTINCT ISNULL(s.host_name, N'?') AS h FROM sys.sysprocesses x JOIN sys.dm_exec_sessions s ON s.session_id = x.spid" +
    " WHERE x.spid <> @@SPID AND x.dbid = DB_ID(" + (N $src) + ") AND ISNULL(s.program_name, N'') NOT LIKE N'SQL Manager%'"))
if ($who.Count -gt 0) { Warn ((T 'Still connected to the old year - what they save from now on will NOT be in the new year. Ask them to stop until this is finished:' 'ما زالوا متصلين بالسنة القديمة - ما يحفظونه من الآن لن يكون في السنة الجديدة. اطلب منهم التوقف حتى ينتهي هذا:') + ' ' + (@($who | ForEach-Object { ([string]$_.h).Trim() } | Sort-Object -Unique) -join ', ')) }

Plan ('Company:  ' + $yrName[$src] + '   ' + $oldYear + '  ->  ' + $year + '  |  الشركة')
Plan (T ('Backup:  ' + $src + '  ->  ' + $bak) 'نسخة احتياطية')
# how big the new year will be: everything except the tables that are emptied
$est = [long]0
try {
    $est = [long](SqlVal ("SELECT ISNULL(SUM(p.reserved_page_count), 0) * 8192 FROM sys.dm_db_partition_stats p WHERE OBJECT_NAME(p.object_id) NOT IN (N''" + (@($kill | ForEach-Object { ', ' + (N ([string]$_)) }) -join '') + ')') $src)
    $est = [long]($est * 1.1) + 50MB
} catch { $est = [long]0 }
$sz = [string][int]($bytes / 1MB) + ' MB'
if (($est -gt 0) -and ($est -lt $bytes)) { $sz = 'about ' + [string][int]($est / 1MB) + ' MB at the end, ' + $sz + ' while working' }
Plan (T ('New database:  ' + $new + '   (' + $sz + ')') 'قاعدة جديدة')
Plan (T ('Dates the new year accepts:  ' + $from.Insert(6, '-').Insert(4, '-') + '  ..  ' + $to.Insert(6, '-').Insert(4, '-')) 'التواريخ المقبولة في السنة الجديدة')
if ($yrNote) { if ($yrOdd) { Warn $yrNote } else { Plan $yrNote } }
Plan (T ('New line in ' + $mst + '.dbo.years:  company ' + $comp + ', year ' + $year + ', 12 monthly periods from ' + $from.Insert(6, '-').Insert(4, '-')) 'سطر جديد في جدول السنوات')
$fromD = D8 $from; $toD = D8 $to
$tax = Get-TaxMoves $src $fromD $toD
if ($tax.Moves.Count -gt 0) {
    Plan (T 'VAT periods of the new year (taxperiods) - moved into its dates:' 'فترات الضريبة في السنة الجديدة - تُنقل إلى تواريخها:')
    foreach ($x in $tax.Moves) { Plan ('    ' + $x.n + ' ' + $x.nm + ':  ' + (Show8 $x.a) + ' .. ' + (Show8 $x.z) + '  ->  ' + (Show8 $x.na) + ' .. ' + (Show8 $x.nz)) }
}
if ($tax.Note) { Plan ('    ' + $tax.Note) }
$yCopy = [bool](SqlVal "SELECT OBJECT_ID(N'dbo.years', N'U')" $src)
if ($yCopy) { Plan (T ('The old copy of the list of years inside ' + $new + ' gets the same new line.') ('النسخة القديمة من قائمة السنوات داخل القاعدة الجديدة تأخذ نفس السطر.')) }
# dates that belong to the data are NOT changed - said, so nothing is a surprise later
Plan (T 'Not changed (they belong to the data): item offers and price promotions with their own dates, item expiry dates, the e-invoice start date (companys), creation / last-login stamps.' 'لا يتغير (تخص البيانات): عروض الأصناف والأسعار بتواريخها، تواريخ انتهاء الأصناف، تاريخ بدء الفوترة الإلكترونية، تواريخ الإنشاء وآخر دخول.')
# ---- server and server_links: every row as it is now and as it will be
$lnk = @(Get-Links $src $year)
if ($lnk.Count -gt 0) {
    if ($V['links'] -eq 'asis') {
        Plan (T 'Server and server links (server, server_links):  left as they are' 'السيرفر وروابط السيرفرات (server, server_links): تبقى كما هي')
        foreach ($x in $lnk) { Plan ((Link-Name $x) + $x.o) }
    } else {
        Plan (T 'Server and server links of the new year (server, server_links) - only the YEAR in db changes, the company number stays:' 'السيرفر وروابط السيرفرات في السنة الجديدة (server, server_links) - تتغير السنة فقط في db ويبقى رقم الشركة:')
        $two = @{}; $odd = 0
        foreach ($x in $lnk) {
            if (-not $x.n) { $odd++; Plan ((Link-Name $x) + $x.o + '   (' + (T 'not a year database - stays' 'ليست قاعدة سنة - تبقى') + ')'); continue }
            if ($x.o -ceq $x.n) { Plan ((Link-Name $x) + $x.o + '   (' + (T 'already right' 'صحيحة') + ')') } else { Plan ((Link-Name $x) + $x.o + '  ->  ' + $x.n) }
            $k = ($x.t + '|' + $x.s + '|' + $x.n).ToLower()
            if (-not $two.ContainsKey($k)) { $two[$k] = @() }
            $two[$k] += $x.o
        }
        # two links to different years of one server would become the same link
        foreach ($k in @($two.Keys)) { $o = @($two[$k] | Sort-Object -Unique); if ($o.Count -gt 1) { Warn ((T 'These links become the same database - check them after opening:' 'هذه الروابط ستصبح لنفس القاعدة - راجعها بعد الفتح:') + ' ' + $k.Split('|')[0] + ' ' + $k.Split('|')[1] + ':  ' + ($o -join ', ')) } }
        if ($odd -lt $lnk.Count) { Plan ('    ' + (T ('The year ' + $year + ' must be opened on those servers too, or the link will not find its database.') ('يجب فتح سنة ' + $year + ' على تلك السيرفرات أيضاً وإلا فلن يجد الرابط قاعدته.'))) }
    }
}
if ($V['bal'] -eq 'zero') { Plan (T 'Accounts, customers, suppliers:  all balances start from ZERO' 'الحسابات والعملاء والموردون: كل الأرصدة تبدأ من الصفر') }
elseif ($V['bal'] -eq 'carry') { Plan (T 'Accounts, customers, suppliers:  the closing balance becomes the opening balance' 'الحسابات والعملاء والموردون: الرصيد الختامي يصبح افتتاحياً') }
else { Plan (T 'Accounts, customers, suppliers:  balances left as they are' 'الحسابات والعملاء والموردون: تبقى الأرصدة كما هي') }
if ($V['stock'] -eq 'zero') { Plan (T 'Stock:  all quantities start from ZERO' 'المخزون: كل الكميات تبدأ من الصفر') }
elseif ($V['stock'] -eq 'carry') { Plan (T 'Stock:  the quantity on hand becomes the opening quantity' 'المخزون: الكمية الحالية تصبح افتتاحية') }
else { Plan (T 'Stock:  quantities left as they are' 'المخزون: تبقى الكميات كما هي') }
if ($V['serial'] -eq 'restart') { Plan (T 'Document numbers:  start again from 1' 'أرقام المستندات: تبدأ من 1') }
elseif ($V['serial'] -eq 'continue') { Plan (T ('Document numbers:  continue after the last document of ' + $src) 'أرقام المستندات: تكمل بعد آخر مستند في السنة القديمة') }
else { Plan (T 'Document numbers:  left as they are (branchs is copied unchanged)' 'أرقام المستندات: تبقى كما هي (ينسخ branchs بدون تغيير)') }
if ($fix.Count -gt 0) {
    $nm = Get-TypeNames $src
    $bn = @{}
    foreach ($r in (SqlRows 'SELECT br_no, ISNULL(br_name, N'''') AS n FROM dbo.branchs' $src)) { $bn[([string]$r.br_no).Trim()] = ([string]$r.n).Trim() }
    foreach ($x in (Fix-Lines $fix $nm $bn)) { Plan ('    ' + $x) }
}
$cnt = @{}
foreach ($r in (SqlRows 'SELECT t.name, SUM(p.rows) AS n FROM sys.tables t JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1) GROUP BY t.name' $src)) { $cnt[[string]$r.name] = [long]$r.n }
$parts = @()
foreach ($t in $kill) { if ($cnt[$t] -gt 0) { $parts += ($t + ' ' + $cnt[$t]) } }
if ($parts.Count -eq 0) { $parts = @('0') }
Plan (T ('Rows emptied in the new database only:  ' + ($parts -join ', ')) 'صفوف تُحذف من القاعدة الجديدة فقط')
Plan ((T 'Kept' 'يبقى') + ':  items ' + [long]$cnt['items'] * [int]($V['d_items'] -ne '1') + ', customers ' + [long]$cnt['customers'] * [int]($V['d_cust'] -ne '1') + ', suppliers ' + [long]$cnt['suppliers'] * [int]($V['d_supp'] -ne '1') + ', accounts ' + [long]$cnt['accounts'])
if (($V['d_items'] -eq '1') -or ($V['d_cust'] -eq '1') -or ($V['d_supp'] -eq '1')) { Warn (T 'You ticked customers, suppliers or items: they will be EMPTY in the new year.' 'وضعت علامة على العملاء أو الموردين أو الأصناف: ستكون فارغة في السنة الجديدة.') }

# zero balances beside documents that stay would not match them
if (($V['bal'] -eq 'zero') -and ($V['d_acc'] -ne '1')) { Warn (T 'The balances start from zero but the vouchers stay in the new year, so the balances will not match them. Tick "Vouchers and journal entries" too, or choose "Leave as they are".' 'الأرصدة تبدأ من الصفر لكن السندات تبقى في السنة الجديدة، فلن تتطابق معها. ضع علامة على "السندات والقيود" أيضاً أو اختر "تركها كما هي".') }
if (($V['stock'] -eq 'zero') -and (($V['d_sales'] -ne '1') -or ($V['d_purch'] -ne '1') -or ($V['d_sto'] -ne '1'))) { Warn (T 'The stock starts from zero but some invoices or stock movements stay in the new year, so the quantities will not match them. Tick sales, purchases and stock movements too, or choose "Leave as they are".' 'المخزون يبدأ من الصفر لكن بعض الفواتير أو حركات المخزون تبقى في السنة الجديدة، فلن تتطابق الكميات معها. ضع علامة على المبيعات والمشتريات وحركات المخزون أيضاً أو اختر "تركها كما هي".') }

# (once, before the question - not again when the work starts)
if (($V['stock'] -eq 'carry') -and ($Phase -ne 'Run')) {
    $n = [int](SqlVal ("SELECT COUNT(*) FROM (SELECT item_no, SUM(qty) q FROM dbo.whbins GROUP BY item_no) w LEFT JOIN (SELECT itemno, SUM(q) q FROM (" +
        " SELECT itemno, CASE WHEN invtype IN ('06','07') THEN qty*pkqty ELSE -qty*pkqty END q FROM dbo.pu_dtl UNION ALL" +
        " SELECT itemno, CASE WHEN invtype IN ('14','15') THEN qty*pkqty ELSE -qty*pkqty END FROM dbo.sales_dtl UNION ALL" +
        " SELECT itemno, CASE WHEN trtype IN ('31','35') OR (trtype IN ('45','46') AND whno = '' AND towhno <> '') THEN qty*pkqty" +
        " WHEN trtype = '32' OR (trtype IN ('45','46') AND towhno = '' AND whno <> '') THEN -qty*pkqty ELSE 0 END FROM dbo.sto_dtl) x GROUP BY itemno) m" +
        " ON m.itemno = w.item_no WHERE ABS(w.q - ISNULL(m.q, 0)) > 0.01") $src)
    if ($n -gt 0) { Warn ((T 'Items whose stored quantity is not the same as their movements. Rebuild the stock balances in TreeSoft first, then come back:' 'أصناف كميتها المخزنة لا تطابق حركاتها. أعد بناء أرصدة المخزون في تري سوفت أولاً ثم ارجع:') + ' ' + $n) }
}
if ($Phase -ne 'Run') { return }

# =============================================================================
#  EMPTYING A HEADER TABLE AT ONCE. SQL Server refuses TRUNCATE for a table that
#  another one points to (sales_dtl -> sales_hdr), and DELETE takes the invoices one
#  by one: minutes for a busy shop, and a log of gigabytes. The details are emptied
#  first, so nothing points to the header any more: the links are taken off, the
#  table is emptied at once and the same links are put back - in the transaction of
#  the new year. Fk-Sign compares every link of the database before and after.
# =============================================================================
$fkQ = 'SELECT f.object_id AS id, f.name AS n, OBJECT_SCHEMA_NAME(f.parent_object_id) AS cs, OBJECT_NAME(f.parent_object_id) AS c, OBJECT_SCHEMA_NAME(f.referenced_object_id) AS ps, OBJECT_NAME(f.referenced_object_id) AS p,' +
    ' CAST(f.delete_referential_action AS int) AS d, CAST(f.update_referential_action AS int) AS u, CAST(f.is_disabled AS int) AS dis, CAST(f.is_not_trusted AS int) AS nt, CAST(f.is_not_for_replication AS int) AS nr,' +
    ' k.constraint_column_id AS o, COL_NAME(k.parent_object_id, k.parent_column_id) AS cc, COL_NAME(k.referenced_object_id, k.referenced_column_id) AS pc' +
    ' FROM sys.foreign_keys f JOIN sys.foreign_key_columns k ON k.constraint_object_id = f.object_id'
function Fk-Sign([string]$db) {
    return (@(SqlRows $fkQ $db | ForEach-Object { @($_.n, $_.cs, $_.c, $_.ps, $_.p, $_.d, $_.u, $_.dis, $_.nt, $_.nr, $_.o, $_.cc, $_.pc) -join '|' } | Sort-Object -CaseSensitive) -join "`n")
}
# $true = the table is empty now; $false = nothing was done, it needs DELETE
function Empty-AtOnce([string]$t, [string]$db) {
    $me = "OBJECT_ID(N'dbo." + $t + "')"
    # a running number would start again; an indexed view or a note on a link would be lost
    if (SqlVal ('SELECT TOP 1 1 FROM sys.identity_columns WHERE object_id = ' + $me) $db) { return $false }
    # (a trigger that watches changes of the structure must not see this either)
    if (SqlVal 'SELECT TOP 1 1 FROM sys.triggers WHERE parent_class = 0 AND is_disabled = 0' $db) { return $false }
    if (SqlVal 'SELECT TOP 1 1 FROM sys.indexes i JOIN sys.views v ON v.object_id = i.object_id' $db) { return $false }
    if (SqlVal ('SELECT TOP 1 1 FROM sys.extended_properties e JOIN sys.foreign_keys f ON f.object_id = e.major_id WHERE e.class = 1 AND f.referenced_object_id = ' + $me) $db) { return $false }
    $k = @(SqlRows ($fkQ + ' WHERE f.referenced_object_id = ' + $me + ' ORDER BY f.object_id, k.constraint_column_id') $db)
    if ($k.Count -eq 0) { return $false }
    $ids = @($k | ForEach-Object { [int]$_.id } | Sort-Object -Unique)
    $off = @(); $on = @()
    $act = @('NO ACTION', 'CASCADE', 'SET NULL', 'SET DEFAULT')
    foreach ($id in $ids) {
        $l = @($k | Where-Object { [int]$_.id -eq $id }); $f = $l[0]
        $ch = (Q ([string]$f.cs)) + '.' + (Q ([string]$f.c))
        # something still points here: only DELETE knows what to do with it
        if (SqlVal ('SELECT TOP 1 1 FROM ' + $ch) $db) { return $false }
        $off += 'ALTER TABLE ' + $ch + ' DROP CONSTRAINT ' + (Q ([string]$f.n))
        $chk = 'CHECK'; if ([int]$f.nt -eq 1) { $chk = 'NOCHECK' }
        $x = 'ALTER TABLE ' + $ch + ' WITH ' + $chk + ' ADD CONSTRAINT ' + (Q ([string]$f.n)) + ' FOREIGN KEY (' + (@($l | ForEach-Object { Q ([string]$_.cc) }) -join ', ') + ') REFERENCES ' + (Q ([string]$f.ps)) + '.' + (Q ([string]$f.p)) + ' (' + (@($l | ForEach-Object { Q ([string]$_.pc) }) -join ', ') + ')' +
            ' ON DELETE ' + $act[[int]$f.d] + ' ON UPDATE ' + $act[[int]$f.u]
        if ([int]$f.nr -eq 1) { $x += ' NOT FOR REPLICATION' }
        $on += $x
        if ([int]$f.dis -eq 1) { $on += 'ALTER TABLE ' + $ch + ' NOCHECK CONSTRAINT ' + (Q ([string]$f.n)) }
    }
    [void](Sql ('IF DB_NAME() <> ' + (N $db) + " RAISERROR('wrong database', 16, 1) ELSE BEGIN " + ($off -join '; ') + '; TRUNCATE TABLE dbo.' + (Q $t) + '; ' + ($on -join '; ') + '; END') $db)
    return $true
}

# ------------------------------------------------------------------------ RUN
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$bf = $bak + '\' + $src + '_before-' + $year + '_' + $stamp + '.bak'
Step ((T 'Backing up' 'أخذ نسخة احتياطية') + ':  ' + $src)
if ($Local) {
    if (-not (Test-Path -LiteralPath $bak)) { [void](New-Item -ItemType Directory -Path $bak -Force) }
    Grant-Sql $bak
} else { try { [void](Sql ('EXEC master.dbo.xp_create_subdir ' + (N $bak))) } catch { } }
[void](Sql ('BACKUP DATABASE ' + (Q $src) + ' TO DISK = ' + (N $bf) + ' WITH COPY_ONLY, INIT, CHECKSUM'))
# (no RESTORE VERIFYONLY: the restore below reads the whole backup WITH CHECKSUM
# anyway - reading it twice only takes time)
Info ('    ' + $bf)
Stop-IfAsked

Step ((T 'Creating the new database' 'إنشاء القاعدة الجديدة') + ':  ' + $new)
$mv = @()
$made = @()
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
    $made += $p
    $mv += 'MOVE ' + (N ([string]$f.name)) + ' TO ' + (N $p)
    if ([string]$f.name -ne $base) { $ren += 'ALTER DATABASE ' + (Q $new) + ' MODIFY FILE (NAME = ' + (N ([string]$f.name)) + ', NEWNAME = ' + (N $base) + ')' }
    Info ('    ' + $p)
}
# no REPLACE: SQL Server itself refuses to write over an existing database
# (looked at again: the backup took a while, and somebody else may have opened the same year)
if (SqlVal ('SELECT DB_ID(' + (N $new) + ')')) { Stop-Bad ((T 'Somebody else opened this year in the meantime. It is not touched - do NOT delete it:' 'قام شخص آخر بفتح هذه السنة في هذه الأثناء. لن يتم المساس بها - لا تحذفها:') + ' ' + $new) }
try {
    [void](Sql ('RESTORE DATABASE ' + (Q $new) + ' FROM DISK = ' + (N $bf) + ' WITH ' + ($mv -join ', ') + ', CHECKSUM, RECOVERY'))
} catch {
    $why = $_.Exception.GetBaseException()
    # 1801 / 3101 / 3102 / 3154 / 3159: the database is somebody else's, not this unfinished copy
    $other = $false
    if ($why -is [System.Data.SqlClient.SqlException]) { foreach ($e in $why.Errors) { if (@(1801, 3101, 3102, 3154, 3159) -contains [int]$e.Number) { $other = $true } } }
    $why = $why.Message
    Close-Conn
    $st = ''
    if (-not $other) { try { $st = [string](SqlVal ('SELECT state_desc FROM sys.databases WHERE name = ' + (N $new))) } catch { } }
    if ($st -eq 'RESTORING') { Warn ((T 'The copy broke off in the middle (disk full or a damaged backup?). This unfinished copy has nothing of its own and must be removed before the next try, in the Query window:' 'توقف النسخ في منتصفه (القرص ممتلئ أو النسخة الاحتياطية تالفة؟). هذه النسخة غير المكتملة ليس فيها شيء خاص بها ويجب حذفها قبل المحاولة التالية من نافذة الاستعلام:') + '  DROP DATABASE ' + (Q $new))
        Warn ((T 'Then delete these files if they are still there - SQL Server leaves them on the disk:' 'ثم احذف هذه الملفات إن كانت ما زالت موجودة - يتركها SQL Server على القرص:') + '  ' + ($made -join '   ')) }
    Stop-Bad ($why + '   ' + (T 'The old year was not changed.' 'السنة القديمة لم تتغير.'))
}

Keep-Open $new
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
    # EVERY table trigger of the new copy is off while it is prepared, and the same
    # ones on again at the end: the history triggers would log every deleted row,
    # and another trigger could change stock or write to another database.
    $trg = @(SqlRows "SELECT QUOTENAME(OBJECT_SCHEMA_NAME(parent_id)) + N'.' + QUOTENAME(OBJECT_NAME(parent_id)) AS t, QUOTENAME(OBJECT_SCHEMA_NAME(parent_id)) + N'.' + QUOTENAME(name) AS g FROM sys.triggers WHERE parent_class = 1 AND is_disabled = 0" $new)
    foreach ($x in $trg) { [void](Sql ('DISABLE TRIGGER ' + $x.g + ' ON ' + $x.t) $new) }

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
    $links = Fk-Sign $new
    foreach ($t in $kill) {
        $done++
        if ($before[$t] -gt 0) {
            if (-not (Empty-AtOnce $t $new)) { [void](Sql ("IF DB_NAME() <> " + (N $new) + " RAISERROR('wrong database', 16, 1) ELSE IF EXISTS (SELECT * FROM sys.foreign_keys WHERE referenced_object_id = OBJECT_ID(N'dbo." + $t + "')) DELETE FROM dbo." + (Q $t) + ' ELSE TRUNCATE TABLE dbo.' + (Q $t)) $new) }
            Info ('    ' + $t + '   -' + $before[$t])
        }
        Progress $done $kill.Count
    }
    if ((Fk-Sign $new) -cne $links) { Stop-Bad (T 'Safety check: the links between the tables are not the same as before.' 'فحص الأمان: الروابط بين الجداول ليست كما كانت.') }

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
        # the foreign currency balances of the accounts, where this version has them
        foreach ($x in @('fcopnbal', 'fccurbal', 'imopnbal', 'imcurbal')) {
            if (SqlVal ('SELECT COL_LENGTH(N''dbo.accounts'', ' + (N $x) + ')') $new) { [void](Sql ('UPDATE dbo.accounts SET ' + (Q $x) + ' = 0 WHERE ' + (Q $x) + ' <> 0') $new) }
        }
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
    } elseif ($V['serial'] -eq 'restart') {
        Step (T 'Document numbers start from 1' 'أرقام المستندات تبدأ من 1')
        $jv = @(SqlRows "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.branchs') AND name LIKE N'jv[_][0-9][0-9]'" $new | ForEach-Object { (Q ([string]$_.name)) + ' = 0' })
        if ($jv.Count -gt 0) { [void](Sql ('UPDATE dbo.branchs SET ' + ($jv -join ', ')) $new) }
    }
    # otherwise ("leave as they are") branchs stays exactly as it was copied

    if ($fix.Count -gt 0) {
        Step (T 'Fixed first numbers' 'أرقام البداية الثابتة')
        foreach ($k in @($fix.Keys)) {
            $bt = $k.Split('|')
            $c = Q ('jv_' + $bt[1])
            [void](Sql ('UPDATE dbo.branchs SET ' + $c + ' = ' + ([long]$fix[$k] - 1) + ' WHERE br_no = ' + (N $bt[0])) $new)
            if ([long](SqlVal ('SELECT ' + $c + ' FROM dbo.branchs WHERE br_no = ' + (N $bt[0])) $new) -ne ([long]$fix[$k] - 1)) { Stop-Bad ('branchs ' + $k) }
        }
        foreach ($x in (Fix-Lines $fix $nm $bn)) { Info ('    ' + $x) }
    }

    if ($tax.Moves.Count -gt 0) {
        Step (T 'VAT periods moved into the new year' 'نقل فترات الضريبة إلى السنة الجديدة')
        foreach ($x in $tax.Moves) {
            $w = ' WHERE ISNULL(prd_brno, '''') = ' + (N $x.b) + ' AND prd_no = ' + $x.n
            [void](Sql ('UPDATE dbo.taxperiods SET prd_start = ' + (N $x.na) + ', prd_end = ' + (N $x.nz) + $w) $new)
            if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.taxperiods' + $w + ' AND prd_start = ' + (N $x.na) + ' AND prd_end = ' + (N $x.nz)) $new) -ne 1) { Stop-Bad ('taxperiods ' + $x.n) }
            Info ('    ' + $x.n + ' ' + $x.nm + ':  ' + (Show8 $x.na) + ' .. ' + (Show8 $x.nz))
        }
    }

    if ($V['links'] -ne 'asis') {
        $all = @(Get-Links $new $year)
        $lk = @($all | Where-Object { $_.n -and ($_.o -cne $_.n) })
        if ($lk.Count -gt 0) {
            Step (T 'Server and server links: the year in db' 'السيرفر وروابط السيرفرات: السنة في db')
            foreach ($t in @($lk | ForEach-Object { $_.t } | Sort-Object -Unique)) {
                [void](Sql ('UPDATE dbo.' + $t + ' SET db = ' + (Link-New $year) + ' WHERE ' + $lnkIs + ' AND RIGHT(RTRIM(db), 4) <> ' + (N $year)) $new)
            }
            $now = @(Get-Links $new $year)
            if (@($now | Where-Object { $_.n -and ($_.o -cne $_.n) }).Count -gt 0) { Stop-Bad 'server / server_links' }
            if ((Link-Heads $all) -cne (Link-Heads $now)) { Stop-Bad (T 'Safety check: something other than the year would change in server / server_links.' 'فحص الأمان: سيتغير شيء غير السنة في server / server_links.') }
            foreach ($x in $lk) { Info ((Link-Name $x) + $x.o + '  ->  ' + $x.n) }
        }
    }

    foreach ($x in $trg) { [void](Sql ('ENABLE TRIGGER ' + $x.g + ' ON ' + $x.t) $new) }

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
    # per01..per12 = the first day of each month of the NEW year (copying them
    # from the old row would leave the old year's months there)
    $d0 = [DateTime]::ParseExact($from, 'yyyyMMdd', [System.Globalization.CultureInfo]::InvariantCulture)
    for ($m = 1; $m -le 12; $m++) { $set['per' + $m.ToString('00')] = N ($d0.AddMonths($m - 1).ToString('yyyyMMdd')) }
    if ($row.Count -gt 0) {
        $srcYr = ([string]$row[0].yrcode).Trim()
        $sel = @($cols | ForEach-Object { if ($set.ContainsKey($_.ToLower())) { $set[$_.ToLower()] } elseif ($_ -eq 'calname') { 'REPLACE(calname, ' + (N $srcYr) + ', ' + (N $year) + ')' } else { Q $_ } })
        [void](Sql ('INSERT INTO dbo.years (' + (($cols | ForEach-Object { Q $_ }) -join ', ') + ') SELECT ' + ($sel -join ', ') + ' FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $srcYr)) $mst)
    } else {
        $k = @($cols | Where-Object { $set.ContainsKey($_.ToLower()) })
        [void](Sql ('INSERT INTO dbo.years (' + (($k | ForEach-Object { Q $_ }) -join ', ') + ') VALUES (' + (($k | ForEach-Object { $set[$_.ToLower()] }) -join ', ') + ')') $mst)
    }
    if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $mst) -ne 1) { Stop-Bad 'years' }
    try {
        $yr = @(SqlRows ('SELECT calname, calstart, calend FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $mst)[0]
        Info ('    ' + $comp + ' / ' + $year + '   ' + ([string]$yr.calname).Trim() + '   ' + ([string]$yr.calstart).Trim() + ' .. ' + ([string]$yr.calend).Trim())
    } catch { }

    # ---- the year database's own old copy of the list of years: the same line
    # (not needed by TreeSoft to open the year - a problem here is only reported)
    if ($yCopy) {
        try {
            $cc = @(SqlRows ("SELECT c.name FROM sys.columns c WHERE c.object_id = OBJECT_ID(N'dbo.years') AND c.is_identity = 0 AND c.is_computed = 0 AND c.name IN (SELECT m.name FROM " + (Q $mst) + ".sys.columns m WHERE m.object_id = OBJECT_ID(N'" + $mst.Replace("'", "''") + ".dbo.years')) ORDER BY c.column_id") $new | ForEach-Object { Q ([string]$_.name) })
            $w = ' WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)
            [void](Sql ('DELETE FROM dbo.years' + $w + '; INSERT INTO dbo.years (' + ($cc -join ', ') + ') SELECT ' + ($cc -join ', ') + ' FROM ' + (Q $mst) + '.dbo.years' + $w) $new)
            if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.years' + $w) $new) -eq 1) { Info ((T 'The old copy of the list of years in' 'النسخة القديمة من قائمة السنوات في') + ' ' + $new + ':  ' + $comp + ' / ' + $year) }
        } catch { Warn ((T 'The old copy of the list of years inside the new database could not be updated (TreeSoft does not need it):' 'تعذر تحديث النسخة القديمة من قائمة السنوات داخل القاعدة الجديدة (لا يحتاجها تري سوفت):') + ' ' + $_.Exception.GetBaseException().Message) }
    }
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

# ---- THE EMPTY SPACE GOES BACK TO WINDOWS. SQL Server keeps the file as big as it
# was when rows are deleted, so a new year stayed as big as the old one. The year
# is finished and saved here: whatever happens below, it stays good - a problem is
# only reported, and Stop leaves the rest of the space where it is.
function File-MB([string]$db) { return [long](SqlVal ('SELECT SUM(CAST(size AS bigint)) / 128 FROM sys.master_files WHERE database_id = DB_ID(' + (N $db) + ')')) }
# one step on the new database. Somebody may already have opened it: a step never
# waits for him for ever (the limit is set each time - a new connection forgets it)
function Try-Step([string]$q, [string]$db, [int]$tries) {
    for ($n = 1; ; $n++) {
        try { [void](Sql ('SET LOCK_TIMEOUT 10000; ' + $q) $db); return } catch {
            if (($n -ge $tries) -or (Asked)) { throw }
            Start-Sleep -Seconds 5
        }
    }
}
function Asked { return (Test-Path -LiteralPath ($script:Out + '.cancel')) }
$mbOld = [long]0; try { $mbOld = File-MB $new } catch { }
$rm = ''
$small = @()      # what could not be made smaller, said once at the end
try {
    Step (T 'Giving the empty space back to Windows' 'إعادة المساحة الفارغة إلى ويندوز')
    # a log that nothing reads yet: in SIMPLE it can be cut (put back below)
    $rm = [string](SqlVal ('SELECT recovery_model_desc FROM sys.databases WHERE name = ' + (N $new)))
    if ($rm -ne 'SIMPLE') { [void](Sql ('ALTER DATABASE ' + (Q $new) + ' SET RECOVERY SIMPLE')) }
    # a table without a clustered index keeps its pages after DELETE
    foreach ($x in (SqlRows "SELECT QUOTENAME(OBJECT_SCHEMA_NAME(t.object_id)) + N'.' + QUOTENAME(t.name) AS t FROM sys.tables t JOIN sys.dm_db_partition_stats p ON p.object_id = t.object_id GROUP BY t.object_id, t.name HAVING SUM(CASE WHEN p.index_id IN (0, 1) THEN p.row_count ELSE 0 END) = 0 AND SUM(p.reserved_page_count) > 64" $new)) {
        try { Try-Step ('ALTER TABLE ' + $x.t + ' REBUILD') $new 1 } catch { }
    }
    # big tables are given free in the background, a moment after the commit
    for ($k = 0; ($k -lt 120) -and (-not (Asked)); $k++) {
        if ([long](SqlVal "SELECT COUNT(*) FROM sys.allocation_units WHERE type = 0" $new) -eq 0) { break }
        Start-Sleep -Milliseconds 500
    }
} catch { $small += $_.Exception.GetBaseException().Message }
# ---- the data files, each by itself
$df = @()
try { $df = @(SqlRows "SELECT name, CAST(size AS bigint) / 128 AS mb, CAST(FILEPROPERTY(name, 'SpaceUsed') AS bigint) / 128 AS used FROM sys.database_files WHERE type = 0 ORDER BY file_id" $new) } catch { $small += $_.Exception.GetBaseException().Message }
foreach ($x in $df) {
    try {
        $cur = [long]$x.mb
        # room for the first weeks, so that the file does not have to grow at once
        $goal = [long][Math]::Ceiling([double]$x.used * 1.1) + 50
        $all = $cur - $goal; $first = $cur
        # in pieces, so that Stop works and the bar moves
        while (($cur - $goal) -gt 10) {
            if (Asked) { break }
            $next = [Math]::Max($goal, $cur - 512)
            Try-Step ('DBCC SHRINKFILE (' + (N ([string]$x.name)) + ', ' + $next + ') WITH NO_INFOMSGS') $new 4
            $was = $cur
            $cur = [long](SqlVal ('SELECT CAST(size AS bigint) / 128 FROM sys.database_files WHERE name = ' + (N ([string]$x.name))) $new)
            Progress ($first - $cur) $all
            if ($cur -ge $was) { break }
        }
    } catch { $small += ([string]$x.name + ': ' + $_.Exception.GetBaseException().Message) }
}
# ---- moving the last pages forward mixes them up: put the bigger indexes in order
# (not the giant ones, one of those could take an hour; the year works without it)
try {
    $t0 = Get-Date
    $did = [int](SqlVal 'SELECT DB_ID()' $new)
    foreach ($x in (SqlRows ("SELECT QUOTENAME(OBJECT_SCHEMA_NAME(s.object_id)) + N'.' + QUOTENAME(OBJECT_NAME(s.object_id)) AS t, QUOTENAME(i.name) AS i FROM sys.dm_db_index_physical_stats(" + $did + ", NULL, NULL, NULL, 'LIMITED') s JOIN sys.indexes i ON i.object_id = s.object_id AND i.index_id = s.index_id" +
        " WHERE s.index_id > 0 AND s.page_count BETWEEN 500 AND 16384 AND s.avg_fragmentation_in_percent > 20 AND i.is_disabled = 0 ORDER BY s.page_count DESC") $new)) {
        if ((Asked) -or (((Get-Date) - $t0).TotalSeconds -gt 45)) { break }
        try { Try-Step ('ALTER INDEX ' + $x.i + ' ON ' + $x.t + ' REORGANIZE') $new 1 } catch { }
    }
} catch { }
# ---- the log: only the part behind the place written last can be cut, and the
# first try often just moves that place to the front - so up to five tries
try {
    foreach ($x in (SqlRows 'SELECT name, CAST(size AS bigint) / 128 AS mb FROM sys.database_files WHERE type = 1' $new)) {
        $cur = [long]$x.mb
        for ($k = 0; ($k -lt 5) -and ($cur -gt 80); $k++) {
            [void](Sql 'CHECKPOINT' $new)
            [void](Sql ('DBCC SHRINKFILE (' + (N ([string]$x.name)) + ', 64) WITH NO_INFOMSGS') $new)
            $cur = [long](SqlVal ('SELECT CAST(size AS bigint) / 128 FROM sys.database_files WHERE name = ' + (N ([string]$x.name))) $new)
        }
        if ($cur -gt 1024) { $small += ([string]$x.name + ' ' + $cur + ' MB (' + [string](SqlVal ('SELECT log_reuse_wait_desc FROM sys.databases WHERE name = ' + (N $new))) + ')') }
    }
} catch { $small += $_.Exception.GetBaseException().Message }
if ($small.Count -gt 0) { Warn ((T 'The new year is ready and complete, but not all of its empty space could be given back:' 'السنة الجديدة جاهزة ومكتملة، لكن تعذرت إعادة كل المساحة الفارغة:') + ' ' + ($small -join '   '))
    Info ((T 'Perhaps somebody already had it open. To finish later: close TreeSoft everywhere, then run this in the Query window:' 'ربما كان أحدهم قد فتحها. للإكمال لاحقاً: أغلق تري سوفت على كل الأجهزة ثم نفذ هذا في نافذة الاستعلام:') + '  DBCC SHRINKDATABASE (' + (Q $new) + ', 10)') }
if ($rm -and ($rm -ne 'SIMPLE')) {
    try { [void](Sql ('ALTER DATABASE ' + (Q $new) + ' SET RECOVERY ' + $rm)) } catch { Warn ('RECOVERY ' + $rm + ': ' + $_.Exception.GetBaseException().Message) }
}
try {
    $mbNew = File-MB $new
    if ($mbOld -gt 0) { Info ('    ' + $new + ':  ' + $mbOld + ' MB  ->  ' + $mbNew + ' MB') }
    if (Asked) { Warn (T 'Stopped while making the file smaller. The new year itself is complete.' 'تم الإيقاف أثناء تصغير الملف. السنة الجديدة نفسها مكتملة.') }
    if ($mbNew -gt 500) {
        $big = @(SqlRows 'SELECT TOP 5 OBJECT_NAME(object_id) AS n, SUM(reserved_page_count) / 128 AS mb FROM sys.dm_db_partition_stats GROUP BY object_id HAVING SUM(reserved_page_count) / 128 >= 50 ORDER BY 2 DESC' $new | ForEach-Object { [string]$_.n + ' ' + [string]$_.mb + ' MB' })
        if ($big.Count -gt 0) { Info ((T 'What still takes the most space (it stays in the new year):' 'أكثر ما يشغل المساحة (يبقى في السنة الجديدة):') + ' ' + ($big -join ', ')) }
    }
} catch { }

Good ((T 'Done. The new year is ready' 'تم. السنة الجديدة جاهزة') + ':  ' + $yrName[$src] + '  -  ' + $year + '   ' + $new)
Info (T 'Open TreeSoft, choose the new year and check a few balances. Do not run TreeSoft''s own "transfer balances" on top of this.' 'افتح تري سوفت واختر السنة الجديدة وراجع بعض الأرصدة. لا تشغل "نقل الأرصدة" من تري سوفت فوق ذلك.')
#@EOF
