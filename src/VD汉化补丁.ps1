param([string]$Root)
$ErrorActionPreference='Stop'
$root=if($Root){$Root}else{Split-Path -Parent $MyInvocation.MyCommand.Path}
$exe=Join-Path $root 'VirtualDesktop.Streamer.exe'
$log=Join-Path $root 'VD汉化补丁.log'
if(!(Test-Path -LiteralPath $exe)){Write-Error '未找到 VirtualDesktop.Streamer.exe';exit 2}
Get-Process -Name 'VirtualDesktop.Streamer' -ErrorAction SilentlyContinue|Stop-Process -Force -ErrorAction SilentlyContinue
$ver=(Get-Item $exe).VersionInfo.ProductVersion
$bak="$exe.bak.$($ver -replace '[^0-9A-Za-z._-]','_')"
if(!(Test-Path $bak)){Copy-Item $exe $bak -Force}
$translations=[ordered]@{'Settings...'='设置...';'Launch Game...'='启动游戏...';'Disconnect'='断开连接';'Exit'='退出';'Enabled'='已启用';'Disabled'='已禁用';'Accounts'='账户';'BINDINGS'='按键绑定';'OPTIONS'='选项';'ADVANCED'='高级';'MEDIA'='媒体';'ABOUT'='关于';'Add account'='添加账户';'Save'='保存';'Cancel'='取消';'Close'='关闭';'Preferred Codec'='首选编码';'Gamepad Emulation'='手柄模拟';'Audio Streaming'='音频串流';'Allow remote connections'='允许远程连接';'Automatically adjust bitrate'='自动调整码率';'Start with Windows'='随 Windows 启动';'Start minimized in tray'='启动后最小化到托盘';'Use touch input'='使用触控输入';'Lock computer on disconnect'='断开连接时锁定电脑';'Auto-select microphone'='自动选择麦克风';'Reset to Defaults'='恢复默认设置';'Screenshots'='截图';'Videos'='视频';'Remove'='移除';'Version:'='版本：';'Check for updates...'='检查更新...';'Show logs'='显示日志';'Virtual Desktop Streamer is connected'='Virtual Desktop Streamer 已连接';'Virtual Desktop Streamer is ready'='Virtual Desktop Streamer 已就绪';'Are you sure you want to continue?'='确定要继续吗？';'Updater not available.'='更新程序不可用。';'No updates are currently available.'='当前没有可用更新。';'Protected content blocked'='受保护内容已阻止';'Restart now?'='现在重启吗？';'Downloading...'='正在下载...'}
$bytes=[IO.File]::ReadAllBytes($exe);$ok=0;$miss=0
foreach($pair in $translations.GetEnumerator()){$old=[Text.Encoding]::ASCII.GetBytes([string]$pair.Key);$new=[Text.Encoding]::UTF8.GetBytes([string]$pair.Value);$found=0;for($i=0;$i -le $bytes.Length-$old.Length;$i++){ $match=$true;for($j=0;$j -lt $old.Length;$j++){if($bytes[$i+$j]-ne $old[$j]){$match=$false;break}};if($match){if($new.Length -le $old.Length){[Array]::Copy($new,0,$bytes,$i,$new.Length);for($j=$new.Length;$j -lt $old.Length;$j++){$bytes[$i+$j]=0x20};$found++;$i+=$old.Length-1}}};if($found){$ok+=$found}else{$miss++}}
[IO.File]::WriteAllBytes($exe,$bytes);@("版本: $ver","成功替换: $ok","未匹配: $miss","备份: $bak")|Set-Content $log -Encoding UTF8
Write-Host "汉化完成：成功 $ok，未匹配 $miss" -ForegroundColor Green
