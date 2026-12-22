#@ID: move-folder
#@API: 1
#@TITLE: Move the TreeSoft folder | نقل مجلد تري سوفت
#@NOTE: Moves the whole program folder, with its databases, to another place. Everyone is disconnected, the databases are detached, the folder is copied and checked, and the databases are attached again with the SAME names. The old folder is kept, renamed "... old". | ينقل مجلد البرنامج كاملاً مع قواعد بياناته إلى مكان آخر. يُقطع اتصال الجميع وتُفصل القواعد ثم يُنسخ المجلد ويُفحص وتُرفق القواعد من جديد بنفس الأسماء. يبقى المجلد القديم باسم "... old".
#@NEEDS: local
#@BUTTON: Move the folder | نقل المجلد
#@FIELD: src | list | Folder to move | المجلد المراد نقله | | refresh
#@FIELD: dest | folder | Move it into | نقله إلى داخل | |
#@FIELD: close | check | Close TreeSoft here if it is open (unsaved work is lost) | إغلاق تري سوفت إن كان مفتوحاً (يضيع ما لم يُحفظ) | 0 |
#@FIELD: links | check | Update desktop, Start menu and taskbar shortcuts | تحديث اختصارات سطح المكتب وقائمة ابدأ وشريط المهام | 1 |
#@END

# =============================================================================
#  THE DATA COMES FIRST. Nothing is ever deleted or overwritten: the folder is
#  COPIED, every file is checked, and only then is the old folder renamed. If
#  any step fails, the databases are attached again from the ORIGINAL files,
#  which this script never changes.
# =============================================================================

function Is-Under([string]$path, [string]$root) {
    return ($path.TrimEnd('\') + '\').StartsWith($root.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)
}
function Get-DbFiles {
    return SqlRows ("SELECT d.name AS db, d.state_desc AS st, d.is_trustworthy_on AS tw, d.is_db_chaining_on AS ch, d.is_broker_enabled AS br," +
        " ISNULL(SUSER_SNAME(d.owner_sid), N'') AS own, mf.type AS ft, mf.physical_name AS f FROM sys.databases d" +
        " JOIN sys.master_files mf ON mf.database_id = d.database_id WHERE d.database_id > 4 AND d.source_database_id IS NULL ORDER BY d.name, mf.file_id")
}
# the program folder a database file belongs to: the nearest folder above it
# that holds the program itself
function Get-Root([string]$file) {
    $p = Split-Path -Parent $file
    for ($i = 0; ($i -lt 4) -and $p; $i++) {
        if ((Test-Path -LiteralPath (Join-Path $p 'ServerSetting.txt')) -or (Test-Path -LiteralPath (Join-Path $p 'TreeSoft.exe'))) {
            if ($p.Length -gt 3) { return $p.TrimEnd('\') }
            return ''
        }
        $p = Split-Path -Parent $p
    }
    return ''
}

if ($Phase -eq 'Init') {
    $roots = New-Object System.Collections.ArrayList
    $mine = ''
    foreach ($r in (Get-DbFiles)) {
        $x = Get-Root ([string]$r.f)
        if ($x) {
            if (-not ($roots -contains $x)) { [void]$roots.Add($x) }
            if ($WorkDb -and ([string]$r.db -eq $WorkDb)) { $mine = $x }
        }
    }
    Set-Choices 'src' $roots
    if ($roots.Count -eq 0) {
        Warn (T 'No database on this server is inside a TreeSoft folder, so there is nothing to move.' 'لا توجد على هذا الخادم قاعدة بيانات داخل مجلد تري سوفت، فلا يوجد ما يُنقل.')
        return
    }
    $cur = [string]$V['src']
    if (-not ($roots -contains $cur)) { if ($mine) { $cur = $mine } else { $cur = $roots[0] } }
    Set-Field 'src' $cur
    $names = @(Get-DbFiles | Where-Object { Is-Under ([string]$_.f) $cur } | ForEach-Object { [string]$_.db } | Sort-Object -Unique)
    Info ((T 'Databases in this folder:' 'قواعد البيانات في هذا المجلد:') + '  ' + ($names -join ', '))
    return
}

# ---------------------------------------------------------------------- CHECK
$src = ([string]$V['src']).TrimEnd('\')
$destRoot = ([string]$V['dest']).Trim()
if (-not (Is-Admin)) { Stop-Bad (T 'The program must be started as administrator for this.' 'يجب تشغيل البرنامج كمسؤول لهذا الاختصار.') }
if (-not $src) { Stop-Bad (T 'Choose the folder to move.' 'اختر المجلد المراد نقله.') }
if (-not $destRoot) { Stop-Bad (T 'Choose where to move it.' 'اختر مكان النقل.') }
if (-not (Test-Path -LiteralPath $src -PathType Container)) { Stop-Bad ((T 'This folder does not exist:' 'هذا المجلد غير موجود:') + ' ' + $src) }
if (-not [System.IO.Path]::IsPathRooted($destRoot) -or $destRoot.StartsWith('\\')) { Stop-Bad (T 'Choose a folder on a disk of this computer, not a network folder.' 'اختر مجلداً على قرص هذا الجهاز وليس مجلد شبكة.') }
# "E:" alone means E:'s CURRENT folder to Windows (for C: that is C:\Windows) -
# the drive itself is meant
if ($destRoot -match '^[A-Za-z]:$') { $destRoot += '\' }
$destRoot = [System.IO.Path]::GetFullPath($destRoot)
$name = Split-Path -Leaf $src
$parent = Split-Path -Parent $src
$new = Join-Path $destRoot $name
if ($new -eq $src) { Stop-Bad (T 'The folder is already there. Choose another place.' 'المجلد موجود هناك أصلاً. اختر مكاناً آخر.') }
if (Is-Under $new $src) { Stop-Bad (T 'The new place is inside the folder itself. Choose another one.' 'المكان الجديد داخل المجلد نفسه. اختر مكاناً آخر.') }
if (Is-Under $destRoot $env:SystemRoot) { Stop-Bad (T 'Not inside the Windows folder.' 'لا يمكن النقل داخل مجلد ويندوز.') }
if (Test-Path -LiteralPath $new) { Stop-Bad ((T 'There is already something with that name, and it is never overwritten:' 'يوجد شيء بهذا الاسم ولا تتم الكتابة فوقه أبداً:') + ' ' + $new) }
$drv = New-Object System.IO.DriveInfo([System.IO.Path]::GetPathRoot($destRoot))
if (-not $drv.IsReady) { Stop-Bad ((T 'This disk is not ready:' 'هذا القرص غير جاهز:') + ' ' + $drv.Name) }
if ($drv.DriveType -ne 'Fixed') { Stop-Bad (T 'Choose an internal disk. SQL Server must not keep its databases on a USB or network disk.' 'اختر قرصاً داخلياً. لا يجوز أن تكون قواعد SQL على قرص USB أو شبكة.') }
if (@('NTFS', 'ReFS') -notcontains $drv.DriveFormat) { Stop-Bad ((T 'This disk is not NTFS:' 'هذا القرص ليس NTFS:') + ' ' + $drv.Name + ' ' + $drv.DriveFormat) }

$old = Join-Path $parent ($name + ' old')
for ($i = 2; Test-Path -LiteralPath $old; $i++) { $old = Join-Path $parent ($name + ' old ' + $i) }

$all = @(Get-DbFiles)
$dbs = @($all | Where-Object { Is-Under ([string]$_.f) $src } | ForEach-Object { [string]$_.db } | Sort-Object -Unique)
if ($dbs.Count -eq 0) { Stop-Bad (T 'No database of this server is in that folder.' 'لا توجد قاعدة بيانات من هذا الخادم في هذا المجلد.') }
foreach ($r in $all) {
    if ($dbs -notcontains [string]$r.db) { continue }
    if ([string]$r.st -ne 'ONLINE') { Stop-Bad ((T 'This database is not ONLINE, repair it first with "Fix SQL problems":' 'هذه القاعدة ليست ONLINE، أصلحها أولاً من "إصلاح مشاكل SQL":') + ' ' + $r.db + ' (' + $r.st + ')') }
    if ([int]$r.ft -gt 1) { Stop-Bad ((T 'This database has FILESTREAM / full-text files, which this shortcut does not move:' 'تحتوي هذه القاعدة على ملفات خاصة لا ينقلها هذا الاختصار:') + ' ' + $r.db) }
}
$snap = SqlVal ("SELECT TOP 1 DB_NAME(source_database_id) FROM sys.databases WHERE source_database_id IN (SELECT database_id FROM sys.databases WHERE name IN (" + (($dbs | ForEach-Object { N $_ }) -join ',') + "))")
if ($snap) { Stop-Bad ((T 'This database has a snapshot, so it cannot be detached:' 'لهذه القاعدة لقطة (snapshot) فلا يمكن فصلها:') + ' ' + $snap) }

# database files in the folder that belong to ANOTHER SQL Server
$ours = @{}
foreach ($r in $all) { $ours[([string]$r.f).ToLower()] = 1 }
foreach ($f in @(Get-ChildItem -LiteralPath $src -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { (-not $_.PSIsContainer) -and (@('.mdf', '.ndf', '.ldf') -contains $_.Extension.ToLower()) })) {
    if ($ours.ContainsKey($f.FullName.ToLower())) { continue }
    try { $h = [System.IO.File]::Open($f.FullName, 'Open', 'Read', 'None'); $h.Close() }
    catch [System.IO.IOException] { Stop-Bad ((T 'Another SQL Server is using this file. Connect to that server and move the folder from there:' 'خادم SQL آخر يستخدم هذا الملف. اتصل بذلك الخادم وانقل المجلد من هناك:') + ' ' + $f.FullName) }
    catch { }
}
# SQL SERVER ITSELF in the folder (its system databases or its program): those
# files are in use as long as SQL Server runs, the copy would fail half way
foreach ($r in @(SqlRows 'SELECT physical_name AS f FROM sys.master_files WHERE database_id <= 4')) {
    if (Is-Under ([string]$r.f) $src) { Stop-Bad ((T 'SQL Server itself keeps its system databases in this folder, so it cannot be moved with this shortcut:' 'يحفظ SQL Server قواعد النظام الخاصة به في هذا المجلد، فلا يمكن نقله بهذا الاختصار:') + ' ' + $r.f) }
}
try {
    foreach ($r in @(SqlRows 'SELECT filename AS f FROM sys.dm_server_services')) {
        $x = ([string]$r.f).Trim().TrimStart('"')
        if ($x.IndexOf('"') -gt 0) { $x = $x.Substring(0, $x.IndexOf('"')) }
        if ($x -and (Is-Under $x $src)) { Stop-Bad ((T 'SQL Server is installed inside this folder, so it cannot be moved with this shortcut:' 'برنامج SQL Server مثبت داخل هذا المجلد، فلا يمكن نقله بهذا الاختصار:') + ' ' + $x) }
    }
} catch [System.ApplicationException] { throw } catch { }
# the default folders of SQL Server pointing into it: they keep the OLD path
$defs = @()
foreach ($q in @("SELECT CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS nvarchar(512))", "SELECT CAST(SERVERPROPERTY('InstanceDefaultLogPath') AS nvarchar(512))",
                 "DECLARE @p nvarchar(512); EXEC master.dbo.xp_instance_regread N'HKEY_LOCAL_MACHINE', N'Software\Microsoft\MSSQLServer\MSSQLServer', N'BackupDirectory', @p OUTPUT; SELECT @p")) {
    try { $x = [string](SqlVal $q); if ($x -and (Is-Under $x $src)) { $defs += $x.TrimEnd('\') } } catch { }
}

# A FILE THAT ANOTHER PROGRAM HOLDS OPEN cannot be copied. Looked for before
# anything is changed, so that the databases are never detached for nothing.
# The databases of this server in the folder are left out: they are detached first.
function Find-Locked {
    $o = @()
    foreach ($f in @(Get-ChildItem -LiteralPath $src -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer })) {
        if ($ours.ContainsKey($f.FullName.ToLower())) { continue }
        try { $h = [System.IO.File]::Open($f.FullName, 'Open', 'Read', 'ReadWrite, Delete'); $h.Close() }
        catch [System.IO.IOException] { $o += $f.FullName; if ($o.Count -ge 5) { break } }
        catch { }
    }
    return $o
}

$files = @(Get-ChildItem -LiteralPath $src -Recurse -Force | Where-Object { -not $_.PSIsContainer })
$bytes = [long]0
foreach ($f in $files) { $bytes += $f.Length }
$need = [long]($bytes * 1.05) + 200MB
if ($drv.AvailableFreeSpace -lt $need) { Stop-Bad ((T 'Not enough free space on' 'المساحة الحرة لا تكفي على') + ' ' + $drv.Name + '  ' + [string][int]($need / 1MB) + ' MB / ' + [string][int]($drv.AvailableFreeSpace / 1MB) + ' MB') }

# THIS PROGRAM MAY ITSELF BE INSIDE THE FOLDER (many keep SQL Manager next to
# TreeSoft). Its own processes are never closed, and they do not stop the move:
# the folder is copied, not moved. Only the RENAME of the old folder has to wait
# until the program is closed - see Rename-Later.
# Its processes: the parent of this one (SqlTableManager.tmp, in TEMP) and the
# .exe of the same name that started it.
function Get-Own {
    $o = @()
    try {
        $me = Get-WmiObject Win32_Process -Filter ('ProcessId=' + $PID)
        $host1 = Get-WmiObject Win32_Process -Filter ('ProcessId=' + $me.ParentProcessId)
        if ($host1) {
            $o += $host1
            $up = Get-WmiObject Win32_Process -Filter ('ProcessId=' + $host1.ParentProcessId)
            if ($up -and ([System.IO.Path]::GetFileNameWithoutExtension($up.Name) -eq [System.IO.Path]::GetFileNameWithoutExtension($host1.Name))) { $o += $up }
        }
    } catch { }
    return $o
}
$own = @(Get-Own)
$ownIds = @($PID) + @($own | ForEach-Object { [int]$_.ProcessId })
$inside = (@($own | Where-Object { $_.ExecutablePath -and (Is-Under $_.ExecutablePath $src) }).Count -gt 0)

function Get-Running {
    $o = @()
    foreach ($p in @(Get-Process -ErrorAction SilentlyContinue)) {
        if ($ownIds -contains $p.Id) { continue }
        $pp = ''
        try { $pp = [string]$p.Path } catch { }
        if ($pp -and (Is-Under $pp $src)) { $o += $p }
    }
    return $o
}
$run = @(Get-Running)
if (($run.Count -gt 0) -and ($V['close'] -ne '1')) {
    Stop-Bad ((T 'A program in this folder is open. Save and close it, or tick "Close TreeSoft here":' 'برنامج من هذا المجلد مفتوح. احفظ العمل وأغلقه، أو ضع علامة على "إغلاق تري سوفت":') + ' ' + (@($run | ForEach-Object { $_.ProcessName } | Sort-Object -Unique) -join ', '))
}
$lockMsg = T 'Another program holds these files open, so they cannot be copied. Close it (or restart Windows) and try again. Nothing was changed:' 'برنامج آخر يفتح هذه الملفات فلا يمكن نسخها. أغلقه (أو أعد تشغيل ويندوز) وحاول مرة أخرى. لم يتغير شيء:'
if ($run.Count -eq 0) {
    $lk = @(Find-Locked)
    if ($lk.Count -gt 0) { Stop-Bad ($lockMsg + ' ' + ($lk -join ' ; ')) }
}

$who = SqlRows ("SELECT DISTINCT ISNULL(s.host_name, N'?') AS h, ISNULL(s.program_name, N'') AS p FROM sys.sysprocesses x JOIN sys.dm_exec_sessions s ON s.session_id = x.spid" +
    " WHERE x.spid <> @@SPID AND x.dbid IN (SELECT database_id FROM sys.databases WHERE name IN (" + (($dbs | ForEach-Object { N $_ }) -join ',') + ")) AND s.program_name NOT LIKE N'SQL Manager%'")

Plan (T ('From:  ' + $src) 'من')
Plan (T ('To:  ' + $new + '   (' + $files.Count + ' files, ' + [string][int]($bytes / 1MB) + ' MB)') 'إلى')
Plan (T ('Databases detached, then attached again with the same names:  ' + ($dbs -join ', ')) 'قواعد تُفصل ثم تُرفق بنفس الأسماء')
Plan (T ('The old folder is kept as:  ' + $old) 'يبقى المجلد القديم باسم')
if ($inside) { Plan (T 'SQL Manager itself runs from this folder. That is fine: the old folder is renamed when you close SQL Manager.' 'مدير SQL نفسه يعمل من هذا المجلد. لا مشكلة: ستُعاد تسمية المجلد القديم عند إغلاق مدير SQL.') }
if (@($who).Count -gt 0) { Plan (T ('Connected now and WILL BE DISCONNECTED:  ' + (@($who | ForEach-Object { ([string]$_.h).Trim() } | Sort-Object -Unique) -join ', ')) 'متصلون الآن وسيُقطع اتصالهم') }
if ($run.Count -gt 0) { Plan (T ('Programs that will be closed:  ' + (@($run | ForEach-Object { $_.ProcessName } | Sort-Object -Unique) -join ', ')) 'برامج سيتم إغلاقها') }

# what else on this PC points at the old folder and is not changed by this script
$shares = @()
try { $shares = @(Get-WmiObject Win32_Share | Where-Object { $_.Path -and (Is-Under $_.Path $src) } | ForEach-Object { $_.Name }) } catch { }
if ($shares.Count -gt 0) { Warn ((T 'This folder is shared on the network. Share the new folder again with the same name afterwards:' 'هذا المجلد مشارك على الشبكة. شارك المجلد الجديد بنفس الاسم بعد النقل:') + ' ' + ($shares -join ', ')) }
$svcs = @()
try { $svcs = @(Get-WmiObject Win32_Service | Where-Object { $_.PathName -and ($_.PathName.ToLower().Contains($src.ToLower() + '\')) } | ForEach-Object { $_.Name }) } catch { }
if ($svcs.Count -gt 0) { Warn ((T 'A Windows service runs from this folder and must be set to the new place by hand:' 'خدمة ويندوز تعمل من هذا المجلد ويجب ضبطها يدوياً على المكان الجديد:') + ' ' + ($svcs -join ', ')) }
if ($defs.Count -gt 0) { Warn ((T 'A default folder of SQL Server (new databases or backups) points into this folder and is not changed. Set it to the new place afterwards (SQL Manager or SSMS, server properties):' 'أحد المجلدات الافتراضية لـ SQL Server (للقواعد الجديدة أو النسخ الاحتياطية) يشير إلى هذا المجلد ولن يتغير. اضبطه على المكان الجديد بعد النقل:') + ' ' + (($defs | Sort-Object -Unique) -join ', ')) }
if ($Phase -ne 'Run') { return }

# ------------------------------------------------------------------------ RUN
if ($run.Count -gt 0) {
    Step (T 'Closing the program' 'إغلاق البرنامج')
    foreach ($p in $run) { try { [void]$p.CloseMainWindow() } catch { } }
    for ($i = 0; ($i -lt 10) -and (@(Get-Running).Count -gt 0); $i++) { Start-Sleep -Seconds 1 }
    foreach ($p in @(Get-Running)) { try { $p.Kill(); [void]$p.WaitForExit(5000) } catch { } }
    if (@(Get-Running).Count -gt 0) { Stop-Bad (T 'The program could not be closed. Nothing was changed.' 'تعذر إغلاق البرنامج. لم يتغير شيء.') }
    $lk = @(Find-Locked)
    if ($lk.Count -gt 0) { Stop-Bad ($lockMsg + ' ' + ($lk -join ' ; ')) }
}
Stop-IfAsked

# the statements that attach everything again, from the old and the new place
$meta = @{}
foreach ($d in $dbs) {
    $m = @{ Files = @(); Row = $null }
    foreach ($r in $all) { if ([string]$r.db -eq $d) { $m.Files += [string]$r.f; $m.Row = $r } }
    $meta[$d] = $m
}
function Map([string]$f, [bool]$toNew) { if ($toNew -and (Is-Under $f $src)) { return $new + $f.Substring($src.Length) } ; return $f }
function AttachSql([string]$d, [bool]$toNew) {
    return 'CREATE DATABASE ' + (Q $d) + ' ON ' + ((@($meta[$d].Files) | ForEach-Object { '(FILENAME = ' + (N (Map $_ $toNew)) + ')' }) -join ', ') + ' FOR ATTACH;'
}
$recover = Join-Path $OutDir ('attach-again-' + $name + '.sql')
[System.IO.File]::WriteAllLines($recover, [string[]](@('-- run this to attach the databases again from the original folder') + @($dbs | ForEach-Object { AttachSql $_ $false })), (New-Object System.Text.UTF8Encoding($true)))

# After a detach, SQL Server can leave a file that only its own account may read
function Open-ToAdmins([string]$f) {
    if ((Run-Exe 'icacls.exe' @($f, '/grant', '*S-1-5-32-544:F', '/C', '/Q')) -ne 0) {
        [void](Run-Exe 'takeown.exe' @('/F', $f, '/A'))
        [void](Run-Exe 'icacls.exe' @($f, '/grant', '*S-1-5-32-544:F', '/C', '/Q'))
    }
}
function Restore-Settings([string]$d) {
    $r = $meta[$d].Row
    if ([string]$r.own) { try { [void](Sql ('ALTER AUTHORIZATION ON DATABASE::' + (Q $d) + ' TO ' + (Q ([string]$r.own)))) } catch { Info ((T 'Owner not set:' 'لم يُضبط المالك:') + ' ' + $d + ' - ' + $_.Exception.GetBaseException().Message) } }
    if ([bool]$r.tw) { try { [void](Sql ('ALTER DATABASE ' + (Q $d) + ' SET TRUSTWORTHY ON')) } catch { } }
    if ([bool]$r.ch) { try { [void](Sql ('ALTER DATABASE ' + (Q $d) + ' SET DB_CHAINING ON')) } catch { } }
    if ([bool]$r.br) { try { [void](Sql ('ALTER DATABASE ' + (Q $d) + ' SET ENABLE_BROKER WITH ROLLBACK IMMEDIATE')) } catch { } }
}
function Detach([string]$d) {
    for ($i = 1; ; $i++) {
        try {
            [void](Sql ('ALTER DATABASE ' + (Q $d) + ' SET SINGLE_USER WITH ROLLBACK IMMEDIATE; EXEC master.dbo.sp_detach_db @dbname = ' + (N $d) + ", @skipchecks = N'true';"))
            return
        } catch {
            if ($i -ge 4) { try { [void](Sql ('ALTER DATABASE ' + (Q $d) + ' SET MULTI_USER WITH ROLLBACK IMMEDIATE')) } catch { } ; throw }
            Start-Sleep -Seconds 2
        }
    }
}
function Exists([string]$d) { return ([int](SqlVal ('SELECT COUNT(*) FROM sys.databases WHERE name = ' + (N $d))) -gt 0) }

$detached = New-Object System.Collections.ArrayList
$attached = New-Object System.Collections.ArrayList
$moved = $false
$noAcl = $false
try {
    Step (T 'Disconnecting everyone and detaching the databases' 'قطع الاتصالات وفصل قواعد البيانات')
    foreach ($d in $dbs) {
        Detach $d
        [void]$detached.Add($d)
        Info ('    ' + $d)
    }
    foreach ($d in $dbs) { foreach ($f in $meta[$d].Files) { Open-ToAdmins $f } }

    Step ((T 'Copying the folder' 'نسخ المجلد') + ':  ' + $new)
    if (-not (Test-Path -LiteralPath $destRoot)) { [void](New-Item -ItemType Directory -Path $destRoot -Force) }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = Join-Path $env:SystemRoot 'System32\robocopy.exe'
    $psi.Arguments = '"' + $src + '" "' + $new + '" /E /COPY:DATS /DCOPY:T /XJ /R:3 /W:2 /MT:8 /NFL /NDL /NP /NJH /NJS'
    $psi.WorkingDirectory = $env:SystemRoot   # the inherited one may not exist, see HOW-TO
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    # BIG DATA: there is no time limit anywhere - not here, not in SQL Manager,
    # not on the SQL commands. A slow disk only makes it take longer. The size
    # of the copy is looked at every 5 s (a folder with many files is costly to
    # count), and Stop is answered within a second.
    $rc = [System.Diagnostics.Process]::Start($psi)
    $tick = 0
    while (-not $rc.WaitForExit(1000)) {
        if (Test-Path -LiteralPath ($script:Out + '.cancel')) { try { $rc.Kill(); [void]$rc.WaitForExit(5000) } catch { } ; Stop-IfAsked }
        $tick++
        if (($tick % 5) -ne 1) { continue }
        $d0 = [long]0
        foreach ($f in @(Get-ChildItem -LiteralPath $new -Recurse -Force -ErrorAction SilentlyContinue)) { if (-not $f.PSIsContainer) { $d0 += $f.Length } }
        Progress $d0 $bytes
    }
    if ($rc.ExitCode -ge 8) { Stop-Bad ((T 'Windows could not copy every file (robocopy code' 'تعذر على ويندوز نسخ كل الملفات (رمز robocopy') + ' ' + $rc.ExitCode + ')') }
    # ROBOCOPY'S TRAP: when it may not copy the PERMISSIONS of the folder
    # (/COPY:S, "ERROR 5 Copying NTFS Security"), it copies nothing at all and
    # still answers 0 = success. Then once more without the permissions: the
    # copy takes those of its new place, and SQL Server gets its own below.
    $miss = 0
    foreach ($f in @(Get-ChildItem -LiteralPath $src -Recurse -Force -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer })) {
        if (-not [System.IO.File]::Exists($new + $f.FullName.Substring($src.Length))) { $miss++ }
    }
    if ($miss -gt 0) {
        Info ((T '    Windows did not let the folder permissions be copied - copying again without them. Files missing:' '    لم يسمح ويندوز بنسخ صلاحيات المجلد - جارٍ النسخ مرة أخرى بدونها. الملفات الناقصة:') + ' ' + $miss)
        $psi.Arguments = $psi.Arguments.Replace('/COPY:DATS', '/COPY:DAT')
        $rc = [System.Diagnostics.Process]::Start($psi)
        while (-not $rc.WaitForExit(1000)) {
            if (Test-Path -LiteralPath ($script:Out + '.cancel')) { try { $rc.Kill(); [void]$rc.WaitForExit(5000) } catch { } ; Stop-IfAsked }
        }
        if ($rc.ExitCode -ge 8) { Stop-Bad ((T 'Windows could not copy every file (robocopy code' 'تعذر على ويندوز نسخ كل الملفات (رمز robocopy') + ' ' + $rc.ExitCode + ')') }
        $noAcl = $true
    }

    # every file is there with its size; the database files are read back in
    # full, both of them, and must be byte for byte the same (SHA-256). A big
    # database takes a while: the bar moves, and Stop puts everything back.
    Step (T 'Checking every copied file' 'فحص كل ملف منسوخ')
    $dbBytes = [long]0
    $srcFiles = @(Get-ChildItem -LiteralPath $src -Recurse -Force | Where-Object { -not $_.PSIsContainer })
    foreach ($f in $srcFiles) { if (@('.mdf', '.ndf', '.ldf') -contains $f.Extension.ToLower()) { $dbBytes += 2 * $f.Length } }
    $script:hashed = [long]0
    $buf = New-Object byte[] (4MB)
    function HashOf([string]$f) {
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $s = [System.IO.File]::Open($f, 'Open', 'Read', 'Read')
        try {
            $k = 0
            while (($n = $s.Read($buf, 0, $buf.Length)) -gt 0) {
                [void]$sha.TransformBlock($buf, 0, $n, $null, 0)
                $script:hashed += $n
                $k++
                if (($k % 16) -eq 0) { Progress $script:hashed $dbBytes; Stop-IfAsked }
            }
            [void]$sha.TransformFinalBlock($buf, 0, 0)
            return [BitConverter]::ToString($sha.Hash)
        } finally { $s.Close() }
    }
    foreach ($f in $srcFiles) {
        $c = $new + $f.FullName.Substring($src.Length)
        if (-not [System.IO.File]::Exists($c)) { Stop-Bad ((T 'Not copied:' 'لم يُنسخ:') + ' ' + $f.FullName) }
        if ((New-Object System.IO.FileInfo($c)).Length -ne $f.Length) { Stop-Bad ((T 'The copy has a different size:' 'حجم النسخة مختلف:') + ' ' + $c) }
        if (@('.mdf', '.ndf', '.ldf') -contains $f.Extension.ToLower()) {
            if ((HashOf $f.FullName) -ne (HashOf $c)) { Stop-Bad ((T 'The copy is not identical:' 'النسخة غير مطابقة:') + ' ' + $c) }
            Info ('    ' + $f.Name + '  =  (' + [string][math]::Round($f.Length / 1MB) + ' MB)')
        }
    }
    Stop-IfAsked

    Step (T 'Attaching the databases from the new place' 'إرفاق قواعد البيانات من المكان الجديد')
    foreach ($d in $dbs) {
        foreach ($f in $meta[$d].Files) { $x = Map $f $true ; Grant-Sql $x ; Grant-Sql (Split-Path -Parent $x) }
        [void](Sql (AttachSql $d $true))
        [void]$attached.Add($d)
        $st = [string](SqlVal ('SELECT state_desc FROM sys.databases WHERE name = ' + (N $d)))
        if ($st -ne 'ONLINE') { Stop-Bad ($d + ': ' + $st) }
        [void](SqlVal 'SELECT COUNT(*) FROM sys.tables' $d)
        Restore-Settings $d
        try { [void](Sql ('ALTER DATABASE ' + (Q $d) + ' SET MULTI_USER WITH ROLLBACK IMMEDIATE')) } catch { }
        Info ('    ' + $d + '  ONLINE')
    }
    $moved = $true
} catch {
    $why = $_.Exception.GetBaseException()
    # ---- back to exactly how it was: the original files were never changed ----
    if ($detached.Count -gt 0) {
        Warn (T 'It did not work - putting the databases back from the original folder.' 'لم تنجح العملية - جارٍ إرجاع قواعد البيانات من المجلد الأصلي.')
        $bad = @()
        foreach ($d in $detached) {
            try {
                if (($attached -contains $d) -and (Exists $d)) { Detach $d }
                if (-not (Exists $d)) {
                    foreach ($f in $meta[$d].Files) { Grant-Sql $f }
                    [void](Sql (AttachSql $d $false))
                    Restore-Settings $d
                }
                try { [void](Sql ('ALTER DATABASE ' + (Q $d) + ' SET MULTI_USER WITH ROLLBACK IMMEDIATE')) } catch { }
                Good ('    ' + $d + '  ' + (T 'is back' 'عادت'))
            } catch { $bad += $d; Rec 'E' ($d + ': ' + $_.Exception.GetBaseException().Message) }
        }
        if ($bad.Count -gt 0) { Warn ((T 'Attach these by hand from the original folder with this file:' 'أرفق هذه القواعد يدوياً من المجلد الأصلي بهذا الملف:') + ' ' + $recover) }
    }
    if (Test-Path -LiteralPath $new) {
        $part = $new + ' incomplete ' + (Get-Date -Format 'yyyyMMdd-HHmmss')
        try { [System.IO.Directory]::Move($new, $part); Info ((T 'The unfinished copy was left here, it can be deleted:' 'بقيت النسخة غير المكتملة هنا ويمكن حذفها:') + ' ' + $part) } catch { }
    }
    if ($why -is [System.OperationCanceledException]) { throw $why }
    Stop-Bad ($why.Message + '   ' + (T 'The folder was NOT moved.' 'لم يُنقل المجلد.'))
}

# A hidden helper that waits until this program is closed and renames then. It
# only ever renames: never deletes, never onto an existing name, and only while
# the new folder is there. The paths go through the environment, not the command.
function Rename-Later {
    $cmd = '$ErrorActionPreference=''Stop''; foreach($i in $env:SM_PIDS.Split('','')){ try{ (Get-Process -Id ([int]$i)).WaitForExit() }catch{} };' +
        ' for($n=0;$n -lt 90;$n++){ if(-not (Test-Path -LiteralPath $env:SM_FROM) -or -not (Test-Path -LiteralPath $env:SM_NEW)){ exit };' +
        ' $t=$env:SM_TO; for($k=2;Test-Path -LiteralPath $t;$k++){ $t=$env:SM_TO+'' ''+$k };' +
        ' try{ [IO.Directory]::Move($env:SM_FROM,$t); exit }catch{ Start-Sleep -Seconds 2 } }'
    $q = New-Object System.Diagnostics.ProcessStartInfo
    $q.FileName = Join-Path $PSHOME 'powershell.exe'
    $q.Arguments = '-NoProfile -WindowStyle Hidden -Command "' + $cmd + '"'
    $q.WorkingDirectory = $env:SystemRoot
    $q.UseShellExecute = $false
    $q.CreateNoWindow = $true
    $q.EnvironmentVariables['SM_PIDS'] = ($ownIds -join ',')
    $q.EnvironmentVariables['SM_FROM'] = $src
    $q.EnvironmentVariables['SM_TO'] = $old
    $q.EnvironmentVariables['SM_NEW'] = $new
    foreach ($x in 'TSC_PWD', 'TSC_USER') { if ($q.EnvironmentVariables.ContainsKey($x)) { $q.EnvironmentVariables.Remove($x) } }
    [void][System.Diagnostics.Process]::Start($q)
}

Step (T 'Renaming the old folder' 'إعادة تسمية المجلد القديم')
$okRen = $false
# this helper must not stand in the folder itself
[Environment]::CurrentDirectory = $env:SystemRoot
if (-not $inside) {
    for ($i = 0; ($i -lt 6) -and (-not $okRen); $i++) {
        try { [System.IO.Directory]::Move($src, $old); $okRen = $true } catch { Start-Sleep -Seconds 1 }
    }
}
if ($okRen) { Info ('    ' + $old) }
else {
    try {
        Rename-Later
        Warn (T ('CLOSE SQL MANAGER NOW: the old folder is still in use. It is renamed by itself after closing, to ' + $old + '.  From now on open SQL Manager and TreeSoft from ' + $new) 'أغلق مدير SQL الآن: المجلد القديم ما زال مستخدماً، وستُعاد تسميته تلقائياً بعد الإغلاق. افتح البرامج من المكان الجديد من الآن')
    } catch { Warn (T ('The old folder is still in use, so it kept its name. Close what is open in it and rename it yourself: ' + $src) 'المجلد القديم ما زال مستخدماً فبقي باسمه. أغلق ما هو مفتوح فيه وأعد تسميته بنفسك') }
}

foreach ($k in 'HKLM:\SOFTWARE\Treesoft', 'HKLM:\SOFTWARE\Wow6432Node\Treesoft') {
    try {
        $x = [string](Get-ItemProperty -Path $k -ErrorAction Stop).InstallDir
        if ($x -and ($x.TrimEnd('\') -eq $src)) { Set-ItemProperty -Path $k -Name 'InstallDir' -Value $new; Info (T '    the updater now knows the new place' 'أصبح برنامج التحديث يعرف المكان الجديد') }
    } catch { }
}

if ($V['links'] -eq '1') {
    Step (T 'Shortcuts' 'الاختصارات')
    $ws = New-Object -ComObject WScript.Shell
    # only a shortcut whose program is INSIDE the moved folder is changed: another
    # TreeSoft on this PC (Treesoft1, Treesoft old ...) keeps its own
    $places = @([Environment]::GetFolderPath('Desktop'), ($env:PUBLIC + '\Desktop'), ($env:ProgramData + '\Microsoft\Windows\Start Menu'))
    foreach ($u in @(Get-ChildItem -LiteralPath (Split-Path -Parent $env:PUBLIC) -Force -ErrorAction SilentlyContinue | Where-Object { $_.PSIsContainer })) {
        $places += ($u.FullName + '\Desktop'), ($u.FullName + '\OneDrive\Desktop'), ($u.FullName + '\AppData\Roaming\Microsoft\Windows\Start Menu'), ($u.FullName + '\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch')
    }
    $n = 0
    foreach ($p in $places) {
        if ((-not $p) -or (-not (Test-Path -LiteralPath $p))) { continue }
        foreach ($l in @(Get-ChildItem -LiteralPath $p -Recurse -Force -Filter '*.lnk' -ErrorAction SilentlyContinue)) {
            try {
                $s = $ws.CreateShortcut($l.FullName)
                if (-not (Is-Under $s.TargetPath $src)) { continue }
                $s.TargetPath = $new + $s.TargetPath.Substring($src.Length)
                if ($s.WorkingDirectory -and (Is-Under $s.WorkingDirectory $src)) { $s.WorkingDirectory = $new + $s.WorkingDirectory.TrimEnd('\').Substring($src.Length) }
                if ($s.IconLocation -and (Is-Under $s.IconLocation $src)) { $s.IconLocation = $new + $s.IconLocation.Substring($src.Length) }
                $s.Save()
                $n++
                Info ('    ' + $l.FullName)
            } catch { Warn ((T 'This shortcut could not be changed:' 'تعذر تغيير هذا الاختصار:') + ' ' + $l.FullName) }
        }
    }
    if ($n -eq 0) { Info (T '    no shortcut pointed at the old folder' 'لا يوجد اختصار يشير إلى المجلد القديم') }
}
if ($noAcl) { Warn (T 'The folder permissions could not be copied: the new folder has the normal permissions of its new place. If TreeSoft users on other PCs work in this folder, check that they can still save.' 'تعذر نسخ صلاحيات المجلد: للمجلد الجديد الصلاحيات العادية لمكانه الجديد. إن كان مستخدمو تري سوفت على أجهزة أخرى يعملون في هذا المجلد فتحقق أنهم ما زالوا يستطيعون الحفظ.') }
Good ((T 'Done. TreeSoft now runs from' 'تم. يعمل تري سوفت الآن من') + '  ' + $new)
Info (T 'Open TreeSoft and check it. When everything is fine you can delete the "old" folder yourself.' 'افتح تري سوفت وتحقق منه. إذا كان كل شيء سليماً يمكنك حذف المجلد القديم بنفسك.')
#@EOF
