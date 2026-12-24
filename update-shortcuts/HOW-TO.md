# TreesoftUpdate shortcuts - how to add or change one

The **Shortcuts** section of the **Advanced** window of TreesoftUpdate reads this folder each time the updater
starts. A new or changed shortcut reaches every PC by itself; no new updater is needed.
(Database scripts are something else: they stay in **Advanced** and `update-scripts`.)

| To do this | Do this |
|---|---|
| Add a shortcut | Upload its `.ps1` file here and add a line to `list.txt` |
| Run it with every update | `name.ps1 \| default` in `list.txt` |
| Run it only when ticked | `name.ps1 \| ask` |
| Hide it | Put `#` in front of its line |
| Send a file with it | Upload the file to `files/` and write a `#@FILE:` line |

GitHub can take up to 5 minutes to hand out a changed file.

## A shortcut file

```powershell
#@TITLE: New sales report | تقرير مبيعات جديد
#@NOTE: What it does. | ماذا يفعل.
#@FILE: sales-new.rdlc
#@END
Put-File 'sales-new.rdlc' 'reports\Sal_Tran_Tax_rpt1.rdlc'
#@EOF
```

Save it as UTF-8. The last line must be `#@EOF`. `#@FILE` is only needed for files of
`files/`; use one line per file, with a name in English letters. Below `#@END` is ordinary
PowerShell (keep it 2.0 compatible for Windows 7).

| Command | What it does |
|---|---|
| `Has-File 'reports\a.rdlc'` | is the file there? |
| `Remove-File 'reports\a.rdlc'` | remove it |
| `Copy-File 'reports\b.rdlc' 'reports\a.rdlc'` | copy b, and name the copy a |
| `Rename-File 'reports\a.rdlc' 'c.rdlc'` | rename it |
| `Put-File 'new.rdlc' 'reports\a.rdlc'` | put a file of `files/` in place |
| `Find-Text 'reports\a.rdlc' 'text'` | how many times the text is in it |
| `Change-Text 'reports\a.rdlc' 'old' 'new'` | change a text inside it |
| `Report-Problems 'reports\a.rdlc'` | broken syntax, or a field or parameter name the report does not have (nothing = fine) |
| `Info` `Good` `Warn` text | a line in the window; warnings are repeated at the end |
| `Stop-Bad text` | stop with an error and undo |
| `T 'en' 'ar'` | one text in both languages |
| `$Treesoft` | the full path of the Treesoft folder |

## What is safe by itself

* Every file is kept in `_ts_update_backup\shortcuts\<date>` before it is changed.
* A shortcut that fails is undone: all its files are put back.
* Databases (`DB\`, .mdf, .ldf, .bak) and `ServerSetting.txt` are refused.
* `Change-Text` refuses a change that would break the report.
* This is only true for the commands above. Do not change files with other commands.

A `default` shortcut runs with EVERY update, so it must do no harm the second time.
Try it with `ask` on one PC first, then change it to `default`.

This repository is public: no passwords, no customer data.
