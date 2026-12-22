param([string]$BoardPath,[string]$RootPath)
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$ErrorActionPreference='Stop'
$config=Join-Path $BoardPath 'Board.local.json'
$legacy=Join-Path $RootPath '@Resources\Config\Local\Departures.json'
$source=if(Test-Path $config){$config}elseif(Test-Path $legacy){$legacy}else{Join-Path $RootPath '@Resources\Config\Departures.example.json'}
$c=Get-Content -LiteralPath $source -Raw -Encoding UTF8 | ConvertFrom-Json
$form=New-Object Windows.Forms.Form
$form.Text='AnlexDesktop - Odjezdy'
$form.Size=New-Object Drawing.Size(460,300)
$form.StartPosition='CenterScreen'
$label=New-Object Windows.Forms.Label
$label.Text='Zastavky (jeden presny nazev na radek)'
$label.SetBounds(12,12,420,22)
$form.Controls.Add($label)
$stops=New-Object Windows.Forms.TextBox
$stops.Multiline=$true
$stops.ScrollBars='Vertical'
$stops.SetBounds(12,40,420,120)
$stops.Text=($c.stops -join [Environment]::NewLine)
$form.Controls.Add($stops)
function Button($title,$x,$action){
 $b=New-Object Windows.Forms.Button
 $b.Text=$title;$b.SetBounds($x,180,130,32);$b.Add_Click($action);$form.Controls.Add($b)
}
function SaveBoard($dest){
 $names=@($stops.Lines | ForEach-Object {$_.Trim()} | Where-Object {$_} | Select-Object -Unique)
 if(!$names.Count){throw 'Zadej alespon jednu zastavku.'}
 @{stops=$names;lines=@();platforms=@()} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $dest 'Board.local.json') -Encoding UTF8
}
Button 'Ulozit' 12 {
 try { SaveBoard $BoardPath; $form.Close() } catch {[Windows.Forms.MessageBox]::Show($_.Exception.Message)}
}
Button 'Nova tabule' 152 {
 try {
 $base=Join-Path $RootPath 'Departures'
 $dest=Join-Path $base ('Board-'+[guid]::NewGuid().ToString('N').Substring(0,8))
 New-Item -ItemType Directory -Path $dest | Out-Null
 # Keep the generated skin in sync via a copy of the current template.
 Set-Content -LiteralPath (Join-Path $dest 'Departures.ini') -Value "[Rainmeter]`r`n@Include=#@#..\Departures\Departures.ini" -Encoding Unicode
 SaveBoard $dest
 [Windows.Forms.MessageBox]::Show('Rainmeter: Refresh all, Manage, Departures, '+(Split-Path $dest -Leaf)+', Load.')
 } catch {[Windows.Forms.MessageBox]::Show($_.Exception.Message)}
}
Button 'Zavrit' 292 {$form.Close()}
[void]$form.ShowDialog()
