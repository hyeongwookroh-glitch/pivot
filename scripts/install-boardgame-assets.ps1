# Patrasche — Kenney SFX packs auto-installer (Windows PowerShell)
# CC0 license, free for commercial/personal use

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = Split-Path -Parent $ScriptDir
$TargetDir = Join-Path $RootDir "assets\sfx\kenney"

New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null

$Packs = @(
  @{ Name = "ui-audio";         Url = "https://kenney.nl/media/pages/assets/ui-audio/e19c9b1814-1677590494/kenney_ui-audio.zip" },
  @{ Name = "interface-sounds"; Url = "https://kenney.nl/media/pages/assets/interface-sounds/d23a84242e-1677589452/kenney_interface-sounds.zip" },
  @{ Name = "impact-sounds";    Url = "https://kenney.nl/media/pages/assets/impact-sounds/8aa7b545c9-1677589768/kenney_impact-sounds.zip" },
  @{ Name = "digital-audio";    Url = "https://kenney.nl/media/pages/assets/digital-audio/7492b26e77-1677590265/kenney_digital-audio.zip" },
  @{ Name = "casino-audio";     Url = "https://kenney.nl/media/pages/assets/casino-audio/f578a13f51-1721639069/kenney_casino-audio.zip" },
  @{ Name = "rpg-audio";        Url = "https://kenney.nl/media/pages/assets/rpg-audio/706161bc16-1677590336/kenney_rpg-audio.zip" }
)

Write-Host "[Kenney SFX installer] target: $TargetDir"

foreach ($pack in $Packs) {
  $Dest = Join-Path $TargetDir $pack.Name

  if ((Test-Path $Dest) -and ((Get-ChildItem $Dest -ErrorAction SilentlyContinue).Count -gt 0)) {
    Write-Host "  [skip] $($pack.Name) (already installed)"
    continue
  }

  $Tmp = [System.IO.Path]::GetTempFileName() + ".zip"
  Write-Host "  [dl]   $($pack.Name)"
  try {
    Invoke-WebRequest -Uri $pack.Url -OutFile $Tmp -UseBasicParsing
  } catch {
    Write-Host "  [fail] $($pack.Name) — download failed. Manual: $($pack.Url)"
    Remove-Item $Tmp -ErrorAction SilentlyContinue
    continue
  }

  New-Item -ItemType Directory -Path $Dest -Force | Out-Null
  try {
    Expand-Archive -Path $Tmp -DestinationPath $Dest -Force
    Write-Host "  [ok]   $($pack.Name) -> $Dest"
  } catch {
    Write-Host "  [fail] $($pack.Name) — unzip failed. File kept at: $Tmp"
    continue
  }
  Remove-Item $Tmp -ErrorAction SilentlyContinue
}

Write-Host "[Kenney SFX installer] done"
