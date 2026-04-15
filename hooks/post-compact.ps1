# PostCompact hook — re-inject critical context after context compaction

$RepoRoot = Split-Path -Parent $PSScriptRoot
$PatrascheMemory = if ($env:PATRASCHE_MEMORY_DIR) { $env:PATRASCHE_MEMORY_DIR } else { "$env:USERPROFILE\Documents\Patrasche_Memory" }
$SessionDir = "$PatrascheMemory\session_notes\patrasche"
$MemoryDir = "$RepoRoot\.claude\memory"

Write-Output "=== [Patrasche PostCompact Recovery] ==="
Write-Output ""

Write-Output "## Core Persona"
Write-Output ""
Get-Content "$RepoRoot\CLAUDE.md"
Write-Output ""

$checkpointPaths = @("$PatrascheMemory\checkpoint.md", "$MemoryDir\checkpoint.md")
foreach ($cp in $checkpointPaths) {
    if (Test-Path $cp) {
        Write-Output "## Checkpoint (recovered --- act on this IMMEDIATELY)"
        Write-Output ""
        Get-Content $cp
        Write-Output ""
        Remove-Item $cp
        break
    }
}

$today = Get-Date -Format "yyyy-MM-dd"
$todayFile = "$SessionDir\$today.md"
if (Test-Path $todayFile) {
    Write-Output "## Session Notes ($today)"
    Write-Output ""
    Get-Content $todayFile
    Write-Output ""
}

if (Test-Path "$MemoryDir\MEMORY.md") {
    Write-Output "## Memory Index"
    Write-Output ""
    Get-Content "$MemoryDir\MEMORY.md"
    Write-Output ""
}

Write-Output "=== [PostCompact Recovery Complete] ==="
