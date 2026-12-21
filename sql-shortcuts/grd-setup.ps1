#@ID: grd-setup
#@API: 1
#@TITLE: Prepare GRD (stock count) | تجهيز GRD (الجرد)
#@NOTE: Installs what GRD needs (.NET 3.5 and Visual FoxPro, only when missing), makes a GRD folder for the company and year you choose, writes its ServerSetting and puts its shortcut on the desktop. The databases are not changed. Needs internet. | يثبت ما يحتاجه GRD (‏.NET 3.5 و Visual FoxPro إن لم يكونا موجودين) وينشئ مجلد GRD للشركة والسنة المختارة ويكتب ملف ServerSetting ويضع الاختصار على سطح المكتب. لا تتغير قواعد البيانات. يحتاج إنترنت.
#@BUTTON: Prepare GRD | تجهيز GRD
#@FIELD: comp | list | Company | الشركة | | refresh
#@FIELD: year | list | Year | السنة | |
#@FIELD: dest | folder | Put the GRD folder in | مكان مجلد GRD | |
#@GROUP: What to do | المطلوب
#@FIELD: net | check | Install .NET Framework 3.5 if it is missing | تثبيت ‎.NET Framework 3.5 إن لم يكن موجوداً | 1 |
#@FIELD: vfp | check | Install Visual FoxPro (VFP) if it is missing | تثبيت Visual FoxPro (VFP) إن لم يكن موجوداً | 1 |
#@FIELD: link | check | Shortcut on the desktop | اختصار على سطح المكتب | 1 |
#@END

# =============================================================================
#  WHAT IS DOWNLOADED. The files are not in the program: they are in a release
#  of the InstallerFiles repository. A file is used only when its SHA-256 is the
#  one written here, so AFTER UPLOADING A NEW FILE CHANGE ITS sha LINE TOO:
#      Get-FileHash .\GRD.zip
# =============================================================================
$base = 'https://github.com/wxwf/InstallerFiles/releases/download/grd-tools/'
$need = @{
    grd = @{ file = 'GRD.zip';                 sha = '16B9FCA68C457B9D8EB736AC71DD1BFA86E152D8934E0E612B7BAADD895919DC' }
    vfp = @{ file = 'vfp_user_9_setup.zip';    sha = 'E5B1F5BACD1071283276F95E86EDE117761BADEE84B5DADB4F9BE88F7B61E516' }
    net = @{ file = 'Install-DotNet35.ps1';    sha = 'A0A4F925931C065AB0CF3FE673DDDC7BE3314766D0DC0C667C7390959394B06D' }
}
$exeName = 'TreeSoftGrd.exe'

# .NET would start other programs in the folder this script was started in,
# and that one may not exist for a 64-bit program
[Environment]::CurrentDirectory = $env:SystemRoot
$sys32 = Join-Path $env:SystemRoot 'SysWOW64'          # GRD and VFP are 32-bit
if (-not (Test-Path -LiteralPath $sys32)) { $sys32 = Join-Path $env:SystemRoot 'System32' }

function Has-Net35 {
    try { return ((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v3.5' -ErrorAction Stop).Install -eq 1) } catch { return $false }
}
function Has-Vfp {
    $c = ${env:CommonProgramFiles(x86)}
    if (-not $c) { $c = $env:CommonProgramFiles }
    foreach ($f in 'Microsoft Shared\VFP\vfp9r.dll', 'Microsoft Shared\VFP\vfp8r.dll', 'System\Ole DB\vfpoledb.dll') {
        if (-not (Test-Path -LiteralPath (Join-Path $c $f))) { return $false }
    }
    return $true
}

# Smart App Control (new Windows 11 PCs) blocks programs without a signature, and
# GRD and Visual FoxPro have none. 1 = on. Only the user can switch it off.
function Has-SmartControl {
    try { return ((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy' -ErrorAction Stop).VerifiedAndReputablePolicyState -eq 1) } catch { return $false }
}
$sacText = T 'Windows "Smart App Control" is on and can block GRD and Visual FoxPro, which are old programs without a signature. See Windows Security > App & browser control.' 'ميزة Smart App Control في ويندوز مفعلة وقد تمنع GRD و Visual FoxPro لأنهما برنامجان قديمان بلا توقيع. انظر أمان Windows ثم التحكم في التطبيقات والمتصفح.'

# every TreeSoft or GRD folder on this PC that has a ServerSetting.txt with a
# login; the ones made for this SQL Server first
function Get-Settings {
    $dirs = @()
    foreach ($d in [System.IO.DriveInfo]::GetDrives()) {
        if (($d.DriveType -eq 'Fixed') -and $d.IsReady) { $dirs += @([System.IO.Directory]::GetDirectories($d.Name)) }
    }
    if ($Local) {
        foreach ($r in @(SqlRows 'SELECT DISTINCT physical_name AS f FROM sys.master_files WHERE type = 0 AND database_id > 4')) {
            $p = Split-Path -Parent ([string]$r.f)
            for ($i = 0; ($i -lt 4) -and $p; $i++) { $dirs += $p; $p = Split-Path -Parent $p }
        }
    }
    $inst = ([string]$env:TSC_SERVER).Split('\')[-1]
    $first = @(); $rest = @(); $seen = @{}
    foreach ($d in $dirs) {
        $f = Join-Path $d 'ServerSetting.txt'
        if ($seen.ContainsKey($f.ToLower()) -or (-not [System.IO.File]::Exists($f))) { continue }
        $seen[$f.ToLower()] = 1
        try { $l = @([System.IO.File]::ReadAllLines($f)) } catch { continue }
        if (($l.Count -lt 4) -or (-not $l[2].Trim()) -or (-not $l[3].Trim())) { continue }
        $o = @{ Dir = $d.TrimEnd('\'); User = $l[2].Trim(); Code = $l[3].Trim() }
        if ($l[0].Trim().Split('\')[-1] -eq $inst) { $first += $o } else { $rest += $o }
    }
    return @($first + $rest)
}

$years = @(SqlRows "SELECT name FROM sys.databases WHERE name LIKE N'db[0-9][0-9]y[0-9][0-9][0-9][0-9]' ORDER BY name" | ForEach-Object { [string]$_.name })
$comp = ''
if (([string]$V['comp']) -match '^([0-9][0-9])') { $comp = $matches[1] }

if ($Phase -eq 'Init') {
    if ($years.Count -eq 0) {
        Warn (T 'There is no TreeSoft year on this server (a name like db01y2026).' 'لا توجد سنة تري سوفت على هذا الخادم (اسم مثل db01y2026).')
        return
    }
    $codes = @($years | ForEach-Object { $_.Substring(2, 2) } | Sort-Object -Unique)
    if ($codes -notcontains $comp) {
        if ($years -contains $WorkDb) { $comp = $WorkDb.Substring(2, 2) } else { $comp = $codes[0] }
    }
    # the names of the companies, when the master database can be read
    $names = @{}
    try {
        if (SqlVal "SELECT OBJECT_ID(N'dbmstr.dbo.companys')") {
            foreach ($r in @(SqlRows 'SELECT comp_id, comp_name FROM dbo.companys' 'dbmstr')) { $names[([string]$r.comp_id).Trim()] = ([string]$r.comp_name).Trim() }
        }
    } catch { }
    $show = @($codes | ForEach-Object { if ($names[$_]) { $_ + ' - ' + $names[$_] } else { $_ } })
    Set-Choices 'comp' $show
    Set-Field 'comp' ([string](@($show | Where-Object { $_.StartsWith($comp) })[0]))
    $ys = @($years | Where-Object { $_.Substring(2, 2) -eq $comp } | ForEach-Object { $_.Substring(5) } | Sort-Object -Descending)
    Set-Choices 'year' $ys
    $y = [string]$V['year']
    if ($ys -notcontains $y) { if ($WorkDb.StartsWith('db' + $comp + 'y') -and ($years -contains $WorkDb)) { $y = $WorkDb.Substring(5) } else { $y = $ys[0] } }
    Set-Field 'year' $y
    if (-not $V['dest']) {
        # beside TreeSoft, otherwise the last hard disk
        $s = @(Get-Settings)
        if ($s.Count -gt 0) { $d = Split-Path -Parent $s[0].Dir }
        else { $d = [string](@([System.IO.DriveInfo]::GetDrives() | Where-Object { ($_.DriveType -eq 'Fixed') -and $_.IsReady })[-1].Name) }
        Set-Field 'dest' $d
    }
    if (Has-Net35) { Info (T '.NET Framework 3.5: installed' 'مثبت') } else { Info (T '.NET Framework 3.5: MISSING' 'غير مثبت') }
    if (Has-Vfp) { Info (T 'Visual FoxPro: installed' 'مثبت') } else { Info (T 'Visual FoxPro: MISSING' 'غير مثبت') }
    return
}

# ---------------------------------------------------------------------- CHECK
$year = ([string]$V['year']).Trim()
$db = 'db' + $comp + 'y' + $year
if (-not (Is-Admin)) { Stop-Bad (T 'The program must be started as administrator for this.' 'يجب تشغيل البرنامج كمسؤول لهذا الاختصار.') }
if ((-not $comp) -or ($years -notcontains $db)) { Stop-Bad (T 'Choose the company and the year.' 'اختر الشركة والسنة.') }
if (-not (SqlVal "SELECT OBJECT_ID(N'dbo.items')" $db)) { Stop-Bad ((T 'This does not look like a TreeSoft year:' 'لا تبدو هذه قاعدة سنة لتري سوفت:') + ' ' + $db) }
$dest = ([string]$V['dest']).Trim()
if (-not $dest) { Stop-Bad (T 'Choose where to put the GRD folder.' 'اختر مكان مجلد GRD.') }
if ((-not [System.IO.Path]::IsPathRooted($dest)) -or $dest.StartsWith('\\')) { Stop-Bad (T 'Choose a folder on a disk of this computer, not a network folder.' 'اختر مجلداً على قرص هذا الجهاز وليس على الشبكة.') }
$dest = [System.IO.Path]::GetFullPath($dest)
$name = 'GRD_' + $comp + '_' + $year
$dir = Join-Path $dest $name
if (Test-Path -LiteralPath $dir) { Stop-Bad ((T 'This GRD folder already exists and is never overwritten. Rename or delete it first, or choose another place:' 'مجلد GRD هذا موجود ولا تتم الكتابة فوقه أبداً. أعد تسميته أو احذفه أولاً أو اختر مكاناً آخر:') + ' ' + $dir) }
$drv = New-Object System.IO.DriveInfo([System.IO.Path]::GetPathRoot($dest))
if (-not $drv.IsReady) { Stop-Bad ((T 'This disk is not ready:' 'هذا القرص غير جاهز:') + ' ' + $drv.Name) }

$doNet = (-not (Has-Net35))
$doVfp = (-not (Has-Vfp))
if ($doNet -and ($V['net'] -ne '1')) { Stop-Bad (T '.NET Framework 3.5 is missing and GRD cannot start without it. Tick it.' 'غير مثبت، ولا يعمل GRD بدونه. ضع علامة أمامه.') }
if ($doVfp -and ($V['vfp'] -ne '1')) { Stop-Bad (T 'Visual FoxPro is missing and GRD cannot start without it. Tick it.' 'غير مثبت، ولا يعمل GRD بدونه. ضع علامة أمامه.') }

# THE LOGIN GRD WILL USE: the one typed in this program, otherwise (Windows
# login) the one a TreeSoft folder on this PC already works with
$sets = @(Get-Settings)
if (($env:TSC_WIN -eq '1') -and ($sets.Count -eq 0)) {
    Stop-Bad (T 'GRD needs a SQL login (sa). Go back, connect with "SQL Server login" and the password, then try again.' 'يحتاج GRD إلى دخول SQL (‏sa). ارجع واتصل بدخول SQL Server وكلمة المرور ثم حاول مرة أخرى.')
}

if (Has-SmartControl) { Warn $sacText }
if ($doNet) { Plan (T 'Install:  .NET Framework 3.5 (from Microsoft - this can take 5 to 30 minutes)' 'تثبيت، وقد يستغرق من 5 إلى 30 دقيقة') }
if ($doVfp) { Plan (T 'Install:  Visual FoxPro runtime' 'تثبيت') }
Plan (T ('New folder:  ' + $dir) 'مجلد جديد')
Plan (T ('ServerSetting:  ' + $env:TSC_SERVER + '  /  ' + $db) 'الإعدادات')
if ($V['link'] -eq '1') { Plan (T ('Desktop shortcut:  ' + $name) 'اختصار سطح المكتب') }
if ($Phase -ne 'Run') { return }

# ------------------------------------------------------------------------ RUN
$work = Join-Path $OutDir ('grd-' + [Guid]::NewGuid().ToString('N'))
[void](New-Item -ItemType Directory -Path $work)

function Sha256([string]$f) {
    $h = New-Object System.Security.Cryptography.SHA256Managed
    $s = [System.IO.File]::OpenRead($f)
    try { return ([BitConverter]::ToString($h.ComputeHash($s))).Replace('-', '') } finally { $s.Close() }
}
# Through another network adapter, when a VPN or a cable without internet has
# taken the first place in Windows. $false = none worked.
function Get-ByCurl([string]$u, [string]$to) {
    $c = Join-Path $env:SystemRoot 'System32\curl.exe'
    if (-not (Test-Path -LiteralPath $c)) { return $false }
    $ways = @()
    if ($env:TS_NET_WAY) { $ways += $env:TS_NET_WAY }
    $ways += ''; $ways += 'ipv4'
    foreach ($a in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
        if (([string]$a.OperationalStatus -ne 'Up') -or ([string]$a.NetworkInterfaceType -eq 'Loopback')) { continue }
        foreach ($x in $a.GetIPProperties().UnicastAddresses) {
            $ip = [string]$x.Address
            if (($ip -match '^\d+\.\d+\.\d+\.\d+$') -and ($ip -notlike '169.254.*')) { $ways += $ip }
        }
    }
    foreach ($w in ($ways | Select-Object -Unique)) {
        $o = '-q -s -f -L --proto =https --tlsv1.2 --ssl-no-revoke --connect-timeout 8 --speed-limit 1 --speed-time 60 -o "' + $to + '"'
        if ($w) { $o += ' -4' }
        if ($w -match '^\d') { $o += ' --interface ' + $w }
        $si = New-Object Diagnostics.ProcessStartInfo($c, ($o + ' "' + $u + '"'))
        $si.UseShellExecute = $false; $si.CreateNoWindow = $true; $si.WorkingDirectory = $env:SystemRoot
        $p = [Diagnostics.Process]::Start($si)
        try {
            while (-not $p.WaitForExit(500)) {
                Stop-IfAsked
                if (Test-Path -LiteralPath $to) { Progress ((New-Object IO.FileInfo $to).Length) 0 }
            }
        } finally { if (-not $p.HasExited) { $p.Kill() } }
        if ($p.ExitCode -eq 0) { return $true }
        if ($p.ExitCode -eq 22) { return $false }
    }
    return $false
}
function Get-Needed([string]$k) {
    $n = $need[$k]
    $to = Join-Path $work $n.file
    Step ((T 'Downloading' 'جارٍ التنزيل') + ':  ' + $n.file)
    $why = ''
    # the program already knows that the normal way does not work: other way first
    $order = @(1, 2, 3, 4)
    if ($env:TS_NET_WAY) { $order = @(4, 1, 2, 3) }
    foreach ($i in $order) {
        Stop-IfAsked
        try {
            if ($i -eq 4) {
                if (-not (Get-ByCurl ($base + $n.file) $to)) { if (-not $why) { $why = 'curl' }; continue }
            } elseif ($i -lt 3) {
                try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072 } catch { }
                $rq = [Net.WebRequest]::Create($base + $n.file)
                $rq.Timeout = 30000
                $rq.ReadWriteTimeout = 60000
                $rq.UserAgent = 'SQL-Manager'
                if ($rq.Proxy) { $rq.Proxy.Credentials = [Net.CredentialCache]::DefaultCredentials }
                $rs = $rq.GetResponse()
                $in = $rs.GetResponseStream()
                $o = [System.IO.File]::Create($to)
                try {
                    $buf = New-Object byte[] 262144
                    $sum = [long]0; $next = [long]0
                    while (($c = $in.Read($buf, 0, $buf.Length)) -gt 0) {
                        $o.Write($buf, 0, $c); $sum += $c
                        if ($sum -ge $next) { Progress $sum $rs.ContentLength; $next = $sum + 1MB; Stop-IfAsked }
                    }
                } finally { $o.Close(); $in.Close(); $rs.Close() }
            } else {
                # Windows 7, where .NET 2.0 cannot open today's HTTPS sites
                $h = New-Object -ComObject WinHttp.WinHttpRequest.5.1
                $h.SetTimeouts(30000, 30000, 30000, 300000)
                $h.Open('GET', $base + $n.file, $false)
                $h.Send()
                if ($h.Status -ne 200) { throw ('HTTP ' + $h.Status) }
                [System.IO.File]::WriteAllBytes($to, [byte[]]$h.ResponseBody)
            }
            if ((Sha256 $to) -eq $n.sha) { return $to }
            $why = T 'the file is not the expected one (SHA-256)' 'الملف ليس هو المتوقع'
        } catch [System.OperationCanceledException] { throw }
        catch { $why = $_.Exception.GetBaseException().Message }
        Start-Sleep -Seconds 1
    }
    Stop-Bad ((T 'Could not be downloaded:' 'تعذر التنزيل:') + ' ' + $base + $n.file + '   ' + $why)
}
function Expand-Zip([string]$zip, [string]$to) {
    [void](New-Item -ItemType Directory -Path $to -Force)
    $ok = $false
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction Stop
        [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $to)
        $ok = $true
    } catch { }
    if (-not $ok) {     # Windows 7 without .NET 4.5: the way Explorer does it
        $sh = New-Object -ComObject Shell.Application
        $sh.NameSpace($to).CopyHere($sh.NameSpace($zip).Items(), 1556)
    }
}
# a program with its own window hidden; waits for it, at most $min minutes
function Run-Wait([string]$exe, [string]$arg, [int]$min) {
    $p = New-Object System.Diagnostics.ProcessStartInfo
    $p.FileName = $exe
    $p.Arguments = $arg
    $p.WorkingDirectory = $env:SystemRoot
    $p.UseShellExecute = $false
    $p.CreateNoWindow = $true
    foreach ($x in 'TSC_PWD', 'TSC_USER') { if ($p.EnvironmentVariables.ContainsKey($x)) { $p.EnvironmentVariables.Remove($x) } }
    $r = [System.Diagnostics.Process]::Start($p)
    if (-not $r.WaitForExit($min * 60000)) { return -1 }
    return $r.ExitCode
}

$restart = $false
$later = $false
$stage = ''
try {
    # everything is downloaded before anything is changed
    $zGrd = Get-Needed 'grd'
    if ($doVfp) { $zVfp = Get-Needed 'vfp' }
    if ($doNet) { $fNet = Get-Needed 'net' }
    Stop-IfAsked

    if ($doNet) {
        Step (T 'Installing .NET Framework 3.5 - please wait, Stop does not work here' 'جارٍ التثبيت، يرجى الانتظار ولا يمكن الإيقاف هنا')
        $log = Join-Path $OutDir 'dotnet35.log'
        $rc = Run-Wait (Join-Path $PSHOME 'powershell.exe') ('-NoProfile -ExecutionPolicy Bypass -File "' + $fNet + '" -LogFile "' + $log + '"') 100
        if ($rc -eq 3010) { $restart = $true }
        elseif ($rc -ne 0) {
            $last = ''
            try { $last = [string](@(Get-Content -LiteralPath $log | Where-Object { $_ -match 'ERROR|could not|timed out' })[-1]) } catch { }
            Stop-Bad ((T '.NET Framework 3.5 could not be installed. Nothing else was changed.' 'تعذر التثبيت، ولم يتغير شيء آخر.') + '  (' + $rc + ')  ' + $last)
        }
        Info '    .NET Framework 3.5  OK'
    }

    if ($doVfp) {
        Step (T 'Installing Visual FoxPro' 'جارٍ تثبيت Visual FoxPro')
        $vd = Join-Path $work 'vfp'
        Expand-Zip $zVfp $vd
        $msi = [string](@(Get-ChildItem -LiteralPath $vd -Recurse | Where-Object { $_.Extension -eq '.msi' })[0].FullName)
        # THE CHANGE FILE IS NEEDED: without it this old setup takes Windows' own
        # SysWOW64\SQLSRV32.dll for an older one and replaces it, at the next restart,
        # with the version of the year 2000 - the "SQL Server" ODBC driver then stops
        # working for every 32-bit program of the PC.
        $mst = Join-Path (Split-Path -Parent $msi) 'keep-windows-sql-driver.mst'
        if (-not (Test-Path -LiteralPath $mst)) { Stop-Bad 'keep-windows-sql-driver.mst ?' }
        $rc = 1618
        for ($i = 0; ($i -lt 20) -and ($rc -eq 1618); $i++) {     # 1618 = Windows is busy with another installation
            if ($i -gt 0) { Start-Sleep -Seconds 15 }
            $rc = Run-Wait (Join-Path $env:SystemRoot 'System32\msiexec.exe') ('/i "' + $msi + '" TRANSFORMS="' + $mst + '" /qn /norestart REBOOT=ReallySuppress ALLUSERS=1 /l*v "' + (Join-Path $OutDir 'vfp-install.log') + '"') 20
        }
        # 3010 = "restart needed": believed only when the tables below do not open
        $later = ($rc -eq 3010)
        if ((-not $later) -and (($rc -ne 0) -or (-not (Has-Vfp)))) { Stop-Bad ((T 'Visual FoxPro could not be installed. Windows Installer answered' 'تعذر تثبيت Visual FoxPro. رد ويندوز') + ' ' + $rc) }
        Info '    Visual FoxPro  OK'
    }
    Stop-IfAsked

    # ---- the GRD folder: made under another name, renamed when it is complete ----
    Step ((T 'Making the GRD folder' 'إنشاء مجلد GRD') + ':  ' + $dir)
    [void](New-Item -ItemType Directory -Path $dest -Force)
    $stage = $dir + ' preparing'
    for ($i = 2; Test-Path -LiteralPath $stage; $i++) { $stage = $dir + ' preparing ' + $i }
    $gd = Join-Path $work 'grd'
    Expand-Zip $zGrd $gd
    $from = [string](@(Get-ChildItem -LiteralPath $gd -Recurse | Where-Object { $_.Name -eq $exeName })[0].DirectoryName)
    if (-not $from) { Stop-Bad ($exeName + ' ?') }
    if ((Run-Exe 'robocopy.exe' @($from, $stage, '/E', '/R:2', '/W:1', '/NFL', '/NDL', '/NP', '/NJH', '/NJS')) -ge 8) { Stop-Bad ((T 'The files could not be copied to' 'تعذر نسخ الملفات إلى') + ' ' + $stage) }
    # GRD keeps its counting tables in its own folder: every user may write there
    [void](Run-Exe 'icacls.exe' @($stage, '/grant', '*S-1-5-32-545:(OI)(CI)M', '/T', '/C', '/Q'))

    # ---- the login, tried for real, and the tables opened, by GRD's own rules ----
    # A separate 32-bit process, as GRD is. Everything goes through the
    # environment; it never prints a password.
    Step (T 'Trying the login and the tables' 'تجربة الدخول والجداول')
    $t = Join-Path $work 'try.ps1'
    [System.IO.File]::WriteAllText($t, @'
$ErrorActionPreference = 'Stop'
try {
    $c = New-Object System.Data.OleDb.OleDbConnection ('Provider=VFPOLEDB;Data Source=' + $env:GRD_DIR)
    $c.Open(); $m = $c.CreateCommand(); $m.CommandText = 'select count(*) from ttkitems'; [void]$m.ExecuteScalar(); $c.Close()
    'VFP=ok'
} catch { 'VFP=' + $_.Exception.GetBaseException().Message }
try {
    $t = [Reflection.Assembly]::LoadFrom($env:GRD_EXE).GetType('UpdateItems.EncDec')
    $o = [Activator]::CreateInstance($t)
    $all = @()
    if ($env:TSC_WIN -ne '1') { $all += ,@($env:TSC_USER, [string]$t.GetMethod('Encrypt').Invoke($o, @([string]$env:TSC_PWD, $true))) }
    else { foreach ($l in $env:GRD_TRY.Split("`n")) { if ($l) { $all += ,@($l.Split("`t")) } } }
    $why = ''; $n = 0
    foreach ($a in $all) {
        $n++
        try {
            $b = New-Object System.Data.SqlClient.SqlConnectionStringBuilder
            $b['Data Source'] = $env:TSC_SERVER; $b['Initial Catalog'] = $env:GRD_DB; $b['Pooling'] = $false; $b['Connect Timeout'] = 15
            $b['User ID'] = $a[0]; $b['Password'] = [string]$t.GetMethod('Decrypt').Invoke($o, @([string]$a[1], $true))
            $c = New-Object System.Data.SqlClient.SqlConnection $b.ConnectionString
            $c.Open(); $m = $c.CreateCommand(); $m.CommandText = 'select count(*) from items'; $q = $m.ExecuteScalar(); $c.Close()
            'LOGIN=' + $n; 'CODE=' + $a[1]; 'ITEMS=' + $q
            exit
        } catch { $why = $_.Exception.GetBaseException().Message }
    }
    'WHY=' + $why
} catch { 'WHY=' + $_.Exception.GetBaseException().Message }
'@, (New-Object System.Text.UTF8Encoding($true)))
    # each different login once (a wrong one is not tried again and again)
    $try = @(); $seen = @{}
    foreach ($s in $sets) { $k = $s.User + "`t" + $s.Code; if ((-not $seen.ContainsKey($k)) -and ($try.Count -lt 4)) { $seen[$k] = 1; $try += $k } }
    $env:GRD_TRY = ($try -join "`n")
    $env:GRD_EXE = Join-Path $from $exeName
    $env:GRD_DIR = $stage
    $env:GRD_DB = $db
    $ErrorActionPreference = 'Continue'
    $ans = @(& (Join-Path $sys32 'WindowsPowerShell\v1.0\powershell.exe') -NoProfile -ExecutionPolicy Bypass -File $t 2>&1 | ForEach-Object { [string]$_ })
    $ErrorActionPreference = 'Stop'
    $got = @{}
    foreach ($l in $ans) { $e = $l.IndexOf('='); if ($e -gt 0) { $got[$l.Substring(0, $e)] = $l.Substring($e + 1) } }
    if ($got['VFP'] -ne 'ok') {
        if ($later -or $restart) { $restart = $true; Warn (T 'The tables could not be opened yet - Windows needs a restart first.' 'تعذر فتح الجداول الآن - يحتاج ويندوز إلى إعادة تشغيل أولاً.') }
        else { Stop-Bad ((T 'Visual FoxPro does not open the tables of GRD:' 'لا يفتح Visual FoxPro جداول GRD:') + ' ' + $got['VFP'] + $(if (Has-SmartControl) { '   ' + $sacText })) }
    }
    if (-not $got['CODE']) {
        Stop-Bad ((T 'No login works for GRD. Go back, connect with "SQL Server login" and the password, then try again.' 'لا يوجد دخول صالح لبرنامج GRD. ارجع واتصل بدخول SQL Server وكلمة المرور ثم حاول مرة أخرى.') + '  ' + $got['WHY'])
    }
    if ($env:TSC_WIN -eq '1') { $user = $try[[int]$got['LOGIN'] - 1].Split("`t")[0] } else { $user = [string]$env:TSC_USER }

    # ---- ServerSetting: server, database, login, code; the other lines stay ----
    $f = Join-Path $stage 'ServerSetting.txt'
    $l = @([System.IO.File]::ReadAllLines($f))
    $l[0] = [string]$env:TSC_SERVER; $l[1] = $db; $l[2] = $user; $l[3] = $got['CODE']
    [System.IO.File]::WriteAllText($f, ($l -join "`r`n"), (New-Object System.Text.UTF8Encoding($true)))
    Info ('    ' + $env:TSC_SERVER + '  /  ' + $db + '  /  ' + $user + '   ' + (T 'login works, items:' 'الدخول يعمل، الأصناف:') + ' ' + $got['ITEMS'])

    [System.IO.Directory]::Move($stage, $dir)
    $stage = ''
} finally {
    if ($stage -and (Test-Path -LiteralPath $stage)) { try { [System.IO.Directory]::Delete($stage, $true) } catch { } }
    try { [System.IO.Directory]::Delete($work, $true) } catch { }
    foreach ($x in 'GRD_TRY', 'GRD_EXE', 'GRD_DIR', 'GRD_DB') { [Environment]::SetEnvironmentVariable($x, $null) }
}

if ($V['link'] -eq '1') {
    Step (T 'Desktop shortcut' 'اختصار سطح المكتب')
    try {
        # for every user of the PC, otherwise only for this one; a shortcut of that
        # name that opens something else stays as it is
        $ws = New-Object -ComObject WScript.Shell
        $exe = Join-Path $dir $exeName
        foreach ($w in 'AllUsersDesktop', 'Desktop') {
            $desk = $ws.SpecialFolders.Item($w)
            $k = Join-Path $desk ($name + '.lnk')
            for ($i = 2; (Test-Path -LiteralPath $k) -and ($ws.CreateShortcut($k).TargetPath -ne $exe); $i++) { $k = Join-Path $desk ($name + ' ' + $i + '.lnk') }
            $s = $ws.CreateShortcut($k)
            $s.TargetPath = $exe
            $s.WorkingDirectory = $dir
            try { $s.Save(); break } catch { if ($w -eq 'Desktop') { throw } }
        }
        Info ('    ' + $k)
    } catch { Warn ((T 'The shortcut could not be made:' 'تعذر إنشاء الاختصار:') + ' ' + $_.Exception.GetBaseException().Message) }
}
Good ((T 'Done. GRD is ready' 'تم. برنامج GRD جاهز') + ':  ' + $dir)
Info (T 'Open it and update the items first: it starts with an empty item list.' 'افتحه وحدّث الأصناف أولاً، فقائمة الأصناف تبدأ فارغة.')
if ($restart) { Warn (T 'Windows asks for a restart to finish the installation. Restart before opening GRD.' 'يطلب ويندوز إعادة التشغيل لإكمال التثبيت. أعد التشغيل قبل فتح GRD.') }
#@EOF
