#@TITLE: Return receipt like the sale receipt | إيصال المرتجع مثل إيصال المبيعات
#@NOTE: Makes the POS return receipt from a copy of the sale receipt. The sale receipt itself is not changed. | ينشئ إيصال المرتجع من نسخة من إيصال المبيعات. إيصال المبيعات نفسه لا يتغير.
#@END

# ============ CHANGE ONLY THESE LINES ========================================
$sale   = 'reports\Pos_Sale_rpt.frx'        # only READ, never changed
$return = 'reports\Pos_RSale_rpt.frx'       # removed; the copy gets this name
$copy   = 'reports\Pos_RSale_rpt_new.frx'   # the name of the copy while it is made

# The words to look for. Not in the sale receipt = nothing is done.
$word = 'مبيعات نقدية'

# THE CONDITION that takes the place of these words in the copy. Write it on the
# line between @' and '@ just as in the report designer, for example
#   [IIf([pos_dtl.type]==0,"text 1","text 2")]
$condition = @'
[IIf( [pos_dtl.type] ==0," فاتورة مرتجع","فاتورة مبيعات")]
'@

# How this text box behaves in the copy: a text that is too wide is made
# narrower (Auto shrink = FontWidth) and stays on one line (Word wrap = off).
$look = ' WordWrap="false" AutoShrink="FontWidth"'
# =============================================================================

function Print-Of([string]$rel) { return [BitConverter]::ToString((New-Object Security.Cryptography.SHA1CryptoServiceProvider).ComputeHash([IO.File]::ReadAllBytes((Full $rel)))) }

if (-not (Has-File $sale)) { Info (T ($sale + ': not in this folder, nothing to do') 'الملف غير موجود'); return }
$bad = @(Report-Problems $sale)
if ($bad.Count -gt 0) { Stop-Bad ($sale + ': cannot be copied - ' + ($bad -join ', ')) }
$before = Print-Of $sale

# 1. are the words in a text box?
$text = Read-Text $sale
$ready = $false; $old = @(); $new = @()
$put = $condition.Trim().Replace('&', '&amp;').Replace('"', '&quot;').Replace('<', '&lt;').Replace('>', '&gt;')
foreach ($m in [regex]::Matches($text, '<TextObject [^<>]*>')) {
    $a = [regex]::Match($m.Value, ' Text="([^"]*)"')
    if (-not $a.Success) { continue }
    $v = $a.Groups[1].Value
    $p = $v.IndexOf($word)
    if ($p -lt 0) { continue }
    $left = $v.Substring(0, $p)
    # inside [ ]: the sale receipt has a condition of its own, copy it as it is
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

# 2. a copy with another name, with the condition in it
Copy-File $sale $copy
for ($i = 0; $i -lt $old.Count; $i++) { if ((Change-Text $copy $old[$i] $new[$i]) -lt 1) { Stop-Bad ($copy + ': the text could not be changed') } }
$bad = @(Report-Problems $copy)
if ($bad.Count -gt 0) { Stop-Bad ($copy + ': ' + ($bad -join ', ')) }

# 3. remove the old return receipt and give the copy its name
if ((Has-File $return) -and ((Print-Of $return) -eq (Print-Of $copy))) {
    Remove-File $copy
    Good (T ($return + ': is already right') 'إيصال المرتجع صحيح')
} else {
    Remove-File $return
    Rename-File $copy ([IO.Path]::GetFileName($return))
    Good (T ($return + ': made from the sale receipt') 'تم إنشاء إيصال المرتجع من إيصال المبيعات')
}

# 4. the sale receipt must be exactly what it was
if ((Print-Of $sale) -ne $before) { Stop-Bad ($sale + ': changed while this was running') }
#@EOF
