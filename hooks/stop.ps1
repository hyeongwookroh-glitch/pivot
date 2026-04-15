# Stop hook — mark session end in today's notes

$PatrascheMemory = if ($env:PATRASCHE_MEMORY_DIR) { $env:PATRASCHE_MEMORY_DIR } else { "$env:USERPROFILE\Documents\Patrasche_Memory" }
$SessionDir = "$PatrascheMemory\session_notes\patrasche"
$today = Get-Date -Format "yyyy-MM-dd"
$SessionFile = "$SessionDir\$today.md"

if (Test-Path $SessionFile) {
    $now = Get-Date -Format "HH:mm"
    Add-Content $SessionFile ""
    Add-Content $SessionFile "---"
    Add-Content $SessionFile "_Session ended: ${now}_"
}
