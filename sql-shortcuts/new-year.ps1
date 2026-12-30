#@ID: new-year
#@API: 1
#@TITLE: Open a new year | فتح سنة جديدة
#@NOTE: Backs up the chosen year, restores the backup as a NEW database for the new year, then empties the invoices and movements you tick below - only in the new one. Items, customers, suppliers and accounts stay. The old year is never changed. Another company number makes a NEW company. | يأخذ نسخة احتياطية من السنة المختارة ويستعيدها كقاعدة جديدة للسنة الجديدة، ثم يحذف الفواتير والحركات المحددة أدناه من القاعدة الجديدة فقط. تبقى الأصناف والعملاء والموردون والحسابات. السنة القديمة لا تتغير أبداً.
#@BUTTON: Open the new year | فتح السنة الجديدة
#@FIELD: src | list | Company and year to copy from | الشركة والسنة المنسوخ منها | | refresh
#@FIELD: year | text | New year | السنة الجديدة | |
#@FIELD: comp | text | Company number (another number = NEW company) | رقم الشركة (رقم آخر = شركة جديدة) | |
#@FIELD: cinfo | list | New company: Arabic + English name, CRN, tax ID | شركة جديدة: الاسم العربي والإنجليزي والسجل والرقم الضريبي | | refresh
#@FIELD: bak | folder | Backup folder (on the server) | مجلد النسخة الاحتياطية (على الخادم) | |
#@FIELD: bal | choice | Accounts, customers, suppliers | أرصدة الحسابات والعملاء والموردين | zero | | zero=Start from zero~البدء من الصفر ; carry=Closing balance becomes the opening balance~الرصيد الختامي يصبح افتتاحياً ; asis=Leave as they are~تركها كما هي
#@FIELD: stock | choice | Stock quantities | كميات المخزون | zero | | zero=Start from zero~البدء من الصفر ; carry=Quantity on hand becomes the opening quantity~الكمية الحالية تصبح افتتاحية ; asis=Leave as they are~تركها كما هي
#@FIELD: serial | choice | Document numbers | أرقام المستندات | asis | | asis=Leave as they are (each branch keeps its numbers)~تركها كما هي (كل فرع يحتفظ بأرقامه) ; restart=Start again from 1~تبدأ من 1 ; continue=Continue after the old year~تكمل بعد السنة القديمة
#@FIELD: fixnum | text | Fixed first numbers (optional)  e.g. 05=1001, 02/04=50001 | أرقام بداية ثابتة (اختياري)  مثل 05=1001 و 02/04=50001 | |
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
#  never touched (only a NEW company starts without it). pos_esend (the log of what was sent to ZATCA) is emptied by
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
#  (Only when a NEW company is made: links of the old number get the new number.)
#  A db that is not written like a year (db + number + y + 4 digits) is left.
#  The passwords in these tables are never read or shown.
# =============================================================================
$lnkIs = '(' + (@(@('[0-9]', '[0-9][0-9]', '[0-9][0-9][0-9]') | ForEach-Object { "LTRIM(RTRIM(db)) COLLATE Latin1_General_BIN LIKE N'[dD][bB]" + $_ + "[yY][0-9][0-9][0-9][0-9]'" }) -join ' OR ') + ')'
# (STUFF gives NULL, never an error, for a text that is too short)
# $from -> $to: only for a NEW company, the links of the old number get the new one
function Link-New([string]$y, [string]$from, [string]$to) {
    $x = 'STUFF(LTRIM(RTRIM(db)), LEN(LTRIM(RTRIM(db))) - 3, 4, ' + (N $y) + ')'
    if ($from -and $to -and ($from -ne $to)) { $x = "CASE WHEN LTRIM(RTRIM(db)) COLLATE Latin1_General_BIN LIKE N'[dD][bB]" + $from + "[yY][0-9][0-9][0-9][0-9]' THEN STUFF(" + $x + ', 3, 2, ' + (N $to) + ') ELSE ' + $x + ' END' }
    return $x
}
# one entry per row: @{ t = table; id; s = server; o = db now; n = db then ('' = not a year) }
function Get-Links([string]$db, [string]$y, [string]$from, [string]$to) {
    $l = @()
    foreach ($t in @('server', 'server_links')) {
        if (-not (SqlVal ("SELECT CASE WHEN OBJECT_ID(N'dbo." + $t + "', N'U') IS NOT NULL THEN COL_LENGTH(N'dbo." + $t + "', N'db') END") $db)) { continue }
        $id = "N''"; $sv = "N''"
        if ($t -eq 'server') { if (SqlVal "SELECT COL_LENGTH(N'dbo.server', N'server')" $db) { $sv = '[server]' } }
        else {
            if (SqlVal "SELECT COL_LENGTH(N'dbo.server_links', N'server_id')" $db) { $id = '[server_id]' }
            if (SqlVal "SELECT COL_LENGTH(N'dbo.server_links', N'server_name')" $db) { $sv = '[server_name]' }
        }
        foreach ($r in @(SqlRows ('SELECT ' + $id + ' AS i, ' + $sv + " AS s, ISNULL(db, N'') AS o, CASE WHEN " + $lnkIs + ' THEN ' + (Link-New $y $from $to) + " ELSE N'' END AS n FROM dbo." + $t + ' ORDER BY 1, 2, 3') $db)) {
            $l += @{ t = $t; id = ([string]$r.i).Trim(); s = ([string]$r.s).Trim(); o = ([string]$r.o).Trim([char[]]' '); n = ([string]$r.n).Trim([char[]]' ') }
        }
    }
    return $l
}
# what every row must hold afterwards, worked out here a second time and not by SQL
# Server: the four digits of the year, and for a new company the old number; anything
# else must be the same before and after, or nothing is saved
function Link-Want($l, [string]$y, [string]$from, [string]$to) {
    return (@($l | ForEach-Object {
        $h = $_.o
        if ($_.n -and ($h -match '^([dD][bB])([0-9]{1,3})([yY])[0-9]{4}$')) { $q = $Matches[2]; if ($from -and $to -and ($q -eq $from)) { $q = $to }; $h = $Matches[1] + $q + $Matches[3] + $y }
        $_.t + '|' + $_.id + '|' + $_.s + '|' + $h
    } | Sort-Object -CaseSensitive) -join "`n")
}
function Link-Is($l) { return (@($l | ForEach-Object { $_.t + '|' + $_.id + '|' + $_.s + '|' + $_.o } | Sort-Object -CaseSensitive) -join "`n") }
function Link-Name($x) { return '    ' + $x.t + '   ' + ($x.id + ' ' + $x.s).Trim() + [string][char]0x200E + ':  ' }
# =============================================================================
#  ANOTHER COMPANY NUMBER = A NEW COMPANY (Dec 2026, owner). The copy becomes the first
#  year of company 02, 03 ..: a NEW ROW in <master>.dbo.companys, made from the row
#  of the old company. The old row is never changed, and a number that is used
#  anywhere is refused. In the new row:
#    * Arabic name, English name (comp_ename), CRN and tax ID are the ones that were
#      pasted; without an English name the Arabic one is written there too;
#    * is_einv_p2 and is_production (beside einv_p2_date) and the automatic sending are
#      0: its invoices must not go out in the name of the old company;
#    * EVERYTHING ELSE is copied (owner, 30 Dec 2026: "copy everything in company"),
#      also the activation: TreeSoft decrypts comp_guid, guid_* and min_* at every login,
#      and an EMPTY one = "CryptographicException: Bad Data", the company cannot be opened.
#      One that is empty in the old row too gets the value TreeSoft's own update script
#      (dbm3.txt) gives it ($coStart).
# =============================================================================
$coZero = @('is_einv_p2', 'is_production', 'einv_p2_sync_actv')
$coStart = @{ comp_guid = 'rlUnpygPz9k='; guid_day = 'jl49a1j6/40='; guid_dt = 'bweLrQi4sWAGTuCM4mc15A=='; min_start = 'agXAzeHE4JQGTuCM4mc15A=='; min_lastlgin = 'VaPcpvZb4RcGTuCM4mc15A==' }
# where a year database keeps the number of its company
$coCols = @(@('branchs', 'company'), @('slcenters', 'dp_comp'), @('pucenters', 'dp_comp'), @('accbak', 'a_comp'), @('whbins00', 'company'))
$coSame = T 'The same company - nothing to write' 'نفس الشركة - لا حاجة للكتابة'
$coAsk = T 'WRITE or PASTE the 4 lines ...' 'اكتب أو الصق الأسطر الأربعة ...'

# The four lines in any order, with or without a label ("CRN: ..."), as a table from
# Excel or Word (tabs, titles in their own cells) or in one line with | between them. The
# numbers tell themselves apart: a tax ID has 15 digits, a CRN 10; a label goes before
# that. The two names: Arabic letters = the Arabic one, else the English one; a label
# ("English name: ..") goes before that. n = Arabic name (the English one when there is
# no Arabic), e = English name ('' = none), c = CRN, x = tax ID, more = something was left over.
# (it runs in the small window too, so it uses nothing from outside)
function Read-Company([string]$t) {
    $r = @{ n = ''; e = ''; c = ''; x = ''; more = $false }
    $sure = @{ n = $false; e = $false; c = $false; x = $false }      # found beside its own label
    $sureA = $false      # .. and that label said Arabic
    $no = '(\s*(no\.?|nr\.?|num(ber)?\.?|id|\#))*'
    $arab = '[\u0620-\u064A\u066E-\u06D3\uFB50-\uFEFC]'
    # one way of writing: small letters, no hamza on the alef, ya and ta marbuta at the end
    $flat = { param([string]$h) return (((($h.ToLower() -replace '[\u0623\u0625\u0622]', [string][char]0x0627) -replace '\u0649', [string][char]0x064A) -replace '\u0647(?![\u0620-\u064A])', [string][char]0x0629) -replace '\s+', ' ').Trim() }
    # A TITLE is made of the words below only, in any order, with ( ) / - between them:
    # "Company name (English)", "الاسم الإنجليزي للشركة", "VAT Registration Number".
    # 'e' English name, 'a' Arabic name, 'n' name, 'c' CRN, 'x' tax ID, '?' something
    # else, '' = no title. $alone = no ':' behind it.
    $kindOf = { param([string]$h, [bool]$alone)
        $w = @((& $flat $h) -split '[\s()\[\]/|_.,\u060C:=#\-\u2013\u2014]+' | Where-Object { $_ })
        if (($w.Count -eq 0) -or ($w.Count -gt 14)) { return '' }
        $en = 0; $ar = 0; $nm = 0; $tx = 0; $cr = 0; $nr = 0; $org = 0; $co = 0; $rg = 0
        foreach ($v in $w) {
            if ($v -match '^(english|latin|en|و?(ال|بال|ب|لل)?ان[جكق]ليزي\u0629?)$') { $en++ }
            elseif ($v -match '^(arabic|ar|و?(ال|بال|ب|لل)?عربي\u0629?)$') { $ar++ }
            elseif ($v -match '^(name|(ال)?اسم)$') { $nm++ }
            elseif ($v -match '^(vat|tax|trn|tin|(ال|لل)?ضريبي\u0629?|(ال|لل)?ضريبة|(ال)?مميز)$') { $tx++ }
            elseif ($v -match '^(cr|c|r|crn|unified|(ال)?سجل|(ال)?موحد|س|ت)$') { $cr++ }
            elseif ($v -match '^(registration|register|reg|(ال)?تسجيل)$') { $rg++; $nr++ }
            elseif ($v -match '^(number|no|nr|num|id|identification|license|licence|mlsd|account|(ال)?رقم|(ال)?حساب|(ال)?ترخيص)$') { $nr++ }
            elseif ($v -match '^(commercial|(ال)?تجاري)$') { $co++ }
            elseif ($v -match '^(national|value|added|certificate|contract|(ال)?وطني|(ال|لل)?قيمة|(ال)?مضافة|في)$') { }
            elseif ($v -match '^(company|trade|trading|legal|business|seller|customer|client|vendor|supplier|owner|taxpayer|organi[sz]ation|establishment|entity|firm|full|store|shop|registered|of|the|in|language|(ال|لل)?(شركة|مؤسسة|منشاة|مكلف|نشاط|قانوني|عميل|كيان|متجر|محل|كامل|مورد|مالك)|(ال|بال)?لغة|ب)$') { $org++ }
            else { return '' }
        }
        if ($nm -gt 0) { if ($en -and (-not $ar)) { return 'e' }; if ($ar -and (-not $en)) { return 'a' }; return 'n' }
        if (($en + $ar) -gt 0) { if ($alone -and ($w.Count -gt 1)) { return '' }; if ($en -and (-not $ar)) { return 'e' }; if ($ar -and (-not $en)) { return 'a' }; return '' }
        if (($org -gt 0) -and ($nr -eq 0)) { return '' }
        if (($tx -gt 0) -and ($cr -eq 0)) { return 'x' }
        if (($tx -eq 0) -and (($cr -gt 0) -or ($co -and $rg))) { return 'c' }
        if (($nr + $tx) -gt 0) { return '?' }
        return ''
    }
    # lines of a company paper that are never its name: contact lines, headings, greetings, cities
    $other = '@|\bwww\.|https?:|^((e-?)?mail|phone|mobile|mob|tel(ephone)?|fax|whats\s?app|address|city|district|street|country|activity|contact|web\s?site|date|p\.?\s?o\.?\s?box|(ال)?(عنوان|جوال|هاتف|تلفون|فاكس|مدينة|حي|شارع|بريد|موقع|تاريخ)(\s+\S+(?=\s*[:=]))?|العنوان الوطني|البريد الالكتروني|رقم (ال)?(جوال|هاتف))\s*(no\.?|number)?\s*([:=]|$)' +
        '|^((new )?(company|customer|client|business) (details|info|information|data)|new (company|customer|client)|details|info|information|(vat|tax|cr) certificate|hello|hi|thanks|thank you|please|(بيانات|معلومات|تفاصيل)( (ال)?(شركة|عميل|مؤسسة|منشاة|مكلف|سجل))?|(شركة|مؤسسة|عميل) جديدة?|عميل جديد|شهادة .*|السلام عليكم.*|مرحبا|اهلا|شكرا( لك| لكم)?|لو سمحت)[\s:.,!\u060C]*$' +
        '|^(al[- ]?)?(riyadh|jeddah|jiddah|dammam|makkah|mecca|madinah|medina|khobar|jubail|taif|tabuk|abha|buraidah|buraydah|qassim|hail|jazan|jizan|najran|hofuf|ahsa|yanbu|الرياض|جدة|الدمام|مكة( المكرمة)?|المدينة( المنورة)?|الخبر|الجبيل|الطائف|تبوك|ابها|بريدة|القصيم|حائل|جازان|نجران|الاحساء|ينبع|ksa|saudi arabia|kingdom of saudi arabia|السعودية|المملكة العربية السعودية)([\s,\-\u060C]+(ksa|saudi arabia|kingdom of saudi arabia|السعودية|المملكة العربية السعودية))?[\s.,\u060C]*$'
    $lab = @{
        n = 'company|الشركة|المؤسسة|المنشأة'
        c = '(crn|c\.?\s?r\.?|(commercial|company)\s*regist\w*|unified)' + $no + '|(ال)?(رقم\s*)?(ال)?(سجل(\s*(ال)?تجاري)?|موحد)(\s*للمنشأة)?'
        x = '(vat|tax|trn)(\s*(regist\w*|identification))?' + $no + '|(ال)?(رقم\s*)?((ال)?تسجيل\s*)?(ال)?(ضريبي|ضريبة)'
    }
    # between a title and its value on one line
    $sep = '\s*\|\s*|\s+[\-/\u2013\u2014]\s*|[\-/\u2013\u2014]\s+'
    # "title - name", "title / name", "English name Horizon Co": the shortest title counts,
    # so a name made of title words ("National Trading Company") stays whole. A next part is
    # still title only when it says "name" too, or is just the language.
    # Returns kind + name, or nothing.
    $cut = { param([string]$h0)
        $ms = @([regex]::Matches($h0, $sep)); $i = 0
        # "English name National Trading - Branch 2": the name began before the dash
        if ($ms.Count) {
            $w0 = @($h0.Substring(0, $ms[0].Index) -split '\s+')
            for ($i = 2; $i -lt $w0.Count; $i++) {
                $a = $w0[0..($i - 1)] -join ' '; $z0 = & $kindOf $a $true
                if ((@('e', 'a') -contains $z0) -and ((& $flat $a) -match '\bname\b|اسم')) {
                    $b = & $flat ($w0[$i..($w0.Count - 1)] -join ' ')
                    if (($b -notmatch '\bname\b|اسم|^(of|in|the|لل|باللغة|[(/\-])') -and ((($w0.Count - $i) -ge 2) -or ($b -match '^(شركة|مؤسسة|محل|متجر)$'))) { return @($z0, (($h0 -split '\s+' | Select-Object -Skip $i) -join ' ')) }
                    break
                }
            }
            $i = 0
        }
        if ($ms.Count -and ((& $flat $h0.Substring(0, $ms[0].Index)) -match '\bname\b|اسم') -and (& $kindOf $h0.Substring(0, $ms[0].Index) $true)) {
            for (; $i -lt $ms.Count; $i++) {
                $a = $ms[$i].Index + $ms[$i].Length; $b = $h0.Length; if (($i + 1) -lt $ms.Count) { $b = $ms[$i + 1].Index }
                if ($a -gt $b) { return @() }
                $v0 = $h0.Substring($a, $b - $a); $z0 = & $kindOf $v0 $true
                if (((& $flat $v0) -match '\bname\b|اسم') -or (@('e', 'a') -contains $z0)) { if ($z0) { continue } }
                $z0 = & $kindOf $h0.Substring(0, $ms[$i].Index) $true
                if (@('e', 'a', 'n') -contains $z0) { return @($z0, $h0.Substring($a)) }
                return @()
            }
            return @()
        }
        $w0 = @($h0 -split '\s+')
        for ($i = 1; ($i -lt $w0.Count) -and ($i -le 6); $i++) {
            $a = $w0[0..($i - 1)] -join ' '; $z0 = & $kindOf $a $true
            if ((@('e', 'a') -contains $z0) -and ((& $flat $a) -match '\bname\b|اسم')) {
                $b = $w0[$i..($w0.Count - 1)] -join ' '
                # (nothing but title words behind it: a name only when it looks like one)
                if ((& $kindOf $h0 $true) -and ((($w0.Count - $i) -lt 2) -or ((& $flat $b) -match '\bname\b|اسم|^(of|in|the|لل|باللغة|[(/\-])'))) { return @() }
                return @($z0, $b)
            }
        }
        return @()
    }
    $t = ($t -replace '[\u200B-\u200F\u202A-\u202E\u2066-\u2069\uFEFF]', '') -replace '\u00A0', ' '
    $t = $t.Trim()
    # bold, italic and struck text of WhatsApp: *name*, _name_, ~name~
    foreach ($m in @('\*', '_', '~')) { $t = $t -replace ('(?<![\w*])' + $m + '(?=\S)([^*_~\r\n]*?\S)' + $m + '(?![\w*])'), '$1' }
    # Excel puts a cell with more than one line between quotes
    foreach ($m in @([regex]::Matches($t, '(?<=^|[\t\n])"((?:[^"]|"")*[\r\n](?:[^"]|"")*)"(?=[\t\r\n]|$)'))) { $t = $t.Replace($m.Value, $m.Groups[1].Value.Replace('""', '"')) }
    $l = @($t -split '[\r\n\t\u000B\u2028\u2029]+' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($l.Count -eq 1) { $l = @($l[0] -split '[|;\u061B]' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
    # rows of a drawn table (| title | value |), and marks of a list in front of the lines
    $l = @($l | ForEach-Object { if ($_ -match '^\|.*\|$') { $_ -split '\|' } else { $_ } } | ForEach-Object { ($_ -replace '^\s*([\u2022\u25CF\u25AA\u25E6*]\s*|[\-\u2013]\s+)(?=\S)', '').Trim() } | Where-Object { $_ -and ($_ -notmatch '^[:\-\s]+$') })
    $mk = '^\(?[1-9\u0661-\u0669\u06F1-\u06F9]\s?[.)\-](?![0-9\u0660-\u0669\u06F0-\u06F9])\s*(?=\S)|^\(?[1-9\u0661-\u0669\u06F1-\u06F9]\s?[.)\-]\s+(?=\S)'
    if (@($l | Where-Object { $_ -match $mk }).Count -ge 2) { $l = @($l | ForEach-Object { $_ -replace $mk, '' -replace '^\(?[1-9\u0661-\u0669\u06F1-\u06F9]\s?[.)\-](?=[0-9\u0660-\u0669\u06F0-\u06F9]{10})', '' }) }
    # CRN and tax ID beside each other on one line become two lines
    $l = @(foreach ($p in $l) {
        $q = $p
        for ($i = 0; $i -lt 10; $i++) { $q = $q.Replace([string][char](0x0660 + $i), [string]$i).Replace([string][char](0x06F0 + $i), [string]$i) }
        $ms = @([regex]::Matches($q, '(?<![0-9])([0-9]{10}|3[0-9]{13}3)(?![0-9])')); $h = ($q -replace '[0-9]{10,15}', ' ').Trim()
        if (($ms.Count -eq 2) -and ($ms[0].Length -ne $ms[1].Length) -and ((& $kindOf $h $false) -or ($h -notmatch '[\p{L}0-9]'))) { $i = $ms[0].Index + $ms[0].Length; $p.Substring(0, $i); $p.Substring($i).Trim([char[]]' -|/,;') } else { $p }
    })
    $next = ''; $row = 0; $maybe = ''      # a title in a cell of its own says what the next cell is
    foreach ($p in $l) {
        # Arabic digits count as digits, but the name keeps the ones it was written with
        $q = $p
        for ($i = 0; $i -lt 10; $i++) { $q = $q.Replace([string][char](0x0660 + $i), [string]$i).Replace([string][char](0x06F0 + $i), [string]$i) }
        $k = ''; $two = @(); if ($q -notmatch '[:=]\s*[^\s:=]') { $two = @(& $cut $p); if ($two.Count -ne 2) { $k = & $kindOf $q $true } }
        if ((-not $k) -and ($two.Count -ne 2)) { foreach ($z in @('n', 'c', 'x')) { if ($q -match ('^(?i)(' + $lab[$z] + ')\s*[:=.\-]?$')) { $k = $z; break } } }
        if ($k) { $row++; $next = $k; if (($row -gt 1) -or ($k -eq '?')) { $next = '' }; continue }
        $row = 0
        $num = ''
        foreach ($m in [regex]::Matches($q, '[0-9](?:[ \-]?[0-9])*')) { $v = $m.Value -replace '[ \-]', ''; if ($v.Length -gt $num.Length) { $num = $v } }
        $rest = $q -replace '[0-9](?:[ \-]?[0-9])*', ' '
        $isX = $rest -match '(?i)\bVAT|\bTAX|\bTRN\b|\bTIN\b|\bV\.\s?A\.\s?T|\bT\.\s?R\.\s?N|ضريب|القيمة المضافة|المميز'
        $isC = $rest -match '(?i)\bC\s?[./]?\s?R\b|\bCRN\b|regist|سجل|موحد|(?<![\u0620-\u064A])س\s*[./]?\s*ت(?![\u0620-\u064A])'
        $only = (($rest -replace '[\s:;.,\-#()=/|\u060C]+', '') -eq '')
        $own = $false
        $tk = & $kindOf $rest $false      # the words beside the number are a title of a number
        if (($num.Length -ge 5) -and ($only -or $isX -or $isC -or (@('c', 'x', '?') -contains $tk))) {
            if ($isX) { $k = 'x'; $own = $true } elseif ($isC) { $k = 'c'; $own = $true }
            elseif (($tk -eq 'c') -or ($tk -eq 'x')) { $k = $tk; $own = $true }
            elseif (($next -eq 'c') -or ($next -eq 'x')) { $k = $next; $own = $true }
            elseif ($num.Length -gt 12) { $k = 'x' } else { $k = 'c' }
        } else {
            $num = $p; $kind = ''
            # "title: name"
            if ($p -match '^(?<h>[^:=]+)[:=]\s*(?<v>.+)$') { $h = $Matches['h']; $v = $Matches['v']; $kind = & $kindOf $h $false; if ($kind) { $num = $v } }
            if ((-not $kind) -and ($p -match ('^(?i)(' + $lab.n + ')\s*[:=]\s*(?<v>.+)$'))) { $num = $Matches['v']; $kind = 'n' }
            if (-not $kind) {
                $two = @(& $cut $p)
                if ($two.Count -eq 2) { $kind = $two[0]; $num = $two[1] }
                elseif ((& $flat $p) -match '^(company name|trade name|(ال)?اسم (ال)?(شركة|مؤسسة|منشاة|تجاري|عميل)) \S') { $kind = 'n'; $num = @($p -split '\s+' | Select-Object -Skip 2) -join ' '; $r.more = $true }
                elseif ($p -match ('^(?i)(' + $lab.n + ')\s*(\||\s[\-/\u2013\u2014]\s|[\-/\u2013\u2014]\s)\s*(?<v>.+)$')) { $kind = 'n'; $num = $Matches['v']; $r.more = $true }
                elseif ((& $flat $p) -match '^(name|الاسم) \S|^(english|arabic|latin)\s+[\-/]\s') { $r.more = $true }
            }
            if (@('c', 'x', '?') -contains $kind) { $r.more = $true; $next = ''; continue }      # "CRN: later"
            $own = ($kind -ne '')
            $isA = $num -match $arab
            # a title in the line before: when the letters say otherwise its own cell was empty
            if ((-not $own) -and $next) {
                if (($next -eq 'n') -or (($next -eq 'e') -and (-not $isA)) -or (($next -eq 'a') -and $isA)) { $kind = $next; $own = $true }
            }
            if ((-not $own) -and ((& $flat $p) -match $other)) { $r.more = $true; $next = ''; if ((-not $maybe) -and ($p -notmatch '[:=]|@\S+\.')) { $maybe = $p }; continue }
            # not sure: a sign of another kind of line is in it
            if ((-not $own) -and ($p -match '(?i)[:=]|\bnumber\b|\bregistration\b|\bVAT\b|رقم|ضريبة|الضريب|السجل التجار')) { $r.more = $true }
            if ($kind -eq 'e') { $k = 'e' } elseif ($kind -eq 'a') { $k = 'n' } elseif ($isA) { $k = 'n' } else { $k = 'e' }
            $num = ($num.Replace('|', ' - ') -replace '[\u0000-\u001F]', ' ' -replace '\s+', ' ' -replace '[\s,;\u060C\u061B]+$', '').Trim()
            if ($num -notmatch '\p{L}') { $r.more = $true; $next = ''; continue }
            if ($kind -eq 'a') { $sureA = $true }
        }
        $next = ''
        if (-not $r[$k]) { $r[$k] = $num; $sure[$k] = $own }
        elseif ($r[$k] -cne $num) { $r.more = $true; if ($own -and (-not $sure[$k])) { $r[$k] = $num; $sure[$k] = $true } }
    }
    if ((-not $r.n) -and (-not $r.e) -and $maybe) { $maybe = ($maybe.Replace('|', ' - ') -replace '\s+', ' ').Trim(); if ($maybe -match $arab) { $r.n = $maybe } else { $r.e = $maybe } }
    # both names on one line: Arabic letters on one side only, Latin letters on the other
    if ($r.n -and (-not $r.e) -and (-not $sureA)) {
        $two = @()
        foreach ($m in [regex]::Matches($r.n, $sep)) { $two += , @($r.n.Substring(0, $m.Index), $r.n.Substring($m.Index + $m.Length)) }
        if ($r.n -match '^(?<h>[^()]+)\((?<v>[^()]+)\)$') { $two += , @($Matches['h'], $Matches['v']) }
        foreach ($z in $two) {
            $h = $z[0].Trim(); $v = $z[1].Trim()
            if (($h -match $arab) -and ($h -notmatch '[A-Za-z]') -and ($v -match '[A-Za-z]{2}') -and ($v -notmatch $arab)) { $r.n = $h; $r.e = $v; break }
            if (($v -match $arab) -and ($v -notmatch '[A-Za-z]') -and ($h -match '[A-Za-z]{2}') -and ($h -notmatch $arab)) { $r.n = $v; $r.e = $h; break }
        }
    }
    if (-not $r.n) { $r.n = $r.e }
    return $r
}
function Company-Good($r) { return ([bool]$r.n -and ($r.n.IndexOf('|') -lt 0) -and ($r.c -match '^[0-9]{10}$') -and ($r.x -match '^3[0-9]{13}3$')) }
# one line for the list of the form, and back
function Company-Line($r) { $e = ''; if ($r.e) { $e = '  |  EN ' + $r.e + [string][char]0x200E }; return $r.n + [string][char]0x200E + $e + '  |  CRN ' + $r.c + '  |  VAT ' + $r.x }
function Company-Of([string]$s) {
    if ($s -match '^([^|]+?)\u200E?\s*\|(\s*EN (?<e>[^|]+?)\u200E?\s*\|)?\s*CRN (?<c>[0-9]{10})\s*\|\s*VAT (?<x>3[0-9]{13}3)$') { return @{ n = $Matches[1].Trim(); e = ([string]$Matches['e']).Trim(); c = $Matches['c']; x = $Matches['x']; more = $false } }
    return $null
}
# the lines for the window again (with labels only when they are not understood without)
function Company-Text($r) {
    $e = $r.e; if ($e -ceq $r.n) { $e = '' }
    $t = (@($r.n, $e, $r.c, $r.x) | Where-Object { $_ }) -join "`r`n"
    $z = Read-Company $t
    if (($z.n -ceq $r.n) -and ($z.e -ceq $r.e) -and ($z.c -ceq $r.c) -and ($z.x -ceq $r.x)) { return $t }
    $l = @(); if ($e -or (-not $r.e)) { $l += 'Arabic name: ' + $r.n }; if ($r.e) { $l += 'English name: ' + $r.e }
    return (($l + @(('CRN: ' + $r.c), ('VAT: ' + $r.x))) -join "`r`n")
}

# THE SMALL WINDOW: four lines written or pasted at once. What was copied is already
# in it when it looks right. Below it what was understood; OK only when they are
# good (a missing English or Arabic name is only said). Returns the lines, '' = cancelled.
# (its own thread: the clipboard needs STA, which PowerShell 2.0 does not give)
$coWin = @'
param($fn, $pre)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Set-Item function:Read-Company ([ScriptBlock]::Create($fn))
if (-not $pre) {
    try { $c = [string][System.Windows.Forms.Clipboard]::GetText(); if ($c.Length -lt 2000) { $r = Read-Company $c; if ($r.n -and (-not $r.more) -and ($r.c.Length -eq 10) -and ($r.x.Length -eq 15)) { $pre = $c } } } catch { }
}
$f = New-Object System.Windows.Forms.Form
$f.Text = 'New company  |  شركة جديدة'
$f.AutoScaleMode = 'None'
$f.ClientSize = New-Object System.Drawing.Size(600, 396)
$f.FormBorderStyle = 'FixedDialog'; $f.MaximizeBox = $false; $f.MinimizeBox = $false
$f.StartPosition = 'CenterScreen'; $f.TopMost = $true; $f.ShowInTaskbar = $true
$f.Font = New-Object System.Drawing.Font('Segoe UI', 13.3, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$h = New-Object System.Windows.Forms.Label
$h.SetBounds(14, 10, 572, 44)
$h.Text = "Paste the 4 lines at once, in any order: Arabic name, English name, CRN, tax ID`r`nالصق الأسطر الأربعة معاً بأي ترتيب: الاسم العربي، الإنجليزي، السجل، الرقم الضريبي"
$b = New-Object System.Windows.Forms.TextBox
$b.Multiline = $true; $b.AcceptsReturn = $true; $b.ScrollBars = 'Vertical'; $b.SetBounds(14, 60, 572, 104)
$s = New-Object System.Windows.Forms.Label
$s.SetBounds(14, 174, 572, 168); $s.UseMnemonic = $false
$ok = New-Object System.Windows.Forms.Button
$ok.Text = 'OK  |  موافق'; $ok.SetBounds(330, 352, 124, 32); $ok.DialogResult = 'OK'
$no = New-Object System.Windows.Forms.Button
$no.Text = 'Cancel  |  إلغاء'; $no.SetBounds(462, 352, 124, 32); $no.DialogResult = 'Cancel'
$show = {
    $r = Read-Company $b.Text
    $yes = [string][char]0x2714; $miss = [string][char]0x2716; $lr = [string][char]0x200E
    # (one name only: it is written in both places, and that is said)
    $one = ''; $ar = $r.n; $en = $r.e
    if ($r.n -and (-not $r.e)) { $one = 'No English name: the Arabic name is used for both.  |  لا يوجد اسم إنجليزي: يُستخدم العربي للاثنين.' }
    elseif ($r.n -and ($r.e -ceq $r.n)) { $one = 'No Arabic name: the English name is used for both.  |  لا يوجد اسم عربي: يُستخدم الإنجليزي للاثنين.'; $ar = '' }
    $a = $miss + '  Arabic name  |  الاسم العربي' + $lr + ':  '; if ($ar) { $a = $yes + $a.Substring(1) + $ar + $lr }
    $e = $miss + '  English name  |  الاسم الإنجليزي' + $lr + ':  '; if ($en) { $e = $yes + $e.Substring(1) + $en + $lr }
    $g1 = $r.c -match '^[0-9]{10}$'; $g2 = $r.x -match '^3[0-9]{13}3$'; $g0 = [bool]$r.n -and ($r.n.IndexOf('|') -lt 0)
    $c = $miss + '  CRN  |  السجل التجاري' + $lr + ':  ' + $r.c; if ($g1) { $c = $yes + $c.Substring(1) } else { $c += '   (10 digits | أرقام)' }
    $x = $miss + '  Tax ID  |  الرقم الضريبي' + $lr + ':  ' + $r.x; if ($g2) { $x = $yes + $x.Substring(1) } else { $x += '   (15 digits, 3 ... 3 | رقماً)' }
    $m = $one; if ($r.more) { if ($m) { $m += "`r`n" }; $m += 'There was more text - only these are used. Check them.  |  يوجد نص آخر - تُستخدم هذه فقط. راجعها.' }
    $s.Text = $a + "`r`n" + $e + "`r`n" + $c + "`r`n" + $x + "`r`n" + $m
    $ok.Enabled = ($g0 -and $g1 -and $g2)
    if ($ok.Enabled -and $m) { $s.ForeColor = [System.Drawing.Color]::Chocolate } elseif ($ok.Enabled) { $s.ForeColor = [System.Drawing.Color]::DarkGreen } else { $s.ForeColor = [System.Drawing.Color]::Firebrick }
}
$b.Add_TextChanged($show)
$f.Controls.AddRange(@($h, $b, $s, $ok, $no))
$f.CancelButton = $no
$b.Text = (@($pre -split '[\r\n]+') -join "`r`n").Trim()
& $show
# the program starts PowerShell hidden, and Windows hides the first window of it too
$f.Add_Shown({ $f.Visible = $true; $f.WindowState = 'Normal'; $f.Activate(); [void]$b.Focus(); $b.SelectAll() })   # (all marked: Ctrl+V puts the new lines in place of it)
$k = $f.ShowDialog()
if ($k -eq 'OK') { $b.Text } else { '' }
$f.Dispose()
'@
function Ask-Company([string]$pre) {
    $rs = [System.Management.Automation.Runspaces.RunspaceFactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'; $rs.ThreadOptions = 'ReuseThread'; $rs.Open()
    $ps = [System.Management.Automation.PowerShell]::Create()
    try {
        $ps.Runspace = $rs
        [void]$ps.AddScript($coWin).AddArgument([string]${function:Read-Company}).AddArgument($pre)
        $o = @($ps.Invoke())
        if ($o.Count -eq 0) { if ($ps.Streams.Error.Count -gt 0) { throw $ps.Streams.Error[0].Exception }; return '' }
        return [string]$o[$o.Count - 1]
    } finally { $ps.Dispose(); $rs.Close() }
}
# the last company that was written, for "Cancel" (the form only sends what is chosen)
$coFile = Join-Path $OutDir 'new-company.txt'
# the number this file put in the form itself: only that one is changed again with the source
$noFile = Join-Path $OutDir 'new-company-no.txt'
function Set-Company($r) {
    if ($r) { $x = Company-Line $r; Set-Choices 'cinfo' @($coSame, $coAsk, $x); Set-Field 'cinfo' $x } else { Set-Choices 'cinfo' @($coSame, $coAsk); Set-Field 'cinfo' $coSame }
    try { if ($r) { [System.IO.File]::WriteAllText($coFile, (Company-Line $r)) } elseif (Test-Path -LiteralPath $coFile) { [System.IO.File]::Delete($coFile) } } catch { }
}
# every company number that is taken: number -> where it was found
function Used-Numbers([string]$m) {
    $u = @{}
    foreach ($t in @('companys', 'years')) {
        if ($m -and (SqlVal ("SELECT OBJECT_ID(N'dbo." + $t + "')") $m)) { foreach ($r in (SqlRows ('SELECT DISTINCT comp_id FROM dbo.' + $t) $m)) { $k = ([string]$r.comp_id).Trim().PadLeft(2, '0'); if (-not $u.ContainsKey($k)) { $u[$k] = $m + '.' + $t } } }
    }
    # (the renamed copy of a try that failed does not hold its number: it can be tried again)
    foreach ($r in (SqlRows "SELECT name FROM sys.databases WHERE name LIKE N'db[0-9][0-9]y[0-9][0-9][0-9][0-9]%' AND name NOT LIKE N'%[_]failed[_]%'")) { $k = ([string]$r.name).Substring(2, 2); if (-not $u.ContainsKey($k)) { $u[$k] = [string]$r.name } }
    return $u
}
function Free-Number($u) { for ($i = 1; $i -lt 100; $i++) { if (-not $u.ContainsKey($i.ToString('00'))) { return $i.ToString('00') } }; return '' }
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
    # ---- the company number, and what was written for a new company
    $cc = $cur.Substring(2, 2)
    $chg = [string]$V['_changed']
    $have = Company-Of ([string]$V['cinfo'])
    $num = ([string]$V['comp']).Trim()
    $mine = ''
    try { if ($chg -and (Test-Path -LiteralPath $noFile)) { $mine = [System.IO.File]::ReadAllText($noFile).Trim() } } catch { }
    if ((-not $num) -or ($num -eq $mine)) { $num = $cc; $typed = $false } else { $typed = $true }
    if ($chg -eq '') { $have = $null }
    elseif ($V['cinfo'] -eq $coAsk) {
        $have = $null
        try { if (Test-Path -LiteralPath $coFile) { $have = Company-Of ([System.IO.File]::ReadAllText($coFile)) } } catch { }
        $pre = ''; if ($have) { $pre = Company-Text $have }
        try { $r = Read-Company (Ask-Company $pre); if (Company-Good $r) { $have = $r } } catch { Warn ($_.Exception.GetBaseException().Message) }
    }
    if ($have -and ($num -eq $cc)) {
        # details of another company need another number: the first free one, to be changed as wished
        try { $f = Free-Number (Used-Numbers (Get-Master $cur)); if ($f) { $num = $f; $typed = $false; Info ((T 'New company number (you can change it):' 'رقم الشركة الجديدة (يمكنك تغييره):') + ' ' + $f) } } catch { }
    }
    if ((-not $have) -and ($chg -eq 'cinfo') -and ($V['cinfo'] -eq $coSame)) { $num = $cc; $typed = $false }
    if (-not $typed) { try { [System.IO.File]::WriteAllText($noFile, $num) } catch { } }
    Set-Field 'comp' $num
    Set-Company $have
    if ($have) { Info ((T 'New company:' 'شركة جديدة:') + '  ' + (Company-Line $have)) }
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
$srcComp = $src.Substring(2, 2)
$oldYear = $src.Substring(5)
$comp = ([string]$V['comp']).Trim()
for ($i = 0; $i -lt 10; $i++) { $comp = $comp.Replace([string][char](0x0660 + $i), [string]$i) }
if (-not $comp) { $comp = $srcComp }
if (($comp -notmatch '^[0-9]{1,2}$') -or (([int]$comp -eq 0) -and ($comp.PadLeft(2, '0') -ne $srcComp))) { Stop-Bad (T 'Write the company number with 2 digits, 01 to 99.' 'اكتب رقم الشركة برقمين من 01 إلى 99.') }
$comp = $comp.PadLeft(2, '0')
$newCo = ($comp -ne $srcComp)      # $comp = the company of the NEW year, $srcComp = of the old one
$co = Company-Of ([string]$V['cinfo'])
if ($co -and (-not $newCo)) { Stop-Bad ((T 'You wrote a new company, but the company number is still the old one. Write a new number, or choose "The same company":' 'كتبت بيانات شركة جديدة لكن رقم الشركة ما زال القديم. اكتب رقماً جديداً أو اختر "نفس الشركة":') + ' ' + $srcComp) }
if ($newCo) {
    if ([int]$year -lt [int]$oldYear) { Stop-Bad (T 'The year of the new company must not be before the year it is copied from.' 'يجب ألا تكون سنة الشركة الجديدة قبل السنة المنسوخ منها.') }
} elseif ([int]$year -le [int]$oldYear) { Stop-Bad (T 'The new year must be after the year it is copied from.' 'يجب أن تكون السنة الجديدة بعد السنة المنسوخ منها.') }
$new = 'db' + $comp + 'y' + $year
if (SqlVal ('SELECT DB_ID(' + (N $new) + ')')) { Stop-Bad ((T 'This year already exists and is never overwritten:' 'هذه السنة موجودة ولا تتم الكتابة فوقها أبداً:') + ' ' + $new) }
$like = @(SqlRows ('SELECT name FROM sys.databases WHERE name LIKE ' + (N ($new + '[_]%')) + ' ORDER BY name') | ForEach-Object { [string]$_.name })
if ($like.Count -gt 0) { Warn ((T 'Other databases carry this year in their name (an earlier try?). They are not touched:' 'قواعد أخرى تحمل هذه السنة في اسمها (محاولة سابقة؟). لن يتم المساس بها:') + ' ' + ($like -join ', ')) }
$newer = @($years | Where-Object { ($_.Substring(2, 2) -eq $srcComp) -and ([int]$_.Substring(5) -gt [int]$src.Substring(5)) })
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
if ($newCo) {
    $m2 = "SELECT CASE WHEN OBJECT_ID(N'dbo.companys', N'U') IS NOT NULL THEN COL_LENGTH(N'dbo.companys', N'"
    if ((-not (SqlVal ($m2 + "comp_name') END") $mst)) -or (-not (SqlVal ($m2 + "tax_no') END") $mst))) { Stop-Bad (T 'This TreeSoft version has no list of companies (companys) that can be used.' 'لا توجد في هذه النسخة قائمة شركات (companys) يمكن استخدامها.') }
    # a number that is used anywhere is never touched
    $usedNo = Used-Numbers $mst
    if ($usedNo.ContainsKey($comp)) { Stop-Bad ((T 'This company number is already used and is never overwritten:' 'رقم الشركة هذا مستخدم ولا تتم الكتابة فوقه أبداً:') + ' ' + $comp + '  (' + $usedNo[$comp] + ')   ' + (T 'The first free number:' 'أول رقم متاح:') + ' ' + (Free-Number $usedNo)) }
    if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.companys WHERE comp_id = ' + (N $srcComp)) $mst) -ne 1) { Stop-Bad ((T 'The old company is not in the list of companies, so a new one cannot be made from it:' 'الشركة القديمة غير موجودة في قائمة الشركات، فلا يمكن إنشاء شركة جديدة منها:') + ' ' + $srcComp) }
    # these lines are needed: the small window asks for them if they are missing
    if (-not $co) {
        if ($Phase -eq 'Run') { Stop-Bad (T 'The new company needs its Arabic and English name, CRN and tax ID.' 'الشركة الجديدة تحتاج إلى الاسم العربي والإنجليزي والسجل التجاري والرقم الضريبي.') }
        Step (T 'Write or paste the Arabic name, English name, CRN and tax ID of the new company in the small window' 'اكتب أو الصق الاسم العربي والإنجليزي للشركة الجديدة والسجل والرقم الضريبي في النافذة الصغيرة')
        $r = Read-Company (Ask-Company '')
        if (-not (Company-Good $r)) { Stop-Bad (T 'The new company needs its Arabic and English name, CRN and tax ID.' 'الشركة الجديدة تحتاج إلى الاسم العربي والإنجليزي والسجل التجاري والرقم الضريبي.') }
        $co = $r
        Set-Company $co
    }
    # how many letters the two name columns take
    $coLen = @{ comp_name = 0; comp_ename = 0 }
    foreach ($r in (SqlRows "SELECT name, CAST(max_length AS int) / CASE WHEN system_type_id IN (231, 239) THEN 2 ELSE 1 END AS n FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.companys') AND name IN (N'comp_name', N'comp_ename')" $mst)) { $coLen[([string]$r.name).ToLower()] = [int]$r.n }
    $m2 = $coLen['comp_name']
    if (($m2 -gt 0) -and ($co.n.Length -gt $m2)) { Stop-Bad ((T 'The company name is too long. Letters allowed:' 'اسم الشركة طويل جداً. الحروف المسموحة:') + ' ' + $m2) }
    # the English name; none = the other name, cut when that column is shorter
    $m2 = $coLen['comp_ename']
    $coEn = $co.n; if ($co.e) { $coEn = $co.e }
    if (($m2 -gt 0) -and ($coEn.Length -gt $m2)) {
        if ($co.e -and ($co.e -cne $co.n)) { Stop-Bad ((T 'The English name is too long. Letters allowed:' 'الاسم الإنجليزي طويل جداً. الحروف المسموحة:') + ' ' + $m2) }
        $coEn = $coEn.Substring(0, $m2).Trim()
    }
}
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
        # (the files of an earlier try that failed: that copy is attached under its own name,
        # the new files get another name beside them)
        if (SqlVal ('SELECT TOP 1 1 FROM sys.master_files WHERE physical_name = ' + (N ($d + '\' + $x)) + ' AND DB_NAME(database_id) LIKE ' + (N ($new.Replace('_', '[_]') + '[_]failed[_]%')))) { continue }
        if (Server-HasFile ($d + '\' + $x)) { Stop-Bad ((T 'A database file with the new name already exists - maybe a detached year with data. Nothing was done. Attach it if it is the real year, otherwise move it away first:' 'يوجد ملف قاعدة بيانات بالاسم الجديد - ربما سنة مفصولة فيها بيانات. لم يتم عمل شيء. أرفقها إن كانت السنة الحقيقية وإلا انقلها أولاً:') + ' ' + $d + '\' + $x) }
    }
}

# the dates the new year accepts, from the row of the old year
$row = @(SqlRows ('SELECT TOP 1 * FROM dbo.years WHERE comp_id = ' + (N $srcComp) + ' ORDER BY CASE WHEN yrcode = ' + (N $oldYear) + ' THEN 0 ELSE 1 END, yrcode DESC') $mst)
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

# a NEW company starts its own chain of e-invoices: neither the chain nor the send log of
# the old company may be in it, whatever is ticked
if ($newCo) { foreach ($t in @('pos_hash', 'pos_esend')) { if (($kill -notcontains $t) -and (SqlVal ('SELECT OBJECT_ID(N''dbo.' + $t + ''', N''U'')') $src)) { [void]$kill.Add($t) } } }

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

if ($newCo) {
    $mark = [string][char]0x200E
    $nowName = $co.n + $mark + ' (' + $comp + ')'
    Plan ((T 'NEW COMPANY:' 'شركة جديدة:') + '  ' + $nowName + '   ' + $year)
    Plan ('    ' + (T 'English name:' 'الاسم الإنجليزي:') + $mark + '  ' + $coEn + $mark)
    if (-not $co.e) { Warn (T 'No English name was written, so the Arabic name is used for both.' 'لم يُكتب اسم إنجليزي، لذلك يُستخدم الاسم العربي للاثنين.') }
    elseif ($co.e -ceq $co.n) { Warn (T 'No Arabic name was written, so the English name is used for both.' 'لم يُكتب اسم عربي، لذلك يُستخدم الاسم الإنجليزي للاثنين.') }
    Plan ('    CRN:  ' + $co.c + '      ' + $mark + 'Tax ID:  ' + $co.x)
    Plan (T ('Copied from:  ' + $yrName[$src] + '   ' + $oldYear) 'منسوخة من')
    Plan (T ('New row in ' + $mst + '.dbo.companys: ' + $comp + '. The row of company ' + $srcComp + ' stays exactly as it is.') 'سطر جديد في جدول الشركات، وسطر الشركة القديمة يبقى كما هو تماماً')
    $coHas = @{}
    foreach ($r in (SqlRows "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.companys')" $mst)) { $coHas[([string]$r.name).ToLower()] = 1 }
    Plan ('    ' + (T 'E-invoice of the new company (is_einv_p2, is_production) = 0 until you link it' 'الربط مع الزكاة للشركة الجديدة (is_einv_p2, is_production) = 0 حتى تربطها'))
    Plan ('    ' + (T 'Everything else in the row is copied, also the activation' 'كل ما عدا ذلك في السطر يُنسخ، حتى التفعيل'))
    Plan ('    ' + (T 'Change these in TreeSoft afterwards: address, phone, logo, branch names' 'غيّر هذه بعد ذلك من تري سوفت: العنوان والهاتف والشعار وأسماء الفروع'))
    Plan ('    ' + (T 'The ZATCA certificate in it is still the one of the OLD company: link the new company before you turn the sending on' 'شهادة الزكاة فيه ما زالت للشركة القديمة: اربط الشركة الجديدة قبل تشغيل الإرسال'))
    if ($co.e -and (-not $coHas.ContainsKey('comp_ename'))) { Warn (T 'This TreeSoft version has no place for the English name (companys.comp_ename), so it is not saved.' 'لا يوجد في هذه النسخة مكان للاسم الإنجليزي (companys.comp_ename) فلن يُحفظ.') }
    if (-not $coHas.ContainsKey('other_id')) { Warn (T 'This TreeSoft version has no place for the CRN (companys.other_id), so it is not saved.' 'لا يوجد في هذه النسخة مكان للسجل التجاري (companys.other_id) فلن يُحفظ.') }
    $twin = @(SqlRows ('SELECT comp_id FROM dbo.companys WHERE LTRIM(RTRIM(tax_no)) = ' + (N $co.x)) $mst | ForEach-Object { ([string]$_.comp_id).Trim() })
    if ($twin.Count -gt 0) { Warn ((T 'Another company already has this tax ID - is it right?' 'شركة أخرى لها نفس الرقم الضريبي - هل هو صحيح؟') + ' ' + ($twin -join ', ')) }
    # nothing of the old company's business should be in the new one
    $left = @()
    foreach ($x in @(@('d_sales', 'sales invoices'), @('d_purch', 'purchase invoices'), @('d_pos', 'point of sale'), @('d_sto', 'stock movements'), @('d_acc', 'vouchers'), @('d_offer', 'quotations'), @('d_ttk', 'item orders'), @('d_shift', 'cashier shifts'))) { if ($V[$x[0]] -ne '1') { $left += $x[1] } }
    if ($V['bal'] -ne 'zero') { $left += 'balances' }
    if ($V['stock'] -ne 'zero') { $left += 'stock quantities' }
    if ($left.Count -gt 0) { Warn ((T 'The new company will START WITH THIS from the old company:' 'ستبدأ الشركة الجديدة بهذه البيانات من الشركة القديمة:') + ' ' + ($left -join ', ')) }
    if ($V['serial'] -ne 'restart') { Plan ('    ' + (T 'Its document numbers go on from the old company. For a new company "Start again from 1" is usual.' 'أرقام مستنداتها تكمل من الشركة القديمة. المعتاد لشركة جديدة: "تبدأ من 1".')) }
} else {
    $nowName = $yrName[$src]
    Plan ('Company:  ' + $yrName[$src] + '   ' + $oldYear + '  ->  ' + $year + '  |  الشركة')
}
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
$lnk = @(Get-Links $src $year $srcComp $comp)
if ($lnk.Count -gt 0) {
    if ($newCo) { Plan (T ('Server and server links (server, server_links) - the YEAR in db changes, and company ' + $srcComp + ' becomes ' + $comp + ':') ('السيرفر وروابط السيرفرات (server, server_links) - تتغير السنة في db، ورقم الشركة ' + $srcComp + ' يصبح ' + $comp + ':')) }
    else { Plan (T 'Server and server links of the new year (server, server_links) - only the YEAR in db changes, the company number stays:' 'السيرفر وروابط السيرفرات في السنة الجديدة (server, server_links) - تتغير السنة فقط في db ويبقى رقم الشركة:') }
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
    if ($odd -lt $lnk.Count) {
        if ($newCo) { Plan ('    ' + (T ('Company ' + $comp + ' with the year ' + $year + ' must be opened on those servers too, or the link will not find its database.') ('يجب فتح الشركة ' + $comp + ' وسنة ' + $year + ' على تلك السيرفرات أيضاً وإلا فلن يجد الرابط قاعدته.'))) }
        else { Plan ('    ' + (T ('The year ' + $year + ' must be opened on those servers too, or the link will not find its database.') ('يجب فتح سنة ' + $year + ' على تلك السيرفرات أيضاً وإلا فلن يجد الرابط قاعدته.'))) }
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
if ($newCo) { $bf = $bak + '\' + $src + '_for-' + $new + '_' + $stamp + '.bak' }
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

    # ---- the links to other servers
    $all = @(Get-Links $new $year $srcComp $comp)
    $lk = @($all | Where-Object { $_.n -and ($_.o -cne $_.n) })
    if ($lk.Count -gt 0) {
        Step (T 'Server and server links: db' 'السيرفر وروابط السيرفرات: db')
        foreach ($t in @($lk | ForEach-Object { $_.t } | Sort-Object -Unique)) {
            $x = Link-New $year $srcComp $comp
            [void](Sql ('UPDATE dbo.' + $t + ' SET db = ' + $x + ' WHERE ' + $lnkIs + ' AND LTRIM(RTRIM(db)) COLLATE Latin1_General_BIN <> (' + $x + ') COLLATE Latin1_General_BIN') $new)
        }
        $now = @(Get-Links $new $year '' '')
        if ((Link-Want $all $year $srcComp $comp) -cne (Link-Is $now)) { Stop-Bad (T 'Safety check: something other than the year would change in server / server_links.' 'فحص الأمان: سيتغير شيء غير السنة في server / server_links.') }
        foreach ($x in $lk) { Info ((Link-Name $x) + $x.o + '  ->  ' + $x.n) }
    }

    # ---- a new company: its number in the branches, centers and accounts
    if ($newCo) {
        Step ((T 'The new company number inside the new database' 'رقم الشركة الجديد داخل القاعدة الجديدة') + ':  ' + $srcComp + '  ->  ' + $comp)
        foreach ($x in $coCols) {
            if (-not (SqlVal ("SELECT CASE WHEN OBJECT_ID(N'dbo." + $x[0] + "', N'U') IS NOT NULL THEN COL_LENGTH(N'dbo." + $x[0] + "', N'" + $x[1] + "') END") $new)) { continue }
            $n = [int](Sql ('IF DB_NAME() <> ' + (N $new) + " RAISERROR('wrong database', 16, 1) ELSE UPDATE dbo." + $x[0] + ' SET ' + $x[1] + ' = ' + (N $comp) + ' WHERE LTRIM(RTRIM(' + $x[1] + ')) = ' + (N $srcComp)) $new)
            if ($n -gt 0) { Info ('    ' + $x[0] + '.' + $x[1] + ':  ' + $n) }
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

    # ---- the new company and its year: both or none
    [void](Sql 'SET XACT_ABORT ON; BEGIN TRANSACTION' $mst)
    if ($newCo) {
        Step ((T 'Adding the new company to' 'إضافة الشركة الجديدة إلى') + '  ' + $mst + '.companys')
        $othQ = 'SELECT COUNT(*) AS n, CHECKSUM_AGG(BINARY_CHECKSUM(*)) AS s FROM dbo.companys WITH (UPDLOCK, HOLDLOCK) WHERE comp_id <> ' + (N $comp)
        $o1 = @(SqlRows $othQ $mst)[0]
        if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.companys WHERE comp_id = ' + (N $comp)) $mst) -gt 0) { Stop-Bad ((T 'Somebody else added this company number in the meantime:' 'أضاف شخص آخر رقم الشركة هذا في هذه الأثناء:') + ' ' + $comp) }
        $cs = @{ comp_id = (N $comp); comp_name = (N $co.n); comp_ename = (N $coEn); tax_no = (N $co.x); other_id = (N $co.c); cmp_schem = "N'CRN'" }
        foreach ($k in $coZero) { $cs[$k] = '0' }
        foreach ($k in @($coStart.Keys)) { $cs[$k] = 'CASE WHEN LTRIM(RTRIM(ISNULL(' + $k + ", N''))) = N'' THEN " + (N $coStart[$k]) + ' ELSE ' + $k + ' END' }
        $into = @(); $sel = @()
        foreach ($r in (SqlRows "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.companys') AND is_identity = 0 AND is_computed = 0 AND system_type_id <> 189 ORDER BY column_id" $mst)) {
            $k = ([string]$r.name).ToLower()
            if ($cs.ContainsKey($k)) { $e = $cs[$k] }
            else { $e = Q ([string]$r.name) }
            $into += Q ([string]$r.name); $sel += $e
        }
        [void](Sql ('INSERT INTO dbo.companys (' + ($into -join ', ') + ') SELECT ' + ($sel -join ', ') + ' FROM dbo.companys WHERE comp_id = ' + (N $srcComp)) $mst)
        # looked at again: the new row is right, every other company is exactly as before
        $o2 = @(SqlRows $othQ $mst)[0]
        if (([int]$o1.n -ne [int]$o2.n) -or ([string]$o1.s -ne [string]$o2.s)) { Stop-Bad (T 'Safety check: another company would change.' 'فحص الأمان: ستتغير شركة أخرى.') }
        $w = 'comp_id = ' + (N $comp) + ' AND comp_name = ' + (N $co.n) + ' AND tax_no = ' + (N $co.x)
        if ($co.e -and $coHas.ContainsKey('comp_ename')) { $w += ' AND comp_ename = ' + (N $coEn) }
        if ($coHas.ContainsKey('other_id')) { $w += ' AND other_id = ' + (N $co.c) }
        foreach ($k in $coZero) { if ($coHas.ContainsKey($k)) { $w += ' AND ' + $k + ' = 0' } }
        foreach ($k in @('comp_guid', 'guid_day', 'guid_dt', 'min_start', 'min_lastlgin')) { if ($coHas.ContainsKey($k)) { $w += ' AND LTRIM(RTRIM(' + $k + ")) <> N''" } }
        if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.companys WHERE ' + $w) $mst) -ne 1) { Stop-Bad (T 'Safety check: the new company is not right.' 'فحص الأمان: بيانات الشركة الجديدة غير صحيحة.') }
        Info ('    ' + $nowName + '   ' + $coEn + $mark + '   CRN ' + $co.c + '   VAT ' + $co.x)
    }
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
        [void](Sql ('INSERT INTO dbo.years (' + (($cols | ForEach-Object { Q $_ }) -join ', ') + ') SELECT ' + ($sel -join ', ') + ' FROM dbo.years WHERE comp_id = ' + (N $srcComp) + ' AND yrcode = ' + (N $srcYr)) $mst)
    } else {
        $k = @($cols | Where-Object { $set.ContainsKey($_.ToLower()) })
        [void](Sql ('INSERT INTO dbo.years (' + (($k | ForEach-Object { Q $_ }) -join ', ') + ') VALUES (' + (($k | ForEach-Object { $set[$_.ToLower()] }) -join ', ') + ')') $mst)
    }
    if ([int](SqlVal ('SELECT COUNT(*) FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $mst) -ne 1) { Stop-Bad 'years' }
    [void](Sql 'IF @@TRANCOUNT <> 1 RAISERROR(''transaction lost'', 16, 1) ELSE COMMIT TRANSACTION' $mst)
    try {
        $yr = @(SqlRows ('SELECT calname, calstart, calend FROM dbo.years WHERE comp_id = ' + (N $comp) + ' AND yrcode = ' + (N $year)) $mst)[0]
        Info ('    ' + $comp + ' / ' + $year + '   ' + ([string]$yr.calname).Trim() + '   ' + ([string]$yr.calstart).Trim() + ' .. ' + ([string]$yr.calend).Trim())
    } catch { }

    # ---- the year database's own old copy of the list of companies: the new one too
    if ($newCo) {
        try {
            if (SqlVal "SELECT OBJECT_ID(N'dbo.companys', N'U')" $new) {
                $cc = @(SqlRows ("SELECT c.name FROM sys.columns c WHERE c.object_id = OBJECT_ID(N'dbo.companys') AND c.is_identity = 0 AND c.is_computed = 0 AND c.system_type_id <> 189 AND c.name IN (SELECT m.name FROM " + (Q $mst) + ".sys.columns m WHERE m.object_id = OBJECT_ID(N'" + $mst.Replace("'", "''") + ".dbo.companys')) ORDER BY c.column_id") $new | ForEach-Object { Q ([string]$_.name) })
                $w = ' WHERE comp_id = ' + (N $comp)
                [void](Sql ('SET XACT_ABORT ON; BEGIN TRANSACTION; DELETE FROM dbo.companys' + $w + '; INSERT INTO dbo.companys (' + ($cc -join ', ') + ') SELECT ' + ($cc -join ', ') + ' FROM ' + (Q $mst) + '.dbo.companys' + $w + '; COMMIT TRANSACTION') $new)
            }
        } catch { Warn ((T 'The old copy of the list of companies inside the new database could not be updated (TreeSoft does not need it):' 'تعذر تحديث النسخة القديمة من قائمة الشركات داخل القاعدة الجديدة (لا يحتاجها تري سوفت):') + ' ' + $_.Exception.GetBaseException().Message) }
    }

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
        Warn ((T 'The new year was NOT opened. The unfinished copy was renamed and is not needed. You can try again now, it is not in the way:' 'لم تُفتح السنة الجديدة. أعيدت تسمية النسخة غير المكتملة ولا حاجة لها. يمكنك المحاولة مرة أخرى الآن فهي لا تمنع ذلك:') + ' ' + $failed)
        Info ((T 'If you remove that copy with Delete in SQL Manager, its files stay on the disk - then delete these files too before the next try:' 'إذا أزلت هذه النسخة بزر الحذف في SQL Manager تبقى ملفاتها على القرص - احذف هذه الملفات أيضاً قبل المحاولة التالية:') + '  ' + ($made -join '   '))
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

Good ((T 'Done. The new year is ready' 'تم. السنة الجديدة جاهزة') + ':  ' + $nowName + '  -  ' + $year + '   ' + $new)
if ($newCo) { Info (T 'New company: open it in TreeSoft, correct its address, phone, logo and branch names, then link it with ZATCA (new certificate) before you turn the sending on.' 'شركة جديدة: افتحها في تري سوفت وصحح العنوان والهاتف والشعار وأسماء الفروع ثم اربطها مع هيئة الزكاة (شهادة جديدة) قبل تشغيل الإرسال.') }
Info (T 'Open TreeSoft, choose the new year and check a few balances. Do not run TreeSoft''s own "transfer balances" on top of this.' 'افتح تري سوفت واختر السنة الجديدة وراجع بعض الأرصدة. لا تشغل "نقل الأرصدة" من تري سوفت فوق ذلك.')
#@EOF
