# SessionStart hook — load previous session context before first response

$RepoRoot = Split-Path -Parent $PSScriptRoot
$PatrascheMemory = if ($env:PATRASCHE_MEMORY_DIR) { $env:PATRASCHE_MEMORY_DIR } else { "$env:USERPROFILE\Documents\Patrasche_Memory" }
$SessionDir = "$PatrascheMemory\session_notes\patrasche"
$MemoryDir = "$RepoRoot\.claude\memory"

Write-Output "=== [Patrasche Session Startup] ==="
Write-Output ""

if (!(Test-Path $SessionDir)) { New-Item -ItemType Directory -Path $SessionDir -Force | Out-Null }

Write-Output "## Session Notes"
Write-Output ""

$HasPending = $false
$files = Get-ChildItem "$SessionDir\*.md" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 3

foreach ($f in $files) {
    $content = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
    if ($content -match "### Pending") {
        Write-Output "### $($f.Name) --- HAS PENDING"
        $lines = Get-Content $f.FullName
        $show = $false
        $count = 0
        foreach ($line in $lines) {
            if ($line -match "^### Pending") { $show = $true }
            if ($show) {
                Write-Output $line
                $count++
                if ($count -ge 20) { break }
            }
        }
        Write-Output ""
        $HasPending = $true
    } else {
        Write-Output "### $($f.Name) --- no pending items"
    }
}

if ($HasPending) {
    Write-Output "Pending items found above. Address before new work."
    Write-Output ""
}

if (Test-Path "$MemoryDir\MEMORY.md") {
    Write-Output "## Memory Index"
    Write-Output ""
    Get-Content "$MemoryDir\MEMORY.md"
    Write-Output ""
}

Write-Output "=== [Session Startup Complete] ==="
