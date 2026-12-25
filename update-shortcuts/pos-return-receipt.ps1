#@TITLE: Return receipt like the sale receipt | إيصال المرتجع مثل إيصال المبيعات
#@NOTE: Writes the sale / return condition in the sale receipt, then makes the return receipt from a copy of it. | يكتب شرط المبيعات والمرتجع في إيصال المبيعات، ثم ينشئ إيصال المرتجع من نسخة منه.
#@END

# ============ CHANGE ONLY THESE LINES ========================================
$sale   = 'reports\Pos_Sale_rpt.frx'        # changed FIRST: the words become the condition
$return = 'reports\Pos_RSale_rpt.frx'       # removed; the copy gets this name
$copy   = 'reports\Pos_RSale_rpt_new.frx'   # the name of the copy while it is made

# The words to look for. Not in the sale receipt = nothing is done.
$word = 'مبيعات نقدية'

# THE CONDITION that takes the place of these words in the sale receipt (and so
# also in its copy, the return receipt). A PC that already has a condition keeps
# it: a new one written here reaches only receipts that still have the words.
# Write it on the line between @' and '@ just as in the report designer, for example
#   [IIf([pos_dtl.type]==0,"text 1","text 2")]
$condition = @'
[IIf( [pos_dtl.type] ==0," فاتورة مرتجع","فاتورة مبيعات")]
'@

# How this text box behaves: a text that is too wide is made
# narrower (Auto shrink = FontWidth) and stays on one line (Word wrap = off).
$look = ' WordWrap="false" AutoShrink="FontWidth"'
# =============================================================================

function Print-Of([string]$rel) { return [BitConverter]::ToString((New-Object Security.Cryptography.SHA1CryptoServiceProvider).ComputeHash([IO.File]::ReadAllBytes((Full $rel)))) }

if (-not (Has-File $sale)) { Info (T ($sale + ': not in this folder, nothing to do') 'الملف غير موجود'); return }
$bad = @(Report-Problems $sale)
if ($bad.Count -gt 0) { Stop-Bad ($sale + ': nothing was changed - ' + ($bad -join ', ')) }

# 1. are the words in a text box?
$text = Read-Text $sale
$ready = $false; $old = @(); $new = @()
$put = $condition.Trim().Replace('&', '&amp;').Replace('"', '&quot;').Replace('<', '&lt;').Replace('>', '&gt;')
foreach ($m in [regex]::Matches($text, '<TextObject [^<>]*>')) {
    $a = [regex]::Match($m.Value, ' Text="([^"]*)"')
    if (-not $a.Success) { continue }
    $v = $a.Groups[1].Value
    if ($put -and $v.Contains($put)) { $ready = $true; continue }   # done by an earlier update
    $p = $v.IndexOf($word)
    if ($p -lt 0) { continue }
    $left = $v.Substring(0, $p)
    # inside [ ]: the sale receipt has a condition of its own, it stays as it is
    if ($left.Split('[').Length -gt $left.Split(']').Length) { $ready = $true; continue }
    $old += $m.Value
    $tag = [regex]::Replace($m.Value, ' (AllowExpressions|WordWrap|AutoShrink)="[^"]*"', '')
    $new += $tag.Replace($a.Value, (' Text="' + $v.Replace($word, $put) + '"' + $look))
}
if (($old.Count -eq 0) -and -not $ready) { Info (T ($sale + ': "' + $word + '" is not in it, nothing was changed') 'النص غير موجود، لم يتم تغيير أي شيء'); return }

# a slip in the condition would only show when a customer prints: look at it now
if ($old.Count -gt 0) {
    if ((-not $put) -or ($put -like '*WRITE-THE-CONDITION*')) { Stop-Bad (T 'The condition is not written in pos-return-receipt.ps1 yet.' 'لم تتم كتابة الشرط بعد') }
    $c = $condition
    if (($c.Split('[').Length -ne $c.Split(']').Length) -or ($c.Split('(').Length -ne $c.Split(')').Length) -or ($c.Split('"').Length % 2 -eq 0)) { Stop-Bad 'the condition is not complete: a [ ] ( ) or " is missing' }
    foreach ($f in [regex]::Matches($c, '\[(\w+)\.(\w+)\]')) {
        if ($text -notmatch ('(?s)<TableDataSource Name="' + $f.Groups[1].Value + '"(?:(?!</TableDataSource>).)*<Column Name="' + $f.Groups[2].Value + '"')) { Stop-Bad ('the condition uses ' + $f.Value + ', which is not in the sale receipt') }
    }
}

# 2. the sale receipt FIRST (Change-Text keeps the old file in _ts_update_backup,
#    and everything goes back by itself when a later step fails)
for ($i = 0; $i -lt $old.Count; $i++) {
    if ((Find-Text $sale $old[$i]) -lt 1) { continue }     # two boxes that are exactly the same
    if ((Change-Text $sale $old[$i] $new[$i]) -lt 1) { Stop-Bad ($sale + ': the text could not be changed') }
}
$bad = @(Report-Problems $sale)
if ($bad.Count -gt 0) { Stop-Bad ($sale + ': ' + ($bad -join ', ')) }
$done = Print-Of $sale

# then an exact copy of it, with another name
Copy-File $sale $copy
if ((Print-Of $copy) -ne $done) { Stop-Bad ($copy + ': is not the same as the sale receipt') }

# 3. remove the old return receipt and give the copy its name
if ((Has-File $return) -and ((Print-Of $return) -eq (Print-Of $copy))) {
    Remove-File $copy
    Good (T ($return + ': is already right') 'إيصال المرتجع صحيح')
} else {
    Remove-File $return
    Rename-File $copy ([IO.Path]::GetFileName($return))
    Good (T ($return + ': made from the sale receipt') 'تم إنشاء إيصال المرتجع من إيصال المبيعات')
}

# 4. both receipts must now be the same
if (((Print-Of $sale) -ne $done) -or ((Print-Of $return) -ne $done)) { Stop-Bad ($return + ': is not the same as the sale receipt') }
#@EOF
