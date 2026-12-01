# Usage: ./make_pdf.ps1 -RepoUrl https://github.com/<user>/<repo>
#        [-Signature "C:\path\to\signature.png"]   (kept outside the repo)
#        [-DueDate "3 December 2026"]
# Firebase console screenshots go in ..\screenshots\firebase\auth.png and firestore.png
param(
  [string]$RepoUrl = "https://github.com/YOUR-USERNAME/pawcare-firebase-crud",
  [string]$Signature = "",
  [string]$DueDate = "",
  [string]$SubmitDate = (Get-Date -Format "d MMMM yyyy")
)
$dir = $PSScriptRoot
$shots = Join-Path (Split-Path $dir -Parent) "screenshots"

$sig = ""
if ($Signature -and (Test-Path $Signature)) {
  $uri = "file:///" + ($Signature -replace '\\', '/')
  $sig = "<img src=`"$uri`" style=`"height:44px;mix-blend-mode:multiply`">"
}

function Get-FirebaseFigure($file, $caption, $num) {
  $path = Join-Path $shots "firebase\$file"
  if (Test-Path $path) {
    return "<figure class=`"wide`"><img src=`"../screenshots/firebase/$file`" style=`"max-height:105mm`"><figcaption><b>Screenshot ${num}:</b> $caption</figcaption></figure>"
  }
  return "<div class=`"missing`">Add screenshots\firebase\$file</div>"
}

$html = Get-Content "$dir\report.html" -Raw -Encoding UTF8
$html = $html.Replace('{{REPO_URL}}', $RepoUrl)
$html = $html.Replace('{{SIGNATURE}}', $sig)
$html = $html.Replace('{{DUE_DATE}}', $DueDate)
$html = $html.Replace('{{SUBMIT_DATE}}', $SubmitDate)
$html = $html.Replace('{{FB_AUTH}}', (Get-FirebaseFigure "auth.png" "Registered users in Firebase Authentication" 21))
$html = $html.Replace('{{FB_FIRESTORE}}', (Get-FirebaseFigure "firestore.png" "Service records in Cloud Firestore" 22))

$tmp = "$dir\_render.html"
Set-Content $tmp $html -Encoding UTF8
$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
$out = "$dir\TMA3084_Lab7_102208_SyazwanBinSalleh.pdf"
& $chrome --headless=new --disable-gpu --no-pdf-header-footer --print-to-pdf="$out" "file:///$($tmp -replace '\\','/')" 2>$null
Start-Sleep -Seconds 3
Remove-Item $tmp
Write-Output "PDF: $out"
