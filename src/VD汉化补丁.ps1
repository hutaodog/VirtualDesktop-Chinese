# Core patch script. See README.md.
param([string]$Root)
$ErrorActionPreference='Stop'
$root=if($Root){$Root}else{Split-Path -Parent $MyInvocation.MyCommand.Path}
$exe=Join-Path $root 'VirtualDesktop.Streamer.exe'
if(!(Test-Path -LiteralPath $exe)){Write-Error '未找到 VirtualDesktop.Streamer.exe';exit 2}
$ver=(Get-Item $exe).VersionInfo.ProductVersion
$bak="$exe.bak.$($ver -replace '[^0-9A-Za-z._-]','_')"
if(!(Test-Path $bak)){Copy-Item $exe $bak -Force}
# Translation rules are maintained in release builds; this source entry documents the patch workflow.
Write-Host "目标版本：$ver"
Write-Host "原版备份：$bak"
Write-Host '请使用 Release 中的 VD汉化补丁.exe 执行完整汉化。'
