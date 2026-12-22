# SQL Manager shortcuts - how to add or change one

The **Special shortcuts** button on the first page of SQL Manager reads this folder every
time it is opened. A new or changed shortcut therefore appears on every PC by
itself; no new version of the program is needed.

| To do this | Do this |
|---|---|
| Add a shortcut | Upload its `.ps1` file here and add the file name to `list.txt` |
| Change one | Edit its `.ps1` file |
| Hide one | Put `#` in front of its name in `list.txt` |
| Change what "Open a new year" deletes | Edit the `#@FIELD` line and the `$groups` table in `new-year.ps1` |

GitHub can take up to 5 minutes to hand out a changed file. **Reload** in the
window reads it again.

## Names a shortcut must not use

The file runs inside the runner, so a variable at the top of the file can overwrite
the runner's own. Never use `$cn` (the SQL connection), `$Out`, `$OutDir`, `$enc`,
`$end`, `$V`, `$Phase`, `$Local`, `$WorkDb` or `$US` for anything else: once `$out`
held a list, and the result could not be written at all. Inside a `function` any
name is safe.

## Starting other programs

Use `Run-Exe`. With `ProcessStartInfo`, always set `WorkingDirectory` (for example
`$env:SystemRoot`): the first SQL Manager with this button starts the script in a
folder a 64-bit program cannot see, and Windows then answers "The directory name
is invalid".

## Files a shortcut needs

Setups and folders do not go in the program. Put them in a **release** of this
repository (Releases > Draft a new release), and let the script download them.
`grd-setup.ps1` is the example: the `$base` link and the `$need` table hold the
file names and their SHA-256. After replacing a file, change its `sha` too
(`Get-FileHash file`), or the shortcut refuses it.

Clean the files first: no server names, passwords or customer tables.

## Keep it safe

* The files run **as administrator** on every PC where a shortcut is used. Whoever
  can change this folder controls those PCs: use two-factor login on the GitHub
  account.
* The repository is **public**: never write a password or customer data here.
* A file must end with its last line (`#@EOF`, and `#EOF` in `list.txt`). A file
  without it counts as half downloaded and is not used.
* Try a change on a test database first.

## A shortcut file

The first lines describe the window. Text is `English | Arabic`.

```
#@ID: my-shortcut
#@API: 1
#@TITLE: My shortcut | اختصاري
#@NOTE: What it does. | ماذا يفعل.
#@NEEDS: local
#@BUTTON: Start | ابدأ
#@FIELD: db   | list   | Database  | القاعدة | | refresh
#@FIELD: days | text   | Days      | الأيام  | 30 |
#@FIELD: dir  | folder | Folder    | المجلد  | |
#@FIELD: mode | choice | How       | الطريقة | a | | a=First way~الأولى ; b=Second way~الثانية
#@GROUP: Options | خيارات
#@FIELD: log  | check  | Write a log | كتابة سجل | 1 |
#@END
```

* `NEEDS: local` - only on the server's own PC. Leave the line out otherwise.
* `API: 1` - a program that is too old for a higher number says so and does not run it.
* A field is `name | kind | English | Arabic | default | flags | choices`.
  `refresh` runs `Init` again when that list changes.

Below `#@END` is ordinary PowerShell (keep it 2.0 compatible for Windows 7). The
file runs three times; `$Phase` says which:

```powershell
if ($Phase -eq 'Init') {                      # fill the lists and defaults
    Set-Choices 'db' @(SqlRows "SELECT name FROM sys.databases WHERE database_id > 4" | ForEach-Object { $_.name })
    Set-Field 'db' $WorkDb
    return
}
if (-not $V['db']) { Stop-Bad (T 'Choose a database.' 'اختر قاعدة.') }
Plan (T ('Database:  ' + $V['db']) 'القاعدة')   # shown before "Start now?"
if ($Phase -ne 'Run') { return }              # Check changes nothing
Step (T 'Working' 'جارٍ العمل')
[void](Sql 'SELECT 1' $V['db'])
Good (T 'Done' 'تم')
#@EOF
```

| Command | What it does |
|---|---|
| `$V['name']` | value of a field; a tick is `'1'` or `'0'` |
| `$WorkDb`, `$Local`, `$OutDir` | selected database, server is this PC, folder for files to keep |
| `T 'en' 'ar'` | one text in both languages |
| `Plan` `Step` `Info` `Good` `Warn` | a line in the window; warnings are repeated at the end |
| `Stop-Bad text` | end with an error |
| `Stop-IfAsked` | end here if the user pressed Stop - call it only where stopping is safe |
| `Progress done total` | percentage |
| `Sql q db`, `SqlVal q db`, `SqlRows q db` | run a query (no time limit) |
| `Q name`, `N text` | `[name]`, `N'text'` with quotes made safe - always use them |
| `Grant-Sql path` | let the SQL Server service use a folder or file |
| `Run-Exe exe @(args)` | run a console program, returns its exit code |
| `Is-Admin` | running as administrator? |
