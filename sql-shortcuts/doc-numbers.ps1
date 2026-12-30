#@ID: doc-numbers
#@API: 1
#@TITLE: Change document numbers (first number) | تغيير أرقام المستندات (أول رقم)
#@NOTE: Sets the number the next invoice or document gets, for example 120000 - for all invoices at once, or by hand for each type in a table. It writes only the counters jv_01, jv_02 .. of the branches (branchs) and, if ticked, makes those columns numeric(10,0) so big numbers fit; no document is changed. A number that documents already have is refused. The old counters are saved in a file first. | يحدد الرقم الذي ستأخذه الفاتورة أو المستند التالي، مثلاً 120000 - لكل الفواتير مرة واحدة، أو يدوياً لكل نوع في جدول. يكتب فقط في عدادات الفروع jv_01 و jv_02 .. (branchs)، وعند التحديد يجعل هذه الأعمدة numeric(10,0) لتتسع للأرقام الكبيرة، ولا يتغير أي مستند. يُرفض أي رقم مستخدم في مستندات. تُحفظ العدادات القديمة في ملف أولاً.
#@BUTTON: Change the numbers | تغيير الأرقام
#@FIELD: src | list | Company and year | الشركة والسنة | | refresh
#@FIELD: br | list | Branch | الفرع | | refresh
#@FIELD: first | text | First number for all of them, e.g. 120000 | أول رقم لها كلها، مثل 120000 | |
#@FIELD: kinds | choice | For which documents | لأي مستندات | inv | | inv=All invoices: sales, purchases and their returns~كل الفواتير: المبيعات والمشتريات ومرتجعاتها ; sale=Only sales invoices and their returns~فواتير المبيعات ومرتجعاتها فقط ; all=All documents: also vouchers, stock and orders~كل المستندات: أيضاً السندات والمخزون والطلبيات
#@FIELD: man | list | Or by hand, each type by itself | أو يدوياً، كل نوع لوحده | | refresh
#@FIELD: cols | check | Make the number columns numeric(10,0), so big numbers fit  [branchs jv_01, jv_02 ..] | اجعل أعمدة الأرقام numeric(10,0) لتتسع للأرقام الكبيرة  [branchs jv_01, jv_02 ..] | 1 |
#@END

# =============================================================================
#  WHAT CHANGES (owner, 30 Dec 2026): branchs.jv_NN is the LAST number used for the
#  document type NN in that branch, the next document gets jv_NN + 1. So "first
#  number 120000" writes 119999. The names of the types are read from trtypes.
#  Only these columns of the chosen branches change, all of them or none.
#  With the tick (owner, 30 Dec 2026) every jv_NN column that is something else is made
#  numeric(10,0), the design TreeSoft's own database has: in numeric(5,0) or smallint
#  the number 120000 does not fit. The values in it, NULL / NOT NULL and the default
#  stay. A column whose values would not fit is left alone.
#  Before the change the old numbers are written to
#     %ProgramData%\SQL Manager\doc-numbers\   as an UPDATE that puts them back.
#  The invoices of the cashier program (pos_hdr) do not use these counters.
# =============================================================================
# which types "For which documents" means
$kindTypes = @{ sale = @('04', '05', '14', '15'); inv = @('04', '05', '06', '07', '14', '15', '16', '17') }
# where a number may already be used: table, branch, type, number (d_ = deleted documents)
$docTabs = @(@('sales_hdr', 'branch', 'invtype', 'ref'), @('pu_hdr', 'branch', 'invtype', 'ref'), @('acc_hdr', 'a_brno', 'a_type', 'a_ref'), @('salofr_hdr', 'branch', 'invtype', 'ref'), @('sto_hdr', 'branch', 'trtype', 'ref'),
    @('d_sales_hdr', 'branch', 'invtype', 'ref'), @('d_pu_hdr', 'branch', 'invtype', 'ref'), @('d_acc_hdr', 'a_brno', 'a_type', 'a_ref'))
$maxNo = 2147483647
$allBr = T 'All branches' 'كل الفروع'
$noHand = T 'No' 'لا'
$askHand = T 'WRITE the numbers in a table ...' 'اكتب الأرقام في جدول ...'
$manFile = Join-Path $OutDir 'doc-numbers.txt'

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

function Get-JvTypes([string]$db) {
    return @(SqlRows "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.branchs') AND name LIKE N'jv[_][0-9][0-9]' ORDER BY name" $db | ForEach-Object { ([string]$_.name).Substring(3) })
}

$mark = [string][char]0x200E
# Arabic digits, 120,000 and 120 000 are understood; '' = not a number
function To-No([string]$t) {
    for ($i = 0; $i -lt 10; $i++) { $t = $t.Replace([string][char](0x0660 + $i), [string]$i).Replace([string][char](0x06F0 + $i), [string]$i) }
    $t = $t -replace '[\s,\u00A0\u060C\u066C\u200E\u200F]', ''
    if ($t -notmatch '^[0-9]{1,10}$') { return '' }
    if (([long]$t -lt 1) -or ([long]$t -gt $maxNo)) { return '' }
    return [string][long]$t
}
# the entries written by hand: 'branch|type' -> first number. The line names its
# database, so numbers written for one year are never used for another one.
function Read-Man([string]$t, [string]$db) {
    $o = New-Object System.Collections.Specialized.OrderedDictionary
    if ($t.StartsWith('OK ')) { $t = $t.Substring(3) }
    else { $i = $t.IndexOf('[' + $db + ']   '); if ($i -lt 0) { return $o }; $t = $t.Substring($i + $db.Length + 5) }
    foreach ($e in ($t -split ', ')) { if ($e -match '^(.+)/([0-9]{2})=([0-9]{1,10})$') { $o[$matches[1].Trim() + '|' + $matches[2]] = [long]$matches[3] } }
    return $o
}
function Man-Line($o, [string]$db) { return [string]$o.Count + ' ' + (T 'numbers by hand' 'رقم يدوي') + $mark + '  [' + $db + ']   ' + (@($o.Keys | ForEach-Object { $_.Replace('|', '/') + '=' + $o[$_] }) -join ', ') }
function Set-Man($o, [string]$db) {
    if ($o -and ($o.Count -gt 0)) { $x = Man-Line $o $db; Set-Choices 'man' @($noHand, $askHand, $x); Set-Field 'man' $x } else { $x = ''; Set-Choices 'man' @($noHand, $askHand); Set-Field 'man' $noHand }
    try { [System.IO.File]::WriteAllText($manFile, $x) } catch { }
}

# ---- everything about the chosen year: branches, types with their names, counters
# $types = the codes shown; $tn[type] = its name; $brs = branches; $bn[branch] = name; $last['branch|type']
# (Read-Last has no try/catch: it also runs inside the transaction, where a hidden error
# would mean the transaction is gone)
function Read-Last([string]$db, $ty) {
    $r = @{ brs = @(); bn = @{}; raw = @{}; last = @{} }
    foreach ($b in (SqlRows ('SELECT br_no, ISNULL(br_name, N'''') AS br_name, ' + (($ty | ForEach-Object { 'CAST(ISNULL(' + (Q ('jv_' + $_)) + ', 0) AS bigint) AS ' + (Q ('jv_' + $_)) }) -join ', ') + ' FROM dbo.branchs ORDER BY br_no') $db)) {
        $n = ([string]$b.br_no).Trim()
        $r.brs += $n; $r.raw[$n] = [string]$b.br_no; $r.bn[$n] = (([string]$b.br_name) -replace '\s+', ' ').Trim()
        foreach ($t in $ty) { $r.last[$n + '|' + $t] = [long]$b[('jv_' + $t)] }
    }
    return $r
}
function Read-Year([string]$db) {
    $ty = @(Get-JvTypes $db)
    if ($ty.Count -eq 0) { return @{ types = @() } }
    $r = Read-Last $db $ty
    $r.all = $ty; $r.tn = @{}
    try { foreach ($x in (SqlRows 'SELECT tr_no, tr_name, tr_ename FROM dbo.trtypes' $db)) {
        $a = (([string]$x.tr_name) -replace '\s+', ' ').Trim(); $e = (([string]$x.tr_ename) -replace '\s+', ' ').Trim()
        $r.tn[([string]$x.tr_no).Trim()] = @(@($e, $a) | Where-Object { $_ }) -join ' - '
    } } catch { }
    # a counter without a name in trtypes is only shown when it is used
    $use = @{}; foreach ($k in $r.last.Keys) { if ($r.last[$k] -ne 0) { $use[$k.Split('|')[1]] = 1 } }
    $r.types = @($ty | Where-Object { ($r.tn.Count -eq 0) -or $r.tn.ContainsKey($_) -or $use.ContainsKey($_) })
    return $r
}
# the highest number the documents of each branch and type have: 'branch|type' -> number
function Read-Used([string]$db) {
    $h = @{}
    foreach ($d in $docTabs) {
        if (-not (SqlVal ("SELECT CASE WHEN OBJECT_ID(N'dbo." + $d[0] + "', N'U') IS NOT NULL THEN COL_LENGTH(N'dbo." + $d[0] + "', N'" + $d[1] + "') + COL_LENGTH(N'dbo." + $d[0] + "', N'" + $d[2] + "') + COL_LENGTH(N'dbo." + $d[0] + "', N'" + $d[3] + "') END") $db)) { continue }
        foreach ($r in (SqlRows ('SELECT ' + $d[1] + ' AS b, ' + $d[2] + ' AS t, CAST(MAX(' + $d[3] + ') AS bigint) AS m FROM dbo.' + $d[0] + ' GROUP BY ' + $d[1] + ', ' + $d[2]) $db)) {
            if ($r.m -is [DBNull]) { continue }
            $k = ([string]$r.b).Trim() + '|' + ([string]$r.t).Trim()
            if ((-not $h.ContainsKey($k)) -or ([long]$r.m -gt $h[$k])) { $h[$k] = [long]$r.m }
        }
    }
    return $h
}

# THE TABLE: one line per branch and type; only the last column can be written.
# Returns lines branch|type=number, or 'CANCEL'. (its own thread: a window needs STA,
# which PowerShell 2.0 does not give)
$gridWin = @'
param($data, $first, $inv, $title, $toNo, $maxNo)
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Set-Item function:To-No ([ScriptBlock]::Create($toNo))
$f = New-Object System.Windows.Forms.Form
$f.Text = 'Numbers by hand  |  الأرقام يدوياً   -   ' + $title
$wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$f.ClientSize = New-Object System.Drawing.Size([Math]::Min(880, $wa.Width - 30), [Math]::Min(620, $wa.Height - 60))
$f.MinimumSize = New-Object System.Drawing.Size(640, 360)
$f.StartPosition = 'CenterScreen'; $f.TopMost = $true; $f.MinimizeBox = $false
# (sizes in pixels like the places: a bigger screen scaling never cuts a text)
$f.AutoScaleMode = 'None'
$f.Font = New-Object System.Drawing.Font('Segoe UI', 13.3, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$w = $f.ClientSize.Width; $hh = $f.ClientSize.Height
$l1 = New-Object System.Windows.Forms.Label
$l1.SetBounds(12, 10, $w - 24, 42); $l1.Anchor = 'Top,Left,Right'
$l1.Text = "Write in the last column the number the NEXT document gets. Empty = stays as it is.`r`nاكتب في العمود الأخير الرقم الذي سيأخذه المستند التالي. الفارغ يبقى كما هو."
$l2 = New-Object System.Windows.Forms.Label
$l2.SetBounds(12, 63, 150, 22); $l2.Text = 'One number  |  رقم واحد'
$n = New-Object System.Windows.Forms.TextBox
$n.SetBounds(166, 60, 110, 26); $n.Text = $first
$b1 = New-Object System.Windows.Forms.Button; $b1.SetBounds(284, 58, 172, 30); $b1.Text = 'In all invoices  |  الفواتير'
$b2 = New-Object System.Windows.Forms.Button; $b2.SetBounds(462, 58, 146, 30); $b2.Text = 'In all lines  |  الكل'
$b3 = New-Object System.Windows.Forms.Button; $b3.SetBounds(614, 58, 118, 30); $b3.Text = 'Empty  |  تفريغ'
$g = New-Object System.Windows.Forms.DataGridView
$g.SetBounds(12, 98, $w - 24, $hh - 98 - 96); $g.Anchor = 'Top,Bottom,Left,Right'
$g.AllowUserToAddRows = $false; $g.AllowUserToDeleteRows = $false; $g.AllowUserToResizeRows = $false
$g.RowHeadersVisible = $false; $g.BackgroundColor = [System.Drawing.Color]::White; $g.EditMode = 'EditOnEnter'
$g.ClipboardCopyMode = 'EnableWithoutHeaderText'; $g.MultiSelect = $false; $g.RowTemplate.Height = 27; $g.ColumnHeadersHeightSizeMode = 'AutoSize'
foreach ($c in @(@('br', "Branch`r`nالفرع", 21), @('code', "Code`r`nالرمز", 8), @('name', "Type (trtypes)`r`nالنوع", 35), @('last', "Last number now`r`nآخر رقم الآن", 17), @('used', "Highest in documents`r`nأعلى رقم في المستندات", 18), @('new', "NEW FIRST NUMBER`r`nأول رقم جديد", 21))) {
    $k = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
    $k.Name = $c[0]; $k.HeaderText = $c[1]; $k.FillWeight = $c[2]; $k.AutoSizeMode = 'Fill'; $k.SortMode = 'NotSortable'; $k.ReadOnly = ($c[0] -ne 'new')
    if (@('last', 'used', 'new') -contains $c[0]) { $k.DefaultCellStyle.Alignment = 'MiddleRight' }
    if ($c[0] -eq 'new') { $k.DefaultCellStyle.BackColor = [System.Drawing.Color]::LightYellow; $k.DefaultCellStyle.Font = New-Object System.Drawing.Font('Segoe UI', 13.3, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel) }
    [void]$g.Columns.Add($k)
}
foreach ($x in $data.Split("`n")) {
    if (-not $x) { continue }
    $p = $x.Split("`t")
    $i = $g.Rows.Add([object[]]@(($p[0] + '  ' + $p[1]), $p[2], $p[3], $p[4], $p[5], $p[6]))
    $g.Rows[$i].Tag = $p[0] + '|' + $p[2]
}
$s = New-Object System.Windows.Forms.Label
$s.SetBounds(12, $hh - 90, $w - 24, 44); $s.Anchor = 'Bottom,Left,Right'; $s.UseMnemonic = $false
$ok = New-Object System.Windows.Forms.Button; $ok.SetBounds($w - 270, $hh - 42, 124, 32); $ok.Anchor = 'Bottom,Right'; $ok.Text = 'OK  |  موافق'; $ok.DialogResult = 'OK'
$no = New-Object System.Windows.Forms.Button; $no.SetBounds($w - 138, $hh - 42, 124, 32); $no.Anchor = 'Bottom,Right'; $no.Text = 'Cancel  |  إلغاء'; $no.DialogResult = 'Cancel'
$check = {
    $good = 0; $bad = 0; $why = ''
    foreach ($r in $g.Rows) {
        $c = $r.Cells['new']; $t = ([string]$c.Value).Trim(); $m = ''
        if ($t) {
            $v = To-No $t
            if (-not $v) { $m = 'not a number from 1 to ' + $maxNo + '  |  ليس رقماً صحيحاً' }
            elseif ([long]$v -le [long]$r.Cells['used'].Value) { $m = 'documents already have ' + $r.Cells['used'].Value + '  |  الرقم مستخدم في مستندات' }
            if ($m) { $bad++; if (-not $why) { $why = $r.Tag.Replace('|', '/') + ':  ' + $m } } else { $good++ }
        }
        if ($m) { $c.Style.ForeColor = [System.Drawing.Color]::Red } else { $c.Style.ForeColor = [System.Drawing.Color]::DarkGreen }
        $c.ToolTipText = $m
    }
    if ($bad) { $s.ForeColor = [System.Drawing.Color]::Firebrick; $s.Text = [string][char]0x2716 + '  ' + $why } else { $s.ForeColor = [System.Drawing.Color]::DarkGreen; $s.Text = [string]$good + '  numbers will change  |  أرقام ستتغير' }
    $ok.Enabled = ($bad -eq 0)
}
$fill = { param($which)
    [void]$g.EndEdit(); $skip = 0
    $v = To-No $n.Text
    if (($which -ne 'none') -and (-not $v)) { $s.ForeColor = [System.Drawing.Color]::Firebrick; $s.Text = 'Write a number in the box first, for example 120000  |  اكتب رقماً في المربع أولاً'; [void]$n.Focus(); return }
    foreach ($r in $g.Rows) {
        if ($which -eq 'none') { $r.Cells['new'].Value = '' }
        elseif (($which -eq 'all') -or ($inv -contains $r.Cells['code'].Value)) {
            # documents with this number or a higher one: the line stays as it is
            if ([long]$r.Cells['used'].Value -ge [long]$v) { $r.Cells['new'].Value = ''; $skip++ } else { $r.Cells['new'].Value = $v }
        }
    }
    & $check
    if ($skip -and $ok.Enabled) { $s.ForeColor = [System.Drawing.Color]::SaddleBrown; $s.Text = $s.Text + "`r`n" + $skip + '  left empty: documents already have higher numbers  |  تُركت فارغة: لها مستندات بأرقام أعلى' }
}
$b1.Add_Click({ & $fill 'inv' }); $b2.Add_Click({ & $fill 'all' }); $b3.Add_Click({ & $fill 'none' })
$g.Add_CellEndEdit({ & $check })
# (what is being typed counts at once, also without leaving the cell)
$g.Add_CurrentCellDirtyStateChanged({ if ($g.IsCurrentCellDirty) { [void]$g.CommitEdit([System.Windows.Forms.DataGridViewDataErrorContexts]::Commit); & $check } })
$f.Controls.AddRange(@($l1, $l2, $n, $b1, $b2, $b3, $g, $s, $ok, $no))
# (no CancelButton: Esc while typing would close the window and lose everything)
& $check
$was = @($g.Rows | ForEach-Object { [string]$_.Cells['new'].Value }) -join '|'
$f.Add_FormClosing({ param($o, $a)
    if (($f.DialogResult -ne 'OK') -and ((@($g.Rows | ForEach-Object { [string]$_.Cells['new'].Value }) -join '|') -ne $was)) {
        if ([System.Windows.Forms.MessageBox]::Show($f, "Close without keeping the numbers you wrote?`r`nهل تريد الإغلاق دون حفظ الأرقام التي كتبتها؟", $f.Text, 'YesNo', 'Question', 'Button2') -ne 'Yes') { $a.Cancel = $true }
    }
})
$f.Add_Shown({ $f.Visible = $true; $f.WindowState = 'Normal'; $f.Activate(); if ($g.Rows.Count -gt 0) { $g.CurrentCell = $g.Rows[0].Cells['new'] }; [void]$g.Focus() })
$k = $f.ShowDialog()
if ($k -eq 'OK') {
    [void]$g.EndEdit(); $o = @()
    foreach ($r in $g.Rows) { $v = To-No ([string]$r.Cells['new'].Value); if ($v) { $o += $r.Tag.Replace('|', '/') + '=' + $v } }
    'OK ' + ($o -join ', ')
} else { 'CANCEL' }
$f.Dispose()
'@
function Ask-Grid($a) {
    $rs = [System.Management.Automation.Runspaces.RunspaceFactory]::CreateRunspace()
    $rs.ApartmentState = 'STA'; $rs.ThreadOptions = 'ReuseThread'; $rs.Open()
    $ps = [System.Management.Automation.PowerShell]::Create()
    try {
        $ps.Runspace = $rs
        [void]$ps.AddScript($gridWin)
        foreach ($x in $a) { [void]$ps.AddArgument($x) }
        $o = @($ps.Invoke())
        if ($o.Count -eq 0) { if ($ps.Streams.Error.Count -gt 0) { throw $ps.Streams.Error[0].Exception }; return 'CANCEL' }
        return [string]$o[$o.Count - 1]
    } finally { $ps.Dispose(); $rs.Close() }
}
# the design of the number columns
function Read-Cols([string]$db) {
    return @(SqlRows "SELECT c.name, TYPE_NAME(c.system_type_id) AS t, CAST(c.precision AS int) AS p, CAST(c.scale AS int) AS s, CAST(c.is_nullable AS int) AS nu, CAST(c.is_computed AS int) + CAST(c.is_identity AS int) AS sp, ISNULL(d.name, N'') AS dn, ISNULL(d.definition, N'') AS dd FROM sys.columns c LEFT JOIN sys.default_constraints d ON d.parent_object_id = c.object_id AND d.parent_column_id = c.column_id WHERE c.object_id = OBJECT_ID(N'dbo.branchs') AND c.name LIKE N'jv[_][0-9][0-9]' ORDER BY c.name" $db)
}
function Is-Num([string]$t) { return (@('numeric', 'decimal') -contains $t) }
function Col-Type($c) { if (Is-Num $c.t) { return [string]$c.t + '(' + $c.p + ',' + $c.s + ')' }; return [string]$c.t }
# (a database from SQL Server 2000 has the default as (0), a new one is stored as ((0)))
function Bare($t) { return ([string]$t) -replace '[\s()]', '' }
# the biggest number a column can hold
function Col-Max($c) {
    if (Is-Num $c.t) { $n = [int]$c.p - [int]$c.s; if ($n -ge 18) { return [long]::MaxValue }; return [long]([Math]::Pow(10, $n)) - 1 }
    if ($c.t -eq 'tinyint') { return [long]255 }; if ($c.t -eq 'smallint') { return [long]32767 }; if ($c.t -eq 'int') { return [long]2147483647 }; if ($c.t -eq 'smallmoney') { return [long]214748 }; if ($c.t -eq 'real') { return [long]16777216 }
    return [long]::MaxValue
}
function In-Kind([string]$t, [string]$kind, $y) { if ($kind -eq 'all') { return $true }; return ($kindTypes[$kind] -contains $t) }

if ($Phase -eq 'Init') {
    Set-Choices 'src' $yrShow
    if ($years.Count -eq 0) { Warn (T 'There is no TreeSoft year on this server (a name like db01y2026).' 'لا توجد سنة تري سوفت على هذا الخادم (اسم مثل db01y2026).'); return }
    $chg = [string]$V['_changed']
    $cur = $pick
    if ($years -notcontains $cur) { if ($years -contains $WorkDb) { $cur = $WorkDb } else { $cur = $years[0] } }
    foreach ($s in $yrShow) { if ($yrDb[$s] -eq $cur) { Set-Field 'src' $s } }
    if (($chg -eq '') -or ($chg -eq 'src')) {
        if (($chg -eq 'src') -and (([string]$V['man']) -match '=')) { Warn (T 'The numbers written by hand were for the other year, they were removed.' 'الأرقام اليدوية كانت للسنة الأخرى، وقد أُزيلت.') }
        Set-Man $null
    }
    $y = Read-Year $cur
    if ($y.types.Count -eq 0) { Set-Choices 'br' @($allBr); Set-Field 'br' $allBr; Set-Man $null; Warn (T 'This TreeSoft version has no document numbers in branchs (jv_01, jv_02 ..).' 'هذه النسخة من تري سوفت لا تحفظ أرقام المستندات في branchs (jv_01 و jv_02 ..).'); return }
    # the branches
    $bl = @($allBr) + @($y.brs | ForEach-Object { $_ + '  -  ' + $y.bn[$_] })
    $bs = [string]$V['br']
    if (($chg -eq '') -or ($chg -eq 'src') -or ($bl -notcontains $bs)) { $bs = $allBr }
    Set-Choices 'br' $bl; Set-Field 'br' $bs
    $only = $y.brs; if ($bs -ne $allBr) { $only = @($bs.Substring(0, $bs.IndexOf('  -  '))) }
    # what was written by hand belongs to one year and to the chosen branches
    $man = $null
    if (($chg -ne '') -and ($chg -ne 'src')) {
        $x = [string]$V['man']
        if ($x -eq $askHand) { $x = ''; try { if (Test-Path -LiteralPath $manFile) { $x = [System.IO.File]::ReadAllText($manFile) } } catch { } }
        $man = Read-Man $x $cur
        $gone = @()
        foreach ($k in @($man.Keys)) { if ($only -notcontains $k.Split('|')[0]) { $man.Remove($k); $gone += $k.Split('|')[0] } }
        if ($gone.Count -gt 0) { Warn ((T 'Removed: the numbers written by hand for another branch. For several branches choose "All branches" and write them in one table. Branch:' 'أُزيلت الأرقام اليدوية لفرع آخر. لعدة فروع اختر "كل الفروع" واكتبها في جدول واحد. الفرع:') + ' ' + (@($gone | Select-Object -Unique) -join ', ')) }
    }
    if (($chg -eq 'man') -and ($V['man'] -eq $askHand)) {
        $kind = [string]$V['kinds']; $first = To-No ([string]$V['first'])
        $used = Read-Used $cur
        $rows = @(); $high = @()
        foreach ($b in $only) { foreach ($t in $y.types) {
            $k = $b + '|' + $t; $v = ''
            $u = [long]0; if ($used.ContainsKey($k)) { $u = $used[$k] }
            if ($man.Contains($k)) { $v = [string]$man[$k] } elseif ($first -and (In-Kind $t $kind $y)) { if ([long]$first -gt $u) { $v = $first } else { $high += $k } }
            $rows += (@($b, $y.bn[$b], $t, $y.tn[$t], $y.last[$k], $u, $v) -join "`t")
        } }
        try {
            $a = Ask-Grid @(($rows -join "`n"), $first, $kindTypes['inv'], ($yrName[$cur] + '  ' + $cur.Substring(5)), [string]${function:To-No}, $maxNo)
            if ($a -ne 'CANCEL') { $man = Read-Man $a $cur
                $high = @($high | Where-Object { -not $man.Contains($_) } | ForEach-Object { $_.Replace('|', '/') + ' ' + $y.tn[$_.Split('|')[1]] + $mark })
                if ($high.Count -gt 0) { Warn ((T ('NOT changed - these already have documents with ' + $first + ' or higher:') 'لن تتغير - لها مستندات بهذا الرقم أو أعلى:') + ' ' + ($high -join ',  ')) }
                if ($first) { Set-Field 'first' ''; Info (T 'The table counts now, so the box "First number" was emptied.' 'الجدول هو المعتمد الآن، لذلك أُفرغ مربع "أول رقم".') } }
        } catch { Warn $_.Exception.GetBaseException().Message }
    }
    Set-Man $man $cur
    # the numbers now
    Info ($yrName[$cur] + '   ' + $cur)
    Info (T 'Last number now (the next document gets the one after it):' 'آخر رقم الآن (المستند التالي يأخذ الذي بعده):')
    foreach ($b in $only) {
        $p = @(); foreach ($t in $y.types) { if ($y.last[$b + '|' + $t] -ne 0) { $p += ($t + ' ' + $y.tn[$t] + $mark + ' = ' + $y.last[$b + '|' + $t]) } }
        Info ('  ' + $b + '  ' + $y.bn[$b] + $mark + ':')
        if ($p.Count -eq 0) { Info ('      ' + (T 'all 0 (the next one is 1)' 'كلها 0 (التالي 1)')) }
        foreach ($z in $p) { Info ('      ' + $z) }
    }
    return
}

# ---------------------------------------------------------------------- CHECK
$src = $pick
if ($years -notcontains $src) { Stop-Bad (T 'Choose the company and year.' 'اختر الشركة والسنة.') }
$st = [string](SqlVal ('SELECT state_desc FROM sys.databases WHERE name = ' + (N $src)))
if ($st -ne 'ONLINE') { Stop-Bad ($src + ': ' + $st) }
Keep-Open $src
if ([string](SqlVal "SELECT CAST(DATABASEPROPERTYEX(DB_NAME(), 'Updateability') AS nvarchar(30))" $src) -ne 'READ_WRITE') { Stop-Bad ($src + ': READ ONLY') }
$y = Read-Year $src
if ($y.types.Count -eq 0) { Stop-Bad (T 'This TreeSoft version has no document numbers in branchs (jv_01, jv_02 ..).' 'هذه النسخة من تري سوفت لا تحفظ أرقام المستندات في branchs (jv_01 و jv_02 ..).') }
$bs = [string]$V['br']
if ($bs -eq $allBr) { $only = $y.brs } else {
    $only = @($y.brs | Where-Object { $bs -eq ($_ + '  -  ' + $y.bn[$_]) })
    if ($only.Count -ne 1) { Stop-Bad (T 'Choose the branch.' 'اختر الفرع.') }
}
$kind = [string]$V['kinds']
$raw = ([string]$V['first']).Trim(); $first = To-No $raw
if ($raw -and (-not $first)) { Stop-Bad ((T ('Write the first number as a number from 1 to ' + $maxNo + '. Not understood:') 'اكتب أول رقم كرقم صحيح. غير مفهوم:') + ' ' + $raw) }
if ([string]$V['man'] -eq $askHand) { Stop-Bad (T 'The table was not finished. Choose "WRITE the numbers in a table" again, or choose "No".' 'لم يكتمل الجدول. اختر "اكتب الأرقام في جدول" من جديد، أو اختر "لا".') }
$man = Read-Man ([string]$V['man']) $src
if ((([string]$V['man']) -match '=') -and ($man.Count -eq 0)) { Stop-Bad (T 'The numbers written by hand are for another year. Choose "No" or write them again.' 'الأرقام اليدوية لسنة أخرى. اختر "لا" أو اكتبها من جديد.') }
# ---- the design of the columns
$fix = @(); $left = 0
$colOf = @{}
foreach ($c in (Read-Cols $src)) {
    $colOf[([string]$c.name).Substring(3)] = $c
    if (([string]$V['cols'] -ne '1') -or ((Is-Num $c.t) -and ($c.p -eq 10) -and ($c.s -eq 0))) { continue }
    $x = Q ([string]$c.name)
    if (([int]$c.sp -ne 0) -or (@('numeric', 'decimal', 'int', 'bigint', 'smallint', 'tinyint', 'float', 'real', 'money', 'smallmoney') -notcontains [string]$c.t)) { Warn ([string]$c.name + '  ' + (Col-Type $c) + ':  ' + (T 'this column cannot be made numeric(10,0), it stays as it is' 'لا يمكن جعل هذا العمود numeric(10,0)، يبقى كما هو')); $left++; continue }
    if ([long](SqlVal ('SELECT COUNT(*) FROM dbo.branchs WHERE ABS(CAST(' + $x + ' AS float)) >= 9999999999.5 OR CAST(' + $x + ' AS float) <> FLOOR(CAST(' + $x + ' AS float))') $src) -gt 0) { Warn ([string]$c.name + '  ' + (Col-Type $c) + ':  ' + (T 'has a value that does not fit in numeric(10,0), it stays as it is' 'فيه قيمة لا تناسب numeric(10,0)، يبقى كما هو')); $left++; continue }
    $fix += $c
}
$fixT = @($fix | ForEach-Object { ([string]$_.name).Substring(3) })
if ((-not $first) -and ($man.Count -eq 0) -and ($fix.Count -eq 0) -and ([string]$V['cols'] -eq '1') -and ($left -eq 0)) { Info (T 'The number columns are numeric(10,0) already.' 'أعمدة الأرقام هي numeric(10,0) أصلاً.') }
if ((-not $first) -and ($man.Count -eq 0) -and ($fix.Count -eq 0)) { Stop-Bad (T 'Write the first number, for example 120000 - or choose "WRITE the numbers in a table".' 'اكتب أول رقم، مثلاً 120000 - أو اختر "اكتب الأرقام في جدول".') }

$used = Read-Used $src
$want = New-Object System.Collections.Specialized.OrderedDictionary      # 'branch|type' -> first number
$past = @(); $kept = @()
foreach ($b in $only) { foreach ($t in $y.types) {
    $k = $b + '|' + $t
    $u = [long]0; if ($used.ContainsKey($k)) { $u = $used[$k] }
    if ($man.Contains($k)) {
        if (($man[$k] -lt 1) -or ($man[$k] -gt $maxNo)) { Stop-Bad ($k.Replace('|', '/') + '=' + $man[$k]) }
        if ($man[$k] -le $u) { Stop-Bad ((T 'Documents already have this number or a higher one, two would get the same. Write a bigger one:' 'توجد مستندات بهذا الرقم أو أعلى، وسيتكرر الرقم. اكتب رقماً أكبر:') + '  ' + $b + ' / ' + $t + ' ' + $y.tn[$t] + $mark + ' = ' + $man[$k] + '   (' + $u + ')') }
        $want[$k] = $man[$k]
        if ($first -and (In-Kind $t $kind $y) -and ($man[$k] -ne [long]$first)) { $kept += ($b + '/' + $t + ' = ' + $man[$k]) }
    } elseif ($first -and (In-Kind $t $kind $y)) {
        if ([long]$first -le $u) { $past += ($b + ' / ' + $t + ' ' + $y.tn[$t] + $mark + ' (' + $u + ')') } else { $want[$k] = [long]$first }
    }
} }
foreach ($k in $man.Keys) { if (-not $want.Contains($k)) { Stop-Bad ((T 'This branch or type is not in the chosen year or branch:' 'هذا الفرع أو النوع غير موجود في السنة أو الفرع المختار:') + ' ' + $k.Replace('|', '/')) } }
if ($past.Count -gt 0) { Warn ((T ('NOT changed - these already have documents with ' + $first + ' or higher:') 'لن تتغير - لها مستندات بهذا الرقم أو أعلى:') + ' ' + ($past -join ',  ')) }
if ($kept.Count -gt 0) { Warn ((T ('These keep the number written by hand, not ' + $first + ' (choose "No" in the by-hand list to use one number for all):') ('هذه تبقى على الرقم اليدوي وليس ' + $first + ' (اختر "لا" في قائمة اليدوي لاستخدام رقم واحد للكل):')) + ' ' + ($kept -join ',  ')) }
$todo = @($want.Keys | Where-Object { $y.last[$_] -ne ($want[$_] - 1) })
if (($todo.Count -eq 0) -and ($fix.Count -eq 0)) { Stop-Bad (T 'Nothing to change: the numbers are already like this, or documents have higher ones.' 'لا يوجد ما يتغير: الأرقام كذلك أصلاً، أو توجد مستندات بأرقام أعلى.') }

Plan ((T 'Company and year:' 'الشركة والسنة:') + '  ' + $yrName[$src] + '   ' + $src)
# a number that does not fit in its column would only fail later
$small = @($todo | Where-Object { $t = $_.Split('|')[1]; ($fixT -notcontains $t) -and ($want[$_] -gt (Col-Max $colOf[$t])) })
if ($small.Count -gt 0) {
    if ([string]$V['cols'] -eq '1') { $m = T 'The number is too big for these columns, and their design cannot be changed (see above). Write a smaller number for them:' 'الرقم أكبر من سعة هذه الأعمدة، ولا يمكن تغيير تصميمها (انظر أعلاه). اكتب لها رقماً أصغر:' }
    else { $m = T 'The number is too big for these columns. Tick "Make the number columns numeric(10,0)":' 'الرقم أكبر من سعة هذه الأعمدة. حدد "اجعل أعمدة الأرقام numeric(10,0)":' }
    Stop-Bad ($m + ' ' + (@($small | ForEach-Object { $t = $_.Split('|')[1]; 'jv_' + $t + ' ' + (Col-Type $colOf[$t]) } | Select-Object -Unique) -join ',  '))
}
if ($fix.Count -gt 0) {
    Plan (T 'Design of the number columns [branchs], for all branches:' 'تصميم أعمدة الأرقام [branchs]، لكل الفروع:')
    foreach ($c in $fix) { Plan ('    ' + $c.name + '   ' + (Col-Type $c) + '  ->  numeric(10,0)') }
} elseif (([string]$V['cols'] -eq '1') -and ($left -eq 0)) { Info (T 'The number columns are numeric(10,0) already.' 'أعمدة الأرقام هي numeric(10,0) أصلاً.') }
$back = @()      # going back: only a hint, never refused when no document has the number
foreach ($b in $only) {
    $l = @($todo | Where-Object { $_.Split('|')[0] -eq $b })
    if ($l.Count -eq 0) { continue }
    Plan ((T 'Branch' 'فرع') + ' ' + $b + '  ' + $y.bn[$b] + $mark + ':')
    foreach ($k in $l) {
        $t = $k.Split('|')[1]
        Plan ('    ' + $t + '  ' + $y.tn[$t] + $mark + ':   ' + (T 'next number' 'الرقم التالي') + $mark + '  ' + ($y.last[$k] + 1) + '  ->  ' + $want[$k])
        if ($want[$k] -le $y.last[$k]) { $back += ($b + '/' + $t) }
    }
}
if ($back.Count -gt 0) { Warn ((T 'These numbers go BACK. No document in this year has them, but make sure none was printed or sent with them:' 'هذه الأرقام ترجع إلى الخلف. لا يوجد مستند بها في هذه السنة، لكن تأكد أنه لم يُطبع أو يُرسل مستند بها:') + ' ' + ($back -join ', ')) }
# (the sections have their own counters in some companies)
try { if (SqlVal "SELECT COL_LENGTH(N'dbo.sctions', N'jv_04')" $src) { if ([long](SqlVal 'SELECT COUNT(*) FROM dbo.sctions WHERE ISNULL(jv_04, 0) + ISNULL(jv_05, 0) + ISNULL(jv_01, 0) <> 0' $src) -gt 0) {
    Warn (T 'This company also has numbers per section [sctions]. Those are not changed here.' 'لهذه الشركة أرقام لكل قسم أيضاً [sctions]. هذه لا تتغير هنا.')
} } } catch { }
Plan (T 'No document is changed. The invoices of the cashier program (point of sale) have their own numbers and do not follow this.' 'لا يتغير أي مستند. فواتير برنامج الكاشير (نقاط البيع) لها أرقامها الخاصة ولا تتبع هذا.')
if ($Phase -ne 'Run') { return }

# ------------------------------------------------------------------------ RUN
# ---- the old numbers first, as SQL that puts them back
Step (T 'Saving the old numbers' 'حفظ الأرقام القديمة')
$sets = @{}; $undo = @()
foreach ($b in $only) {
    $l = @($todo | Where-Object { $_.Split('|')[0] -eq $b })
    if ($l.Count -eq 0) { continue }
    $sets[$b] = @($l | ForEach-Object { (Q ('jv_' + $_.Split('|')[1])) + ' = ' + ($want[$_] - 1) }) -join ', '
    $undo += ('UPDATE dbo.branchs SET ' + (@($l | ForEach-Object { (Q ('jv_' + $_.Split('|')[1])) + ' = ' + $y.last[$_] }) -join ', ') + ' WHERE br_no = ' + (N $y.raw[$b]) + ';')
}
$dir = Join-Path ([Environment]::GetFolderPath('CommonApplicationData')) 'SQL Manager\doc-numbers'
if (-not (Test-Path -LiteralPath $dir)) { [void](New-Item -ItemType Directory -Path $dir -Force) }
if ($fix.Count -gt 0) {
    foreach ($c in $fix) { $undo += ('-- the design before:  ' + $c.name + '  ' + (Col-Type $c)) }
    # every number of every branch, only to look at
    foreach ($b in $y.brs) { $undo += ('-- all numbers before, branch ' + $b + ':  ' + (@($y.all | ForEach-Object { 'jv_' + $_ + ' = ' + $y.last[$b + '|' + $_] }) -join ', ')) }
}
$uf = Join-Path $dir ($src + '_' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.sql')
[System.IO.File]::WriteAllText($uf, ('-- the document numbers of ' + $src + ' before the change. Run it only if no new document was saved since.' + "`r`nUSE " + (Q $src) + ";`r`n" + ($undo -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding($true)))
Info ('    ' + $uf)
Stop-IfAsked

if ($todo.Count -gt 0) { Step (T 'Writing the new numbers' 'كتابة الأرقام الجديدة') } else { Step (T 'Changing the design of the columns' 'تغيير تصميم الأعمدة') }
try {
    [void](Sql 'SET XACT_ABORT ON; SET LOCK_TIMEOUT 20000; BEGIN TRANSACTION' $src)
    [void](SqlRows 'SELECT br_no FROM dbo.branchs WITH (TABLOCKX, HOLDLOCK)' $src)
    # somebody may have saved a document since the question: then nothing is written
    $base = Read-Last $src $y.all
    foreach ($k in $todo) { if ($base.last[$k] -ne $y.last[$k]) { Stop-Bad ((T 'Somebody saved a document in the meantime, so nothing was changed. Start again:' 'قام شخص بحفظ مستند في هذه الأثناء، لذلك لم يتغير شيء. ابدأ من جديد:') + ' ' + $k.Replace('|', '/')) } }
    # the columns first, then the numbers (all of it in the same transaction)
    $live = 'IF @@TRANCOUNT <> 1 OR DB_NAME() <> ' + (N $src) + " RAISERROR('transaction lost', 16, 1) ELSE "
    foreach ($c in $fix) {
        $x = Q ([string]$c.name); $nu = ' NULL'; if ([int]$c.nu -eq 0) { $nu = ' NOT NULL' }
        # (a default stands in the way only when the kind of the type changes)
        $df = ([string]$c.dn -ne '') -and (-not ([string]$c.t -eq 'numeric'))
        if ($df) { [void](Sql ($live + 'ALTER TABLE dbo.branchs DROP CONSTRAINT ' + (Q ([string]$c.dn))) $src) }
        [void](Sql ($live + 'ALTER TABLE dbo.branchs ALTER COLUMN ' + $x + ' numeric(10,0)' + $nu) $src)
        if ($df) { [void](Sql ($live + 'ALTER TABLE dbo.branchs ADD CONSTRAINT ' + (Q ([string]$c.dn)) + ' DEFAULT ' + $c.dd + ' FOR ' + $x) $src) }
    }
    if ($fix.Count -gt 0) {
        $after = @{}; foreach ($c in (Read-Cols $src)) { $after[[string]$c.name] = $c }
        foreach ($c in $fix) { $a = $after[[string]$c.name]; if (((Col-Type $a) -ne 'numeric(10,0)') -or ($a.nu -ne $c.nu) -or ([string]$a.dn -ne [string]$c.dn) -or ((Bare $a.dd) -ne (Bare $c.dd))) { Stop-Bad ((T 'Safety check: a column is not as planned, nothing was changed:' 'فحص الأمان: عمود ليس كما هو مخطط، لم يتغير شيء:') + ' ' + $c.name) } }
    }
    # (each line writes only while the transaction is still there)
    foreach ($b in $only) { if ($sets.ContainsKey($b)) { [void](Sql ($live + 'UPDATE dbo.branchs SET ' + $sets[$b] + ' WHERE br_no = ' + (N $y.raw[$b])) $src) } }
    $now = Read-Last $src $y.all
    foreach ($k in @($base.last.Keys)) {
        $e = $base.last[$k]; if ($todo -contains $k) { $e = $want[$k] - 1 }
        if ($now.last[$k] -ne $e) { Stop-Bad ((T 'Safety check: a number is not as planned, nothing was changed:' 'فحص الأمان: رقم ليس كما هو مخطط، لم يتغير شيء:') + ' ' + $k.Replace('|', '/')) }
    }
    [void](Sql 'IF @@TRANCOUNT <> 1 RAISERROR(''transaction lost'', 16, 1) ELSE COMMIT TRANSACTION' $src)
} catch {
    $e = $_.Exception.GetBaseException()
    if (($e -is [System.Data.SqlClient.SqlException]) -and ($e.Number -eq 1222)) { Stop-Bad (T 'Another program is using the branch table right now, so nothing was changed. Close TreeSoft on the other computers and start again.' 'برنامج آخر يستخدم جدول الفروع الآن، لذلك لم يتغير شيء. أغلق تري سوفت على الأجهزة الأخرى وابدأ من جديد.') }
    if (($e -is [System.Data.SqlClient.SqlException]) -and (@(5074, 4922, 4928) -contains $e.Number)) { Stop-Bad ((T 'Something in this database is built on that column, so its design cannot be changed. Nothing was changed. Remove the tick to change only the numbers.' 'يوجد شيء في قاعدة البيانات مبني على هذا العمود فلا يمكن تغيير تصميمه. لم يتغير شيء. أزل التحديد لتغيير الأرقام فقط.') + '   ' + $e.Message) }
    throw
}
foreach ($c in $fix) { Info ('    ' + $c.name + '   ' + (Col-Type $c) + '  ->  numeric(10,0)') }
foreach ($k in $todo) { $bt = $k.Split('|'); Info ('    ' + $bt[0] + ' / ' + $bt[1] + '  ' + $y.tn[$bt[1]] + $mark + ':   ' + ($y.last[$k] + 1) + '  ->  ' + $want[$k]) }
if ($todo.Count -eq 0) { Good ((T 'Done. The number columns are numeric(10,0) now; no number was changed' 'تم. أعمدة الأرقام أصبحت numeric(10,0)، ولم يتغير أي رقم') + '   (' + $fix.Count + ')'); return }
Good ((T 'Done. The next documents get these numbers' 'تم. المستندات التالية تأخذ هذه الأرقام') + '   (' + $todo.Count + ')')
Info (T 'If TreeSoft is open, close it and open it again, then make one invoice and look at its number.' 'إذا كان تري سوفت مفتوحاً فأغلقه وافتحه من جديد، ثم أنشئ فاتورة واحدة وانظر إلى رقمها.')
#@EOF
