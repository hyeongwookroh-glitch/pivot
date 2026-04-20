# Stop hook — mark session end in today's notes

$PivotMemory = if ($env:PIVOT_MEMORY_DIR) { $env:PIVOT_MEMORY_DIR } else { "$env:USERPROFILE\Documents\Pivot_Memory" }
$SessionDir = "$PivotMemory\session_notes\pivot"
$today = Get-Date -Format "yyyy-MM-dd"
$SessionFile = "$SessionDir\$today.md"

if (Test-Path $SessionFile) {
    $now = Get-Date -Format "HH:mm"
    Add-Content $SessionFile ""
    Add-Content $SessionFile "---"
    Add-Content $SessionFile "_Session ended: ${now}_"
}
